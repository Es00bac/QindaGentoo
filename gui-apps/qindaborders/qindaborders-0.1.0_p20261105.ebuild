# Copyright 2026 QindaQt contributors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit cmake git-r3

DESCRIPTION="QindaBorders - share one keyboard and mouse between QindaQt machines"
HOMEPAGE="https://github.com/Es00bac/QindaQt"
# The hub on qinda is read first; the laptop keeps a bare mirror at the same
# path, fast-forwarded from qinda before an emerge.
EGIT_REPO_URI="file:///home/cabewse/git/QindaBorders.git
	file:///home/cabewse/work_SPaC3/QindaBorders
	file:///home/cabewse/work_space/QindaBorders"
# AGENT-NOTE: pin the reviewed commit here and bump the revision with it;
# an unpinned git-r3 ebuild builds whatever the hub holds.
# 8cade61: first release; live-tested qinda <-> qinda-top (repeated crossings
# both ways), ctest 3/3 suites on both hosts.
# 51af86c: the virtual pointer matches joydev's absolute-mouse rule, so it no
# longer gets a /dev/input/js* node that older games mistake for a gamepad;
# extra buttons move to the relative nudge device. ctest 36/36, live 4/4.
EGIT_COMMIT="51af86cc23fd3150acb77515d175f17f3766e4d1"

LICENSE="GPL-3+"
SLOT="0"
KEYWORDS="~amd64"
IUSE="test"
RESTRICT="!test? ( test )"

# dev-libs/libei: the InputCapture portal hands over an EIS socket.
# gui-wm/qindaqt-desktop: its capture portal backend (InputCapture v1) and
# org.qindaqt.Compositor1.Outputs; r47 also carries the Borders panel applet
# once integrated. sys-apps/systemd: the user unit.
RDEPEND="
	>=dev-qt/qtbase-6.8:6=[dbus,network]
	dev-libs/libei
	gui-wm/qindaqt-desktop
	sys-apps/systemd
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
	elog "QindaBorders needs /dev/uinput, so each user must be in the 'input' group."
	elog
	elog "Set it up once on both machines (see ${EPREFIX}/usr/share/doc/${PF}/README.md):"
	elog "  qindabordersd --peer OTHER-NAME OTHER-ADDRESS --side left|right|top|bottom --enable"
	elog "  qindabordersd --new-secret      (on one machine; --set-secret on the other)"
	elog "  systemctl --user enable --now qindabordersd.service"
	elog
	elog "The desktop asks for permission to use the keyboard and mouse each login"
	elog "and after every screen lock. Meta+Shift+Escape always takes control back."
}
