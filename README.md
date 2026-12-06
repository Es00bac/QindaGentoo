# QindaGentoo — the Sloom Studio / QindaQt Portage overlay

## Install QindaQt on Gentoo

On an amd64 **systemd** stage3 with stable keywords. The full guide (licenses, the
optional Gentoo binary host, the one-time QindaTK bootstrap and logging in) is
[docs/INSTALL.md](docs/INSTALL.md).

```sh
emerge --ask app-eselect/eselect-repository dev-vcs/git
eselect repository add qindaqt git https://github.com/Es00bac/QindaGentoo.git
emaint sync -r qindaqt
eselect profile set qindaqt:qindaqt/systemd
# grant the two non-free licenses and break the QindaTK cycle as INSTALL.md describes, then:
emerge --ask --verbose @profile
systemctl enable sddm.service    # choose "QindaQt (Wayland)" at the login screen
```

## Packages

Repository name: `qindaqt`. One overlay for everything developed here:

| Package | Source project |
| --- | --- |
| `media-gfx/qindaanime-studio` | `QindaAnimeStudio` (native pose, face, reference and layered animation studio) |
| `games-action/afterbliss` | `Games/SomeQindaWorld` (native CyberPengu / Ducké adventure) |
| `games-action/nx2navi-local-bin` | `Switch2/OcarinaOfTime26/NX2navi` (optional private native build; local game distfiles, compute mesh fallback and DualSense prompts) |
| `games-util/nx2navi-android`, `games-util/nx2navi-save-sync` | `Switch2/OcarinaOfTime26/NX2navi` (optional private Android candidate and authenticated Tailscale save exchange; landscape title verified, phone scene loading still exceeds memory) |
| `gui-wm/qindaqt-desktop` | `container-wm` |
| `gui-apps/qindaqt-apps`, `gui-apps/qindaqt-system-monitor`, `gui-apps/qindaqt-removable-media`, `gui-apps/qindaqt-windows-runner` | `container-wm` |
| `gui-apps/qindaoffice` | `QindaOffice` |
| `gui-apps/qindaanime` | `QindaAnime` (QindaStream) |
| `net-print/qindaqt-printing` | QindaQt printing defaults (CUPS and packaged drivers) |
| `net-print/ipp-usb` | OpenPrinting driverless USB transport |
| `gui-apps/qqterm` | `QindaQt_Apps` |
| `www-client/qindafox-bin` | `QindaQt_Apps/QindaFox` |
| `app-misc/qindaweb-agent` | `QindaWeb` (native Claude Code/Codex plugin manifests and OpenCode MCP examples; uses QindaTK AgentHost) |
| `dev-util/codex-bin` | OpenAI Codex official Linux musl bundle, packaged through Portage |
| `app-misc/chatgpt-desktop` | OpenAI official Linux desktop RPM, packaged through Portage |
| `dev-util/claude-code` | Anthropic Claude Code official native release, packaged through Portage |
| `dev-util/devin-cli` | Cognition Devin CLI official Linux bundle, packaged through Portage |
| `dev-util/google-antigravity-cli` | Google Antigravity official standalone CLI (`agy`), packaged through Portage |
| `dev-util/google-antigravity` | Google Antigravity 2 desktop app (separate from Antigravity IDE), imported from GURU and updated from Google's download page |
| `dev-util/opencode-bin` | OpenCode official Linux release, packaged through Portage |
| `app-arch/qindaarchive` | `QindaArchive` (QindaTK archive manager: ZIP, 7z, RAR, tar.*, CAB, ISO and 70+ formats through libarchive, 7-Zip and optional per-format backends) |
| `dev-util/qindacode` | `QindaCode` (native QindaTK coding workspace; local backend enabled by default) |
| `dev-util/opencode2-bin` | Co-installable OpenCode 2 runtime, exposed as `opencode2` with self-updates disabled |
| `dev-util/ghidra-bin` | NSA Ghidra official release build (`/opt/ghidra`), the native backend for REA analysis |
| `dev-util/electron-bin` | Electron official Linux release archive, one slot per major (`/opt/electron-bin-44`, `electron-44` launcher, setuid `chrome-sandbox`); optional runtime for Electron desktop apps |
| `media-gfx/qindastudio` | `QindaStudio` |
| `media-gfx/qindapaint` | `QindaPaint` (native Rust brush engine and QindaTK painting interface; optional preview package) |
| `media-sound/vsco2-ce` | CC0 orchestral sample library (SFZ) for the Origin game score renderer, installed to `/usr/share/sounds/vsco2-ce` (not developed here; 2.3 GB) |
| `media-sound/vcsl` | CC0 Versilian Community Sample Library (percussion, bells, gongs), installed to `/usr/share/sounds/vcsl` (not developed here) |
| `media-gfx/qindamoss` | `QindaMOSS` (native QindaTK MOSS Image studio) |
| `media-gfx/animator` | `Animator` (agent-operated animation studio as an Electron desktop app; live ebuild of the hub's `main`, reads the `~/git/Animator.git` mirror, keyworded `**` in the profile; `0.1.0_p20261206` is a pinned snapshot of the public GitHub `main`; optional) |
| `sci-ml/stable-diffusion-cpp`, `sci-ml/moss-image-models` | Pinned native Vulkan runtime and MOSS Base/SFT model data |
| `app-misc/venusprolinux` | `QindaVenusPro` (Venus Pro mouse utility with the QindaTK interface) |
| `app-misc/qindamouse` | `QindaMouse` (optional multi-family mouse configuration and host bindings; [candidate notes](app-misc/qindamouse/README.md)) |
| `app-misc/qindamux` | `QindaMux` (optional terminal menu for the tmux sessions on another machine over ssh: live preview, attach, create, rename and close; one Python file) |
| `games-emulation/qindasnes9x` | `QindaSnes9x` (Snes9x 1.63 SNES emulator with the QindaTK interface; upstream release + frontend snapshot; non-commercial core, `bindist` restricted) |
| `games-util/origin-beta-bin` | Qind Qompany: Origin of Species private beta launcher; validated binary from qinda |
| `app-office/obsidian` | Obsidian public Linux desktop release, packaged through Portage |
| `sys-boot/qinda-boot` | `QindaBoot` (graphical boot menu and Plymouth splash) |
| `sci-ml/qinda-llm-server` | `QindaLLM` (LLM Server mode, qinda only) |
| `gui-apps/qindallamawatch` | `QindaLlamaWatch` (desktop monitor for a remote llama.cpp server; counterpart of `qinda-llm-top`) |
| `gui-apps/qindafirewall` | `QindaFirewall` (firewall settings and break-in alerts in plain English; pkexec helper over ufw or its own nftables table) |
| `net-wireless/qindasdr` | `QindaSDR` (native QindaTK aircraft telemetry, RTL-SDR spectrum/waterfall, and Bluetooth drone Remote ID encounter log with local lookup) |
| `gui-apps/qindaborders` | `QindaBorders` (share one keyboard and mouse between QindaQt machines over Tailscale; InputCapture portal + uinput; Borders panel applet over D-Bus) |
| `gui-apps/qindatrellis` | `QindaTrellis` (native image-to-3D client for the desktop's TRELLIS.2 runtime, with all controls and live hardware warnings) |
| `app-portage/qindaportage` | `LocalAiPortage` (QindaPortage: Portage manager with a local LLM, dependency graph, impact previews, qinda-local overlay for URL installs) |
| `media-gfx/qindahane-bin` | `QindaHane` (Tiltmark painting app; proprietary prebuilt archive cut by its `tools/package-gentoo-bin`, fetch-restricted) |
| `app-accessibility/gabbee` | `gabbee` (dictation; QindaQt's `org.qindaqt.Voice1` provider) |
| `app-accessibility/qindahear` | `QindaHear` (native microphone sound amplifier with speech denoising, shared/per-ear EQ, compression and presets) |
| `x11-themes/qinda-seven` | `QindaThemes` (seven themes, paired decorations, and KDE color schemes) |
| `kde-plasma/sloom-globalmenu`, `kde-plasma/sloom-panelmenu`, `media-gfx/sloom-studio-bin` | `sloom-studio-gpl` |
| `kde-plasma/kwin`, `kde-plasma/plasma-activities` | retained pinned 6.6.x copies for older desktop deliveries |

The [complete non-game project coverage map](docs/first-party-coverage.md)
includes existing toolkit, media, artwork and screensaver packages, plus the
optional QindaFoxAgent, QindaTK agent guide, JevReader and QindaDeck host
companions. Package availability does not add a component to the default desktop delivery or
activate it. Historical source pins, distfiles and fetch restrictions remain
unchanged when a repository becomes public.

### Printing

`net-print/qindaqt-printing-1-r1` is the desktop profile's independent printing
component. Install or update it without rebuilding QindaQt or QindaOffice:

```sh
qinda-sync packages '=net-print/qindaqt-printing-1-r1'
```

It supplies CUPS with USB and DNS-SD support, PDF/PostScript filters,
`cups-browsed` for discovered local-network print queues, `ipp-usb` for modern
IPP-over-USB printers, Gutenprint for common older printers, and Splix for
Samsung SPL printers including the ML-2160/ML-216x family. The Splix 2.0.2
floor includes upstream's missing-page cache-race repair and additional
printer definitions; physical Samsung qualification remains a separate gate.
The existing
Settings **Printers & scanners** route opens `system-config-printer`, including
its PolicyKit administration helper, printer setup, job controls and USB
automatic-setup rules. Qt's CUPS support remains a profile default.

The component owns `qindaqt-printing.target` and a vendor preset, not a second
print daemon. The target starts the standard CUPS socket/path, Avahi and
`cups-browsed`; the latter requires the CUPS service. Gentoo's cups-browsed
2.1.1 defaults to DNS-SD discovery, without enabling the old UDP browsing
protocol. CUPS server policy, saved printers, jobs and existing Avahi settings
stay administrator-owned. No printer is shared with the network by this
package. Existing administrator configuration can independently enable sharing.

Only the component's first installation applies its target preset, then starts
the target when installing into the running system. Image/chroot installations
only establish boot policy. Earlier administrator preset rules and unit masks
take priority. Upgrades neither re-enable a disabled target nor restart the
providers. `systemctl disable qindaqt-printing.target` opts out of this boot
default; it does not stop an ongoing job. To prohibit a particular provider
from all activation paths, mask that provider's unit. A member's standalone
`disable` does not block activation through the printing target. This is
ordinary systemd dependency behavior.

Revision 1-r1 normalizes EAPI 8's empty real-root value before activation and
uses `EROOT` for presets, so Prefix/image installs cannot start host services.
The original version enabled boot policy but skipped immediate activation;
an already installed system can start it with
`systemctl start qindaqt-printing.target`. Upgrades still preserve a deliberate
administrative disable rather than guessing that every inactive target is a bug.

If CUPS was already running when the filters were first installed, it can retain
its previous MIME/filter database and reject a supported document format.
Let existing print jobs finish, then run `systemctl restart cups.service` once.
The package does not guess that an active queue is safe to interrupt, and
ordinary component upgrades never restart CUPS.

`ipp-usb-0.9.34` is packaged here because neither configured upstream repository
supplies it. Its source archive includes the BSD-2 `goipp` dependency, so
Portage builds offline from the pinned Manifest. Upstream's udev rules start
the service only for supported IPP-over-USB devices; its default HTTP listener
is loopback-only. The original configuration is installed under `/etc/ipp-usb`
with Portage configuration protection. Reconnect a USB printer already attached
during first installation so its normal setup rule runs. Legacy Samsung SPL
models use CUPS and Splix; they do not need IPP-over-USB support.

Package acceptance includes offline systemd preset fixtures for fresh install,
administrator opt-out, masks, upgrades and image roots:

```sh
python3 -m unittest discover -s tests -p test_printing_defaults.py -v
```

These fixtures do not print or alter the running machine. A physical test page
and a QindaWrite document are separate installed-printer acceptance checks.

### QindaStream

`gui-apps/qindaanime` delivers QindaStream, an optional native QindaTK streaming
player for movies, TV and anime from anime.nexus and SolarMovies.
It keeps watchlists, favorites, ordered playlists and watch progress in
local SQLite, with no site account. It uses the site's anonymous verification,
filler flags and WebVTT intro/outro chapters. Snapshot 0.1.0_p20261018 adds offline
episode downloads with queue/cancel/resume/remove controls and next-episode
preparation using an independent connection and media cache. Downloads retain
audio, subtitles, chapters and saved progress; complete archives play locally.
Pre-buffering defaults on, with a persistent Playback-menu setting. The immutable
fetch-restricted archive pins `52117ca` and is reproducible from the QindaAnime
hub. Its nine offline test programs include real synthetic HLS download/playback
with the fetcher disconnected. It is explicitly selectable and is not added to
the desktop's default package set.

Revision 0.1.0_p20261018-r1 pins `b4d830c` and fixes native player creation under
the desktop's en_US.utf8 numeric locale. libmpv requires C numeric parsing;
terminal LC overrides had concealed that requirement. Fatal initialization
errors now remain visible and prevent episode authentication or silent queuing.
The native regressions and an eight-start GUI probe exercise the desktop locale.
Historical archives and recipes remain unchanged.

Snapshot 0.1.0_p20261019 pins `d8dc1cf` and renames the app to QindaStream,
with a scalable play/screen/broadcast icon bundled into the window and header
and installed for the desktop launcher. The package atom, internal storage
identity and library backup format remain compatible with QindaAnime;
`qindaanime` and the previous desktop shortcut launch `qindastream`.
All eleven offline tests pass, with visual checks at 1320×820 and 940×620
and launcher checks under X11. This optional package remains explicitly selected.

Snapshot 0.1.0_p20261108 pins `a8fc3b0`, restores Anime Nexus cover art with
referrer-aware requests and libavif decoding, and adds a native Roku app with a
Portage-owned companion, user service and sideload helpers. The companion handles
anonymous verification, JPEG artwork and seekable H.264/AAC video. All 16 offline
checks pass; Roku Express device checks cover live catalog artwork plus native
synthetic playback, pause, seeking, resume and favorites. Selected live episodes
authenticated but hit an upstream CDN TLS failure, so live playback is not claimed.
The Roku README documents pairing, the per-device firewall rule and service setup.
The package remains optional; earlier recipes and distfiles are preserved.

Revision 0.1.0_p20261108-r1 pins `961714f` and adds the site's advertised-edge
probe/selection to the shared desktop/Roku protocol. It chooses a working HTTPS
CDN without changing API masters, paths or resource-token scope. The actual Roku
played Overgeared episode 1 beyond 229 seconds, sought to 688 seconds and resumed
beyond 691 seconds; 635 English subtitle cues were delivered. All 16 offline
checks pass. This validates startup, continuity and seek/resume, rather than a
complete episode or every source edge. The initial snapshot remains immutable.

Snapshot 0.1.0_p20261109 pins `1dbc6a4` and preserves all Roku audio tracks,
selects English by default and retains English-bearing lower-quality source
renditions. Explicit native track choices persist per series; ordinary playback
no longer creates an implicit language override. Sources without English wait
for a Japanese/captions opt-in, and paused sessions stay alive. On the Roku
Express, both tracks appeared in the native language menu, English started
selected, and both manual switches worked. All 16 offline checks pass. Earlier
recipes and distfiles remain immutable; the package remains optional.

Revision 0.1.0_p20261109-r1 pins `f48313e` and restores the moved
SolarMovies catalog on desktop and Roku. Concurrent compatible-domain checks
have a 3.5-second limit; server 6 starts first, with successful servers reused
for the session and checked anew after relaunch. It supports progressive MP4
and wrapped HLS media through the private gateway. All 16 offline targets
pass. Ramayana: Rise of a Legend played on the desktop and beyond 118 seconds
on the Roku Express through server 5 after server 6 failed decoding. That
fallback supplies Telugu only; English preference still requires an explicit
available-audio choice. FFmpeg 8.1 or newer is required. Earlier recipes and
distfiles remain immutable; this optional package is not added to delivery.

### Removable media

`gui-apps/qindaqt-removable-media` owns the removable-media executable, launcher
and compatibility XDG autostart entry. It builds only the `RemovableMedia`
component from the reviewed source; the desktop package owns shared QML runtime
libraries. Future desktop recipes using that source must configure
`-DQINDAQT_BUILD_REMOVABLE_MEDIA=OFF` to avoid overlapping package files.
The source supervisor owns the helper in new sessions; the session-bus singleton
makes the compatibility autostart's second `--watch` invocation inert.
UDisks and the FAT/exFAT/ext4 providers are Portage dependencies. The initial
unreleased, rejected recipe is masked; r2 is in the shared delivery. Its dependency floor is the current shared
pre20260927-r7 desktop; the component also runs on the laptop's newer desktop.
The r3 recipe pairs with the reviewed pre20261002-r23 desktop and includes the
Devices-v1 exporter required by File Manager's automatic device sidebar and
public safe-removal action. Updating the desktop alone or signing in again
while r2 remains installed cannot add that exporter. Adopt the matching
component through Portage, then sign out and back in; never restart or mutate
a user's devices as a package-check side effect. The source's synthetic
`--check-devices-contract` qualifies the staged component's actual exported
snapshot without connecting to UDisks or submitting a device action.
Desktop pre20261002-r24 is a packaging-only partner: the same reviewed R23
source `1a5359e4894700a00b545e80e624e3b3a12952be`, configure flags and runtime
APIs, with its exact removable-media post-dependency changed from r2 to r3.
R24 repack consumes the immutable signed R23 gpkg through Portage, verifies
its full signature, exact recipe/source and all 2,622 image paths, then stages
that unchanged image. No compile or stripping is allowed; the newly signed
R24 metadata changes the media post-dependency without a desktop code or
compositor ABI change. The abandoned source-build recipe remains in Git
history, with its bounded attempt retained. [The signed-image checkpoint ADR](docs/adr/0001-signed-image-dependency-checkpoints.md)
records the exact trust/image-parity checks and Portage rollback contract. Install the pair through
Portage so the previous exact r2 dependency does not block the new component.

Desktop pre20261002-r25 repairs display Apply admission using the existing native lock receipt monitor. Portage verifies the same signed R23 image, rebuilds only the display service and its private runtime archive from reviewed source `927039197`, and replaces those two image files. The rest of the R24 image, media dependency and compositor ABI are retained.

Desktop pre20261002-r32 repairs once-per-second compositor frame stalls from
controller process inspection. It pins `container-wm` source `b331c826c`, compiles
only the independent controller plugin, and stages the exact signed r31 desktop
image after checking its signature, embedded recipe and 2,653-path ledger. It
replaces only the controller library, under `qindaqt_controllers_r32.so` so the
running compositor can load fresh code without restarting. The r31 dependencies,
ABI, profiles and other program bytes are retained. This is the existing bounded
repair mechanism; unrelated source changes still require a full release build.

The signed r32 artifact is 63,313,920 bytes (SHA-256
`83637df1d16e3af764a4a87027093f1b80ec5475682c5cfc3d2b08ec6b84f5ca`).
Signature, embedded recipe and retained-image parity pass. Laptop Portage install
and all 2,374 installed file/symlink comparisons pass; the fresh plugin loads
in the original compositor with saved profiles unchanged. Its normal-priority
worker is live. The final trace has no long stalls; the controller disconnected
between traces, so connected-device playback is not inferred from that sample.

Desktop pre20261002-r29 is a focused overview selection candidate. It pins source `42ec5bfa87721dbba05157fdf6030071e71da5d6`, applying the independently reviewed Gather pointer repair to the exact R23 shell source retained by R28. Portage verifies the complete immutable signed R28 image and its 2,622-path ledger, builds the shell and the generated plugin required for staging, stages the installed RPATH, and replaces only `/usr/bin/qindaqt-shell`. Existing display/keyring repairs, shared libraries and services remain at R28 bytes. The signed 63,600,640-byte R29 artifact (SHA-256 d1700908f34a690850132e58c76fc1a179ceaf93451a6da80864097496c16a3b) passes full signature, embedded recipe and image parity on both machines. Exact-artifact private mouse/touch ordinary-window raise/focus and laptop Portage/supervised-shell adoption pass, preserving KWin and 19 other tracked processes. The old shell also passes the private ordinary cases; physical confirmation of the owner’s hot-corner failure remains open. The shared delivery atom is unchanged.

### Supplied Breeze Painted icon family

`x11-themes/qinda-breeze-painted-1.0.0_p20260929` installs the complete supplied
`QindaQt-Breeze-Painted` XDG family under `/usr/share/icons`: 7,172 unchanged
128 x 128 RGBA PNG category/name paths and the original `index.theme`.
It is independent of QindaThemes and introduces no desktop dependency or
selection change. Its only runtime dependency is the system hicolor theme;
Breeze in the original inheritance list is an optional ambient fallback.

The immutable fetch-restricted `${PF}.tar.gz` consolidates the ten original
2026-09-29 icon batch ZIPs plus Source-and-Manifest ZIP. Its `INPUT-SHA256SUMS`
pins all eleven input files, and `PACKAGE-README.txt` records upstream Breeze
snapshot `533733ff0b463f4d1118b22595346b99be0029fd` and preservation scope.
The archive contains the complete original source companion, manifests,
licenses, renderer/build source and modification notices. Installed originals
are retained uncompressed under `/usr/share/doc/${PF}/theme` and `/source`;
the supplied shell installer is documentation only and must never be run.
This artwork is the supplied procedural gouache/ink treatment, not the later
separate hand-drawn family.

Archive: `qinda-breeze-painted-1.0.0_p20260929.tar.gz`, 94,243,325 bytes;
SHA256 `c92ca981df77279751c089e27b0f2ea115f1105d41b72ef15cc0b825a05176ef`.
The Portage Manifest pins its BLAKE2B and SHA512 as well. Exact original inputs
(SHA256, matching the archived INPUT-SHA256SUMS):

```text
865aa9cf5e3192b03fa1c92255851cac638fde65275b0b980f0d59fa9be28064  QindaQt-Breeze-Painted-01-of-10-720-icons.zip
e1f7abd659c1ebac8032e2ef46fada460a0441bf38b2e0cee46347ce5e9e8d1f  QindaQt-Breeze-Painted-02-of-10-720-icons.zip
953bea4a430c596d15865653b478e3a3c3c0e38beac6ee45fc821cd7705a9bac  QindaQt-Breeze-Painted-03-of-10-720-icons.zip
c8da3bf972a41f07de5278a45265cac39ef3c1871439126eefcce9db160e35ce  QindaQt-Breeze-Painted-04-of-10-720-icons.zip
7fe9ee006c6dfbcd923f053b83d804d089fec31307d3066f95b68058d9287be9  QindaQt-Breeze-Painted-05-of-10-720-icons.zip
479703559fe4524c26080cfb7dafe45dc81bfaeb36b88ceede62ae584a42d3be  QindaQt-Breeze-Painted-06-of-10-720-icons.zip
2319a3033040ab2854729df96c0e88535dd4a025b02ba2201dc6e8daa04ef736  QindaQt-Breeze-Painted-07-of-10-720-icons.zip
69924a8338ded774636a6075ad67e19ebcc2ba5ebc57c90aa59f65c44c7562a6  QindaQt-Breeze-Painted-08-of-10-720-icons.zip
89ff0fb5dd62a89dfb06e6a6a46f79637a4e68926b5169f975f216490c554161  QindaQt-Breeze-Painted-09-of-10-720-icons.zip
47839d5a83de2834ee9f607ee1d316f748c16cb8ed66339407a253a257836bf9  QindaQt-Breeze-Painted-10-of-10-692-icons.zip
c236ae058dcec5fb252e844c313a87f6910c235843399595238ef0a37de5457e  QindaQt-Breeze-Painted-Source-and-Manifest.zip
```

The source preparation verifies all supplied PNG hashes, dimensions and RGBA
modes and the complete 7,172-file runtime inventory. Package-image and installed
QA must compare the original manifest against the runtime icon root, verify
Portage ownership/integrity and read-only native catalog/QIcon rendering, and
confirm that the existing selected icon family stays unchanged on both hosts.
Settings discovers the valid installed XDG index through the existing bounded
catalog; no hard-coded registry or forced Settings write is needed.

### Complete hand-rendered icon family

`x11-themes/qinda-breeze-handdrawn-1.0.0_p20261001` packages the independent
`QindaQt-Handdrawn` XDG family: the same 7,172 category/name paths as the supplied
painted pack, backed by 3,261 distinct canonical colored-pencil and pastel
drawings. Original source-identical aliases share their corresponding drawing.
The runtime consists of static 128 x 128 RGBA PNGs with authored colors;
symbolic filenames do not introduce runtime recoloring. All twelve categories
have fixed128 discovery metadata and only hicolor is a runtime dependency.

The source is QindaIconArt commit
`6cdcfeccf22411534f2b0fb07579c7c53c5e73b6`, independently verified complete with
zero missing names or provenance errors. The fetch-restricted archive is
`qinda-breeze-handdrawn-1.0.0_p20261001.tar.xz`, 740,774,588 bytes, SHA256
`6a8e2810c331c6a47f42989fcac85a88c984bea03d077279642c78926b55cb5d`;
its prefix is `QindaIconArt-6cdcfeccf22411534f2b0fb07579c7c53c5e73b6/`.
The Manifest also pins SHA512 and BLAKE2B. The archive retains original raster
references, raw generated atlases, prompts/tool records, unchanged-pixel crop
proofs, per-atlas reviews and the source-bound release manifest. The hand-rendered
appearance was generated with ImageGen; it is not a claim of human authorship.

Source preparation verifies full artwork provenance, then rebuilds the complete
release manifest and rejects incomplete authoring checkpoints before installation.
Runtime `COPYING-ICONS` and `HANDDRAWN-MODIFICATIONS.txt` prominently preserve
LGPL notices and explain the separate method. Source notices and release proofs
remain uncompressed under `/usr/share/doc/${PF}`. Complete raw provenance is
available in the pinned source archive without duplicating it in the runtime
package. The package makes the theme available for discovery and never changes
the saved icon choice. Delivery requires package-image byte/inventory checks,
native QindaQt catalog and twelve exact Qt render samples, followed by Portage
ownership, integrity and signed-binary identity checks on each host.

### Plasma-free runtime dependency gate (PF25)

`tools/check-plasma-dependencies` checks only the resolved runtime closure rooted
at exact QindaQt desktop and fork package versions. Stock Plasma may remain
independently installed: it fails the gate only when a runtime dependency path
from either root reaches it. The final allow-list is exactly
`kde-plasma/kwayland` and `kde-plasma/layer-shell-qt`; no temporary locker or
shortcut exceptions and no global Plasma masks are introduced.

After configuring the reviewed candidate repository/profile in a clean Portage
image, supply both immutable recipe versions (these example versions are
placeholders, not a published delivery):

```sh
tools/check-plasma-dependencies --resolve \
  --root '=gui-wm/qindaqt-desktop-0.1.0_pre20261002-r2' \
  --root '=gui-wm/qindaqt-kwin-6.6.6_p1-r3'
```

This invokes Portage's backtracking resolver in pretend/empty-tree mode with
world selection and automatic configuration writes disabled. It does not fetch,
merge, unmerge, update world, change profiles or start services. Its traversal
uses selected alternatives, USE flags and virtual providers and follows both
RDEPEND and PDEPEND (including runtime slot-operator edges). Build-only edges
are excluded from the reported runtime closure; the source resolver can still
refuse candidates whose build dependencies cannot be solved. Candidate selection
uses the configured repositories/profile; isolated, unregistered worktree recipes
are not magically visible. This gate does not qualify build-time dependencies,
co-installation files, physical login, portals, locks or secret migration.

For a read-only installed diagnostic, `--installed` accepts one or both exact
roots and uses installed metadata without dynamic recipe substitution. A
single-root diagnostic is **not** the final two-root delivery gate:

```sh
tools/check-plasma-dependencies --installed \
  --root '=gui-wm/qindaqt-desktop-0.1.0_pre20260927-r7'
python3 -m unittest discover -s tests -p test_plasma_dependencies.py -v
```

Exit 0 means the inspected graph passes the category policy, exit 1 reports every
reachable forbidden package with a shortest dependency chain, and exit 2 means
invalid input, unavailable roots, incomplete resolution, unsupported resolver
API, or malformed graph. A missing fork/root cannot produce a final gate pass.
The installed diagnostic refuses runtime nodes needing installation. Neither
mode calls Portage's scheduler or commits mtimedb. The resolver adapter uses
private Portage APIs (qualified initially on 3.0.81.3); API drift fails closed
and requires a focused adapter recheck.

`--graph FILE` inspects a supplied resolved-runtime snapshot for review/fixtures;
it explicitly reports that this is not Portage resolution evidence. Schema 1 has
exactly `schemaVersion:1`, `roots:[exact-cpv,...]` naming both roots and
`nodes:{exact-cpv:[runtime-child-cpv,...]}`. Every root and edge must exist;
duplicate keys/roots/edges and unknown schema fields are rejected. Supplied
snapshots cannot prove that a producer included every dependency, so use
`--resolve` for real candidate acceptance. Focused tests cover shared libraries,
forbidden direct/transitive paths, unrelated installed Plasma, runtime versus
build edges, PDEPEND, cycles, duplicate identities, and fail-closed input/API
errors.

### Documentation build tools

The `dev-python/mkdocs` recipe and its small Python dependency recipes keep the
QindaQt wiki's required `mkdocs build --strict` gate available through Portage.
They are developer tooling and are not entries in `metadata/qinda-delivery`.

### Third-party packages

`app-office/obsidian` packages Obsidian's official Linux release tarball and Debian metadata archive through Portage; its ebuild, license text, and checksums are tracked here.

`net-misc/adguard-cli-bin` packages AdGuard's signed Linux CLI release through
Portage. The ebuild pins the archive checksum and keeps the proprietary binary
out of the binhost. Per-user settings and license activation remain outside the
package. After activation, enable persistent filtering for that user with
`systemctl --user enable --now adguard-cli.service`.

`dev-util/codex-bin`, `dev-util/claude-code`, and `dev-util/opencode-bin`
package the official native CLI releases through Portage, with versioned recipes
and release checksums shared through qinda. The October 5 update selects Codex
0.160.1, Claude Code 2.1.289, and OpenCode 1.18.34. Codex retains its upstream
musl bundle under `/opt/codex`; Claude retains `/opt/bin/claude`; OpenCode is
installed under `/usr/bin`. All three commands are available under `/usr/bin`.

Claude's packaged `/etc/claude-code/managed-settings.json` disables its automatic
updater and installation checks and selects the system certificate store, so
updates remain Portage-owned. The Qinda recipe preserves the installed native
settings and the `/usr/bin/claude` compatibility symlink from the former
`sloom-private` package. OpenCode's packaged `/etc/opencode/opencode.json`
disables automatic updates at the managed configuration tier, keeping release
changes under Portage as well. These developer tools are optional;
install or update only the three selected tools with:

```sh
qinda-sync packages '=dev-util/codex-bin-0.160.1' \
  '=dev-util/claude-code-2.1.289' '=dev-util/opencode-bin-1.18.34'
```

Installed acceptance on qinda-top (2026-10-05): all three version and help checks
passed, all 48 regular files and 3 symlinks matched Portage's CONTENTS records,
and OpenCode's resolved configuration confirmed `autoupdate: false`. Claude's
managed updater and installation checks remained disabled. Only these three
packages were upgraded; qinda adoption uses the explicit package command above.

The October 13 OpenAI update selects Codex 0.162.1 and ChatGPT Desktop
26.1007.21434. Codex keeps the upstream standalone musl bundle. ChatGPT uses
OpenAI's versioned x86_64 RPM and retains the existing GTK startup workaround.
Both verify their embedded version; their Manifests pin the exact upstream
payloads checked against OpenAI's release/repository SHA256 metadata. ChatGPT
remains an optional selection, outside the default desktop delivery. Update only
these two tools with:

```sh
qinda-sync packages '=dev-util/codex-bin-0.162.1' \
  '=app-misc/chatgpt-desktop-26.1007.21434'
```

Do not run upstream installers or let a second package manager replace these
Portage-owned files.

The October 20 Codex update adds official stable release 0.163.0 with the same
standalone musl bundle layout. Update it independently with
`qinda-sync packages '=dev-util/codex-bin-0.163.0'`.

#### November 14 coding-tool updates

The shared overlay packages the current stable releases on both hosts:
Codex **0.169.0**, Claude Code **2.1.325**, Kimi Code **2.6.2**, OpenCode
**1.19.5**, the co-installable OpenCode 2 **2.3.0**, and ZCode **3.18.2**.
The existing `opencode` and `opencode2` commands retain their separate release
series. Kimi Code and ZCode now have shared `qindaqt` recipes rather than
machine-local recipes. Kimi retains the Portage-owned launchers, disabled
self-updates, and telemetry shutdown workaround. These additions are optional;
they do not enter the desktop's default package set or shared delivery.

Codex and Claude payloads are checked against their official release manifests;
Kimi and OpenCode archives against GitHub release SHA256 digests; ZCode's RPM
against the SHA512 and size in its official Linux `latest.yml`. Portage Manifests
pin every downloaded payload, with earlier recipes and checksums preserved.
All six packages can be selected explicitly:

```sh
sudo emerge --oneshot '=dev-util/codex-bin-0.169.0::qindaqt' \
  '=dev-util/claude-code-2.1.325::qindaqt' \
  '=dev-util/kimi-code-bin-2.6.2::qindaqt' \
  '=dev-util/opencode-bin-1.19.5::qindaqt' \
  '=dev-util/opencode2-bin-2.3.0::qindaqt' \
  '=dev-util/zcode-3.18.2::qindaqt'
```

#### Google Antigravity CLI

`dev-util/google-antigravity-cli-1.5.9` packages Google's official native Linux
CLI, exposed as `agy`. The amd64 and arm64 archives match both the GitHub
release SHA256 digests and the official updater's SHA512 manifests. The `agy`
launcher sets Google's documented `AGY_CLI_DISABLE_AUTO_UPDATE=true`, keeping
the executable and future release updates owned by Portage.

Install with `sudo emerge --ask dev-util/google-antigravity-cli::qindaqt`, then
run `agy` in a project directory and complete Google's sign-in flow. This is
an optional developer tool; it is not part of the default desktop delivery.

#### Daily AI application updates

`app-portage/qinda-ai-cli-updater-0.2.1[cron]` installs
`/etc/cron.daily/qinda-ai-update` on **qinda and qinda-top**. Cronie/anacron
runs it daily and catches up when a machine was off. The job publishes
current official releases through qinda's overlay hub, syncs the consuming
repository, and installs updates through Portage. Existing build limits and
binary-package signing remain in force. Running applications are not restarted;
new desktop versions take effect on their next launch. No model jobs run.

Coverage: Claude Code, Codex, Antigravity CLI, OpenCode 1 and 2, Kimi Code,
ZCode, ChatGPT Desktop, Claude Desktop including its Claude Code Desktop
surface, and the Antigravity 2 desktop app. Only applications already
installed on each host are merged. Optional missing applications remain
available without being installed by the daily job.

Release discovery uses official Codex and Claude manifests, GitHub releases
for Antigravity CLI/OpenCode/Kimi, OpenAI's RPM metadata, Anthropic's Debian
package index, and the official ZCode and Antigravity download pages.
Published SHA256 checksums are verified where supplied. ZCode RPM and
Antigravity desktop downloads have versioned official HTTPS URLs; fresh
downloads are pinned in Portage Manifests before publication. All historical
recipes/checksums are retained. Changed layouts, checksums or failed staging
checks stop publication. CLI smoke checks use only version/help; desktop
checks inspect the Portage image without launching the application.

Each publisher uses an isolated clone and a process lock. Hub pushes and
laptop mirror updates never force an existing branch. Dirty or divergent
working copies are preserved. If the official release refresh fails, cron
still attempts already published package updates and records the failure.

Install and enable on both hosts:

```sh
sudo emerge app-portage/qinda-ai-cli-updater::qindaqt
sudo systemctl enable --now cronie.service
```

Disable the old `qinda-ai-cli-update.timer` user timer if it was enabled;
version 0.1.0's timer only published Codex/Claude recipes. Version 0.2.1
provides the actual daily package updates through cron.

Inspect coverage with `qinda-ai-cli-update --list`, compare official versions
with `qinda-ai-cli-update --check`, or run the daily job now with
`sudo qinda-ai-cli-update --daily`. Logs are in `/var/log/qinda-ai-update.log`,
rotated weekly with eight weeks retained. A maintainer can use `--publish`
on qinda to refresh recipes without merging packages, or `--prepare CHECKOUT`
to stage changes without publication. Offline checks:

```sh
python3 -B -m unittest discover -s tests -p test_ai_cli_updater.py -v
```

Installed on **both hosts on 2026-11-16**: updater 0.2.1, Antigravity CLI
1.5.9 (`agy`), and Antigravity App 2.32.1. The real cron wrapper completed
successfully on each host and Cronie is enabled and active. The first run
installed Claude Code 2.1.326, ChatGPT Desktop 26.1111.21308 and Claude
Desktop 5.11492.5; the other covered tools already matched their official
release feeds. All 22 offline regression checks pass. Running desktop
sessions were preserved; their new versions apply on the next launch.

Installed acceptance on qinda-top (2026-10-13): all 44 Codex files and 2
symlinks and all 3,544 desktop files matched Portage's CONTENTS records. Codex
version/help checks passed. The desktop executable, bundled Node runtime and
TPM device-key addon resolved their runtime libraries. A new XWayland window
appeared and the app ran for 18 seconds using a separate profile. Dependency
builds used a per-invocation `FEATURES=-distcc` fallback with the configured
build parallelism retained. Both verified upstream archives are published in
qinda's distfile cache; app adoption on qinda remains the explicit command above.

`sci-ml/qinda-llm-server` and `sci-ml/gguf-coding-models` are qinda's local
coding-model service. `qinda-llm.service` runs llama.cpp's `llama-server`
(::guru's `sci-misc/llama-cpp[vulkan]`, on the RX 5700 XT through RADV) in
router mode with an API key, over the Ornith 1.5 35B-A3B GGUF weights (Qwen3.6
35B-A3B optional) pinned to Hugging Face revisions under `/usr/share/gguf`. Settings are
in `/etc/qinda-llm/`. Its "LLM Server" boot mode (`qinda-llm-server.target`)
skips SDDM and the desktop and shows the `qinda-llm-top` console on tty1. It
runs on qinda only, so it is not in `metadata/qinda-delivery`; qinda-top's
coding agents reach it over Tailscale.

`sci-ml/trellis2-cpp-bin`, `sci-ml/trellis2-q4-models`, and
`sci-ml/trellis2-studio-bin` provide local image-to-3D generation on qinda.
The pinned Vulkan runtime uses the RX 5700 XT; the Q4 512-resolution weights
are Portage-owned under `/mnt/void/ai-models/trellis2-q4` on the HDD.
`/mnt/void` must be mounted for model installation. Run
`trellis2 input.png output.glb` for the 512-resolution CLI workflow, or
launch Trellis Studio with per-user config pointing to the same server and
weights. These packages are optional and are not in the cross-machine profile
package set.

`sci-ml/qinda-notes-llm` is the laptop's offline notes model for QindaNote's
live notes: Qwen3.5-4B (unsloth UD-Q4_K_XL, pinned; USE=vision adds the
image projector) under `/usr/share/gguf`, served by the same
`sci-misc/llama-cpp[vulkan]` on the integrated GPU. It is on demand:
`qinda-notes-llm.socket` listens on `127.0.0.1:8080`, the first connection
starts llama-server and waits for the model, and it unloads after
`NOTES_IDLE_EXIT` (15 min) without a connection. Settings are in
`/etc/qinda-notes-llm/serve.env`; enable once with
`systemctl enable --now qinda-notes-llm.socket`.

`sys-boot/qinda-boot` is the boot experience of both hosts: a themed rEFInd
menu of boot modes in `EFI/qinda` on the ESP (first in the firmware boot
order, systemd-boot kept as fallback and "Advanced" row) and the `qindaqt`
Plymouth splash. First deployment is `emerge --config sys-boot/qinda-boot`,
then an initramfs rebuild; kernel updates keep the menu current.

`net-wireless/*` is the SDRangel software-defined-radio stack: `sdrangel` itself
plus the twelve upstream libraries it needs that Gentoo does not package
(`aptdec`, `cm256cc`, `cspice`, `dab-cmdline`, `dsdcc`, `ggmorse`, `inmarsatc`,
`libsigmf`, `mbelib`, `serialdv`, `sgp4`). These are not developed here; they
live in this overlay because it is the version-controlled one, so the patches
carried against them are tracked and reach both machines. `licenses/CSPICE` is
the NASA/Caltech licence `net-wireless/cspice` refers to.

`sci-ml/ctranslate2`, `dev-python/faster-whisper`, `dev-python/av` and
`app-accessibility/faster-whisper-models` are Gabbee's offline dictation,
`app-accessibility/gabbee[whisper]`, which is on by default: when online
recognition fails, the recording is transcribed on the machine itself.
On QindaQt this offline support is required: a new session may start Voice1
before the keyring unlocks, and dictation must not produce a mock transcript.
They are the CTranslate2 engine built on oneDNN for the CPU, faster-whisper
on top of it, PyAV (a verbatim copy of ::guru's, because this overlay's only
master is ::gentoo), and Whisper models pinned to upstream revisions and
installed under `/usr/share/faster-whisper`, so nothing is downloaded at run
time. `distil-small.en` is the default model, chosen by measurement on both
machines; the `base-en` and `large-v3-turbo` USE flags add others. The profile
accepts the `~amd64` Hugging Face packages they need from ::gentoo.

`profiles/qindaqt/systemd` is the desktop profile: parent
`default/linux/amd64/23.0/desktop/systemd` plus the QindaQt package set,
USE defaults, keywords and licenses. Select it with
`eselect profile set qindaqt:qindaqt/systemd`.

The profile installs `x11-misc/qindaqt-xdg-menu` so KWin can resolve installed application desktop entries for screenshot and portal permissions after Plasma removal.
The r6 desktop package holds exclusive native power composition off until its physical login receipts are qualified; Power1 remains installed and active while the session uses the nonexclusive path.

The profile installs `x11-misc/dotool` for Gabbee's focused-window typing
route and `x11-themes/qinda-seven` for the appearance catalog. The latter pins
the source-controlled theme pack in the local Git hub; Portage owns its 21
installed data files. The user still chooses a theme in Settings → Appearance.

## Workflow

1. Bump an ebuild in the source project's `packaging/gentoo/` (or edit here directly).
2. Copy the completed recipe and its Manifest entries into this tree, preserving
   other packages.
3. Update `metadata/qinda-delivery` to name the exact versions to share, then commit
   the overlay. `qinda-sync code .` publishes the committed branch to qinda.
   `qinda-sync publish /path/to/package.tar.gz` verifies its Manifest and makes
   the archive available in qinda's `/var/cache/distfiles` from either machine.
4. Run `qinda-sync` on either machine to install that delivery through Portage.
   From qinda, `tools/push-to-laptop` runs the same command on `qinda-top`.

Both machines point their `qindaqt` repo at this git repository
(`sync-type = git`), and the laptop also pulls binaries from the desktop's
binhost on port 8090.

## One command on either machine

`tools/qinda-sync` is installed as `/usr/local/bin/qinda-sync` on both hosts.
Run it as `cabewse`; it uses passwordless sudo only for Portage-owned files and
installation. The default command reads the committed `metadata/qinda-delivery`
from qinda's bare Git hub, obtains missing archives and pinned shared Git sources,
preserves existing overlay entries, and asks Portage to install those exact
versions. Available binaries use the existing binhost; source builds retain the
host's configured compiler flags and `MAKEOPTS`. On qinda the install also
writes a signed binary package (`--buildpkg`), so `qinda-sync` on `qinda-top`
then installs the same build from the binhost. Already installed versions are
skipped. It never updates `@world` or restarts the desktop.

```sh
qinda-sync                              # install the published delivery here
qinda-sync packages --prepare-only       # fetch inputs and show the package plan
qinda-sync packages =x11-misc/qinda-patrol-0.2.0
qinda-sync code ~/work_space/container-wm # exchange committed work with qinda
qinda-sync publish /path/to/package.tar.gz # supply an archive built on either host
```

For code, run the command in each checkout when publishing or receiving work.
It uses qinda's existing `/home/cabewse/git/PROJECT.git` repositories, fast-forwards
when one side is ahead, and pushes the current branch without force. Dirty trees
or divergent branches stop with Git's explanation; unfinished work is never
auto-committed, reset, or overwritten. Other checked-out worktrees remain under
their current owner's control. New projects need a bare repository on the hub.

Conflicting existing recipes or archive hashes also stop for an explicit version
bump; the helper does not repair unrelated overlay changes. Updates run when
invoked, so an offline laptop catches up with one command when it reconnects.
There is no background timer. `QINDA_HUB` overrides the SSH host alias if needed.

### Prepared native desktop cutover (2026-10-02)

The new desktop `0.1.0_pre20261002-r2` and fork `6.6.6_p1-r3` recipes are
exact manager source freeze candidates, **not release-qualified delivery**.
Desktop source is `29f7174a62175475f6ba54fa7627dc2fd4c8a21f`; fork source is
`55d1f2738723316fae4686468757aef66ce7590b`. Matching private qinda archives
and actual new Manifest rows are prepared for independent review. Native/runtime
qualification, publication and installation remain pending manager gates.
The held fork p1 recipe/archive are preserved on their original
branch; p1-r3 retains source ABI serial1 (6.6.6.1) and uses `${PF}.tar.gz`,
so new source bytes never replace the held p1 archive.

The profile now derives from the ordinary Gentoo desktop/systemd profile,
adds the native fork, and stops selecting KDE portal/polkit and Sloom Plasma
applet packages. Existing independently installed Plasma packages and user
world remain untouched. Desktop/fork runtime dependencies keep only the
explicit PF25 KWayland and LayerShellQt allowances. Native session lock and
Schedule1 nightlight are fork built-ins; `KWIN_NATIVE_SHORTCUTS=ON` selects
the reviewed native adapter, Activities are OFF, and the desktop selects
`QINDAQT_NATIVE_POWER_EXCLUSIVE=ON` with ordinary native QtQuick presentation.
The frozen desktop source includes the reviewed native Power option and
startup-failure repair. Its portal composition exports 13 ordinary interfaces
and 5 protected sharing/input interfaces, with all 18 selected natively and a
closed default; source review does not qualify their runtime behavior.
CUPS and Qt PrintSupport supply the native Print portal's existing FD/spool
flow.

Review uses a task-local candidate repository and profile through process
settings only. Read-only two-root PF25 resolution on **each** host is required;
a syntax pass, empty synthetic graph, missing source archive or unresolved
Portage graph does not count as delivery. Host configuration is not changed
by preparation. Laptop resolution waits while its test lock exists. Final
source qualification, archive publication, integrated runtime gates and install
remain manager-owned.

The first actual two-host PF25 candidate resolution found KIO's unconditional
`kde-plasma/keditfiletype` post-dependency (and its `kde-cli-tools-common`):
579 runtime packages on qinda-top and592 on qinda, two forbidden providers
each. The narrow matching KIO6.27/6.29-r1 recipes preserve implementation and
all other dependencies, omitting only that external association editor because
QindaQt Settings and File Manager Open With already edit MIME app associations.
See `kde-frameworks/kio/QINDAQT-PROVENANCE.md` for original recipe/patch hashes
and the standalone utility's broader limits. Subsequent805 closure passed589 packages on qinda and576 on qinda-top,
zero forbidden on both; those receipts remain bound to their original roots.
Final revision2/revision3 closure must be recorded separately.

The Gabbee `0.1.0_p20261002` checkpoint pins integrated source
`0a232449a64ac54b1c065ec391f6ba53f7fbe95e`, which selects native QindaQt
KWin scripting endpoints and binds watchdog recovery to the physical native
compositor/portal pair while preserving independent stock compatibility.
The new desktop floor selects that snapshot. In `qindaqt` mode its recipe
installs the frontend physical-session drop-in and native recovery unit
drop-ins, omitting the obsolete KDE portal backend drop-in; generic stock
fallback source remains unchanged. This git-r3 recipe retains the existing
local-hub source workflow and has no source distfile/Manifest digest to invent.
Build-only signing and manager review precede publication or installation.
Native watchdog source was independently reviewed and its40 focused fixtures
passed on qinda. Signed build-only output is package preparation; installed
physical-session behavior remains a separate manager gate.
The r2 Gabbee recipe pins `a8b54c8`: physical login generation changes and two failed Display1 snapshots permit bounded recovery. The r3 recipe pins `5d1685d` for the initial selective portal restart. The r4 recipe pins `7b0af2f`: a fresh login retains its healthy session-owned native portal, even if D-Bus unique names repeat, and restarts only stale portal peers before dictation rebind. The isolated-bus r4 source suite passed 375 tests and 20 subtests; installed physical-session behavior remains a separate gate.

Final desktop revision 2 and fork revision 3 preserve all earlier recipes and
archive records. Historical fork revision 1 has a bare-modifier parser defect;
revision 2 lacks native repeat activation. Neither is final delivery. Revision 3
includes both reviewed fixes, retains exact6.6.6.1 ABI, and is undergoing the
authorized private signed build-only. The final desktop source includes the
accepted helper regression and release documentation. Exact two-host closure,
manager runtime acceptance and installs remain separate gates; no old source
archive is recut under its existing filename.

Desktop revision 1 remains a superseded archive/source candidate. Revision 2
includes the independently accepted native release contract and fork pin
metadata repair. Root reports actual native Shortcuts 8/8 and protected input
receipts accepted; package build/signature/installed gates stay separate.

### Prepared installed-application Plasma edge cleanup

The matching installed-version KAuth6.27-r1, Kirigami-addons1.12.1-r1 and
KDEConnect26.04.3-r4 recipes preserve upstream implementation and licensing.
KAuth retains its Polkit backend while the native session supplies its agent;
Kirigami drops an unused Plasma metadata dependency; KDEConnect adds a
default-on optional Plasma applet without removing its daemon or applications.
The native profile disables only that applet, Sloom's Plasma panel menu,
xdg-utils' Plasma integration and LXQt's separate monitor module. The native
Settings display controls remain the native profile's display route.
Per-package QINDAQT-PROVENANCE.md binds original recipe/patch and source hashes.

These source/metadata candidates do not unmerge apps, change host world,
qualify newer upstream versions, or prove installed runtime readiness.
Six focused metadata/source-preparation checks cover native/default behavior.
Actual builds, QML/app smoke, native Polkit agent registration and reviewed
per-host world/depclean plans remain manager gates. The earlier exact-root
PF25 receipts are not relabeled as installed-world closure evidence.

### October 4 installed native permission-list repair

Fork `6.6.6_p1-r6` pins independently accepted `24d0c6a6`, a descendant of
installed r5 `dd74a6c1`; it preserves the deployed shortcut release and
introspection repairs. Public interface lookup and private locker/capture
launch checks now decode native desktop-entry fields as XDG string lists.
Native-only permission and launcher trust checks remain in force; source and
plugin ABI stay `6.6.6.1`. The fork archive verifies all 3,417 source files.

Desktop `0.1.0_pre20261002-r13` pins incident source `ab7fc8f3` over deployed
r12 `2b5db406` and requires this exact r6 fork. It uses the full source recipe,
rebuilding every desktop consumer against the matched staged r6 SDK rather
than layering onto an old signed image. Both old recipes and distfiles remain.
Both full Portage builds, exact signed artifact review and software-only real
greeter gates pass, including a repeat with the installed r13 greeter. The pair
is installed on both hosts; all 456 fork and 2,291 desktop files/links verify
with world selections unchanged. The current desktop stays open at the owner's
request and adopts the repair at the next login. Physical presentation and PAM
authentication remain unqualified by the contained test. The approved delivery
now names this exact pair, preserving every unrelated atom. The independent
consumer review preserves a bounded Network nested disk-fallback contract gap:
preferred compiled resources are present and static closure passes, but the
disk-only authenticator fails and requires a separate install-path repair.

### Prepared native application portal and Secret Service providers

The native profile enables `dev-libs/qtkeychain[keyring]`. QtKeychain 0.17.0
otherwise omits its libsecret backend and falls back to an activatable KWallet
daemon even when QindaQt owns `org.freedesktop.secrets`. Rebuild QtKeychain
through Portage after syncing this profile, then reopen password-using apps;
backend selection is cached for each application process. This changes backend
availability, without migrating or deleting existing credentials.

Claude 1.49585.0-r1 keeps its exact vendor archive and launcher while new
default-OFF qindaqt USE selects Desktop-r2 and supported trash-cli. Pinentry
1.3.2-r2 retains all GUI/optional caching choices and uses the generic Secret
Service virtual instead of a hardcoded GTK keyring daemon. Virtual 0-r3 keeps
the original stock provider alternatives and selects Desktop-r2 in native mode.
Ten focused source/metadata checks pass; actual selected graph evidence chooses
native portal/Secret Service and trash providers without KDE portal/cli or
GNOME/PAM descendants. The graph has an explicit native runtime-provider cycle;
resolver success is not a no-cycle or installed-readiness claim.

Per-package provenance binds unchanged original archives, patches and launcher.
No app/data/credential change, build, installation, migration or daemon stop is
part of this source checkpoint. The manager owns provider-file collision and
rollback handling before Desktop installation, plus physical application and
Secret Service registration gates. Matching installed-version build dependencies
are checked against the installed VDB; do not trigger an unrelated deep newuse
world upgrade to rebuild these narrow recipes.

Laptop Pinentry1.3.3 uses matching1.3.3-r1; qinda1.3.2 uses1.3.2-r2.
The same provider-only substitution preserves each installed upstream revision.
Both versions' required build dependencies are present in qinda's actual VDB,
allowing manager review of independent signed build-only without a downgrade or
unrelated KF upgrade. Laptop targets omit qinda-only KDEConnect/LXQt/Gwenview.

Before its first binary artifact, desktop-r2 carries an install-only downstream
patch corresponding exactly to upstream8a622b4b76d25d509ca50e8ca7fbf62d62753a4e.
It installs the actual Keyring `_qml.qmltypes` filename bound by generated
qmldir. The immutable29f archive and compiled application code are unchanged.
Retained Portage phase continuation uses independently accepted source and recipe
changes; package signing and installed qualification remain separate gates.


### October 4 installed Mail recovery package

Office `0.1.0_p20261004` pins integrated source `f1f3492b` through
`QINDAOFFICE_COMMIT` and requires QtKeychain's native `keyring` feature. Mail's
Sign in action opens the owning window's account dialog and displays errors.
The native adapter reads a unique preserved KWallet Password import only after
primary NotFound, through a pinned Secret Service owner and bounded typed
QString decoding. Primary writes and immutable original imports retain their
separate namespaces; removal reports when a preserved credential remains.

Reciprocal source reviews and the manager's 12/12 Mail CTests (246 Qt checks,
zero failures/skips) pass. Independent laptop/qinda archives match SHA256
`1023366d211de2d94329ad5fd8b9386f74903a980255896dcce78f1bb094bf83`.
The full Portage build exits zero with the configured compiler limits unchanged;
required-signature, exact recipe/source and static library-closure review accept
package SHA256 `7b5aadf100fad4bdb33fe3f57d60143a8648bb2934b27e3d7c186c1375adc672`.
Exact binary-only installation exits zero on both hosts. All 68 installed files
verify, Mail matches accepted SHA256
`23a8136a7bbc146cba50b2f872fcb3397b52e80168b51fc7e7e660121c081f82`, and
world/world_sets remain unchanged. The approved delivery changes only Office's
atom; every older recipe/archive remains available.

Live collection unlock and actual server authentication are separate adoption
checks. Google browser sign-in requires a per-user desktop OAuth client from the
intended app's Google project; its consent branding is a project setting, and
Office ships no client credentials. Existing desktop sessions stay open.

### Native lock PAM policy — October 7

`sys-auth/qindaqt-lock-pam-1` owns `/etc/pam.d/qindaqt-lock`, the fixed
service named by the desktop's real-UID authentication worker. The installed
r13 desktop supplied the executables and keyring module without this policy;
Gentoo's `other` stack therefore denied authentication without a conversation,
and the greeter never revealed its password field. The profile and exact
delivery select the small policy package so the existing locker can use it
without restarting the desktop. Future desktop snapshots must also require
it as a runtime dependency.

Authentication and account checks use the site's `system-auth` substack,
including its normal password and failed-attempt policy. Password changes are
denied. The worker's session hook contains only a required `pam_permit` and
optional native keyring notification, so it creates no new login/logind
session and keyring failure cannot grant or withhold authentication. No
credentials or existing login PAM files are changed. Portage owns the new
root-owned mode-0644 configuration and applies normal CONFIG_PROTECT.

### Prepared everyday reliability desktop revision 15

Desktop `0.1.0_pre20261002-r15` pins reviewed runtime source `bef80e861680f6d7bd53a556c39e13d97ff9e742`
and the existing exact fork `6.6.6_p1-r6`/ABI `6.6.6.1`. It requires
`sys-auth/qindaqt-lock-pam-1`, contains accepted dormant UPower activation and
native keyring owner replacement recovery, and includes the reviewed six-file
Network QML disk-fallback installation repair. ADR-0345's nonexclusive power
default remains OFF; no authentication or compositor authority is relaxed.

The exact-prefix source archive was cut twice with `git archive` and `gzip -n`;
all 9,329 tracked blobs match the pin. Its 38,909,120 bytes have SHA256
`cc2ff5806006890d76ddea6a41af6563b078a2b11ad079c747198b9f0b8d512a`.
Earlier recipes and Manifest rows remain unchanged. Source/private acceptance
passes lock 3/3, Power1 9/9 and supervisor/keyring 5/5; source release contract
checks require the lock PAM package and preserve the accepted OFF policy.

This is a prepared recipe/archive candidate. Independent exact recipe review,
signed full-source build-only and artifact review precede manager-owned
publication/installation. Installed fresh-login, owner-entered authentication,
physical battery/AC transitions and complete native power parity remain separate
gates. Current delivery metadata and existing sessions are unchanged.

## Prepared AI usage desktop revision 16

Desktop pre20261002-r16 pins reviewed runtime source
2188d8e0e339ce4b56acb841a4b570f58a3002cc. It includes the compiled AI
usage applet, QtCore report publisher/public SDK, manifest and all eleven stock
profiles, retaining native ED-01–03 fixes and repaired Network disk fallback.
Exact fork r6/ABI 6.6.6.1, lock-PAM >=1 and NativePowerExclusive OFF remain. No
Python runtime dependency is added. Reproducible archive: 39,011,614 bytes,
SHA256
6b8eab5eebb2859cadf4c5be0b45486c64d967e473072ca799dfa60d6cfbbe94; all 9,431
tracked blobs verified. Earlier recipes/distfiles, especially held immutable
r15, remain unchanged. Exact recipe review precedes private signed full-source
build-only and independent artifact/image review. Preparation changes no
normal binhost or installed delivery metadata; manager owns later Portage
installation and installed-session qualification.

### October 8 prepared compact Audio and Viewer delivery: r19

Desktop revision 0.1.0_pre20261002-r19 pins manager source
`e884c310d009b5c45b1c82aec81c1a554febbd1d`. It adds reviewed two-line common
Audio device controls with Details disclosure and Viewer bounded PDF text/find,
keyboard actions and actual displayed-frame publication. It retains all r18
core services, public SDKs, AgentUsage publisher/profiles, Network fallback,
exact fork r6/ABI6.6.6.1, lock-PAM>=1 and native power exclusivity OFF.
The recipe changes only the source pin and descriptive comments; dependency
and whole-tree build/install policy remain identical to r18.

The reproducible Git archive plus gzip-n contains 9,803 tracked regular blobs
(32 executable), 39,521,461 bytes, SHA256
`a7158408158d8fd756c2481aae521add97a86c778e2a1ff4e147ca9ba08e42dc`.
Two independent cuts match, every Git blob/tar mode is verified, and matching
new recipe/DIST rows mirror across desktop and isolated overlay. Each historic
Manifest prefix is preserved; r18 and earlier rollback packages are immutable.

Manager Audio owning strict7/nineCTest/full57Qt and Viewer strict7/eightCTest/
full44Qt pass; exact independent source/private-native review and wide/compact
normal/2x captures are preserved. A source gate does not establish installed
usability. Source release tests7/7, recipe syntax and release contract pass.
One first checker invocation used an unsupported option and was rejected;
its raw result is retained separately from the corrected passing invocation.

Independent recipe/archive review precedes a separately granted private signed
Portage full-source build. Require actual resolver selection and full signature/
image closure; retain r18 AgentUsage, Network, Audio and Bluetooth installed-only
SDK/required-header-poison/restoration checks, compositor/plugin ABI and unit/
activation checks. Check Viewer executable, compiled QML and Poppler linkage,
plus compiled Audio Details QML, in the new image. Artifact acceptance and
Portage installation are separate gates. R18 remains installed; do not restart
the owner's session. Physical audio, full mixer, provider feeds and all remaining
ED/Android/Windows journeys remain open.

### Focused Windows Program Runner component

`gui-apps/qindaqt-windows-runner` configures only `src/apps/windows_runner` from its immutable source pin. It installs only the compiled handler/desktop entry, its docs and a new CONFIG_PROTECT `/etc/xdg/qindaqt-mimeapps.list` with three PE defaults. Installed R23 File Manager/shared libraries and `/usr/share/applications/qindaqt-mimeapps.list` are unchanged; XDG user overrides retain priority. Future desktop recipes disable `QINDAQT_BUILD_WINDOWS_RUNNER` to avoid duplicate ownership. Actual Wine/installed journey qualification remains separate from source/package evidence.


### Focused Android Applications component

The separate gui-apps/qindaqt-android-applications recipe configures only the
manager, native collector and their static dependencies. It owns the manager
executable, component-only setup menu entry, libexec collector and fixed
root-owned recipe, and requires QindaPortage for visible setup actions. A
verified native helper reports Unavailable until guest image/package/task
facts are admitted; package presence is not an Android-app launch claim.
The desktop package and its existing files are not replaced.


### October 16 stability round: desktop r30, fork r7

Desktop `0.1.0_pre20261002-r30` is one full build of integrated container-wm commit `4930c053f6f0877ff4bd70eb1240a0b3de7f6cc3`. It ends the
R23/R25/R28/R29 repack chain. The six stability lanes (ADR-0377..0396) contribute:

- event-driven, self-healing session liveness;
- coalesced compositor title updates and per-window visibility degradation;
- lock authentication that starts on input, and a greeter that survives recoverable faults;
- shell task-list, catalog, audio-meter lease and Settings teardown repairs;
- capture-backend exit reasons;
- the session-bus `OOMPolicy=continue` drop-in;
- header isolation (ADR-0388): every `<qindaqt/...>` include must resolve inside the tree. Earlier builds on
  qinda compiled the power service and keyring daemon against the installed desktop's older headers, so
  they disagreed with their own libraries about class layout.

Native power exclusivity stays OFF. The Windows program runner and the Android Applications manager and
collector are left to `gui-apps/qindaqt-windows-runner` and `gui-apps/qindaqt-android-applications`, which own
those files. The desktop requires the exact fork `6.6.6_p1-r7`, `gabbee-0.1.0_p20261002-r7`,
QindaTK r18 and `qindaqt-removable-media-0.1.0_p20260930-r3`.

Fork `6.6.6_p1-r7` pins qindaqt-kwin `d3d54af3d844507748f352ee540389624f6eae07`:

- permission checks never walk network, FUSE or autofs mounts;
- display power follows bus owner changes;
- the locker and capture broker are relaunched with backoff;
- children keep their inherited core limit.

Public types and the plugin ABI serial are unchanged.

Both archives were cut twice with `git archive` and `gzip -n -9`, and the cuts are byte-identical. Their sizes and
hashes are in the Manifests.

`sys-power/qindaqt-power-defaults-1` is installed per machine, not through the profile set. On the laptop:
`qinda-sync packages =sys-power/qindaqt-power-defaults-1`, then `sudo emerge --noreplace
sys-power/qindaqt-power-defaults` to record it in world, then
`systemctl daemon-reload && systemctl reload systemd-logind`.

`virtual/notification-daemon-0-r1[qindaqt]` is satisfied by the desktop's own notification host, so
`x11-misc/notification-daemon` can be depcleaned.

### Desktop harmony candidate (2026-10-19)

`gui-wm/qindaqt-desktop-0.1.0_pre20261002-r33` pins source
`011a523b713e3a0f54690a1ef27d248a2fbfa46c` for a full source-built
runtime/theme candidate. It preserves the existing native-power cutover setting
and leaves unfinished Neon artwork outside the ordinary desktop image.
Build/install and sleep/presentation receipts are separate gates; this recipe
does not claim an installed or film-quality release.

Desktop r34 pins `da2a20f4c4a0276163943ac82c368466c6f9bcb7` and repairs the native Power page
constructing hidden legacy controls without a policy port. Source regression,
legacy keyboard and saver-preview suites pass. The optional
`gui-apps/qindaqt-neon-confluence-preview-0.1.0_p20261019-r1` owns only its
scene directory and remains a limited-animation preview. Signed build,
installed readback and running-session adoption are distinct gates.

Desktop r35 pins `89e341e468f398ae3ce1ae6a26bd89a7cdf30877` and also restores the
Settings1 title-shape enum constraint. Its rejection assertion fails before
the schema fix and passes afterward. R34 was stopped before producing any
binary artifact; neither its committed archive nor its Manifest was recut.
R35 preserves native-power exclusivity OFF and the independently owned preview.

### Programmable controller and shared macro update

`gui-wm/qindaqt-desktop-0.1.0_pre20261002-r40` is an explicit laptop update over
the signed r39 image. It adds controller keyboard/mouse combinations, Unicode
text blocks, named RGB profiles, held layers, contact gyro and a shared macro
editor with native keyboard and physical mouse triggers. Fullscreen media alone
no longer yields desktop control. The installed Harmony Settings source remains
the packaging baseline; unrelated desktop programs are retained from the
authenticated r39 image. The shared delivery catalog remains at its existing
r32 baseline. This recipe does not select a system-wide new desktop baseline.

Its source `645fb4dfc89d47cd63fc897723217478ba9e4402` carries verified input
candidate `8ae1a235f` plus the installed source prerequisite. Fourteen focused
CTest groups (126 QtTest results) and strict source documentation checks pass.
The repack helper pins and authenticates every r39 image path before staging,
and the new plugin filename permits session adoption without restarting KWin.

The r40 recipe additionally applies its tracked shortcut-client PIC patch: the
production static client is also linked into the resident controller module.
The focused source fixture now builds that actual target rather than a test
substitute. The immutable source archive is retained; incremental packaging
reuses the completed compilation after applying this build-only correction.

The r41 follow-up compiles only Settings Input QML over the authenticated signed
r40 image. It gives confirmation dialogs a positive wrapping width while their
overlay is being sized or destroyed. The controller plugin remains r40, with
its current services/profiles and all other programs preserved. The immutable
r40 source archive is reused with a tracked QML patch, not recut.

The r42 QML-only follow-up owns confirmation dialogs on demand and disposes
them after closing. It retains the same signed r40 base and controller runtime;
the complete application opening/shutdown checks are the adoption gate for both
Controllers and Macros. Source fixtures also verify both cancellation lifetimes.

The final r42 delivery is Portage-installed on qinda-top. Its signed artifact is
87,674,880 bytes, SHA-256
`2533aade6b725d94b50995a0519a68191a3dae524045ecd5de62b5bd4095e92c`.
The exact embedded recipe/signature and complete image verify; 2,699 r40 base
paths remain unchanged and only four Input paths change. All 2,420 installed
files/symlinks match. Three complete application opening/shutdown cycles per
Controllers/Macros destination and both final installed probes are warning-free.
The owning source implementation is `0c1e29fb3`; 14 focused groups / 128 QtTest
results pass without failures or skips. Live native macro assignment, wait-only
playback and cleanup pass. The original compositor/shell and r40 controller
plugin remain running; five DualSense profiles are updated and five other
profiles plus saved motion speeds are preserved. The shared r32 catalog remains
unchanged. No model worker or independent model review was launched.

### Controller focus repair over r49 (2026-11-07)

`gui-wm/qindaqt-desktop-0.1.0_pre20261002-r50` is a controller-only repair over
the exact signed r49 image. Source `eb7595bcb` is r49's pin `0831fd09c` plus
ADR-0447 in `src/controllers`: a process the focused application started through a
session boundary (a terminal tab, an agent shell) is a separate program. Before
this, a focused QQTerm paused the owner's DualSense (pointer and dictation) while
agents ran headless `qinda-origin` tests from its tabs. Only one Wine prefix still
relates two programs across sessions. Focused games, gamescope, same-session
launchers, Wine and Steam keep priority.

The recipe builds only the controller plugin from `src/controllers/standalone`.
`files/qindaqt-desktop-r49-repack.py` authenticates the signed r49 package
(87,644,160 bytes, SHA-256
`4a1d6310f4b36b2466f03dff3c80f07b8568be1085f12044e9c56fc29eda6407`) with the
pinned qinda public key, its embedded recipe and its 2,728-path ledger. The
recipe then installs the new plugin as `qindaqt_controllers_r50.so` in place of
`qindaqt_controllers.so`, so the running compositor can adopt it without a
restart. A non-root image-stage install verifies that the r50 image equals r49
except for that plugin swap. Controller ctest passes 16/16 groups, and focus
ownership passes 23/23. Copy the r49 binary package from
`/var/cache/binpkgs/gui-wm/qindaqt-desktop/` into DISTDIR before building.
This recipe does not change `metadata/qinda-delivery`.

## MOSS Image native studio (2026-10-20)

The optional `media-gfx/qindamoss-0.1.0_p20261020-r4` is installed on qinda
and qinda-top. qinda also has `sci-ml/stable-diffusion-cpp-0.0.20261020` and
`sci-ml/moss-image-models-20261020-r1`. The native QindaTK application uses
SSH for generation; it has no web frontend or listening daemon. These
packages are keyworded for explicit selection and do not enter the default
desktop delivery or profile package set.

The user freed SSD space during installation. Model r1 installs the approximately
12 GiB Base/SFT Q4, Qwen3.5-9B Q4_K_M, FLUX.2 VAE and tokenizer bundle under
`/usr/share/moss-image`; the original `/mnt/void/ai-models/moss-image` file
paths remain as relative compatibility symlinks. Historical recipes and
Manifest entries remain immutable.

The RX 5700 XT Vulkan path, laptop SSH transfer and native display are verified.
Real tests cover SFT generation, a 1024-square capacity check, masked editing,
and a two-image Base batch with standard SLG and negative skipping disabled.
The 512-square, eight-step SFT example took 228.77 seconds. Sixteen focused
UI/protocol/validation tests pass. See the QindaMOSS repository's
`docs/verification-20261020.md` for exact evidence and scope.

## Fresh Start desktop client (2026-10-23)

`gui-apps/fscc-native-0.2.0` packages the native Fresh Start Command Center
client, including the forms and e-signature workspace. It is an optional,
fetch-restricted private source snapshot with an input hash inventory in
`SOURCE-STATE.json`. It is not added to the default desktop delivery or profile
package set. FSCC remains a separate business and repository; this recipe
only supplies Portage installation and dependency tracking. The application
and its tests use synthetic data only.

The source snapshot is based on `7778c937264d4f1b69a0bb0242d45d18fba1e409`
plus the validated 0.2.0 native forms, Windows packaging and PDF updates.
Four Linux test suites and four Windows suites passed, with synthetic signing
tours for password and mock IAP. The original FSCC source repository is not
pushed as part of this package publication.

## Audio stability desktop revision 44 — prepared

`gui-wm/qindaqt-desktop-0.1.0_pre20261002-r44` pins `f0f875f5ccc58271a2b50e2f295969aaa0f6d33c`.
It carries the verified October 21 and October 29 Audio1/client, Audio Settings
and nonblocking Wayland notifier repairs over the installed r43 delivery base.
All 47 changed production/test files match accepted main; other desktop paths,
KWin r7 ABI, dependencies and the r40/r42 packaging patches are retained.
The guarded console-gain path remains disabled. Older recipes and archives
stay immutable, and the shared delivery catalog is unchanged.

The source/archive/recipe can be selected explicitly with:

```sh
sudo -v && qinda-sync packages '=gui-wm/qindaqt-desktop-0.1.0_pre20261002-r44'
```

Independently cut laptop and qinda source archives match: 354,137,332 bytes,
SHA-256 `6a821ca31f2e6c124d88b3604201a3531170cbda1b07f20dca631a73bf20f4c7`.
The Portage-generated Manifest retains every earlier archive entry.

This is a source-build delivery until a signed binary has been produced. The
command asks Portage to build/install when no matching binary exists; it does
not restart the desktop. Log out and back in to adopt the new shell/services.
The existing saved EQ rack was previously refused: its boost may become audible
after adoption, so lower the output volume before the new login. Full Portage
package build, signature/image verification and installed acceptance are pending.

## Keyring activation desktop revision 45 — prepared

`gui-wm/qindaqt-desktop-0.1.0_pre20261002-r45` keeps r44's source pin
`f0f875f5ccc58271a2b50e2f295969aaa0f6d33c` and archive bytes (354,137,332 bytes,
SHA-256 `6a821ca31f2e6c124d88b3604201a3531170cbda1b07f20dca631a73bf20f4c7`) and
adds `files/qindaqt-desktop-r45-keyring-activation.patch`: exactly the
`src/services/keyring` part of container-wm `a40cb9f60` (ADR-0430). D-Bus
activation of `org.freedesktop.secrets` now runs
`/usr/libexec/qindaqt-keyring-activate`, which starts the prompt-only user
keyring only beside a live compositor. Lingering user timers that ask for a
secret before login can no longer take the bus name ahead of the trusted
`qindaqt-keyring@UID.service`, so the login password unlocks the login
collection again. Callers before login fail at once instead of waiting 120 s.

The source/archive/recipe can be selected explicitly with:

```sh
sudo -v && qinda-sync packages '=gui-wm/qindaqt-desktop-0.1.0_pre20261002-r45'
```

The source is a container-wm candidate, branch
`fix/keyring-activation-ownership-20261030` (head `eee0a23c8`, source unchanged
from `a40cb9f60`), not yet integrated into main: the independent review's only
blocking finding is that no real login has been observed yet. The patch applies
cleanly to the r44 source; pkgcheck reports exactly r44's existing findings; an
unprivileged qinda plan is one r42-to-r45 upgrade with no downloads or
dependency changes. r45 carries every r44 caveat: it is a
source-build delivery, adoption needs a new login, and the output volume should
be lowered before that login because of the saved EQ rack. The trusted PAM
owner has not yet completed a real login on qinda; that first login is the
acceptance check (`journalctl -b -u qindaqt-keyring@1000.service` shows the
owner running, not `status=3`). The shared delivery catalog is unchanged and
the archive is not yet published for the laptop.

## Keyring request review revision 48 — prepared

Desktop `0.1.0_pre20261002-r48` retains revision 47's exact base source and its
existing patches, adding product `539aecf5adf1b870d6ef97253e39a7c93177d4f0` as a source patch. The
daemon, importer and helper use bounded QMP2 and must be updated together.
The screen shows actual bus/process identity, available executable and parent
context, operation, missing agent reason and shared unlock scope before password
entry. Protected executable paths remain explicitly unavailable and require a
labelled continuation. Missing process identity cannot approve.

Source verification: five focused CTest groups (28 Qt results plus a two-prompt
private Wayland journey), eight private standard/native protocol cases, strict
MkDocs and 583-document validation pass. This recipe has not yet had a signed
Portage build or installation; the preparing session has no passwordless sudo.
The prepared archive is byte-identical to the verified revision 47 base archive;
the additional patch carries the new code. No released recipe/archive is changed.

Run `sudo -v`, then
`qinda-sync packages '=gui-wm/qindaqt-desktop-0.1.0_pre20261002-r48'` when
ready to authenticate for the package installation. Sign out and back in after
the upgrade so the resident daemon and helper use the same protocol. The helper
and a previous running daemon reject each other's metadata until adoption.
No running desktop/keyring is restarted by this preparation.

The r48 Manifest and five-patch application check pass. All changed production
files match the tested product commit after accounting for the retained r45
activation-helper install stanza. `pkgcheck` exits 0 with inherited exact-6.6.6
LayerShellQt/KWayland availability and cross-profile solvability findings; this
revision does not change those dependency expressions.

## QQ_Term 0.4.0 and QindaTK r23 — agent CLIs

`gui-apps/qqterm-0.4.0` pins QindaQt_Apps `215554e`; `dev-libs/qindatk-0.1.0-r23`
pins QindaTK `5b6dbe5b` (D-363) and keeps ABI subslot 18, so other toolkit
consumers need no rebuild. Together they let Claude Code, Codex, Kimi Code
and OpenCode use what they negotiate with a terminal: the kitty keyboard
protocol (Shift+Enter adds a line), synchronized output, bracketed-paste-aware
paste review, clipboard writes, attention and status requests, faint text,
and box-drawing characters that join without seams. Closing a terminal hangs
up its program before killing it. 0.4.0 is also the first package of the
selection and command-assistant work, so the recipe now requires Qt Network
with TLS.

The toolkit passes 172 protocol unit vectors and 61 PTY round trips besides
its 28 earlier terminal checks; the application passes eight private
regression groups in ten consecutive runs. An independent review of both
changes found reply-injection and tokenizer defects that are fixed and
tested. Each CLI was run from its installed package with offscreen
rendering. A person at the keyboard on the live desktop has not been part of
the evidence, and the engine's reflow and logical-copy gaps remain open.

Install both with
`qinda-sync packages '=dev-libs/qindatk-0.1.0-r23' '=gui-apps/qqterm-0.4.0'`.
Running terminals and other toolkit applications keep their loaded code;
`qqterm --new-instance` opens the new executable.

## QQ_Term 0.3.2 — cursor visibility and responsiveness

`gui-apps/qqterm-0.3.2` pins QindaQt_Apps `a431eb6`. Exact fixed-row
viewport geometry keeps the live screen/cursor visible after startup, resizing,
history eviction and zoom; a scrolled reader stays anchored to the same text.
Changed rows prepare paint data on the GUI thread. Unchanged rows avoid
repainting, compatible ASCII draws in runs, and Unicode/fallback glyphs keep
their cell positions and clipping. Toolkit ABI subslot 18 is retained.

All six private application regression groups pass (45 QtTest results plus the
D-Bus process fixture). Pixel comparisons and startup/output captures pass;
300 repeated 120-cell row paints take 10–12 ms versus 263 ms before the repair.
That is a rendering-path measurement, not an overall application speed ratio.
The existing reflow/logical-copy gaps remain open. Historical recipes are kept.

Install only this update with
`qinda-sync packages '=gui-apps/qqterm-0.3.2'`. Existing processes keep their
loaded code; `qqterm --new-instance` opens the updated executable without
closing an older terminal. Build limits come from Portage unchanged.

## QQ_Term 0.3.1 — verified interaction repairs

`gui-apps/qqterm-0.3.1` pins QindaQt_Apps `44088c4` and retains QindaTK ABI
subslot 18. It adds regex search, explicit web/email links, quoted file drops,
multiline-paste review and readable Qt accessibility text, and makes zoom local
to its window. Four private regression groups pass (31 QtTest results plus the
D-Bus process fixture); rendered search and paste UI were inspected.

This release does not include the rejected QindaTK reflow experiment. The
separate engine acceptance probe still demonstrates cropped live rows after
width shrink and physical newlines in wrapped copies. Full parity and native
screen-reader qualification remain open; see `docs/terminal-parity.md` in the
source repository. Historical recipes remain unchanged.

## Office 2026-11-05 current-lane delivery

`gui-apps/qindaoffice-0.1.0_p20261105` pins QindaOffice
`a22a182630a4e05b545dd89ec0d36c2e23f321d8`. It completes the already-started
Calc drawing, modern-chart data/compatibility-image, slicer/timeline, and
Page Layout/Options/proofing/template components. Broader Excel feature
backlogs remain explicitly open in the source parity plan. No new lane was
started for this delivery.

The integrated development build and all 36 selected suites passed, including
ECMA/ChartEx/Microsoft selector schemas, headless UI, printing, clipboard and
menu export; wide/narrow and PDF/image captures were inspected. The immutable
archive vendors QXlsx and the DrawingML presets. The new recipe declares
GPL-3+, MIT and Apache-2.0 and installs the bundled QXlsx license; the source
installs the preset license and notice. Earlier recipes/archives remain intact.

Install this focused delivery with
`qinda-sync packages '=gui-apps/qindaoffice-0.1.0_p20261105'`.
The recipe inherits configured build limits and does not restart live apps.

Installed and verified on qinda on 2026-11-05: Portage completed the one-package
upgrade with its inherited `-j24 -l24` settings. The installed VDB recipe pins
the source above, all 95 package files pass `qcheck`, and the actual installed
Calc executable passes isolated offscreen default-access, read-only and
editing/recalculation/Undo process checks. The bundled license files are
owned by the package. No live application window was launched or restarted.


## Office 2026-11-11 Books agent and accountant delivery

`gui-apps/qindaoffice-0.1.0_p20261111` pins QindaOffice
`c3bfcbf10edfd81801eb633dcb964d6867dba5a4`. QindaBooks exposes all 184 current public Books/payroll
service operations and fifteen company/navigation/output operations through
QindaTK's CLI, MCP and local JSON-RPC. People use the same services through
accountant centers, customer/vendor transaction histories and credit/refund
workflows. Agents use explicit window grants, typed queries, revision checks,
native accounting validation and retry receipts. The dependency floor is
QindaTK r22/7109c8a9 (D-362), which is installed and tested on qinda.

This is control of the current implementation. Complete QuickBooks
Enterprise/Accountant and Online Advanced feature parity remains required and
unfinished; the source's `docs/plans/books-parity.md` records the gaps.
The immutable archive vendors QXlsx and installs the interface documentation.
Historical recipes and archives remain unchanged. The build inherits the
configured system limits and installation does not restart live applications.

Qualification and installed acceptance are recorded in
[the delivery notes](docs/qindaoffice-books-agent-delivery.md).

Installed and verified on qinda on 2026-11-11: the full Portage build/merge
completed with inherited build limits, all 141 owned files pass `qcheck`, and
the installed Books/agent clients pass the 199-operation discovery,
invoice/payment/retry, PDF, Read/MCP and default-disconnection checks in an
isolated offscreen session. Running user applications were preserved.

## Native Save dialog correction — 2026-11-17

`dev-libs/qindatk-0.1.0-r26` pins c0a09495d7984218dbc08aadcab10664dda15ecb
on top of installed r25, preserving ABI subslot 18. A Save file URL now selects
the parent folder and suggested leaf separately; a nonexistent destination
no longer leaves a blank filename in the process working directory.

The signed Portage package is installed on both machines, with matching shared
library/widgets archive hashes and passing package integrity checks. Native
browser fixtures on qinda pass at 100% and 150%: first-attachment routing,
folder/name defaults, seat input, exact downloaded bytes, Escape cancellation
and cleanup. The laptop used binary-only Portage; its running apps/desktop
were preserved. QindaWeb's separate font-publication repair is still undergoing
its combined gate and is not included in installed browser r3.

## QindaWeb font and download delivery — 2026-11-17

`www-client/qindaweb-0.4.0_alpha1-r5` pins
be63a3741cfd6181606ddcff242ca3e65c947666. Its native UI now follows QindaQt
font families, point size and accessibility text scale; its appearance client
stops before callback state is destroyed. Native download destinations use
QindaTK r26, and bookmarks expose tags, fixed-address keywords and JSON export.

Signed r5 is installed on both machines through Portage, with identical
executables, matching bridge modules and passing package integrity checks.
Qinda ran native installed-app MCP grant/navigation/replay/revocation and
normal-quit checks at both scales. The full pre-teardown-fence snapshot passes
39 routine and 27 Gecko suites; the added teardown regression fails before
and passes after the fence. The r5 Portage build runs with test enabled.
The laptop used binary-only installation and retained its running r3 browser;
close every QindaWeb window and reopen once to load r5.

This is an incremental daily-driver milestone. Native translation/model data,
actual AdGuard traffic/certificate qualification and interceptor retirement,
advanced input/frame/upload actions, runtime/ESR work and later native
qualification remain. The reported reload crash is not claimed fixed.

QindaWeb r6 pins `bf5fb5c8d0a1865f0677203d807fa2a6b28badd1`: native AltGr
typing and action-owned keymap snapshots, with refusal after a layout change.
Source/routine/full Gecko agent and wire input checks pass on qinda. The
signed r6 is installed and integrity-checked on both hosts; laptop delivery
was binary-only. Installed native MCP at150% also passes trusted typing,
Backspace, revocation/replay and clean quit. The100% startup/click failures
remain open. Exact default delivery now selects r6, preserving the installed
milestone across normal synchronization. This is not final readiness.
