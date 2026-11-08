# Copyright 2026 Qinda contributors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit cmake xdg

# gui-wm/qindaqt-desktop owns the AppShell and global-menu archives and
# headers linked for the desktop global menu (no CMake configs).

DESCRIPTION="Native QindaTK archive manager for ZIP, 7z, RAR, tar and many more formats"
HOMEPAGE="https://github.com/Es00bac"
SRC_URI="${PF}.tar.xz"

LICENSE="LGPL-3+"
SLOT="0"
KEYWORDS="~amd64"
IUSE="+cab +compressors +installers +legacy +rar +rar-create +squashfs test unar"
RESTRICT="fetch !test? ( test )"

RDEPEND="
	>=gui-wm/qindaqt-desktop-0.1.0_pre20260907-r1
	>=dev-libs/qindatk-0.1.0-r19
	dev-qt/qtbase:6[concurrent,dbus,gui,widgets]
	dev-qt/qtdeclarative:6
	app-arch/libarchive:=[bzip2,lzma,lz4,zstd]
	app-arch/7zip
	cab? (
		app-arch/cabextract
		app-arch/gcab
	)
	compressors? (
		app-arch/brotli
		app-arch/lrzip
		app-arch/lzip
		app-arch/lzop
		app-arch/zpaq
	)
	installers? (
		app-arch/innoextract
		app-arch/unshield
	)
	legacy? (
		app-arch/arj
		app-arch/lha
		app-arch/unace
		app-arch/zoo
	)
	rar? ( app-arch/unrar )
	rar-create? ( app-arch/rar )
	squashfs? ( sys-fs/squashfs-tools )
	unar? ( app-arch/unar )
"
DEPEND="
	>=gui-wm/qindaqt-desktop-0.1.0_pre20260907-r1
	>=dev-libs/qindatk-0.1.0-r19
	dev-qt/qtbase:6[concurrent,dbus,gui,widgets]
	dev-qt/qtdeclarative:6
	app-arch/libarchive:=[bzip2,lzma,lz4,zstd]
"
BDEPEND="
	virtual/pkgconfig
	test? ( dev-qt/qtbase:6[concurrent,gui,widgets] )
"

pkg_nofetch() {
	einfo "Obtain ${PF}.tar.xz from qinda's verified distfile cache."
	einfo "From the matching QindaArchive checkout: python3 tools/source-archive.py"
}

src_configure() {
	local mycmakeargs=(
		-DBUILD_TESTING=$(usex test ON OFF)
	)
	cmake_src_configure
}

src_test() {
	QT_QPA_PLATFORM=offscreen QT_QUICK_BACKEND=software cmake_src_test
}

pkg_postinst() {
	xdg_pkg_postinst

	elog "QindaArchive uses libarchive and 7-Zip for the common formats."
	elog "Further formats are handled by optional backends, one USE flag each:"
	elog "  rar          read RAR with unrar"
	elog "  rar-create   create and edit RAR with the proprietary 'rar' (on by default;"
	elog "               rar is trialware: a licence is needed after 40 days)"
	elog "  legacy       LHA, ARJ, ACE, Zoo"
	elog "  cab          CAB extract and create"
	elog "  installers   Inno Setup and InstallShield"
	elog "  squashfs     SquashFS and AppImage"
	elog "  compressors  lzip, lzop, lrzip, brotli, ZPAQ"
	elog "  unar         StuffIt and other exotics (needs gcc[objc])"
	elog "Run 'qindaarchive --backends' to see which backends were found."
}
