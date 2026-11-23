# Copyright 2026 QindaQt contributors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit cmake xdg

DESCRIPTION="QindaQt Wayland desktop, services and bundled applications"
HOMEPAGE="https://github.com/Es00bac/QindaQt"
# r49: QindaLink moves out to its own package, gui-apps/qindalink. This
# package still builds the shell's link panel applet and focus relay but passes
# -DQINDAQT_BUILD_LINK_{SERVICE,APP,MIRROR}=OFF so it installs no Link file. The r40/r42/r46/r48
# fixes are in main; the r45 keyring-activation fix lives only on
# fix/keyring-activation-ownership-20261030 (a40cb9f60), so it stays a patch, and the cut script
# refuses a commit it does not apply to. Cut from a main that has been reconciled with the installed
# r47 source (2e00b187e, package/firewall-applet-r47-20261031).
# r49 content: hub main joined with that installed line (integrate/login-stability-20261105) plus
# the November 5 login-stability fixes: dock reveal over invisible windows (ADR-0442), focused-app
# controller ownership with the reconnect-safe node watch (ADR-0428), shortcut Sessions that
# survive locks and remembered approvals (ADR-0446, needs Gabbee r9), and session self-recovery
# (ADR-0445: paced child restarts, unparkable units, service watchdogs, bus-loss exit, hung shell).
# r51 (2026-11-07): hub main 698838f17 = r49 content plus ADR-0447 (the r50 controller repair),
# ADR-0448 (one lock password entry across outputs; pairs with qindaqt-kwin r8, which keeps lock
# keyboard focus steady) and the System Monitor chart rework (shipped by gui-apps/qindaqt-system-monitor).
# r52 (2026-11-07): hub main 7cbeb9adb = r51 plus the portal file chooser rework (navigation, places,
# file-manager and GTK bookmarks, previews; ADR-0450), File Manager folder-open latency (ADR-0451),
# and the bug-hunt fixes: launcher theme environment, calendar read-only on load failure, UPower
# refresh coalescing, and the reduced Compositor1.Windows peer view (ADR-0452).
# r53 (2026-11-07): hub main 637fe2189 = r52 plus bug-hunt ranks 6-10: Login Screen saves recover
# when pkexec cannot start; Link Unpair reports storage failures; the polkit agent keeps the open dialog
# when a different queued request is cancelled; dock panels only from the installed shell (ADR-0453);
# the greeter treats a full socket as pending and exits for a fresh greeter after a failed unlock.
# r55 (2026-11-15): one full build of package/qind-qompany-r55 = hub main (r53 content plus the
# November 12 application-menu label sizing) plus the Qind Qompany option set (ADR-0455: cut-corner
# chrome and the keycaps style, plate dressing, the roster, rungs and tape presentations, the
# chapter card, two themes, the Ledger and Roster layout, seven wallpapers, The Lantern saver) plus
# work/controller-visual-mapper (dd37a78fb), the controller picture mapper qinda already runs as the
# host-local r54 repack, so this revision replaces r54 on qinda without dropping it. The themes name
# Fira Sans, hence the new font dependency. r54 stays a qinda-only branch recipe.
# r56 (2026-11-15): package/text-wave-r56 = hub main bab7a251d (r55 content plus the text wave:
# every shell surface follows fonts.pointSize x accessibility.textScale and panels grow with it
# (ADR-0458); window and container chrome use the interface font (ADR-0457); Settings > Appearance
# Text and size presets and interface density with Tokens.size (ADR-0456); the QindaTK apps publish
# QST tokens (ADR-0460); quick-launch pins grow a name tab out of the bar) joined again with
# work/controller-visual-mapper. SLOT gains the SDK ABI sub-slot (ADR-0459) and Barlow, the
# Qind Qompany signage face, becomes a dependency.
# r57 (2026-11-16): package/text-wave2-r57 = hub main 23a5e63c0 joined with the r56 line. Repairs
# r56: the application token session publishes synchronously, so Screenshot, Voice, Viewer and
# QindaLutris really take the session theme (r56 published nothing); the notification applet
# imports QindaQt.Tokens (its implicit size was 0) and task-list roster members tolerate a null
# host. No public struct changed: the SDK ABI sub-slot stays 1.
# r58 (2026-11-20): package/voice-assistant-r58 = hub main 593ba9530 joined with the r57 line.
# WindowManagement1 gains the read-only DescribeScene method (ADR-0462) and the rename-tab
# operation for the voice provider's command interpreter (pairs with gabbee 0.1.0_p20261120),
# plus the bug sweep merged after r57: the screensaver preview survives a slow first frame, panel
# tooltips open outside the band, duplicate services stop cleanly. The window_management headers
# gained one virtual and one enum value; nothing outside this package implements or links them,
# and no themes/design-token struct changed: the SDK ABI sub-slot stays 1. The compositor plugin
# is adopted at the next login.
# r59 (2026-11-20): package/maximized-title-r59 = hub main 215269488 joined with the r58 line.
# Settings > Appearance gains "When maximized" for windows and for containers (ADR-0463): with
# Auto-hide a maximized window or container gives its title rows to the content and the bar drops
# down over the content while the pointer rests at the top of the screen. Both default to
# "shown", which is the r58 behaviour. Two Settings1 keys are new, so the resident
# qindaqt-settings-service must be restarted after the install; the decoration and compositor
# plugins are adopted at the next login. No themes/design-token struct changed: the SDK ABI
# sub-slot stays 1.
# r60 (2026-11-22): package/dropped-title-r60 = hub main 175a82ba2 joined with the r59 line.
# A maximized container's auto-hidden title row now hangs from the top of the screen when it
# drops (ADR-0464): the outline is the attached row's turned upside down, a split-deck (Corner
# Bar) row hangs its name tab and deck from a rail along the top, and nothing is painted below
# the row (no frame edge across the gap, no focused-member cue). Renderer and compositor plugin
# only; no settings key changed and the public ChromeRenderer::paint() symbol is kept, so the SDK
# ABI sub-slot stays 1. The compositor plugin is adopted at the next login.
# r61 (2026-11-23): package/urushi-r61 = hub main 17fdada3f joined with the r60 line.
# Adds the Urushi option set, inlay chrome, multi-input applets, and 5-layer active split-pane
# focus clarity (ADR-0465): twin schema v2 color themes (Urushi Lacquer dark, Urushi Washi light),
# lacquer-inlay window/container chrome with the 17th medallions button style, C++ InlayPlate and
# InlayDivider controls, the three-zone urushi-atelier layout with upper-left global menu and
# AtelierCard desktop timepiece, interactive multi-input upgrades (Clock calendar + focus timer
# and stopwatch, TaskListRoster member menu/popover/scroll, GatherOverview 4-way D-pad/touch nav,
# ActiveApplication container raise/ungroup, SystemStatus expanded controls, GlobalMenu overflow,
# WorkspaceSwitcher wheel stepping), 5 bundled 2560x1440 wallpapers, the Kintsugi Nocturne
# screensaver, and unambiguous active-window focus in split containers and member handles.
# schema-v2.json adds enum values ("inlay", "medallions") on existing keys, so restart the
# resident qindaqt-settings-service after install; compositor and decoration plugins are adopted
# at the next login. No public SDK struct changed: the SDK ABI sub-slot stays 1.
# Full coherent image: core, SDK headers, QML and native plugin share one source.
# 7eec5555c7a67d40bb78458b355683944379ceed is replaced when cutting the package (it pins the full sha).
# AGENT-GUARD: archive prefix and S are the fixed name QindaQt, never contain the commit. The
# compile commands carry source paths; a stable path keeps ccache hits across snapshots
# (see the ccache section of gentoo-desktop.md).
QINDAQT_COMMIT="7eec5555c7a67d40bb78458b355683944379ceed"
SRC_URI="https://github.com/Es00bac/QindaQt/archive/${QINDAQT_COMMIT}.tar.gz -> ${PF}.tar.gz"
S="${WORKDIR}/QindaQt"
PATCHES=( "${FILESDIR}/qindaqt-desktop-r45-keyring-activation.patch" )
# SDL3 controller input is an independent plugin over the installed compositor SDK.

LICENSE="GPL-3+"
# AGENT-NOTE (ADR-0459): the sub-slot is the SDK ABI of the shared libraries
# other packages link (libqindaqt_tokens_qml.so, libqindaqt_app_shell.so,
# libqindaqt_application_window_client.so.1). 1 = the r55 ThemeSpec layout.
# Bump it only for a binary-interface change; consumers depend with := and
# Portage rebuilds them when it changes.
SLOT="0/1"
KEYWORDS="~amd64"
RESTRICT="fetch"

# Candidate native cutover: own fork/lock/nightlight/shortcuts, Power1,
# polkit agent, screenshot and portal helpers. The physical login keeps native
# power exclusivity off until its receipt barrier passes on the laptop.
RDEPEND="
	>=x11-themes/qinda-icons-1.0.0_p20260928-r2
	media-fonts/fira-sans
	media-fonts/barlow
	media-fonts/hack
	>=app-accessibility/gabbee-0.1.0_p20261002-r9[qindaqt]
	>=media-plugins/swh-plugins-0.4.17
	>=media-libs/noise-suppression-for-voice-1.10
	>=media-libs/libsndfile-1.2
	>=media-libs/libsdl3-3.2:=
	!gui-apps/qindaqt-apps
	>=dev-qt/qtbase-6.11:6=[concurrent,cups,dbus,gui,network,sql,wayland,widgets]
	>=dev-qt/qtdeclarative-6.11:6=[widgets]
	>=dev-qt/qtsvg-6.11:6=
	>=dev-qt/qtimageformats-6.11:6=
	>=dev-qt/qtwebsockets-6.11:6=
	>=dev-qt/qtwebengine-6.11:6=[qml]
	>=dev-libs/qindatk-0.1.0-r18
	>=app-text/poppler-26.05:=[qt6]
	>=kde-frameworks/kcalendarcore-6.0:6=
	=gui-wm/qindaqt-kwin-6.6.6_p1-r8:=
	=kde-plasma/layer-shell-qt-6.6.6*:6=
	=kde-plasma/kwayland-6.6.6*:6=
	>=kde-frameworks/kconfig-6.0:6=
	>=kde-frameworks/kcoreaddons-6.0:6=
	>=kde-frameworks/kglobalaccel-6.0:6=
	>=kde-frameworks/kidletime-6.0:6=
	>=kde-frameworks/kio-6.0:6=
	>=kde-frameworks/karchive-6.0:6=
	>=kde-frameworks/kservice-6.0:6=
	>=kde-frameworks/syntax-highlighting-6.0:6=
	kde-misc/kio-fuse
	=x11-libs/qtermwidget-2.4*:0=
	x11-libs/libxcb
	>=media-video/wireplumber-0.5
	>=net-misc/networkmanager-1.44
	dev-libs/libei:=
	>=dev-libs/openssl-3.2:=
	media-libs/fontconfig
	net-wireless/bluez
	sys-apps/dbus
	sys-apps/systemd
	>=sys-apps/xdg-desktop-portal-1.20.4
	net-print/cups
	sys-auth/polkit
	>=sys-auth/qindaqt-lock-pam-1
	sys-libs/pam
	|| (
		sys-apps/tuned[ppd]
		sys-power/power-profiles-daemon
	)
	sys-power/upower
	x11-base/xwayland
	x11-misc/xdg-utils
	x11-misc/xkeyboard-config
"
PDEPEND=">=media-video/qqmpv-0.1.0_p20260919
	>=gui-apps/qqterm-0.1.0_p20260920
	>=gui-apps/qindaqt-removable-media-0.1.0_p20261115-r1"

# Plugin and native lock consume the exact co-installable fork ABI.
DEPEND="${RDEPEND}
	sys-apps/dbus
	dev-libs/wayland
	dev-libs/wayland-protocols
	dev-util/wayland-scanner
	sys-libs/pam
"

BDEPEND="
	>=kde-frameworks/extra-cmake-modules-6.0:0
	virtual/pkgconfig
"

pkg_nofetch() {
	eerror "Create ${PF}.tar.gz from Git commit ${QINDAQT_COMMIT} using git archive"
	eerror "with prefix QindaQt/, then place it in DISTDIR."
}

src_configure() {
	local mycmakeargs=(
		-DBUILD_TESTING=OFF
		-DQINDAQT_BUILD_KWIN_PLUGIN=ON
		-DQINDAQT_BUILD_SHELL=ON
		-DQINDAQT_BUILD_PRODUCTION_SHELL=ON
		-DQINDAQT_BUILD_VIEWER=ON
		-DQINDAQT_BUILD_SYSTEM_MONITOR=OFF
		# gui-apps/qindalink owns the service, app, mirror, unit and autostart entry.
		-DQINDAQT_BUILD_LINK_SERVICE=OFF
		-DQINDAQT_BUILD_LINK_APP=OFF
		-DQINDAQT_BUILD_LINK_MIRROR=OFF
		-DQINDAQT_BUILD_REMOVABLE_MEDIA=OFF
		-DQINDAQT_BUILD_OBS_BRIDGE=OFF
		# gui-apps/qindaqt-windows-runner and gui-apps/qindaqt-android-applications
		# own these programs, desktop entries and the Android collector.
		-DQINDAQT_BUILD_WINDOWS_RUNNER=OFF
		-DQINDAQT_BUILD_ANDROID_MANAGER=OFF
		-DQINDAQT_BUILD_ANDROID_NATIVE_COLLECTOR=OFF
		-DQINDAQT_KWIN_BUILD_ACTIVITIES=OFF
		-DQINDAQT_NATIVE_POWER_EXCLUSIVE=OFF
		-DKDE_INSTALL_LIBEXECDIR=libexec
		-DQINDAQT_ENABLE_HOST_UINPUT_TESTS=OFF
		-DQINDAQT_ENABLE_STRICT_WARNINGS=OFF
	)
	cmake_src_configure
}

src_install() {
	cmake_src_install
	dodoc README.md
}

pkg_postinst() {
	xdg_pkg_postinst
	# AGENT-NOTE: Settings1 is D-Bus activated and survives package merges and
	# logouts. r61 adds schema-v2 enum values ("inlay", "medallions"); a
	# resident service started before the merge rejects them until restarted.
	elog "This revision adds Settings1 schema values (inlay chrome, medallions)."
	elog "If a qindaqt-settings-service from before the upgrade is still running,"
	elog "stop it once; D-Bus starts the new one on the next request:"
	elog "  kill -TERM \$(pgrep -f '^/usr/bin/qindaqt-settings-service')"
	elog "Compositor and decoration plugins are adopted at the next login."
}
