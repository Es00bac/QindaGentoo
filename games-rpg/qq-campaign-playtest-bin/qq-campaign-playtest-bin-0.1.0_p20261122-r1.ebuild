# Copyright 2026 Sloom Software LLC
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit desktop xdg

DESCRIPTION="Qind Qompany: Origin of Species single-player campaign (playtest build)"
HOMEPAGE="https://sloom.studio/origin"
# Prebuilt kit cut by QQ_Game_SDK_Unified game/campaign/tools/playtest_kit.py from the shared
# game build of main (kit/BUILT_FROM names the commit; see game/campaign/docs/21_PLAYTEST_DELIVERY.md).
# Dynamically linked against the system Qt 6 and QindaTK; assets and the campaign data are
# bundled. The archive's top directory is kit/.
SRC_URI="${PF}.tar.zst"
S="${WORKDIR}/kit"

LICENSE="all-rights-reserved"
SLOT="0"
KEYWORDS="-* ~amd64"
RESTRICT="fetch mirror strip"
QA_PREBUILT="opt/qq-campaign-playtest/*"

RDEPEND="
	>=sys-libs/glibc-2.31
	app-arch/zstd
	>=sys-devel/gcc-10[cxx]
	app-text/poppler[qt6]
	dev-db/sqlite
	dev-libs/icu
	dev-libs/libvterm
	dev-libs/nss
	dev-libs/openssl
	dev-libs/wayland
	dev-libs/qindatk
	dev-qt/qtbase:6[dbus,gui,network,opengl,wayland,widgets]
	dev-qt/qtdeclarative:6
	dev-qt/qtmultimedia:6
	dev-qt/qtquick3d:6
	dev-qt/qtshadertools:6
	dev-qt/qtsvg:6
	dev-util/spirv-tools
	gnome-base/librsvg
	media-libs/alsa-lib
	media-libs/game-music-emu
	media-libs/libbluray
	media-libs/libdvdnav
	media-libs/libglvnd
	media-libs/libjxl
	media-libs/libmodplug
	media-libs/libopenmpt
	media-libs/libpulse
	media-libs/libsndfile
	media-libs/opus
	media-libs/shaderc
	media-libs/vulkan-loader
	media-video/ffmpeg
	sys-apps/systemd
	x11-libs/libX11
	x11-libs/libxkbcommon
"
# Linked on qinda against Qt 6.11.1 and qindatk 0.1.0-r26 (the laptop carries the same versions);
# FFmpeg 8.1 and poppler 26.05 come in through QindaTK and Qt Multimedia.
BDEPEND="app-arch/zstd"

pkg_nofetch() {
	einfo "Publish the playtest kit through qinda-sync:"
	einfo "  ${PF}.tar.zst"
	einfo "Cut it with QQ_Game_SDK_Unified game/campaign/tools/playtest_kit.py, commit the matching"
	einfo "Manifest to the overlay hub, then run: tools/qinda-sync publish /path/to/${PF}.tar.zst"
	einfo "See QQ_Game_SDK_Unified game/campaign/docs/21_PLAYTEST_DELIVERY.md."
}

src_unpack() {
	# Portage's default unpack skips .tar.zst here ("Skipping unpack"): extract it explicitly.
	tar -C "${WORKDIR}" -I zstd -xf "${DISTDIR}/${A}" || die
}

src_compile() { :; }

src_install() {
	local dest=/opt/qq-campaign-playtest
	# The 20261107 kit carried 2,105 owner-only (0600) assets; installed root-owned, the player
	# could read no models. Everything in the kit is game data or the launcher: all readable.
	chmod -R a+rX "${S}" || die
	dodir "${dest%/*}"
	dodoc PLAYTEST.md
	# The kit is ~15 GB: move it, don't copy it, so the image costs no second copy.
	mv "${S}" "${ED}${dest}" || die
	dosym "${dest}/qq-campaign" /usr/bin/qq-campaign-playtest
	domenu "${FILESDIR}/qq-campaign-playtest.desktop"
}

pkg_postinst() {
	xdg_pkg_postinst
	einfo "Run qq-campaign-playtest (or Games > Origin of Species: Campaign (playtest))."
	einfo "Read ${EPREFIX}/opt/qq-campaign-playtest/PLAYTEST.md first."
}
