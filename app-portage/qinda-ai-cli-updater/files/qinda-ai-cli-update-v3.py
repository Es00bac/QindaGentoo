#!/usr/bin/env python3
"""Update the Qinda AI tools from official releases, entirely through Portage."""
# SPDX-License-Identifier: GPL-2.0-only
import argparse
from concurrent.futures import ThreadPoolExecutor
from datetime import datetime
import fcntl
import hashlib
import os
from pathlib import Path
import re
import shlex
import socket
import subprocess
import sys
import tempfile

from qinda_ai_releases_v2 import (
    Asset, Release, CODEX_BASE, CODEX_ASSET, CLAUDE_PLATFORMS,
    TARGETS, SMOKE_BINARIES, DESKTOP_BINARIES,
    run, get, version, digest, codex_release, claude_release,
    github_release, antigravity_release, chatgpt_release, claude_desktop_release,
    zcode_release, antigravity_desktop_release, latest_releases,
)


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
    # Portage phases switch to the portage user. The owner's private cache
    # cannot be traversed by that user, and root-owned build trees cannot be
    # removed by TemporaryDirectory's unprivileged cleanup. Use Portage's
    # configured build location, keeping its normal locking and ownership.
    build_root = run("portageq", "envvar", "PORTAGE_TMPDIR", capture=True)
    env = dict(os.environ, DISTDIR=str(distdir), PORTAGE_TMPDIR=build_root)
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
        # Ebuild FILESDIR/eclass reads also need to traverse the source clone.
        # Keep public overlay staging outside the owner's private cache.
        with tempfile.TemporaryDirectory(prefix="qinda-ai-release-", dir="/var/tmp") as name:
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
