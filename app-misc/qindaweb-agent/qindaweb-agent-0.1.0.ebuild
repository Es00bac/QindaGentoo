# SPDX-License-Identifier: GPL-2.0-only
# Copyright 2026 QindaQt contributors
EAPI=8
PYTHON_COMPAT=( python3_{12..15} )
inherit git-r3 python-any-r1

DESCRIPTION="Native QindaWeb browser controls for Claude Code, Codex and OpenCode"
HOMEPAGE="https://github.com/Es00bac/QindaQt"
EGIT_REPO_URI="file:///home/cabewse/git/QindaWeb.git"
EGIT_BRANCH="work/agent-integrations-20261117"
EGIT_COMMIT="ad68d8a60b72c92c67c31d75906c3ea8c3f11a8d"

LICENSE="GPL-3+"
SLOT="0"
KEYWORDS="~amd64"
RDEPEND="
	>=dev-libs/qindatk-0.1.0-r25[qindaqt]
	>=www-client/qindaweb-0.4.0_alpha1-r3
"
BDEPEND="${PYTHON_DEPS}"

src_configure() { :; }
src_compile() { :; }

src_test() {
	"${PYTHON}" - "${S}/data/agent" <<'PY' || die "invalid agent connection metadata"
import json, pathlib, sys, tomllib
for path in pathlib.Path(sys.argv[1]).rglob('*'):
	if path.suffix == '.json':
		json.loads(path.read_text())
	elif path.suffix == '.toml':
		tomllib.loads(path.read_text())
PY
}

src_install() {
	insinto /usr/share/qindaweb-agent
	doins -r data/agent/.
}

pkg_postinst() {
	elog "QindaWeb native agent plugins and client examples: /usr/share/qindaweb-agent"
	elog "The backend is the Portage-installed /usr/bin/qinda-agent mcp."
	elog "Choose Read or Edit agent access in a QindaWeb window before controlling it."
	elog "Client connection settings remain per-user; this package does not rewrite them."
}
