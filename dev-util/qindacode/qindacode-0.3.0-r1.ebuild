# Copyright 2026 Qinda contributors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit cmake xdg

DESCRIPTION="Native QindaTK coding workspace for OpenCode with GPT-focused workflows"
HOMEPAGE="https://github.com/Es00bac"
# -r1: QindaCode commit 566ea7aa7cf51fcb1e9241a6359a10c00295708b from its public GitHub archive
# instead of a hand-cut tarball. The commit was not recorded in the 0.3.0 recipe; it was identified by
# rebuilding the 0.3.0 archive with tools/source-archive.py from it, which reproduces the Manifest
# hash exactly, so the source is unchanged.
QINDACODE_COMMIT="566ea7aa7cf51fcb1e9241a6359a10c00295708b"
SRC_URI="https://github.com/Es00bac/QindaCode/archive/${QINDACODE_COMMIT}.tar.gz -> ${PF}.gh.tar.gz"
S="${WORKDIR}/QindaCode-${QINDACODE_COMMIT}"

LICENSE="LGPL-3+ MIT"
SLOT="0"
KEYWORDS="~amd64"
IUSE="+browser +local-backend test"
RESTRICT="!test? ( test )"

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
