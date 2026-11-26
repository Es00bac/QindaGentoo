# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

DESCRIPTION="Cognition's Devin coding agent for the terminal"
HOMEPAGE="https://devin.ai/cli https://github.com/CognitionAI/devin-cli"
BASE_URI="https://static.devin.ai/cli/${PV}"
SRC_URI="
	amd64? ( ${BASE_URI}/devin-${PV}-x86_64-unknown-linux.tar.gz )
	arm64? ( ${BASE_URI}/devin-${PV}-aarch64-unknown-linux.tar.gz )
"
S="${WORKDIR}"

LICENSE="all-rights-reserved"
SLOT="0"
KEYWORDS="-* ~amd64 ~arm64"
RESTRICT="bindist mirror strip"

RDEPEND="
	app-misc/ca-certificates
	dev-vcs/git
	net-misc/socat
	sys-apps/bubblewrap
	sys-apps/ripgrep
"

QA_PREBUILT="
	opt/${PN}/bin/devin
	opt/${PN}/libexec/devin-telemetry
"

src_install() {
	exeinto "/opt/${PN}/bin"
	doexe bin/devin
	dosym -r "/opt/${PN}/bin/devin" /usr/bin/devin

	exeinto "/opt/${PN}/libexec"
	doexe libexec/devin-telemetry

	insinto "/opt/${PN}/share"
	doins -r share/devin
	doman share/man/man1/*.1

	# Devin's distribution marker delegates upgrades to the package manager.
	insinto "/opt/${PN}"
	newins - distribution <<< "linux-package"
}
