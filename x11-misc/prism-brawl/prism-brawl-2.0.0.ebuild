# Copyright 2026 QindaQt contributors
# Distributed under the terms of the GNU General Public License v2
EAPI=8
inherit cmake xdg git-r3
DESCRIPTION="Qinda Prism Brawl platform fighter on the climb, with the campaign's rigged cast"
HOMEPAGE="https://github.com/Es00bac/QindaQt"
# 2.0 moved from the screensaver suite to its own project.
EGIT_REPO_URI="file:///home/cabewse/git/QindaMegaBrawlSmash.git"
EGIT_BRANCH="prism-brawl-2.0.0"
EGIT_COMMIT="189dfdaf6285d0d8763b6776c097b8cec5a8dbb5"
EGIT_CHECKOUT_DIR="${WORKDIR}/${P}"
S="${EGIT_CHECKOUT_DIR}/prism-brawl"
# The rigged crew and cast assets live in the checkout's sibling common/ directory.
LICENSE="GPL-3+"
SLOT="0"
KEYWORDS="~amd64"
RDEPEND="
	>=dev-qt/qtbase-6.4:6=[gui,wayland]
	kde-plasma/layer-shell-qt:6=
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
	)
	cmake_src_configure
}
