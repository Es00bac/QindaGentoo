# Copyright 2026 Qinda contributors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

DESCRIPTION="OpenCode 2 coding agent, co-installable with the legacy CLI"
HOMEPAGE="https://opencode.ai https://github.com/anomalyco/opencode"
SRC_URI="https://github.com/anomalyco/opencode/releases/download/v${PV}/opencode-linux-x64.tar.gz -> ${P}.tar.gz"
S="${WORKDIR}"

LICENSE="MIT"
SLOT="0"
KEYWORDS="~amd64"
REQUIRED_USE="elibc_glibc"
RESTRICT="mirror strip"
QA_PREBUILT="usr/libexec/opencode2/opencode"

RDEPEND="sys-libs/glibc"

src_install() {
	exeinto /usr/libexec/opencode2
	doexe opencode
	sed "s|@EPREFIX@|${EPREFIX}|g" "${FILESDIR}/opencode2" > "${T}/opencode2" || die
	dobin "${T}/opencode2"
	newdoc "${FILESDIR}/LICENSE" LICENSE
}
