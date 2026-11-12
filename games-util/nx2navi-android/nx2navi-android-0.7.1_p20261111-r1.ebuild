# Copyright 2026 QindaQt contributors
# Distributed under the terms of the GNU General Public License v2

EAPI=8
PYTHON_COMPAT=( python3_{13..14} )
inherit python-single-r1

DESCRIPTION="Private S26 Ultra Android candidate with Xbox prompts and tailnet save pairing"
HOMEPAGE="https://github.com/tangerineturtle1/NX2navi"
SRC_URI="${PF}.tar.zst"
S="${WORKDIR}/android"
LICENSE="all-rights-reserved MIT BSD-2 BSD ZLIB Apache-2.0-with-LLVM-exceptions"
SLOT="0"
KEYWORDS="~amd64"
RESTRICT="fetch mirror bindist strip"
REQUIRED_USE="${PYTHON_REQUIRED_USE}"
RDEPEND="${PYTHON_DEPS}
	dev-util/android-tools
	>=games-action/nx2navi-local-bin-0.7.1_p20261110
	>=games-util/nx2navi-save-sync-0.7.1_p20261111-r1
"
BDEPEND="app-arch/zstd"

pkg_nofetch() {
	einfo "Create this private payload with tools/bundle_android.py."
	einfo "The APK fixes landscape presentation; full scene loading still hits the memory limit."
}

src_unpack() {
	tar --zstd -xf "${DISTDIR}/${PF}.tar.zst" -C "${WORKDIR}" || die
}

src_compile() { :; }

src_install() {
	local wrapper="${T}/nx2navi-android-install"
	insinto /opt/${PN}
	doins -r OcarinaOfTime-S26Ultra.apk manifest.json data tools licenses
	dodoc README.md LICENSE LICENSE-ADDITIONS THIRD_PARTY_NOTICES.md
	sed "s|/usr/bin/python3 |/usr/bin/${EPYTHON} |" "${FILESDIR}/nx2navi-android-install" > "${wrapper}" || die
	exeinto /usr/bin
	doexe "${wrapper}"
}

pkg_postinst() {
	einfo "Connect an authorized phone, close its game, then run nx2navi-android-install."
	einfo "The helper resumes verified data, preserves saves, and pairs with the PC tailnet service."
	einfo "The title background is verified; a complete playable scene on the phone remains unverified."
}
