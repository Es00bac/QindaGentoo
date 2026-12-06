# SPDX-License-Identifier: GPL-2.0-only
# Copyright 2026 QindaQt contributors
EAPI=8
PYTHON_COMPAT=( python3_{12..15} )
inherit python-any-r1

DESCRIPTION="Native QindaWeb browser controls for Claude Code, Codex and OpenCode"
HOMEPAGE="https://github.com/Es00bac/QindaQt"
# -r1: the QindaWeb agent data from the public GitHub archive instead of a file:// git-r3
# checkout that exists only on the developers' machines. The work/agent-integrations-20261117
# branch was never published; the same content is on the public feature/daily-driver branch.
# The public history was rewritten to remove personal data, so the commit differs from
# the hub's f8a32bf0287e while data/agent is the same; the unpacked trees differ only in docs/ and
# sample ebuilds under packaging/.
QINDAWEB_COMMIT="8a097487d5ed54ad42a514a4e8bba6cf2c95ffb5"
SRC_URI="https://github.com/Es00bac/QindaWeb/archive/${QINDAWEB_COMMIT}.tar.gz -> ${PF}.gh.tar.gz"
S="${WORKDIR}/QindaWeb-${QINDAWEB_COMMIT}"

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
