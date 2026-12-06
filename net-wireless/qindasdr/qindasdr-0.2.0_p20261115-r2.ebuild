# Copyright 2026 QindaSDR contributors
# Distributed under the terms of the GNU General Public License v2

EAPI=8
inherit cmake xdg

DESCRIPTION="QindaTK radio receiver: RTL-SDR listening, decoders, aircraft map, ESP32 spectrum"
HOMEPAGE="https://github.com/Es00bac/QindaGentoo"
# -r2: the commit the r1 recipe recorded, from its public GitHub archive instead of a hand-cut tarball.
# The r1 archive could not be reproduced byte for byte from this commit (the tree is the recorded one),
# so this revision pins the recorded commit rather than a proven one.
QINDASDR_COMMIT="cb550ac05dc4f8fd1259915be38f503ca2ba0678"
SRC_URI="https://github.com/Es00bac/QindaSDR/archive/${QINDASDR_COMMIT}.tar.gz -> ${PF}.gh.tar.gz"
S="${WORKDIR}/QindaSDR-${QINDASDR_COMMIT}"

LICENSE="LGPL-3+"
SLOT="0"
KEYWORDS="~amd64"
IUSE="test"
RESTRICT="!test? ( test )"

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
