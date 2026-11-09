# Copyright 2026 Qinda contributors
# Distributed under the terms of the GNU General Public License v2
EAPI=8

inherit cmake xdg

DESCRIPTION="Native QindaTK Switch and Switch 2 ROM library and download manager"
# Source snapshots are published through the private qinda Git hub.
HOMEPAGE="https://github.com/Es00bac"
QINDA_CDNSP_COMMIT="c906b72e7430447d97be55933299807298039c0f"
SRC_URI="${PF}.tar.gz"
S="${WORKDIR}/QindaCDNSP-${QINDA_CDNSP_COMMIT}"
LICENSE="MIT"
SLOT="0"
KEYWORDS="~amd64"
IUSE="test"
RESTRICT="fetch !test? ( test )"

RDEPEND="
	app-misc/ca-certificates
	>=dev-libs/qindatk-0.1.0-r21
	>=dev-qt/qtbase-6.8:6=[concurrent,gui,network,ssl]
	>=dev-qt/qtdeclarative-6.8:6=
	>=dev-qt/qtsvg-6.8:6=
"
DEPEND="${RDEPEND}"
BDEPEND="virtual/pkgconfig"
DOCS=( README.md LICENSE )

src_configure() {
	local mycmakeargs=( -DBUILD_TESTING=$(usex test) )
	cmake_src_configure
}

src_test() {
	QT_QPA_PLATFORM=offscreen QT_QUICK_BACKEND=software cmake_src_test
}

pkg_nofetch() {
	einfo "Supply the immutable source archive from qinda:~/git/CDNSP.git."
	einfo "From its synchronized checkout, run:"
	einfo "tools/make-dist ${QINDA_CDNSP_COMMIT} /tmp/${PF}.tar.gz"
	einfo "Place ${PF}.tar.gz in Portage's configured distfiles directory."
}
