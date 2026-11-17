#!/usr/bin/env python3
"""Update the Qinda AI tools from official releases, entirely through Portage."""
# SPDX-License-Identifier: GPL-2.0-only
import argparse
from datetime import datetime
from concurrent.futures import ThreadPoolExecutor
from dataclasses import dataclass
import fcntl
import hashlib
import gzip
import json
import os
from pathlib import Path
import re
import shlex
import socket
import subprocess
import sys
import tempfile
from urllib.parse import unquote
import xml.etree.ElementTree as ET


CODEX_BASE = "https://releases.openai.com/codex"
CLAUDE_BASE = "https://downloads.claude.ai/claude-code-releases"
CODEX_ASSET = "codex-package-x86_64-unknown-linux-musl.tar.gz"
CLAUDE_PLATFORMS = {
    "linux-x64": "amd64-glibc", "linux-x64-musl": "amd64-musl",
    "linux-arm64": "arm64-glibc", "linux-arm64-musl": "arm64-musl",
}
CHATGPT_BASE = "https://persistent.oaistatic.com/codex-app-prod/linux/rpm/x86_64"
CLAUDE_DESKTOP_BASE = "https://downloads.claude.ai/claude-desktop/apt/stable"
TARGETS = (
    "dev-util/claude-code", "dev-util/codex-bin", "dev-util/google-antigravity-cli",
    "dev-util/opencode-bin", "dev-util/opencode2-bin", "dev-util/kimi-code-bin",
    "dev-util/zcode", "app-misc/chatgpt-desktop", "app-misc/claude-desktop-bin",
    "dev-util/google-antigravity",
)
SMOKE_BINARIES = {
    "codex-bin": "opt/codex/bin/codex", "claude-code": "opt/bin/claude",
    "google-antigravity-cli": "opt/google/antigravity-cli/antigravity",
    "opencode-bin": "usr/bin/opencode", "opencode2-bin": "usr/libexec/opencode2/opencode",
    "kimi-code-bin": "opt/kimi-code/kimi",
}
DESKTOP_BINARIES = {
    "zcode": "opt/ZCode/zcode", "chatgpt-desktop": "opt/chatgpt/ChatGPT",
    "claude-desktop-bin": "opt/claude-desktop/claude-desktop",
    "google-antigravity": "opt/google/antigravity/antigravity",
}


def run(*args, capture=False, **kwargs):
    result = subprocess.run([str(a) for a in args], check=True, text=True,
                            stdout=subprocess.PIPE if capture else None, **kwargs)
    return result.stdout.strip() if capture else None


def version(value):
    if not isinstance(value, str) or not re.fullmatch(r"\d+\.\d+\.\d+", value):
        raise ValueError(f"Expected a stable x.y.z version, got {value!r}")
    return tuple(map(int, value.split(".")))


def digest(value):
    if not isinstance(value, str) or not re.fullmatch(r"[0-9a-f]{64}", value):
        raise ValueError("Missing or invalid upstream SHA256")
    return value


def get(url):
    return run("curl", "--fail", "--location", "--silent", "--show-error",
               "--proto", "=https", "--proto-redir", "=https", "--retry", "2", "--retry-all-errors",
               "--connect-timeout", "20", "--max-time", "120", url, capture=True)


@dataclass(frozen=True)
class Asset:
    url: str
    name: str
    sha256: str | None
    size: int | None = None


@dataclass(frozen=True)
class Release:
    package: str
    version: str
    assets: tuple[Asset, ...]
    category: str = "dev-util"
    edits: tuple[tuple[str, str], ...] = ()

    @property
    def atom(self):
        return f"{self.category}/{self.package}"


def codex_release(channel, metadata):
    tag = channel.get("tag_name", "")
    if not tag.startswith("rust-v"):
        raise ValueError("Codex channel has no release tag")
    ver = tag.removeprefix("rust-v")
    version(ver)
    if metadata.get("tag_name") != tag:
        raise ValueError("Codex channel and pinned release disagree")
    found = [a for a in metadata["assets"] if a.get("name") == CODEX_ASSET]
    if len(found) != 1:
        raise ValueError("Expected exactly one Codex musl bundle")
    asset = found[0]
    url = f"{CODEX_BASE}/releases/{ver}/{CODEX_ASSET}"
    if asset.get("browser_download_url") != url:
        raise ValueError("Codex asset URL does not match the official release")
    sha = digest(asset.get("digest", "").removeprefix("sha256:"))
    return Release("codex-bin", ver, (Asset(url, f"codex-bin-{ver}-linux-musl.tar.gz", sha),))


def claude_release(ver, metadata):
    version(ver)
    if metadata.get("version") != ver:
        raise ValueError("Claude channel and pinned manifest disagree")
    assets = []
    for platform, suffix in CLAUDE_PLATFORMS.items():
        info = metadata["platforms"][platform]
        if info.get("binary") != "claude" or type(info.get("size")) is not int or info["size"] <= 0:
            raise ValueError(f"Invalid Claude manifest entry: {platform}")
        assets.append(Asset(f"{CLAUDE_BASE}/{ver}/{platform}/claude",
                            f"claude-{suffix}-{ver}", digest(info["checksum"]), info["size"]))
    return Release("claude-code", ver, tuple(assets))


def github_release(metadata, repository, package, filenames, prefix="v"):
    tag = metadata.get("tag_name", "")
    if metadata.get("draft") or metadata.get("prerelease") or not tag.startswith(prefix):
        raise ValueError(f"Not a stable {package} release")
    ver = tag[len(prefix):]
    version(ver)
    assets = []
    for upstream, local in filenames.items():
        found = [a for a in metadata["assets"] if a.get("name") == upstream]
        if len(found) != 1:
            raise ValueError(f"Missing/duplicate {package} asset: {upstream}")
        info = found[0]
        url = f"https://github.com/{repository}/releases/download/{tag}/{upstream}"
        if unquote(info.get("browser_download_url", "")) != unquote(url):
            raise ValueError(f"Unexpected {package} download origin")
        size = info.get("size")
        if type(size) is not int or size <= 0:
            raise ValueError(f"Invalid {package} asset size")
        assets.append(Asset(url, local.format(ver=ver),
                            digest(info.get("digest", "").removeprefix("sha256:")), size))
    return Release(package, ver, tuple(assets))


def antigravity_release(metadata):
    return github_release(metadata, "google-antigravity/antigravity-cli", "google-antigravity-cli", {
        f"agy_cli_linux_{cpu}{musl}.tar.gz":
            f"google-antigravity-cli-{{ver}}-{arch}{'-musl' if musl else ''}.tar.gz"
        for cpu, arch in (("x64", "amd64"), ("arm64", "arm64"))
        for musl in ("", "_musl")
    }, prefix="")


def get_bytes(url):
    return subprocess.run(["curl", "--fail", "--location", "--silent", "--show-error",
                           "--proto", "=https", "--proto-redir", "=https", "--retry", "2",
                           "--connect-timeout", "20", "--max-time", "120", url],
                          check=True, stdout=subprocess.PIPE).stdout


def chatgpt_release(repomd, fetch=get_bytes):
    ns = {"r": "http://linux.duke.edu/metadata/repo", "c": "http://linux.duke.edu/metadata/common"}
    entry = ET.fromstring(repomd).find("r:data[@type='primary']", ns)
    location = entry.find("r:location", ns).get("href")
    if not re.fullmatch(r"repodata/[0-9a-f]{64}-primary\.xml\.gz", location):
        raise ValueError("Unexpected ChatGPT repository metadata location")
    checksum = entry.find("r:checksum", ns)
    if checksum.get("type") != "sha256":
        raise ValueError("ChatGPT repository metadata has no SHA256")
    compressed = fetch(f"{CHATGPT_BASE}/{location}")
    if hashlib.sha256(compressed).hexdigest() != digest(checksum.text):
        raise ValueError("ChatGPT repository metadata checksum mismatch")
    candidates = []
    for item in ET.fromstring(gzip.decompress(compressed)).findall("c:package", ns):
        if item.findtext("c:name", namespaces=ns) != "chatgpt" or item.findtext("c:arch", namespaces=ns) != "x86_64":
            continue
        ver = item.find("c:version", ns)
        value = ver.get("ver")
        version(value)
        if ver.get("epoch") != "0" or ver.get("rel") != "1":
            raise ValueError("ChatGPT packaging revision changed; recipe review required")
        expected = f"chatgpt-{value}-1.x86_64.rpm"
        if item.find("c:location", ns).get("href") != expected:
            raise ValueError("Unexpected ChatGPT package URL")
        sha = item.find("c:checksum", ns)
        if sha.get("type") != "sha256":
            raise ValueError("ChatGPT package has no SHA256")
        size = int(item.find("c:size", ns).get("package"))
        candidates.append(Release("chatgpt-desktop", value,
            (Asset(f"{CHATGPT_BASE}/{expected}", f"chatgpt-desktop-{value}.x86_64.rpm", digest(sha.text), size),), "app-misc"))
    if not candidates:
        raise ValueError("ChatGPT repository has no x86_64 package")
    return max(candidates, key=lambda r: version(r.version))


def claude_desktop_release(index):
    candidates = []
    for paragraph in index.split("\n\n"):
        fields = dict(line.split(": ", 1) for line in paragraph.splitlines() if ": " in line and not line.startswith(" "))
        if fields.get("Package") != "claude-desktop" or fields.get("Architecture") != "amd64":
            continue
        ver = fields["Version"]
        if not re.fullmatch(r"\d+\.\d+\.\d+", ver):
            continue
        expected = f"pool/main/c/claude-desktop/claude-desktop_{ver}_amd64.deb"
        if fields.get("Filename") != expected:
            raise ValueError("Unexpected Claude Desktop package URL")
        candidates.append(Release("claude-desktop-bin", ver,
            (Asset(f"{CLAUDE_DESKTOP_BASE}/{expected}", f"claude-desktop-bin-{ver}_amd64.deb",
                   digest(fields["SHA256"]), int(fields["Size"])),), "app-misc"))
    if not candidates:
        raise ValueError("Claude repository has no stable amd64 package")
    return max(candidates, key=lambda r: version(r.version))


def zcode_release(page):
    pattern = r"https://cdn-zcode\.z\.ai/zcode/electron/releases/(\d+\.\d+\.\d+)/linux-x64/ZCode-\1-linux-x64\.rpm"
    versions = set(re.findall(pattern, page))
    if not versions:
        raise ValueError("Official ZCode page has no versioned Linux RPM")
    ver = max(versions, key=version)
    url = f"https://cdn-zcode.z.ai/zcode/electron/releases/{ver}/linux-x64/ZCode-{ver}-linux-x64.rpm"
    # Z.ai publishes versioned HTTPS downloads without an RPM SHA256 feed.
    # Always fetch fresh bytes before initially pinning a new release's Manifest.
    return Release("zcode", ver, (Asset(url, f"ZCode-{ver}-linux-x64.rpm", None),))


def antigravity_desktop_release(page):
    builds = set(re.findall(r"https://storage\.googleapis\.com/antigravity-public/antigravity-hub/"
                           r"(\d+\.\d+\.\d+)-(\d+)/linux-x64/Antigravity\.tar\.gz", page))
    if not builds:
        raise ValueError("Official Antigravity page has no versioned desktop build")
    ver, execution = max(builds, key=lambda item: (version(item[0]), int(item[1])))
    base = f"https://storage.googleapis.com/antigravity-public/antigravity-hub/{ver}-{execution}"
    return Release("google-antigravity", ver, tuple(
        Asset(f"{base}/{platform}/Antigravity.tar.gz", f"google-antigravity-{ver}_{arch}.tar.gz", None)
        for platform, arch in (("linux-x64", "amd64"), ("linux-arm", "arm64"))),
        edits=((r'^EXECUTION_ID="\d+"$', f'EXECUTION_ID="{execution}"'),))


def latest_releases():
    channel = json.loads(get(f"{CODEX_BASE}/channels/latest"))
    ver = channel.get("tag_name", "").removeprefix("rust-v")
    version(ver)
    codex = codex_release(channel, json.loads(get(f"{CODEX_BASE}/releases/{ver}/release.json")))
    ver = get(f"{CLAUDE_BASE}/latest").strip()
    version(ver)
    claude = claude_release(ver, json.loads(get(f"{CLAUDE_BASE}/{ver}/manifest.json")))
    antigravity = antigravity_release(json.loads(get("https://api.github.com/repos/google-antigravity/antigravity-cli/releases/latest")))
    opencode = github_release(json.loads(get("https://api.github.com/repos/anomalyco/opencode/releases/latest")),
        "anomalyco/opencode", "opencode-bin", {"opencode-linux-x64.tar.gz": "opencode-bin-{ver}-amd64.tar.gz"})
    kimi = github_release(json.loads(get("https://api.github.com/repos/MoonshotAI/kimi-code/releases/latest")),
        "MoonshotAI/kimi-code", "kimi-code-bin", {"kimi-code-linux-x64.tar.gz": "kimi-code-bin-{ver}-linux-x64.tar.gz"},
        prefix="@moonshot-ai/kimi-code@")
    chatgpt = chatgpt_release(get(f"{CHATGPT_BASE}/repodata/repomd.xml"))
    desktop = claude_desktop_release(get(f"{CLAUDE_DESKTOP_BASE}/dists/stable/main/binary-amd64/Packages"))
    zcode = zcode_release(get("https://zcode.z.ai/en"))
    agy_desktop = antigravity_desktop_release(get("https://antigravity.google/download"))
    # OpenCode 1 and 2 are co-installed here; retain their separate major tracks.
    history = json.loads(get("https://api.github.com/repos/anomalyco/opencode/releases?per_page=100"))
    twos = [r for r in history if re.fullmatch(r"v2\.\d+\.\d+", r.get("tag_name", ""))
            and not r.get("draft") and not r.get("prerelease")]
    if not twos:
        raise ValueError("OpenCode has no stable 2.x release in its release feed")
    opencode2 = github_release(max(twos, key=lambda r: version(r["tag_name"][1:])),
        "anomalyco/opencode", "opencode2-bin", {"opencode-linux-x64.tar.gz": "opencode2-bin-{ver}.tar.gz"})
    if not opencode.version.startswith("1."):
        ones = [r for r in history if re.fullmatch(r"v1\.\d+\.\d+", r.get("tag_name", ""))
                and not r.get("draft") and not r.get("prerelease")]
        opencode = github_release(max(ones, key=lambda r: version(r["tag_name"][1:])),
            "anomalyco/opencode", "opencode-bin", {"opencode-linux-x64.tar.gz": "opencode-bin-{ver}-amd64.tar.gz"})
    return (codex, claude, antigravity, opencode, opencode2, kimi, zcode, chatgpt, desktop, agy_desktop)


def verify_asset(path, asset):
    with path.open("rb") as handle:
        actual = hashlib.file_digest(handle, "sha256").hexdigest()
    if (asset.sha256 is not None and actual != asset.sha256) or (asset.size is not None and path.stat().st_size != asset.size) or path.stat().st_size == 0:
        raise ValueError(f"Upstream checksum/size mismatch: {path}")


def fetch_asset(asset, distdir):
    destination = distdir / asset.name
    if destination.exists() and asset.sha256 is not None:
        verify_asset(destination, asset)
        print(f"Verified cached {asset.name}", flush=True)
        return
    print(f"Downloading {asset.name}", flush=True)
    fd, name = tempfile.mkstemp(prefix=f".{asset.name}.", dir=distdir)
    os.close(fd)
    incoming = Path(name)
    try:
        run("curl", "--fail", "--location", "--silent", "--show-error",
            "--proto", "=https", "--proto-redir", "=https", "--retry", "2", "--retry-all-errors",
            "--connect-timeout", "20", "--max-time", "1800", "--output", incoming, asset.url)
        verify_asset(incoming, asset)
        incoming.chmod(0o644)
        try:
            os.link(incoming, destination)
        except FileExistsError:
            verify_asset(destination, asset)
            if asset.sha256 is None:
                with incoming.open("rb") as source, destination.open("rb") as existing:
                    if hashlib.file_digest(source, "sha256").digest() != hashlib.file_digest(existing, "sha256").digest():
                        raise ValueError(f"Cached archive differs from the official download: {destination}")
        print(f"{'Verified upstream checksum for' if asset.sha256 else 'Pinned official HTTPS download'} {asset.name}", flush=True)
    finally:
        incoming.unlink(missing_ok=True)


def latest_recipe(repository, package, category="dev-util"):
    candidates = []
    for recipe in (repository / category / package).glob(f"{package}-*.ebuild"):
        match = re.fullmatch(re.escape(package) + r"-(\d+\.\d+\.\d+)(?:-r(\d+))?\.ebuild", recipe.name)
        if match:
            candidates.append((version(match[1]), int(match[2] or 0), match[1], recipe))
    if not candidates:
        raise ValueError(f"No existing stable recipe for {package}")
    _, _, ver, recipe = max(candidates)
    return ver, recipe


def pending_releases(repository, releases):
    pending = []
    for release in releases:
        current, recipe = latest_recipe(repository, release.package, release.category)
        print(f"{release.atom}: overlay {current}, upstream latest {release.version}", flush=True)
        if version(release.version) < version(current):
            raise ValueError(f"Upstream {release.package} channel moved backwards; refusing downgrade")
        if version(release.version) > version(current):
            pending.append((release, recipe))
    return pending


def update_delivery(repository, releases):
    path = repository / "metadata/qinda-delivery"
    original = updated = path.read_text()
    for release in releases:
        updated, count = re.subn(r"^=" + re.escape(release.atom) + r"-[^\n]+$",
                                 f"={release.atom}-{release.version}", updated, flags=re.M)
        if count > 1:
            raise ValueError(f"Duplicate delivery entry for {release.atom}")
    if updated != original:
        path.write_text(updated)
    return updated != original


def stage_check(recipe, release, env):
    # newbin/doins may require root ownership even in a staging image. Nothing
    # is merged here. Keep the machine's configured build limits unchanged.
    run("sudo", "-n", "env", f"DISTDIR={env['DISTDIR']}",
        f"PORTAGE_TMPDIR={env['PORTAGE_TMPDIR']}", "ebuild", recipe,
        "clean", "unpack", "prepare", "compile", "install")
    image = Path(env["PORTAGE_TMPDIR"]) / "portage" / release.category / recipe.stem / "image"
    if release.package in DESKTOP_BINARIES:
        binary = image / DESKTOP_BINARIES[release.package]
        run("sudo", "-n", "test", "-s", binary)
        run("sudo", "-n", "test", "-x", binary)
        print(f"Desktop Portage image checked without launching the application: {release.atom}", flush=True)
        return
    binary = image / SMOKE_BINARIES[release.package]
    command = ("sudo", "-n", "env", "DISABLE_AUTOUPDATER=1", "AGY_CLI_DISABLE_AUTO_UPDATE=true", binary)
    reported = run(*command, "--version", capture=True, timeout=60)
    if not re.search(r"(?<![\d.])" + re.escape(release.version) + r"(?![\d.])", reported):
        raise ValueError(f"Staged binary reports unexpected version: {reported}")
    run(*command, "--help", capture=True, timeout=60)
    print(f"Staged version/help checks passed: {reported}", flush=True)


def prepare(repository, releases, distdir, temporary):
    pending = pending_releases(repository, releases)
    assets = [asset for release, _ in pending for asset in release.assets]
    # Download parallelism is unrelated to build jobs. Never change MAKEOPTS.
    with ThreadPoolExecutor(max_workers=5) as pool:
        list(pool.map(lambda asset: fetch_asset(asset, distdir), assets))
    env = dict(os.environ, DISTDIR=str(distdir), PORTAGE_TMPDIR=str(temporary))
    changed = []
    for release, previous in pending:
        recipe = previous.parent / f"{release.package}-{release.version}.ebuild"
        contents = previous.read_text()
        for pattern, replacement in release.edits:
            contents, count = re.subn(pattern, replacement, contents, flags=re.M)
            if count != 1:
                raise ValueError(f"Recipe layout changed; review required: {release.atom}")
        with recipe.open("x") as handle:
            handle.write(contents)
        manifest = previous.parent / "Manifest"
        old_rows = set(manifest.read_text().splitlines())
        run("ebuild", recipe, "manifest", env=env)
        if not old_rows <= set(manifest.read_text().splitlines()):
            raise ValueError(f"Manifest generation changed historical checksums: {manifest}")
        stage_check(recipe, release, env)
        changed += [recipe.relative_to(repository), manifest.relative_to(repository)]
    if update_delivery(repository, releases):
        changed.append(Path("metadata/qinda-delivery"))
    if changed:
        run("pkgcheck", "scan", "--exit", "error", "--profiles", "default/linux/amd64/23.0/desktop/systemd",
            *dict.fromkeys(release.atom for release, _ in pending), cwd=repository)
        run("git", "-C", repository, "diff", "--check")
    return changed


def refresh_consumers(hub, checkout, laptop):
    if checkout.is_dir():
        branch = run("git", "-C", checkout, "branch", "--show-current", capture=True)
        dirty = run("git", "-C", checkout, "status", "--porcelain", capture=True)
        if branch == "master" and not dirty:
            try:
                run("git", "-C", checkout, "pull", "--ff-only", hub, "master")
            except subprocess.CalledProcessError:
                print("WARNING: qinda checkout could not fast-forward; its work was preserved.", flush=True)
        else:
            print("qinda checkout has edits or another branch; leaving it untouched.", flush=True)
    if laptop:
        env = dict(os.environ, GIT_SSH_COMMAND="ssh -o BatchMode=yes -o ConnectTimeout=10")
        try:
            run("git", "-C", hub, "push", f"{laptop}:git/QindaGentoo.git", "master:master", env=env, timeout=120)
        except (subprocess.CalledProcessError, subprocess.TimeoutExpired):
            print("WARNING: laptop mirror was not updated; the next daily check will retry.", flush=True)


def installed_targets():
    """Update named applications already present; do not install missing apps."""
    installed = []
    for atom in TARGETS:
        found = run("portageq", "match", "/", atom, capture=True)
        print(f"{atom}: {found or 'not installed; available for future updates'}", flush=True)
        if found:
            installed.append(atom + "::qindaqt")
    return installed


def daily(owner="cabewse", state=Path("/var/lib/qinda-ai-cli-updater")):
    if os.geteuid() != 0:
        raise ValueError("The daily package merge runs as root from cron")
    host = socket.gethostname().split(".")[0]
    if host not in ("qinda", "qinda-top"):
        raise ValueError("The daily updater is configured for qinda and qinda-top")
    state.mkdir(parents=True, exist_ok=True)
    with (state / "daily.lock").open("a") as lock:
        try:
            fcntl.flock(lock, fcntl.LOCK_EX | fcntl.LOCK_NB)
        except BlockingIOError:
            print("Another daily update is already running.", flush=True)
            return
        print(f"\n{datetime.now().astimezone().isoformat()} Daily AI updates on {host}", flush=True)
        prefix = ("runuser", "-u", owner, "--")
        publish = ("/usr/bin/qinda-ai-cli-update", "--publish")
        failures = []
        try:
            if host == "qinda":
                run(*prefix, *publish, timeout=21600)
            else:
                run(*prefix, "ssh", "-o", "BatchMode=yes", "-o", "ConnectTimeout=20",
                    "qinda", shlex.join(publish), timeout=21600)
        except (OSError, subprocess.SubprocessError) as exc:
            failures.append(f"Official release refresh: {exc}")
            print(f"Release refresh failed; attempting already published updates: {exc}", flush=True)
        if host == "qinda-top":
            mirror = Path("/home") / owner / "git/QindaGentoo.git"
            run(*prefix, "git", "-C", mirror, "fetch", "--refmap=", "origin",
                "refs/heads/master:refs/remotes/qinda-ai/master", timeout=120)
            current = run(*prefix, "git", "-C", mirror, "rev-parse", "master", capture=True)
            wanted = run(*prefix, "git", "-C", mirror, "rev-parse", "refs/remotes/qinda-ai/master", capture=True)
            run(*prefix, "git", "-C", mirror, "merge-base", "--is-ancestor", current, wanted)
            run(*prefix, "git", "-C", mirror, "update-ref", "refs/heads/master", wanted, current)
        run("emaint", "sync", "-r", "qindaqt", timeout=1800)
        targets = installed_targets()
        if targets:
            run("emerge", "--ask=n", "--update", "--oneshot", *targets, timeout=21600)
        print(f"{datetime.now().astimezone().isoformat()} Daily package updates completed", flush=True)
        if failures:
            raise ValueError("; ".join(failures))


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    modes = parser.add_mutually_exclusive_group()
    modes.add_argument("--check", action="store_true", help="only compare releases (the default)")
    modes.add_argument("--prepare", type=Path, metavar="CHECKOUT", help="prepare and verify recipes without publishing")
    modes.add_argument("--publish", action="store_true", help="verify, commit and fast-forward qinda's overlay hub")
    modes.add_argument("--daily", action="store_true", help="cron: refresh official releases and update installed tools through Portage")
    modes.add_argument("--list", action="store_true", help="list the covered applications and installed versions")
    parser.add_argument("--owner", default="cabewse", help="overlay owner used by the root cron job")
    parser.add_argument("--hub", type=Path, default=Path(os.environ.get("QINDA_AI_HUB", str(Path.home() / "git/QindaGentoo.git"))))
    parser.add_argument("--checkout", type=Path, default=Path(os.environ.get("QINDA_AI_CHECKOUT", str(Path.home() / "work_SPaC3/QindaGentoo"))))
    parser.add_argument("--laptop", default=os.environ.get("QINDA_AI_LAPTOP", "qinda-top"), help="mirror SSH alias; empty disables mirroring")
    args = parser.parse_args()
    if args.daily:
        daily(args.owner)
        return
    if args.list:
        installed_targets()
        return
    if os.geteuid() == 0:
        parser.error("Use --daily as root, or run release checks/publishing as the ordinary overlay owner")
    if args.publish and socket.gethostname().split(".")[0] != "qinda":
        parser.error("Publish on qinda, the source-of-truth machine")
    state = Path(os.environ.get("XDG_CACHE_HOME", str(Path.home() / ".cache"))) / "qinda-ai-cli-updater"
    state.mkdir(parents=True, exist_ok=True)
    with (state / "lock").open("a") as lock:
        try:
            # Both hosts may request the shared publisher at the same time.
            # A publisher waits for its predecessor, then rechecks the feeds.
            flags = fcntl.LOCK_EX if args.publish else fcntl.LOCK_EX | fcntl.LOCK_NB
            fcntl.flock(lock, flags)
        except BlockingIOError:
            print("Another release check is already running.")
            return
        releases = latest_releases()
        with tempfile.TemporaryDirectory(prefix="run-", dir=state) as name:
            temporary = Path(name)
            temporary.chmod(0o755)
            repository = args.prepare.resolve() if args.prepare else temporary / "overlay"
            if not args.prepare:
                run("git", "clone", "--quiet", "--single-branch", "--branch", "master", args.hub, repository)
            if not (args.prepare or args.publish):
                pending_releases(repository, releases)
                return
            distdir = Path(run("portageq", "envvar", "DISTDIR", capture=True))
            changes = prepare(repository, releases, distdir, temporary)
            if args.publish:
                if changes:
                    run("git", "-C", repository, "add", "--", *changes)
                    subject = "ai-tools: publish current official releases"
                    run("git", "-C", repository, "commit", "-m", subject,
                        "-m", "Checked official release feeds and available upstream checksums, pinned versioned archives in Portage Manifests, and passed image/CLI smoke/metadata checks. Desktop applications and model workers were not launched. MAKEOPTS inherited unchanged.")
                    # A simultaneous publisher causes a non-fast-forward rejection, never a force push.
                    run("git", "-C", repository, "push", "origin", "HEAD:refs/heads/master")
                else:
                    print("Overlay already contains the latest releases.", flush=True)
                refresh_consumers(args.hub, args.checkout, args.laptop)
            elif changes:
                print("Prepared verified recipes; commit and publish the checkout to make them available.")


if __name__ == "__main__":
    try:
        main()
    except (OSError, ValueError, KeyError, subprocess.SubprocessError) as exc:
        print(f"qinda-ai-cli-update: {exc}", file=sys.stderr)
        sys.exit(1)
