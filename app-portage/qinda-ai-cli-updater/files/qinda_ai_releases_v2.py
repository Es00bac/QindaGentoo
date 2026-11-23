#!/usr/bin/env python3
"""Official release metadata and payload descriptions for the Qinda AI updater."""
# SPDX-License-Identifier: GPL-2.0-only
from dataclasses import dataclass
import gzip
import hashlib
import json
import re
import subprocess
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
    # Kimi tags CLI and desktop releases in one feed, and GitHub's releases/latest
    # endpoint returns the newest stable across both, so a desktop release fails
    # the CLI prefix check and aborts every tool's refresh. Scan the feed for the
    # newest stable CLI-tagged release instead.
    prefix = "@moonshot-ai/kimi-code@"
    kimi_releases = [r for r in json.loads(get("https://api.github.com/repos/MoonshotAI/kimi-code/releases?per_page=100"))
                     if not r.get("draft") and not r.get("prerelease")
                     and r.get("tag_name", "").startswith(prefix)]
    if not kimi_releases:
        raise ValueError("Kimi has no stable CLI release in its release feed")
    kimi = github_release(max(kimi_releases, key=lambda r: version(r["tag_name"][len(prefix):])),
        "MoonshotAI/kimi-code", "kimi-code-bin", {"kimi-code-linux-x64.tar.gz": "kimi-code-bin-{ver}-linux-x64.tar.gz"},
        prefix=prefix)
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

