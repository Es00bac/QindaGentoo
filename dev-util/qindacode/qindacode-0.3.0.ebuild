# Copyright 2026 Qinda contributors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit cmake xdg

DESCRIPTION="Native QindaTK coding workspace for OpenCode with GPT-focused workflows"
HOMEPAGE="https://github.com/Es00bac"
SRC_URI="${PF}.tar.xz"

LICENSE="LGPL-3+ MIT"
SLOT="0"
KEYWORDS="~amd64"
IUSE="+browser +local-backend test"
RESTRICT="fetch !test? ( test )"

RDEPEND="
	>=dev-libs/qindatk-0.1.0-r19
	>=dev-libs/libvterm-0.3
	>=dev-qt/qtbase-6.8:6[gui,network,ssl]
	>=dev-qt/qtdeclarative-6.8:6
	>=dev-qt/qtsvg-6.8:6
	>=dev-qt/qtwebsockets-6.8:6
	browser? ( >=dev-qt/qtwebengine-6.8:6[qml] )
	local-backend? ( >=dev-util/opencode2-bin-2.2.5 )
"
DEPEND="${RDEPEND}"
BDEPEND="virtual/pkgconfig"

pkg_nofetch() {
	einfo "Obtain ${PF}.tar.xz from qinda's verified distfile cache."
	einfo "From the matching QindaCode checkout: python3 tools/source-archive.py"
}

src_configure() {
	local mycmakeargs=(
		-DBUILD_TESTING=$(usex test ON OFF)
		-DQINDACODE_BROWSER=$(usex browser ON OFF)
	)
	cmake_src_configure
}

src_test() {
	QT_QPA_PLATFORM=offscreen QT_QUICK_BACKEND=software cmake_src_test
}
