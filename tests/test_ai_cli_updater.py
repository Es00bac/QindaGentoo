"""Offline integrity and publication regressions for the release updater."""
import hashlib
import gzip
import importlib.util
import os
from pathlib import Path
import subprocess
import sys
import tempfile
import unittest
from unittest.mock import patch


SOURCE = Path(__file__).resolve().parents[1] / "app-portage/qinda-ai-cli-updater/files/qinda-ai-cli-update-v3.py"
sys.path.insert(0, str(SOURCE.parent))
SPEC = importlib.util.spec_from_file_location("qinda_ai_update", SOURCE)
updater = importlib.util.module_from_spec(SPEC)
sys.modules[SPEC.name] = updater
PREVIOUS_BYTECODE_SETTING = sys.dont_write_bytecode
sys.dont_write_bytecode = True
SPEC.loader.exec_module(updater)
sys.dont_write_bytecode = PREVIOUS_BYTECODE_SETTING


class ReleaseTests(unittest.TestCase):
    def codex_metadata(self):
        return {"tag_name": "rust-v0.166.0", "assets": [{
            "name": updater.CODEX_ASSET, "digest": "sha256:" + "a" * 64,
            "browser_download_url": f"{updater.CODEX_BASE}/releases/0.166.0/{updater.CODEX_ASSET}",
        }]}

    def test_only_stable_versions_can_enter_urls_and_recipes(self):
        for value in ["../1.2.3", "1.2.3-alpha.1", "1.2", "1.2.3\n", "1.2.3;id", None]:
            with self.subTest(value=value), self.assertRaises(ValueError):
                updater.version(value)
        self.assertEqual(updater.version("0.166.0"), (0, 166, 0))

    def test_codex_requires_matching_tag_digest_and_official_url(self):
        channel = {"tag_name": "rust-v0.166.0"}
        self.assertEqual(updater.codex_release(channel, self.codex_metadata()).version, "0.166.0")
        for field, value in [("digest", ""), ("browser_download_url", "https://example.com/binary")]:
            metadata = self.codex_metadata()
            metadata["assets"][0][field] = value
            with self.subTest(field=field), self.assertRaises(ValueError):
                updater.codex_release(channel, metadata)
        with self.assertRaises(ValueError):
            updater.codex_release({"tag_name": "rust-v0.165.0"}, self.codex_metadata())

    def test_claude_requires_all_supported_platforms_and_matching_version(self):
        metadata = {"version": "2.1.316", "platforms": {
            p: {"binary": "claude", "size": 3, "checksum": "a" * 64}
            for p in updater.CLAUDE_PLATFORMS}}
        self.assertEqual(len(updater.claude_release("2.1.316", metadata).assets), 4)
        with self.assertRaises(ValueError):
            updater.claude_release("2.1.315", metadata)
        del metadata["platforms"]["linux-arm64-musl"]
        with self.assertRaises(KeyError):
            updater.claude_release("2.1.316", metadata)

    def test_corrupt_cached_payload_is_preserved_and_rejected(self):
        with tempfile.TemporaryDirectory() as name:
            root = Path(name)
            target = root / "binary"
            target.write_bytes(b"corrupt")
            asset = updater.Asset("https://example.com/binary", "binary", hashlib.sha256(b"valid").hexdigest())
            with patch.object(updater, "run") as run, self.assertRaises(ValueError):
                updater.fetch_asset(asset, root)
            run.assert_not_called()
            self.assertEqual(target.read_bytes(), b"corrupt")

    def test_bad_download_never_becomes_a_distfile(self):
        with tempfile.TemporaryDirectory() as name:
            root = Path(name)
            asset = updater.Asset("https://example.com/binary", "binary", hashlib.sha256(b"valid").hexdigest())
            def download(*args, **kwargs):
                Path(args[args.index("--output") + 1]).write_bytes(b"invalid")
            with patch.object(updater, "run", side_effect=download), self.assertRaises(ValueError):
                updater.fetch_asset(asset, root)
            self.assertEqual(list(root.iterdir()), [])

    def test_size_is_checked_as_well_as_checksum(self):
        with tempfile.TemporaryDirectory() as name:
            target = Path(name) / "binary"
            target.write_bytes(b"valid")
            with self.assertRaises(ValueError):
                updater.verify_asset(target, updater.Asset("unused", "binary", hashlib.sha256(b"valid").hexdigest(), 6))


class RecipeTests(unittest.TestCase):
    def test_privileged_builds_use_portages_configured_location(self):
        with tempfile.TemporaryDirectory() as name:
            root = Path(name)
            package = root / "dev-util/codex-bin"
            package.mkdir(parents=True)
            (package / "codex-bin-0.169.0.ebuild").write_text("EAPI=8\n")
            (package / "Manifest").write_text("DIST old 1 SHA512 old\n")
            (root / "metadata").mkdir()
            (root / "metadata/qinda-delivery").write_text("=dev-util/codex-bin-0.169.0\n")
            def execute(*args, **kwargs):
                if args[:3] == ("portageq", "envvar", "PORTAGE_TMPDIR"):
                    return "/var/tmp"
            with patch.object(updater, "run", side_effect=execute), patch.object(updater, "stage_check") as stage:
                updater.prepare(root, [updater.Release("codex-bin", "0.170.0", ())], root, root / "private-cache")
            self.assertEqual(stage.call_args.args[2]["PORTAGE_TMPDIR"], "/var/tmp")

    def test_no_downgrade_and_highest_revision_is_the_template(self):
        with tempfile.TemporaryDirectory() as name:
            root = Path(name)
            package = root / "dev-util/codex-bin"
            package.mkdir(parents=True)
            for ver in ["0.163.0", "0.163.0-r1", "0.162.1"]:
                (package / f"codex-bin-{ver}.ebuild").write_text("EAPI=8\n")
            current, recipe = updater.latest_recipe(root, "codex-bin")
            self.assertEqual(current, "0.163.0")
            self.assertEqual(recipe.name, "codex-bin-0.163.0-r1.ebuild")
            self.assertEqual(updater.pending_releases(root, [updater.Release("codex-bin", current, ())]), [])
            with self.assertRaises(ValueError):
                updater.pending_releases(root, [updater.Release("codex-bin", "0.162.1", ())])

    def test_delivery_keeps_unrelated_packages_and_is_idempotent(self):
        with tempfile.TemporaryDirectory() as name:
            root = Path(name)
            (root / "metadata").mkdir()
            path = root / "metadata/qinda-delivery"
            path.write_text("# delivery\n=dev-util/codex-bin-0.163.0\n=other/package-42\n=dev-util/claude-code-2.1.289\n")
            releases = (updater.Release("codex-bin", "0.166.0", ()), updater.Release("claude-code", "2.1.316", ()))
            self.assertTrue(updater.update_delivery(root, releases))
            self.assertIn("=other/package-42\n", path.read_text())
            self.assertFalse(updater.update_delivery(root, releases))

    def test_manifest_rewrite_is_rejected_before_staging(self):
        with tempfile.TemporaryDirectory() as name:
            root = Path(name)
            package = root / "dev-util/codex-bin"
            package.mkdir(parents=True)
            (package / "codex-bin-0.163.0.ebuild").write_text("EAPI=8\n")
            (package / "Manifest").write_text("DIST historical 1 SHA512 original\n")
            def corrupt_manifest(*args, **kwargs):
                if args[0] == "portageq":
                    return "/var/tmp"
                (package / "Manifest").write_text("DIST historical 1 SHA512 changed\n")
            release = updater.Release("codex-bin", "0.166.0", ())
            with patch.object(updater, "run", side_effect=corrupt_manifest), patch.object(updater, "stage_check") as stage:
                with self.assertRaisesRegex(ValueError, "historical checksums"):
                    updater.prepare(root, [release], root, root)
                stage.assert_not_called()


class SuiteReleaseTests(unittest.TestCase):
    def antigravity_metadata(self):
        return {"tag_name": "1.5.9", "draft": False, "prerelease": False, "assets": [
            {"name": name, "digest": "sha256:" + "a" * 64, "size": 123,
             "browser_download_url": "https://github.com/google-antigravity/antigravity-cli/releases/download/1.5.9/" + name}
            for name in ("agy_cli_linux_x64.tar.gz", "agy_cli_linux_x64_musl.tar.gz",
                         "agy_cli_linux_arm64.tar.gz", "agy_cli_linux_arm64_musl.tar.gz")]}

    def test_antigravity_requires_every_libc_arch_and_official_checksums(self):
        meta = self.antigravity_metadata()
        self.assertEqual(len(updater.antigravity_release(meta).assets), 4)
        for key, value in (("digest", ""), ("browser_download_url", "https://other.invalid/cli"), ("size", -1)):
            meta = self.antigravity_metadata()
            meta["assets"][0][key] = value
            with self.subTest(key=key), self.assertRaises(ValueError):
                updater.antigravity_release(meta)
        meta = self.antigravity_metadata()
        meta["prerelease"] = True
        with self.assertRaises(ValueError):
            updater.antigravity_release(meta)

    def test_claude_desktop_uses_numeric_version_and_rejects_other_paths(self):
        def entry(ver):
            return (f"Package: claude-desktop\nVersion: {ver}\nArchitecture: amd64\n"
                    f"Filename: pool/main/c/claude-desktop/claude-desktop_{ver}_amd64.deb\n"
                    f"Size: 123\nSHA256: {'a' * 64}\n")
        release = updater.claude_desktop_release(entry("5.99.0") + "\n" + entry("5.100.0"))
        self.assertEqual(release.version, "5.100.0")
        self.assertEqual(release.atom, "app-misc/claude-desktop-bin")
        with self.assertRaises(ValueError):
            updater.claude_desktop_release(entry("5.100.0").replace("pool/main", "../outside"))

    def test_chatgpt_checks_metadata_and_payload_hashes(self):
        primary = (f'<metadata xmlns="http://linux.duke.edu/metadata/common"><package>'
            f'<name>chatgpt</name><arch>x86_64</arch><version epoch="0" ver="26.1111.21308" rel="1"/>'
            f'<checksum type="sha256">{"b" * 64}</checksum><size package="123"/>'
            f'<location href="chatgpt-26.1111.21308-1.x86_64.rpm"/></package></metadata>')
        blob = gzip.compress(primary.encode())
        sha = hashlib.sha256(blob).hexdigest()
        index = (f'<repomd xmlns="http://linux.duke.edu/metadata/repo"><data type="primary">'
            f'<checksum type="sha256">{sha}</checksum>'
            f'<location href="repodata/{sha}-primary.xml.gz"/></data></repomd>')
        release = updater.chatgpt_release(index, fetch=lambda _: blob)
        self.assertEqual(release.assets[0].sha256, "b" * 64)
        self.assertEqual(release.category, "app-misc")
        with self.assertRaisesRegex(ValueError, "checksum mismatch"):
            updater.chatgpt_release(index, fetch=lambda _: blob + b"corrupt")
        with self.assertRaisesRegex(ValueError, "metadata location"):
            updater.chatgpt_release(index.replace("repodata/", "../"), fetch=lambda _: blob)

    def test_zcode_requires_a_versioned_vendor_rpm_link(self):
        prefix = "https://cdn-zcode.z.ai/zcode/electron/releases/"
        page = prefix + "3.9.0/linux-x64/ZCode-3.9.0-linux-x64.rpm " + prefix + "3.18.2/linux-x64/ZCode-3.18.2-linux-x64.rpm"
        self.assertEqual(updater.zcode_release(page).version, "3.18.2")
        with self.assertRaises(ValueError):
            updater.zcode_release(page.replace("cdn-zcode.z.ai", "example.invalid"))

    def test_antigravity_desktop_cannot_select_the_separate_ide(self):
        page = ("https://storage.googleapis.com/antigravity-public/antigravity-hub/2.32.1-12345/linux-x64/Antigravity.tar.gz "
                "https://edgedl.me.gvt1.com/antigravity/stable/99.0.0-999/linux-x64/Antigravity%20IDE.tar.gz")
        release = updater.antigravity_desktop_release(page)
        self.assertEqual(release.version, "2.32.1")
        self.assertEqual(release.edits, ((r'^EXECUTION_ID="\d+"$', 'EXECUTION_ID="12345"'),))
        self.assertTrue(all("antigravity-hub/2.32.1-12345/" in a.url for a in release.assets))

    def test_unhashed_cached_archive_must_match_a_fresh_vendor_download(self):
        with tempfile.TemporaryDirectory() as name:
            root = Path(name)
            cached = root / "release.tar.gz"
            cached.write_bytes(b"corrupt")
            def download(*args, **kwargs):
                Path(args[args.index("--output") + 1]).write_bytes(b"fresh vendor archive")
            with patch.object(updater, "run", side_effect=download), self.assertRaisesRegex(ValueError, "differs"):
                updater.fetch_asset(updater.Asset("https://vendor.invalid/release", cached.name, None), root)
            self.assertEqual(cached.read_bytes(), b"corrupt")
            self.assertEqual(list(root.iterdir()), [cached])

    def test_optional_apps_do_not_enter_the_default_delivery(self):
        with tempfile.TemporaryDirectory() as name:
            root = Path(name)
            (root / "metadata").mkdir()
            delivery = root / "metadata/qinda-delivery"
            delivery.write_text("=dev-util/codex-bin-0.169.0\n")
            self.assertFalse(updater.update_delivery(root, [updater.Release("google-antigravity", "2.32.1", ())]))
            self.assertEqual(delivery.read_text(), "=dev-util/codex-bin-0.169.0\n")


class DailyTests(unittest.TestCase):
    def test_only_installed_named_apps_are_selected(self):
        def matching(*args, **kwargs):
            return "app-misc/claude-desktop-bin-5.11492.5" if args[-1] == "app-misc/claude-desktop-bin" else ""
        with patch.object(updater, "run", side_effect=matching):
            self.assertEqual(updater.installed_targets(), ["app-misc/claude-desktop-bin::qindaqt"])

    def test_failed_refresh_still_updates_published_apps_and_returns_failure(self):
        calls = []
        def execute(*args, **kwargs):
            calls.append(args)
            if "--publish" in args:
                raise subprocess.CalledProcessError(1, args)
        with tempfile.TemporaryDirectory() as name, patch.object(updater.os, "geteuid", return_value=0), \
                patch.object(updater.socket, "gethostname", return_value="qinda"), \
                patch.object(updater, "run", side_effect=execute), \
                patch.object(updater, "installed_targets", return_value=["dev-util/codex-bin::qindaqt"]):
            with self.assertRaisesRegex(ValueError, "release refresh"):
                updater.daily(state=Path(name))
        self.assertIn(("emerge", "--ask=n", "--update", "--oneshot", "dev-util/codex-bin::qindaqt"), calls)
        self.assertFalse(any("--deep" in call or "@world" in call for call in calls))

    def test_divergent_laptop_mirror_stops_before_any_merge(self):
        calls = []
        def execute(*args, **kwargs):
            calls.append(args)
            if "merge-base" in args:
                raise subprocess.CalledProcessError(1, args)
            if "rev-parse" in args:
                return "old" if args[-1] == "master" else "new"
        with tempfile.TemporaryDirectory() as name, patch.object(updater.os, "geteuid", return_value=0), \
                patch.object(updater.socket, "gethostname", return_value="qinda-top"), \
                patch.object(updater, "run", side_effect=execute):
            with self.assertRaises(subprocess.CalledProcessError):
                updater.daily(state=Path(name))
        self.assertTrue(any("--refmap=" in call for call in calls))
        self.assertFalse(any("update-ref" in call or "emerge" in call for call in calls))

    def test_desktop_staging_never_launches_the_app(self):
        release = updater.Release("chatgpt-desktop", "26.1111.21308", (), "app-misc")
        with patch.object(updater, "run") as execute:
            updater.stage_check(Path("chatgpt-desktop-26.1111.21308.ebuild"), release,
                                {"PORTAGE_TMPDIR": "/tmp/fixture", "DISTDIR": "/tmp/distfiles"})
        commands = [call.args for call in execute.call_args_list]
        self.assertEqual(len(commands), 3)
        self.assertIn("ebuild", commands[0])
        self.assertEqual(commands[1][:4], ("sudo", "-n", "test", "-s"))
        self.assertEqual(commands[2][:4], ("sudo", "-n", "test", "-x"))


class PublicationTests(unittest.TestCase):
    def test_concurrent_hub_commit_is_never_overwritten(self):
        with tempfile.TemporaryDirectory() as name:
            root = Path(name)
            hub, seed, competing = root / "hub.git", root / "seed", root / "competing"
            env = dict(os.environ, GIT_AUTHOR_NAME="Fixture", GIT_AUTHOR_EMAIL="fixture@example.invalid",
                       GIT_COMMITTER_NAME="Fixture", GIT_COMMITTER_EMAIL="fixture@example.invalid",
                       XDG_CACHE_HOME=str(root / "cache"))
            def git(*args):
                return subprocess.run(["git", *map(str, args)], check=True, env=env, capture_output=True, text=True).stdout.strip()
            git("init", "--bare", "--initial-branch=master", hub)
            git("clone", hub, seed)
            (seed / "initial").write_text("initial\n")
            git("-C", seed, "add", "initial")
            git("-C", seed, "commit", "-m", "Initial")
            git("-C", seed, "push", "origin", "master")
            git("clone", hub, competing)
            def prepare(repository, releases, distdir, temporary):
                (repository / "candidate").write_text("candidate\n")
                (competing / "other-work").write_text("preserve\n")
                git("-C", competing, "add", "other-work")
                git("-C", competing, "commit", "-m", "Concurrent work")
                git("-C", competing, "push", "origin", "master")
                return [Path("candidate")]
            argv = ["updater", "--publish", "--hub", str(hub), "--checkout", str(root / "absent"), "--laptop", ""]
            with patch.dict(os.environ, env), patch.object(sys, "argv", argv), patch.object(updater.socket, "gethostname", return_value="qinda"), patch.object(updater.os, "geteuid", return_value=1000), patch.object(updater, "latest_releases", return_value=()), patch.object(updater, "prepare", side_effect=prepare), patch.object(updater, "refresh_consumers") as refresh:
                with self.assertRaises(subprocess.CalledProcessError):
                    updater.main()
                refresh.assert_not_called()
            self.assertEqual(git("-C", hub, "rev-parse", "master"), git("-C", competing, "rev-parse", "HEAD"))
            self.assertEqual(git("-C", hub, "show", "master:other-work"), "preserve")


if __name__ == "__main__":
    unittest.main()
