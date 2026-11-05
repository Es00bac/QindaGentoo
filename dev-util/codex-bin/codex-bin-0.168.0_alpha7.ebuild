EAPI=8

DESCRIPTION="OpenAI Codex command-line coding agent (official standalone binary, alpha)"
HOMEPAGE="https://learn.chatgpt.com/docs/codex/cli https://github.com/openai/codex"
MY_PV="${PV/_alpha/-alpha.}"
SRC_URI="https://releases.openai.com/codex/releases/${MY_PV}/codex-package-x86_64-unknown-linux-musl.tar.gz -> ${P}-linux-musl.tar.gz"
S="${WORKDIR}"

LICENSE="Apache-2.0"
SLOT="0"
KEYWORDS="~amd64"
RESTRICT="mirror strip"
QA_PREBUILT="opt/codex/*"

RDEPEND="
	app-misc/ca-certificates
	dev-vcs/git
	sys-apps/ripgrep
"

src_prepare() {
	default
	grep -q '"version": "'"${MY_PV}"'"' codex-package.json || die "Unexpected upstream version"
}

src_install() {
	dodir /opt/codex
	cp -a bin codex-package.json codex-path codex-resources "${ED}/opt/codex/" || die
	dosym -r "${EPREFIX}/opt/codex/bin/codex" /usr/bin/codex
	dosym -r "${EPREFIX}/opt/codex/bin/codex-code-mode-host" \
		/usr/bin/codex-code-mode-host
}
