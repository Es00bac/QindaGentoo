# Copyright 2026 QindaQt contributors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit cmake xdg

DESCRIPTION="QindaQt Wayland desktop, services and bundled applications"
HOMEPAGE="https://github.com/Es00bac/QindaQt"
# r50: controller-only repair over the exact signed r49 image (ADR-0447). The
# focused window's application no longer owns games started through a session
# boundary: a focused QQTerm kept pausing the owner's DualSense (pointer and
# dictation) while agents ran headless qinda-origin tests from its tabs. Source
# eb7595bcb is r49's pin 0831fd09c plus only that change in src/controllers (and
# its tests and docs); every other r49 image byte is retained after the helper
# authenticates the signed package and its 2,728-path ledger.
QINDAQT_COMMIT="eb7595bcb1f7d08b39878dae0942d0b864cd8f6a"
SRC_URI="https://github.com/Es00bac/QindaQt/archive/${QINDAQT_COMMIT}.tar.gz -> ${PF}.tar.gz
 qindaqt-desktop-0.1.0_pre20261002-r49-1.gpkg.tar"
S="${WORKDIR}/QindaQt"
# SDL3 controller input is an independent plugin over the installed compositor SDK.

LICENSE="GPL-3+"
SLOT="0"
KEYWORDS="~amd64"
RESTRICT="fetch strip"
QA_PREBUILT="*"
CMAKE_USE_DIR="${S}/src/controllers/standalone"

# Candidate native cutover: own fork/lock/nightlight/shortcuts, Power1,
# polkit agent, screenshot and portal helpers. The physical login keeps native
# power exclusivity off until its receipt barrier passes on the laptop.
RDEPEND="
	>=x11-themes/qinda-icons-1.0.0_p20260928-r2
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
	=gui-wm/qindaqt-kwin-6.6.6_p1-r7:=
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
	=gui-apps/qindaqt-removable-media-0.1.0_p20260930-r3"

# Plugin and native lock consume the exact co-installable fork ABI.
DEPEND="${RDEPEND}
	sys-apps/dbus
	dev-libs/wayland
	dev-libs/wayland-protocols
	dev-util/wayland-scanner
	sys-libs/pam
"

BDEPEND="
	sys-apps/portage
	app-crypt/gnupg
	>=kde-frameworks/extra-cmake-modules-6.0:0
	virtual/pkgconfig
"

pkg_nofetch() {
	eerror "Create ${PF}.tar.gz from Git commit ${QINDAQT_COMMIT} using git archive"
	eerror "with prefix QindaQt/, then place it in DISTDIR. Copy the signed"
	eerror "qindaqt-desktop-0.1.0_pre20261002-r49-1.gpkg.tar binary package there too."
}

src_unpack() {
	unpack "${PF}.tar.gz"
}

src_configure() {
	local mycmakeargs=( -DBUILD_TESTING=OFF -DQINDAQT_BUILD_KWIN_PLUGIN=ON )
	cmake_src_configure
}

src_compile() {
	cmake_src_compile qindaqt_controller_plugin
}

src_install() {
	# AGENT-GUARD: authenticate the exact immutable r49 image before staging;
	# the helper never writes a live root. Preserve the current desktop.
	python3 "${FILESDIR}/qindaqt-desktop-r49-repack.py" \
		"${DISTDIR}/qindaqt-desktop-0.1.0_pre20261002-r49-1.gpkg.tar" \
		"${FILESDIR}/qindaqt-desktop-r49-image-ledger.json" "${D}" "${T}" || die
	# Qt retains loaded plugin code: a new filename permits adoption in the
	# existing graphical session without restarting the compositor or shell.
	local plugin_dir="usr/$(get_libdir)/qt6/plugins/qindaqt-kwin/plugins"
	rm "${ED}/${plugin_dir}/qindaqt_controllers.so" || die
	insinto "/${plugin_dir}"
	newins "${BUILD_DIR}/controllers/qindaqt_controllers.so" qindaqt_controllers_r50.so
	mv "${ED}/usr/share/doc/qindaqt-desktop-0.1.0_pre20261002-r49" \
		"${ED}/usr/share/doc/${PF}" || die
}
