# Copyright 2026 QindaSDR contributors
# Distributed under the terms of the GNU General Public License v2

EAPI=8
inherit cmake xdg

DESCRIPTION="Native QindaTK aircraft telemetry and radio spectrum observatory"
HOMEPAGE="https://github.com/Es00bac/QindaGentoo"
# Immutable application source in qinda:~/git/QindaSDR.git.
QINDASDR_COMMIT="432557ea87fd2a3d6a0a4b04f73f75bca4c83e67"
SRC_URI="${PF}.tar.xz"
S="${WORKDIR}/QindaSDR-${PV}"

LICENSE="LGPL-3+"
SLOT="0"
KEYWORDS="~amd64"
IUSE="test"
RESTRICT="fetch !test? ( test )"

RDEPEND="
	>=dev-qt/qtbase-6.5:6[gui]
	>=dev-qt/qtdeclarative-6.5:6
	>=dev-libs/qindatk-0.1.0-r19:0=
	net-wireless/dump1090[rtlsdr]
	|| ( net-wireless/rtl-sdr net-wireless/rtl-sdr-blog )
"
DEPEND="${RDEPEND}"
BDEPEND="virtual/pkgconfig"

pkg_nofetch() {
	einfo "Fetch the immutable archive from qinda with qinda-sync."
	einfo "Source commit: ${QINDASDR_COMMIT} in ~/git/QindaSDR.git"
}

src_configure() {
	local mycmakeargs=( -DBUILD_TESTING=$(usex test) )
	cmake_src_configure
}

pkg_postinst() {
	xdg_pkg_postinst
	elog "Launch QindaSDR from the application menu or run qindasdr."
	elog "The application owns the radio only while its receiver is running."
}
