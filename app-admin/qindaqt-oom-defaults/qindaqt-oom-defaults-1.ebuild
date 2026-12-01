# Copyright 2026 QindaQt contributors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit systemd

DESCRIPTION="systemd-oomd policy and OOM protection for remote access on QindaQt hosts"
HOMEPAGE="https://github.com/Es00bac/QindaQt"

LICENSE="GPL-3+"
S="${WORKDIR}"
SLOT="0"
KEYWORDS="~amd64"

RDEPEND=">=sys-apps/systemd-257"

src_install() {
	local unitdir=$(systemd_get_systemunitdir)
	unitdir=${unitdir#"${EPREFIX}"}

	insinto /usr/lib/systemd/oomd.conf.d
	doins "${FILESDIR}"/50-qindaqt-oomd.conf
	insinto "${unitdir}/user@.service.d"
	doins "${FILESDIR}"/50-qindaqt-user-oomd.conf
	local unit
	for unit in sshd tailscaled; do
		insinto "${unitdir}/${unit}.service.d"
		doins "${FILESDIR}"/50-qindaqt-oom-protect.conf
	done
}

pkg_postinst() {
	elog "Enable the userspace OOM killer and load the drop-ins:"
	elog "  systemctl daemon-reload && systemctl enable --now systemd-oomd.service"
	elog "Inspect what it watches with: oomctl"
	elog "The sshd and tailscaled OOM score applies from their next restart."
}
