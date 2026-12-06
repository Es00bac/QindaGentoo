# SPDX-License-Identifier: GPL-2.0-only
# Copyright 2026 QindaQt contributors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit cmake xdg

DESCRIPTION="QQ_Term - QindaTK terminal for the QindaQt desktop, one session per window"
HOMEPAGE="https://github.com/Es00bac/QindaQt_Apps"
# 0.4.0: agent CLI support (negotiated keys, safe paste, program clipboard,
# attention and status requests, seamless box drawing) on top of the selection
# and command-assistant work. Needs the terminal protocol layer of qindatk r23.
# The engine reflow limitation is unchanged.
# 0.4.0-r1: the same QindaQt_Apps commit, fetched from the public GitHub archive instead of a
# file:// git-r3 checkout that exists only on the desktop. Nothing in the build reads Git metadata.
QQTERM_COMMIT="215554ed20982ae9419884176376f693ce1d5272"
SRC_URI="https://github.com/Es00bac/QindaQt_Apps/archive/${QQTERM_COMMIT}.tar.gz -> ${PF}.gh.tar.gz"
S="${WORKDIR}/QindaQt_Apps-${QQTERM_COMMIT}"

LICENSE="GPL-3+"
SLOT="0"
KEYWORDS="~amd64"
IUSE="test"
RESTRICT="!test? ( test )"

# The desktop owns the token module and global-menu archives. Qt private
# headers require rebuilds on Qt upgrades; retain the installed toolkit ABI.
# The command assistant's direct provider routes need Qt Network with TLS.
RDEPEND="
	>=gui-wm/qindaqt-desktop-0.1.0_pre20260907-r1
	>=dev-libs/qindatk-0.1.0-r23:0/18
	>=dev-qt/qtbase-6.11:6=[dbus,gui,network,ssl,wayland]
	>=dev-qt/qtdeclarative-6.11:6=
	>=kde-frameworks/kwindowsystem-6.0:6=
	media-fonts/wqy-microhei
"
DEPEND="${RDEPEND}"
BDEPEND="
	virtual/pkgconfig
	test? (
		>=dev-lang/python-3.11
		dev-libs/glib:2
		sys-apps/dbus
	)
"

src_configure() {
	local mycmakeargs=(
		-DBUILD_TESTING=$(usex test)
	)
	cmake_src_configure
}

src_test() {
	QT_QPA_PLATFORM=offscreen QT_QUICK_BACKEND=software cmake_src_test
}
