# Copyright 2026 QindaQt contributors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit cmake xdg

DESCRIPTION="QindaQt system monitor: a dense QindaTK dashboard with detachable panels"
HOMEPAGE="https://github.com/Es00bac/QindaQt"
# Immutable source reviewed and verified before packaging.
# pre20261107: chart styles, value displays, a Sensors panel, persisted display options and a
# layout that fits 720p through 4K (ADR-0449).
# pre20261116: the token session publishes synchronously, so the monitor
# really follows the session theme, font and text size (the pre20261115 build
# published nothing and kept the toolkit preset); process columns and meter
# labels grow with the text.
# pre20261116-r1: the dashboard is laid out from text units: sizes scale with the text, and a
# window too small for the dock at the current font shows one scrolling column instead of
# clipping (container-wm cf018ec39).
# pre20261116-r2: built from the public QindaQt commit 93ed2f375e30e1f6ba6df89fe90381b0f557ea1d
# (https://github.com/Es00bac/QindaQt), the same one as gui-wm/qindaqt-desktop-r67 and fetched as
# GitHub's commit archive, so anyone can install it and the three packages share one distfile.
# Replaces -r1, which needed a hand-cut archive of hub commit 926fc84c, never published. The
# application sources (src/apps/system_monitor and its docs page) are byte-identical in the two
# commits; only the tree around them is newer, matching the r67 desktop it is built against.
QINDAQT_COMMIT="93ed2f375e30e1f6ba6df89fe90381b0f557ea1d"
SRC_URI="https://github.com/Es00bac/QindaQt/archive/${QINDAQT_COMMIT}.tar.gz -> qindaqt-${QINDAQT_COMMIT}.gh.tar.gz"
S="${WORKDIR}/QindaQt-${QINDAQT_COMMIT}"

LICENSE="GPL-3+"
SLOT="0"
KEYWORDS="~amd64"

# The existing desktop owns the common QindaQt runtime libraries. This component
# installs only System Monitor, never a second copy of those libraries.
RDEPEND="
	>=gui-wm/qindaqt-desktop-0.1.0_pre20261002-r67:=
	>=dev-libs/qindatk-0.1.0-r3
	>=dev-qt/qtbase-6.11:6=[concurrent,dbus,gui,network,wayland,widgets]
	>=dev-qt/qtdeclarative-6.11:6=[widgets]
	>=dev-qt/qtsvg-6.11:6=
	media-libs/fontconfig
"
# The shared project configuration also resolves these desktop/app providers.
DEPEND="${RDEPEND}
	>=media-video/wireplumber-0.5
	>=net-misc/networkmanager-1.44
	>=kde-frameworks/syntax-highlighting-6.0:6=
	=x11-libs/qtermwidget-2.4*:0=
	dev-libs/wayland
	dev-libs/wayland-protocols
"
BDEPEND="
	dev-util/wayland-scanner
	>=kde-frameworks/extra-cmake-modules-6.0:0
	virtual/pkgconfig
"

src_configure() {
	local mycmakeargs=(
		-DBUILD_TESTING=OFF
		-DQINDAQT_BUILD_SHELL=OFF
		-DQINDAQT_BUILD_PRODUCTION_SHELL=OFF
		-DQINDAQT_BUILD_KWIN_PLUGIN=OFF
		# The viewer is the other QindaTK application in this tree and is not
		# part of this package; building it would only cost time here.
		-DQINDAQT_BUILD_VIEWER=OFF
		-DQINDAQT_BUILD_SYSTEM_MONITOR=ON
		-DQINDAQT_ENABLE_STRICT_WARNINGS=OFF
		-DKDE_INSTALL_LIBEXECDIR=libexec
	)
	cmake_src_configure
}

src_compile() {
	cmake_build qindaqt-system-monitor
}

src_install() {
	DESTDIR="${D}" cmake --install "${BUILD_DIR}" --component SystemMonitor \
		|| die "Could not stage System Monitor"
	dodoc docs/wiki/apps/system-monitor.md
}
