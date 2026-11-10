# SPDX-License-Identifier: GPL-2.0-only
# Copyright 2026 QindaQt contributors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit cmake xdg git-r3

DESCRIPTION="QQ_Term - QindaTK terminal for the QindaQt desktop, one session per window"
HOMEPAGE="https://github.com/Es00bac/QindaQt_Apps"
# Read the published hub, or its refreshed laptop bare mirror.
EGIT_REPO_URI="file:///home/cabewse/git/QindaQt_Apps.git"
# 0.3.2: exact viewport geometry and cached, batched visible-row rendering.
# Toolkit ABI and the existing engine reflow limitations are unchanged.
EGIT_COMMIT="a431eb6d96792c1faa9b4df1af9700630560245f"

LICENSE="GPL-3+"
SLOT="0"
KEYWORDS="~amd64"
IUSE="test"
RESTRICT="!test? ( test )"

# The desktop owns the token module and global-menu archives. Qt private
# headers require rebuilds on Qt upgrades; retain the installed toolkit ABI.
RDEPEND="
	>=gui-wm/qindaqt-desktop-0.1.0_pre20260907-r1
	>=dev-libs/qindatk-0.1.0-r18:0/18
	>=dev-qt/qtbase-6.11:6=[dbus,gui,wayland]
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
