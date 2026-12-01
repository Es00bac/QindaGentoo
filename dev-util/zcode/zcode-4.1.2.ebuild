# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit desktop xdg

DESCRIPTION="ZCode desktop coding agent by Z.ai"
HOMEPAGE="https://zcode.z.ai/"
SRC_URI="https://cdn-zcode.z.ai/zcode/electron/releases/${PV}/linux-x64/ZCode-${PV}-linux-x64.rpm"
S="${WORKDIR}"
LICENSE="all-rights-reserved"
SLOT="0"
KEYWORDS="~amd64"
RESTRICT="bindist mirror strip"
QA_PREBUILT="opt/ZCode/*"
BDEPEND="app-arch/libarchive"
RDEPEND="
	app-accessibility/at-spi2-core:2
	app-misc/ca-certificates
	dev-libs/expat
	dev-libs/glib:2
	dev-libs/nspr
	dev-libs/nss
	media-libs/alsa-lib
	media-libs/mesa[gbm(+)]
	net-print/cups
	sys-apps/dbus
	sys-libs/glibc
	virtual/udev
	x11-libs/cairo
	x11-libs/gdk-pixbuf:2
	x11-libs/gtk+:3[X]
	x11-libs/libdrm
	x11-libs/libX11
	x11-libs/libXcomposite
	x11-libs/libXdamage
	x11-libs/libXext
	x11-libs/libXfixes
	x11-libs/libXrandr
	x11-libs/libxcb
	x11-libs/libxkbcommon
	x11-libs/pango
	x11-misc/xdg-utils
	dev-libs/libayatana-appindicator
	x11-libs/libnotify
	x11-libs/libxshmfence
"

src_unpack() {
	bsdtar -xf "${DISTDIR}/${A}" || die
}
src_install() {
	dodir /opt/ZCode
	cp -a opt/ZCode/. "${ED}/opt/ZCode/" || die
	dosym -r /opt/ZCode/zcode /usr/bin/zcode
	domenu usr/share/applications/zcode.desktop
	insinto /usr/share/icons
	doins -r usr/share/icons/hicolor
	if [[ -f ${ED}/opt/ZCode/chrome-sandbox ]]; then
		fperms 4711 /opt/ZCode/chrome-sandbox
	fi
}

pkg_pretend() {
	[[ ${CHOST} == x86_64*-linux-gnu ]] || die "Vendor binary requires x86_64 glibc"
}
