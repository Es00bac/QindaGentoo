# Copyright 2026 QindaSDR contributors
# Distributed under the terms of the GNU General Public License v2

EAPI=8
inherit cmake xdg

DESCRIPTION="QindaTK radio receiver: RTL-SDR listening, decoders, aircraft map, ESP32 spectrum"
HOMEPAGE="https://github.com/Es00bac/QindaGentoo"
# Immutable application source in qinda:~/git/QindaSDR.git.
# Archive: git archive --format=tar --prefix=QindaSDR-${PV}/ ${QINDASDR_COMMIT} | xz -T1
QINDASDR_COMMIT="cb550ac05dc4f8fd1259915be38f503ca2ba0678"
SRC_URI="${PF}.tar.xz"
S="${WORKDIR}/QindaSDR-${PV}"

LICENSE="LGPL-3+"
SLOT="0"
KEYWORDS="~amd64"
IUSE="test"
RESTRICT="fetch !test? ( test )"

# qtmultimedia plays demodulated audio. qtbase needs network and ssl for the
# map tiles and the optional assistant; nothing connects unless the user asks.
# The rtl-sdr library and headers build the qindasdr-rtl receiver helper.
RDEPEND="
	>=dev-qt/qtbase-6.5:6[dbus,gui,network,sql,sqlite,ssl]
	>=dev-qt/qtdeclarative-6.5:6
	>=dev-qt/qtmultimedia-6.5:6
	>=dev-qt/qtserialport-6.5:6
	>=dev-libs/qindatk-0.1.0-r23:0=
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
	elog "The Radio tab now tunes live, plays audio and decodes; start with its Listen panel."
	elog "Drone ID scanning uses a powered Bluetooth adapter while the app is open."
	elog "The assistant is optional: it needs your own Anthropic API key, entered in the"
	elog "app, and contacts api.anthropic.com only when you send it a message."
}
