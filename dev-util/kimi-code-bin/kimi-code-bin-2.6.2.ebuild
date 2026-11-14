# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

DESCRIPTION="Moonshot AI Kimi Code agent (official standalone binary)"
HOMEPAGE="https://github.com/MoonshotAI/kimi-code"
SRC_URI="https://github.com/MoonshotAI/kimi-code/releases/download/%40moonshot-ai/kimi-code%40${PV}/kimi-code-linux-x64.tar.gz -> ${P}-linux-x64.tar.gz"
S="${WORKDIR}"

LICENSE="MIT"
SLOT="0"
KEYWORDS="~amd64"
REQUIRED_USE="elibc_glibc"
RESTRICT="mirror strip"
QA_PREBUILT="opt/kimi-code/kimi"

RDEPEND="
	app-misc/ca-certificates
	dev-vcs/git
	sys-apps/fd
	sys-apps/ripgrep
	sys-libs/glibc
"

src_install() {
	exeinto /opt/kimi-code
	doexe kimi
	dobin "${FILESDIR}/kimi" "${FILESDIR}/kimi-code-web"
	dosym kimi /usr/bin/kimi-code
}
