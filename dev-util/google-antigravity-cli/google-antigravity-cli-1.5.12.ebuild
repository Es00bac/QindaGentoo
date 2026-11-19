# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

DESCRIPTION="Command-line interface for Google's Antigravity agentic development platform"
HOMEPAGE="https://antigravity.google/ https://github.com/google-antigravity/antigravity-cli"
BASE_URI="https://github.com/google-antigravity/antigravity-cli/releases/download/${PV}"
SRC_URI="
	amd64? (
		!elibc_musl? ( ${BASE_URI}/agy_cli_linux_x64.tar.gz -> ${P}-amd64.tar.gz )
		elibc_musl? ( ${BASE_URI}/agy_cli_linux_x64_musl.tar.gz -> ${P}-amd64-musl.tar.gz )
	)
	arm64? (
		!elibc_musl? ( ${BASE_URI}/agy_cli_linux_arm64.tar.gz -> ${P}-arm64.tar.gz )
		elibc_musl? ( ${BASE_URI}/agy_cli_linux_arm64_musl.tar.gz -> ${P}-arm64-musl.tar.gz )
	)
"
S="${WORKDIR}"

LICENSE="all-rights-reserved"
SLOT="0"
KEYWORDS="-* ~amd64 ~arm64"
RESTRICT="bindist mirror strip"
QA_PREBUILT="opt/google/antigravity-cli/antigravity"

RDEPEND="
	app-misc/ca-certificates
	dev-vcs/git
"

src_install() {
	exeinto /opt/google/antigravity-cli
	doexe antigravity

	# Keep release changes in Portage, including for existing shell sessions.
	# https://antigravity.google/docs/cli-troubleshooting
	newbin - agy <<-EOF
		#!/bin/sh
		export AGY_CLI_DISABLE_AUTO_UPDATE=true
		exec "${EPREFIX}/opt/google/antigravity-cli/antigravity" "\$@"
	EOF
}
