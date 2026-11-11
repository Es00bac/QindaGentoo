# Copyright 2026 QindaQt contributors
# Distributed under the terms of the GNU General Public License v2

EAPI=8
PYTHON_COMPAT=( python3_{13..14} )
inherit python-single-r1 systemd

DESCRIPTION="Private tailnet save transfer for the native Ocarina builds"
HOMEPAGE="https://github.com/tangerineturtle1/NX2navi"
SRC_URI="${PF}.tar.zst"
S="${WORKDIR}/save-sync"
LICENSE="MIT all-rights-reserved"
SLOT="0"
KEYWORDS="amd64"
RESTRICT="fetch mirror bindist"
REQUIRED_USE="${PYTHON_REQUIRED_USE}"
RDEPEND="${PYTHON_DEPS} net-vpn/tailscale"
BDEPEND="app-arch/zstd"

src_unpack() {
	tar --zstd -xf "${DISTDIR}/${PF}.tar.zst" -C "${WORKDIR}" || die
}

src_install() {
	insinto /usr/share/${PN}
	doins -r tools launcher
	exeinto /usr/bin
	sed "s|/usr/bin/python3 |/usr/bin/${EPYTHON} |" "${FILESDIR}/nx2navi-save-sync" > "${T}/nx2navi-save-sync" || die
	doexe "${T}/nx2navi-save-sync"
	systemd_douserunit "${FILESDIR}/nx2navi-save-sync.service"
	dodoc LICENSE LICENSE-ADDITIONS
}
