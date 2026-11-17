# Copyright 2026 QindaQt contributors
# Distributed under the terms of the GNU General Public License v2

EAPI=8
PYTHON_COMPAT=( python3_{12..15} )
inherit python-single-r1

DESCRIPTION="Daily official AI tool release checks and Portage updates on both Qinda hosts"
HOMEPAGE="https://github.com/Es00bac/QindaGentoo"
S="${WORKDIR}"
LICENSE="GPL-2"
SLOT="0"
KEYWORDS="~amd64"
IUSE="+cron"
REQUIRED_USE="${PYTHON_REQUIRED_USE}"
RDEPEND="
	${PYTHON_DEPS}
	app-admin/logrotate
	dev-util/pkgcheck
	dev-vcs/git
	net-misc/curl
	net-misc/openssh
	sys-apps/portage
	sys-apps/util-linux
	cron? ( sys-process/cronie )
"
BDEPEND="${PYTHON_DEPS}"

src_compile() { :; }

src_install() {
	python_domodule "${FILESDIR}/qinda_ai_releases_v2.py"
	python_newscript "${FILESDIR}/qinda-ai-cli-update-v3.py" qinda-ai-cli-update
	if use cron; then
		exeinto /etc/cron.daily
		newexe "${FILESDIR}/qinda-ai-update-cron" qinda-ai-update
	fi
	insinto /etc/logrotate.d
	newins "${FILESDIR}/qinda-ai-update-logrotate" qinda-ai-update
}

pkg_postinst() {
	elog "The daily cron job checks official releases on qinda and updates installed"
	elog "AI tools through Portage on qinda and qinda-top. Enable cronie.service."
	elog "Logs: /var/log/qinda-ai-update.log; coverage: qinda-ai-cli-update --list"
	elog "Run now: sudo qinda-ai-cli-update --daily"
	elog "Disable the old user timer if it was enabled to avoid duplicate checks."
}
