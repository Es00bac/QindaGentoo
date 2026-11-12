# Copyright 2026 QindaSDR contributors
# Distributed under the terms of the GNU General Public License v2

EAPI=8
inherit cmake xdg

DESCRIPTION="QindaTK aircraft map, ISM captures and Bluetooth/ESP32 drone ID logs"
HOMEPAGE="https://github.com/Es00bac/QindaGentoo"
# Immutable application source in qinda:~/git/QindaSDR.git.
QINDASDR_COMMIT="70394ab7221acd3309187337a2e0bb55c49b3c18"
SRC_URI="${PF}.tar.xz"
S="${WORKDIR}/QindaSDR-${PV}"

LICENSE="LGPL-3+"
SLOT="0"
KEYWORDS="~amd64"
IUSE="test"
RESTRICT="fetch !test? ( test )"

RDEPEND="
	>=dev-qt/qtbase-6.5:6[dbus,gui,sql,sqlite]
	>=dev-qt/qtdeclarative-6.5:6
	>=dev-qt/qtserialport-6.5:6
	>=dev-libs/qindatk-0.1.0-r19:0=
	>=net-wireless/rtl_433-25.12
	net-wireless/bluez
	net-wireless/dump1090[rtlsdr]
	|| ( net-wireless/rtl-sdr net-wireless/rtl-sdr-blog )
"
DEPEND="${RDEPEND}"
BDEPEND="virtual/pkgconfig test? ( sys-apps/dbus )"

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
	elog "Drone ID scanning uses a powered Bluetooth adapter while the app is open."
}
