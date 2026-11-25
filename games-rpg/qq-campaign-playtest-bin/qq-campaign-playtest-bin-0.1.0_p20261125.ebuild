# Copyright 2026 Sloom Software LLC
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit desktop xdg

DESCRIPTION="Qind Qompany: Origin of Species single-player campaign (playtest build)"
HOMEPAGE="https://sloom.studio/origin"
# The verified unified Linux player package is archived under kit/.
SRC_URI="${PF}.tar.zst"
S="${WORKDIR}/kit"

LICENSE="all-rights-reserved"
SLOT="0"
KEYWORDS="-* ~amd64"
RESTRICT="fetch mirror strip"
QA_PREBUILT="opt/qq-campaign-playtest/*"

# Qt and its player libraries ship in runtime/. Graphics and audio use the host drivers.
RDEPEND="media-libs/libglvnd"
BDEPEND="app-arch/zstd"

pkg_nofetch() {
	einfo "Obtain the verified unified playtest archive ${PF}.tar.zst from qinda."
}

src_unpack() {
	# Portage's default unpack skips .tar.zst here ("Skipping unpack"): extract it explicitly.
	tar -C "${WORKDIR}" -I zstd -xf "${DISTDIR}/${A}" || die
}

src_compile() { :; }

src_install() {
	local dest=/opt/qq-campaign-playtest
	# Keep the package bytes intact. The installed entry point uses the same bundled
	# loader as play, with the existing game's Qt settings and save-slot identity.
	local launcher="${T}/qq-campaign-playtest"
	sed -e 's|^root=\$PWD$|root=/opt/qq-campaign-playtest|' \
		-e '/^case "\$0"/d' \
		-e '/^\. "\$root\/runtime\/launch-game.sh"/,$d' play > "${launcher}" || die
	echo 'unset SQ_PROJECT_ID SQ_PROJECT_TITLE' >> "${launcher}" || die
	sed '/^export SQ_PROJECT_ID=/d' runtime/launch-game.sh >> "${launcher}" || die
	dobin "${launcher}"
	chmod -R a+rX "${S}" || die
	dodir /opt
	mv "${S}" "${ED}${dest}" || die
	domenu "${FILESDIR}/qq-campaign-playtest.desktop"
}

pkg_postinst() {
	xdg_pkg_postinst
	einfo "Launch Qind Qompany from the Games menu or run qq-campaign-playtest."
}
