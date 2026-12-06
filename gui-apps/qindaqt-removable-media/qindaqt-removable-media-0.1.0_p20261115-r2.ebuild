# Copyright 2026 QindaQt contributors
# Distributed under the terms of the GNU General Public License v2

EAPI=8
inherit cmake xdg

DESCRIPTION="QindaQt graphical removable-media prompts, mounting and safe removal"
HOMEPAGE="https://github.com/Es00bac/QindaQt"
# Rebuilt against the desktop r55 theme ABI (ThemeSpec gained cornerStyle);
# the 20260930 build passes an older ThemeSpec layout to the desktop's
# QindaQt.Tokens library and exits 3 on every start.
# -r2: built from the public QindaQt commit 93ed2f375e30e1f6ba6df89fe90381b0f557ea1d
# (https://github.com/Es00bac/QindaQt), the same one as gui-wm/qindaqt-desktop-r67 and fetched as
# GitHub's commit archive, so anyone can install it and the three packages share one distfile.
# Replaces -r1, which needed a hand-cut archive of hub commit f2fa8d66, never published. The
# application sources (src/apps/removable_media and its docs page) are byte-identical in the two
# commits; only the tree around them is newer, matching the r67 desktop it is built against.
QINDAQT_COMMIT="93ed2f375e30e1f6ba6df89fe90381b0f557ea1d"
SRC_URI="https://github.com/Es00bac/QindaQt/archive/${QINDAQT_COMMIT}.tar.gz -> qindaqt-${QINDAQT_COMMIT}.gh.tar.gz"
S="${WORKDIR}/QindaQt-${QINDAQT_COMMIT}"
LICENSE="GPL-3+"
SLOT="0"
KEYWORDS="~amd64"

RDEPEND="
	>=gui-wm/qindaqt-desktop-0.1.0_pre20261002-r67:=
	>=dev-qt/qtbase-6.11:6=[dbus,gui,network,wayland,widgets]
	>=dev-qt/qtdeclarative-6.11:6=[widgets]
	sys-fs/udisks
	sys-fs/dosfstools
	sys-fs/exfatprogs
	sys-fs/e2fsprogs
"
DEPEND="${RDEPEND}
	>=media-video/wireplumber-0.5
	>=net-misc/networkmanager-1.44
	>=kde-frameworks/kcalendarcore-6.0:6=
	>=kde-frameworks/kio-6.0:6=
	>=kde-frameworks/karchive-6.0:6=
	>=kde-frameworks/syntax-highlighting-6.0:6=
	dev-libs/wayland
	dev-libs/wayland-protocols
"
BDEPEND="dev-util/wayland-scanner
	>=kde-frameworks/extra-cmake-modules-6.0:0
	virtual/pkgconfig"

src_configure() {
	local mycmakeargs=(
		-DBUILD_TESTING=OFF
		-DKDE_INSTALL_LIBEXECDIR=libexec
		-DQINDAQT_BUILD_KWIN_PLUGIN=OFF
		-DQINDAQT_BUILD_SHELL=OFF
		-DQINDAQT_BUILD_PRODUCTION_SHELL=OFF
		-DQINDAQT_BUILD_VIEWER=OFF
		-DQINDAQT_BUILD_SYSTEM_MONITOR=OFF
		-DQINDAQT_BUILD_QINDALUTRIS=OFF
		-DQINDAQT_BUILD_OBS_BRIDGE=OFF
		-DQINDAQT_BUILD_REMOVABLE_MEDIA=ON
		-DQINDAQT_ENABLE_STRICT_WARNINGS=ON
	)
	cmake_src_configure
}
src_compile() {
	cmake_build qindaqt-removable-media
}
src_install() {
	# AGENT-NOTE: BUILD_DIR can revert to S in a resumed install phase.
	# This recipe configures the default out-of-source directory S_build.
	DESTDIR="${D}" cmake --install "${S}_build" --component RemovableMedia \
		|| die "Could not stage removable media"
	# Compatibility for installed sessions predating the supervisor child.
	# The session-bus singleton makes a second --watch invocation inert.
	insinto /etc/xdg/autostart
	doins "${FILESDIR}/qindaqt-removable-media.desktop"
	dodoc docs/wiki/apps/removable-media.md
}
