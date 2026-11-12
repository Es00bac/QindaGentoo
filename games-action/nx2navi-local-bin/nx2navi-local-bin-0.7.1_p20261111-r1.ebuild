# Copyright 2026 QindaQt contributors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit desktop xdg

DESCRIPTION="Private native Ocarina build with compute mesh rendering and DualSense prompts"
HOMEPAGE="https://github.com/tangerineturtle1/NX2navi"
_BASE_KIT="${PN}-0.7.1_p20261111"
SRC_URI="${_BASE_KIT}.tar.zst nx2navi-prompt-fix-20261111.tar.zst nx2navi-local-romfs-1.1.1.bin"
S="${WORKDIR}/kit"
LICENSE="all-rights-reserved MIT BSD-2 BSD ZLIB Apache-2.0"
SLOT="0"
KEYWORDS="~amd64"
RESTRICT="fetch mirror bindist strip"
QA_PREBUILT="opt/nx2navi-local/ocarina opt/nx2navi-local/nx2navi_xlate"

RDEPEND="
	app-shells/bash
	app-arch/zstd
	media-libs/libsdl3
	media-libs/opus
	media-libs/libvpx
	media-libs/dav1d
	media-libs/vulkan-loader
	media-libs/mesa[vulkan]
	sys-devel/gcc[cxx]
"
BDEPEND="app-arch/zstd"

pkg_nofetch() {
	einfo "This package requires a private build from the owner's game files."
	einfo "Keep the immutable ${_BASE_KIT}.tar.zst from tools/package_linux_local.py."
	einfo "Create nx2navi-prompt-fix-20261111.tar.zst with tools/package_prompt_update.py. Keep all game distfiles local."
}

src_unpack() {
	tar -C "${WORKDIR}" -I zstd -xf "${DISTDIR}/${_BASE_KIT}.tar.zst" || die
	tar -C "${WORKDIR}" -I zstd -xf "${DISTDIR}/nx2navi-prompt-fix-20261111.tar.zst" || die
}

src_compile() { :; }

src_install() {
	local game=/opt/nx2navi-local
	dodir /opt
	chmod -R a+rX "${S}" || die
	mv "${S}" "${ED}${game}" || die
	insinto "${game}/romfs"
	newins "${DISTDIR}/nx2navi-local-romfs-1.1.1.bin" romfs.bin
	exeinto /usr/bin
	newexe "${FILESDIR}/nx2navi-local" nx2navi-local
	insinto /etc/nx2navi-local
	newins "${FILESDIR}/nx2navi.ini" nx2navi.ini
	domenu "${FILESDIR}/nx2navi-local.desktop"
	newicon "${ED}${game}/navi.png" nx2navi-local.png
}

pkg_postinst() {
	xdg_pkg_postinst
	einfo "Start nx2navi-local from the Games menu or a terminal."
	einfo "Settings and saves are stored in the current user's XDG directories."
}
