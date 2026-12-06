# Copyright 2026 QindaQt contributors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit cmake xdg

DESCRIPTION="QindaLlamaWatch - live QindaTK monitor for a remote llama.cpp server"
HOMEPAGE="https://github.com/Es00bac/QindaQt"
# AGENT-NOTE: pin the reviewed commit here and bump the revision with it.
# cbacd612: first release; verified built, 16 unit tests passing, and run
# live against qinda's qinda-llm.service (router, ornith).
# r1 (e39db7c): Recent requests reads request timings from the whole boot,
# so they no longer scroll out of the backlog during long prompt reads.
# r2 (376f49d): model-crash alert (banner, desktop notification, counts);
# steady prompt-reading rate between 2,048-token batches.
# r3 (2ed2c05): real prompt-reading progress from the journal
# ("reading 57,494 of ~78k (74%) · ~3m 47s left").
# r4: the same QindaLlamaWatch commit as r3, fetched from the public GitHub archive instead
# of a file:// git-r3 checkout that exists only on the developers' machines. The unpacked
# tree is identical to the hub's; nothing in the build reads Git metadata.
QINDALLAMAWATCH_COMMIT="2ed2c05e7e0529a77f4c759261a63d148984dd98"
SRC_URI="https://github.com/Es00bac/QindaLlamaWatch/archive/${QINDALLAMAWATCH_COMMIT}.tar.gz -> ${PF}.gh.tar.gz"
S="${WORKDIR}/QindaLlamaWatch-${QINDALLAMAWATCH_COMMIT}"

LICENSE="GPL-3+"
SLOT="0"
KEYWORDS="~amd64"
IUSE="test"
RESTRICT="!test? ( test )"

# gui-wm/qindaqt-desktop owns the AppShell and global-menu archives and
# headers this app links (no CMake package configs, hence find_library in
# CMakeLists.txt). dev-libs/qindatk is a runtime QML import only.
# net-misc/openssh: host telemetry and the journal are read over `ssh`.
RDEPEND="
	>=gui-wm/qindaqt-desktop-0.1.0_pre20260907-r1
	>=dev-qt/qtbase-6.11:6=[dbus,gui,network,wayland]
	>=dev-qt/qtdeclarative-6.11:6=
	>=dev-libs/qindatk-0.1.0-r12
	net-misc/openssh
"
DEPEND="${RDEPEND}"
BDEPEND="virtual/pkgconfig"

src_configure() {
	local mycmakeargs=(
		-DBUILD_TESTING=$(usex test)
	)
	cmake_src_configure
}
