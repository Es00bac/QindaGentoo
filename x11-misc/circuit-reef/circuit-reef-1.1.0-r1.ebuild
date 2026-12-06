# Copyright 2026 QindaQt contributors
# Distributed under the terms of the GNU General Public License v2
EAPI=8
inherit cmake xdg
DESCRIPTION="Qinda circuit-reef refined native screensaver"
HOMEPAGE="https://github.com/Es00bac/QindaQt"
# -r1: the same screensaver-suite commit as before, fetched from the public GitHub archive
# (https://github.com/Es00bac/QindaScreensavers, which the three screensavers share as one
# distfile) instead of a file:// git-r3 checkout that exists only on the developers' machines.
# The unpacked tree is identical to the hub's.
QINDA_SCREENSAVERS_COMMIT="9076c73a76ddf1689cd1c613e8a7aac57b846a2b"
SRC_URI="https://github.com/Es00bac/QindaScreensavers/archive/${QINDA_SCREENSAVERS_COMMIT}.tar.gz
	-> QindaScreensavers-${QINDA_SCREENSAVERS_COMMIT}.gh.tar.gz"
S="${WORKDIR}/QindaScreensavers-${QINDA_SCREENSAVERS_COMMIT}/circuit-reef"
LICENSE="GPL-3+"
SLOT="0"
KEYWORDS="~amd64"
RDEPEND="
	>=dev-qt/qtbase-6.4:6=[gui,wayland]
	kde-plasma/layer-shell-qt:6=
	>=dev-qt/qtdeclarative-6.4:6=
	>=media-libs/libsdl2-2.0.18[wayland]
	x11-libs/cairo
	virtual/opengl
"
DEPEND="${RDEPEND}"
BDEPEND="virtual/pkgconfig"
# Portage's configured MAKEOPTS is inherited unchanged.
src_configure() {
 local mycmakeargs=(
  -DBUILD_SHARED_LIBS=OFF
  -DBUILD_TESTING=OFF
  -DREEF_BUILD_QT=ON
  -DREEF_BUILD_QML_MODULE=ON
 )
 cmake_src_configure
}
