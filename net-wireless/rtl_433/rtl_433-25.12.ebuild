# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2
EAPI=8
inherit cmake

DESCRIPTION="Decode OOK and FSK ISM-band devices and capture unrecognized radio bursts"
HOMEPAGE="https://github.com/merbanan/rtl_433"
SRC_URI="https://github.com/merbanan/rtl_433/archive/refs/tags/${PV}.tar.gz -> ${P}.tar.gz"
LICENSE="GPL-2"
SLOT="0"
KEYWORDS="~amd64"
IUSE="+rtlsdr soapysdr ssl test"
RESTRICT="!test? ( test )"
DEPEND="
	rtlsdr? ( net-wireless/rtl-sdr:= virtual/libusb:1 )
	soapysdr? ( net-wireless/soapysdr:= )
	ssl? ( dev-libs/openssl:= )
"
RDEPEND="${DEPEND}"
BDEPEND="virtual/pkgconfig"

src_configure() {
	local mycmakeargs=(
		-DENABLE_RTLSDR=$(usex rtlsdr)
		-DENABLE_SOAPYSDR=$(usex soapysdr)
		-DENABLE_OPENSSL=$(usex ssl)
		-DBUILD_TESTING=$(usex test)
		-DBUILD_DOCUMENTATION=OFF
		-DCMAKE_INSTALL_SYSCONFDIR=/etc
	)
	cmake_src_configure
}
