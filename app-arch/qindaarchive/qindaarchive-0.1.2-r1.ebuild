# Copyright 2026 Qinda contributors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit cmake xdg

# The desktop global menu comes from QindaTK itself (D-361, qindatk r21).

DESCRIPTION="Native QindaTK archive manager for ZIP, 7z, RAR, tar and many more formats"
HOMEPAGE="https://github.com/Es00bac"
# -r1: QindaArchive commit 449554c49fd219e5464d75ed909edd95bfa56f14 from its public GitHub archive
# instead of a hand-cut tarball. The unpacked tree is identical to the 0.1.2 archive's, and the build
# reads no Git metadata.
QINDAARCHIVE_COMMIT="449554c49fd219e5464d75ed909edd95bfa56f14"
SRC_URI="https://github.com/Es00bac/QindaArchive/archive/${QINDAARCHIVE_COMMIT}.tar.gz -> ${PF}.gh.tar.gz"
S="${WORKDIR}/QindaArchive-${QINDAARCHIVE_COMMIT}"

LICENSE="LGPL-3+"
SLOT="0"
KEYWORDS="~amd64"
IUSE="+cab +compressors +installers +legacy +rar +rar-create +squashfs test unar"
RESTRICT="!test? ( test )"

RDEPEND="
	>=dev-libs/qindatk-0.1.0-r21
	dev-qt/qtbase:6[concurrent,gui,widgets]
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
	>=dev-libs/qindatk-0.1.0-r21
	dev-qt/qtbase:6[concurrent,gui,widgets]
	dev-qt/qtdeclarative:6
	app-arch/libarchive:=[bzip2,lzma,lz4,zstd]
"
BDEPEND="
	virtual/pkgconfig
	test? ( dev-qt/qtbase:6[concurrent,gui,widgets] )
"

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
