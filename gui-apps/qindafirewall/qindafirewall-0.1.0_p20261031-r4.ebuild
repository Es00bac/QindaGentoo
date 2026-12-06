# Copyright 2026 QindaQt contributors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit cmake xdg

DESCRIPTION="QindaFirewall - firewall settings and break-in alerts in plain English"
HOMEPAGE="https://github.com/Es00bac/QindaQt"
# AGENT-NOTE: pin the reviewed commit here and bump the revision with it.
# 08c7064: first release; 9 test suites pass on both hosts (real nft loads
# under unshare -rn), security-reviewed helper, run live against both journals.
# r1 (eff1687): Devices page (known devices, makers, per-kind behaviour checks,
# new-device and router-identity alerts, restrict by MAC); no more false
# port-scan alerts for SSDP replies and Tailscale; home IPv6 counts as home;
# safe firewall defaults for discovery replies, Tailscale and WiZ status.
# r2 (c70230c): background monitor (qindafirewall-monitor, user unit
# qindafirewall-monitor.service, D-Bus org.qindaqt.Firewall1 for the panel
# applet); notifications with buttons; Telegram phone channel; the responder
# (automatic one-hour blocks of internet guessers/scanners through the new
# prompt-free helper verbs autoblock/autounblock, polkit rule names them);
# honest status when another firewall layer runs first (otherLayers);
# timed ufw blocks enable the expiry timer. 17 test suites pass.
# r3 (a44249a): ufw6-* chains are no longer reported as another layer.
# r4: QindaFirewall from the public GitHub archive instead of a file:// git-r3 checkout that
# exists only on the developers' machines.
# The public history was rewritten to remove personal data, so the commit differs from
# the hub's a44249a50f88 while the code is the same: the unpacked trees differ only in test
# fixtures, a sample ebuild under packaging/ and a placeholder IP address in a comment of
# src/explain/addressbook.h. Nothing in the build reads Git metadata.
QINDAFIREWALL_COMMIT="5d871924c9f70ecd6c3e0b446299787581dcd9af"
SRC_URI="https://github.com/Es00bac/QindaFirewall/archive/${QINDAFIREWALL_COMMIT}.tar.gz -> ${PF}.gh.tar.gz"
S="${WORKDIR}/QindaFirewall-${QINDAFIREWALL_COMMIT}"

LICENSE="GPL-3+"
SLOT="0"
KEYWORDS="~amd64"
IUSE="test"
RESTRICT="!test? ( test )"

# gui-wm/qindaqt-desktop owns the AppShell and global-menu archives and
# headers this app links (no CMake package configs, hence find_library in
# CMakeLists.txt). dev-libs/qindatk is a runtime QML import only.
# sys-auth/polkit: pkexec starts the helper. sys-apps/iproute2: `ss` lists
# open ports, `ip` the devices at home. sys-apps/hwdata: who made a device.
# sys-apps/systemd: the journal is the default log source and the
# boot/expiry units. A firewall program is needed to change anything.
RDEPEND="
	>=gui-wm/qindaqt-desktop-0.1.0_pre20260907-r1
	>=dev-qt/qtbase-6.11:6=[dbus,gui,network,wayland]
	>=dev-qt/qtdeclarative-6.11:6=
	>=dev-libs/qindatk-0.1.0-r12
	sys-auth/polkit
	sys-apps/iproute2
	sys-apps/hwdata
	sys-apps/systemd
	|| ( net-firewall/nftables net-firewall/ufw )
"
DEPEND="${RDEPEND}"
BDEPEND="virtual/pkgconfig"

src_configure() {
	local mycmakeargs=(
		-DBUILD_TESTING=$(usex test)
	)
	cmake_src_configure
}

pkg_postinst() {
	xdg_pkg_postinst
	elog "QindaFirewall reads login attempts from the system journal. Your account"
	elog "must be in the wheel, systemd-journal or adm group to see them."
	elog
	elog "Members of wheel can view the firewall without a password; changes ask"
	elog "for the administrator password (polkit action org.qindaqt.firewall.helper)."
	elog
	elog "Turning the firewall on in the app enables qindafirewall.service (nftables)"
	elog "or ufw.service, so it survives a restart. Timed blocks on ufw are lifted by"
	elog "qindafirewall-expire.timer, which the helper enables with the first timed block."
	elog
	elog "To keep watching when the window is closed (notifications, phone messages and"
	elog "automatic blocks of internet guessers), each user turns on the background"
	elog "monitor in Settings, or runs:"
	elog "  systemctl --user enable --now qindafirewall-monitor.service"
	elog "See ${EPREFIX}/usr/share/doc/qindafirewall/monitor.md."
}
