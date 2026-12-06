# Copyright 2026 QindaQt contributors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit cmake

DESCRIPTION="QindaBorders - share one keyboard and mouse between QindaQt machines"
HOMEPAGE="https://github.com/Es00bac/QindaQt"
# AGENT-NOTE: pin the reviewed commit here and bump the revision with it.
# 8cade61: first release; live-tested qinda <-> qinda-top (repeated crossings
# both ways), ctest 3/3 suites on both hosts.
# 51af86c: the virtual pointer matches joydev's absolute-mouse rule, so it no
# longer gets a /dev/input/js* node that older games mistake for a gamepad;
# extra buttons move to the relative nudge device. ctest 36/36, live 4/4.
# -r1: QindaBorders from the public GitHub archive instead of a file:// git-r3 checkout that
# exists only on the developers' machines.
# The public history was rewritten to remove personal data, so the commit differs from
# the hub's 51af86cc23fd while the code is the same: the unpacked trees differ only in README.md and
# a sample ebuild under packaging/. Nothing in the build reads Git metadata.
QINDABORDERS_COMMIT="6e151a692e3cdcb765461ae268f4ba3a8ba9e791"
SRC_URI="https://github.com/Es00bac/QindaBorders/archive/${QINDABORDERS_COMMIT}.tar.gz -> ${PF}.gh.tar.gz"
S="${WORKDIR}/QindaBorders-${QINDABORDERS_COMMIT}"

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
