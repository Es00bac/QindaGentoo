# Copyright 2026 QindaQt contributors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit cmake xdg

# AGENT-CONTRACT: ${PV} is the Snes9x core release plus the frontend
# snapshot date. The upstream release is fetched unchanged (the same distfile
# and hash as ::gentoo games-emulation/snes9x); the frontend is an exact git
# archive of QINDASNES9X_COMMIT, named after ${PF} like the other first-party
# checkpoints, and is unpacked into the upstream tree as qindatk/.
SNES9X_PV="${PV%%_p*}"
QINDASNES9X_COMMIT="d9547e673422fadbfa6d36ce68383c025ef61cd7"

DESCRIPTION="Snes9x Super NES emulator with a QindaTK interface for the QindaQt desktop"
HOMEPAGE="https://github.com/snes9xgit/snes9x"
SRC_URI="
	fetch+https://github.com/snes9xgit/snes9x/archive/${SNES9X_PV}.tar.gz -> snes9x-${SNES9X_PV}.tar.gz
	${PF}.tar.gz
"
S="${WORKDIR}/snes9x-${SNES9X_PV}"
CMAKE_USE_DIR="${S}/qindatk"

# Snes9x: the core and upstream frontend glue (non-commercial use only).
# LGPL-2.1+: the APU's SPC DSP. ZLIB: bundled MiniZip. GPL-3+: the frontend.
LICENSE="Snes9x GPL-3+ LGPL-2.1+ ZLIB"
SLOT="0"
KEYWORDS="~amd64"
IUSE="test"
RESTRICT="bindist fetch !test? ( test )"

# gui-wm/qindaqt-desktop owns the AppShell and global-menu archives and
# headers this frontend links (no CMake configs; see CMakeLists.txt).
RDEPEND="
	>=gui-wm/qindaqt-desktop-0.1.0_pre20260907-r1
	>=dev-qt/qtbase-6.11:6=[dbus,gui,wayland]
	>=dev-qt/qtdeclarative-6.11:6=
	>=dev-libs/qindatk-0.1.0
	media-libs/libsdl2[joystick,sound]
	virtual/zlib:=
"
DEPEND="${RDEPEND}"
BDEPEND="virtual/pkgconfig"

pkg_nofetch() {
	eerror "Create ${PF}.tar.gz from QindaSnes9x commit ${QINDASNES9X_COMMIT}"
	eerror "with git archive, prefix QindaSnes9x-${QINDASNES9X_COMMIT}/ and gzip -n:"
	eerror "  git -C ~/work_SPaC3/QindaSnes9x archive --format=tar \\"
	eerror "    --prefix=QindaSnes9x-${QINDASNES9X_COMMIT}/ ${QINDASNES9X_COMMIT} \\"
	eerror "    | gzip -n > ${PF}.tar.gz"
	eerror "and place it in DISTDIR, or fetch the published archive from qinda"
	eerror "with tools/qinda-sync."
}

src_unpack() {
	default
	mv "${WORKDIR}/QindaSnes9x-${QINDASNES9X_COMMIT}" "${S}/qindatk" || die
}

src_configure() {
	local mycmakeargs=(
		-DBUILD_TESTING=$(usex test)
	)
	cmake_src_configure
}

src_install() {
	cmake_src_install
	dodoc qindatk/README.md qindatk/LICENSE.md
	newdoc LICENSE LICENSE.snes9x
}
