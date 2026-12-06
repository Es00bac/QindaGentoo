# Copyright 2026 QindaQt contributors
# Distributed under the terms of the GNU General Public License v2

EAPI=8
PYTHON_COMPAT=( python3_{12..14} )

inherit optfeature python-single-r1

DESCRIPTION="QindaMux - terminal menu for the tmux sessions on another machine"
HOMEPAGE="https://github.com/Es00bac"
# AGENT-NOTE: pin the tested commit here and bump the version with it.
# 709db04: first release. 48 offline checks pass on both hosts; browsing,
# attach and detach, create, rename and close were exercised from qinda-top
# against a separate tmux server on qinda.
# 2991507: quitting waits for a refresh under way before closing the shared
# ssh connection, so no idle ssh process is left behind.
# -r2: the same QindaMux commit as -r1, fetched from the public GitHub archive instead of
# a file:// git-r3 checkout that exists only on the developers' machines. The unpacked tree
# is identical to the hub's; nothing in the build reads Git metadata.
QINDAMUX_COMMIT="2991507886a96843f50a79fddacffd421bf4c8b8"
SRC_URI="https://github.com/Es00bac/QindaMux/archive/${QINDAMUX_COMMIT}.tar.gz -> ${PF}.gh.tar.gz"
S="${WORKDIR}/QindaMux-${QINDAMUX_COMMIT}"

LICENSE="MIT"
SLOT="0"
KEYWORDS="~amd64"
IUSE="test"
REQUIRED_USE="${PYTHON_REQUIRED_USE}"
RESTRICT="!test? ( test )"

# One standard-library Python file plus the ssh client. tmux runs on the
# machine that holds the sessions, which need not be this one.
RDEPEND="
	${PYTHON_DEPS}
	virtual/openssh
"
BDEPEND="${PYTHON_DEPS}"

src_test() {
	"${EPYTHON}" -m unittest -q tests.test_qindamux || die "offline checks failed"
}

src_install() {
	python_newscript qindamux.py qindamux
	dodoc README.md
}

pkg_postinst() {
	optfeature "sessions on this machine (qindamux --local)" app-misc/tmux
}
