# Copyright 2026 Sloom Software LLC
# Distributed under the terms of the GNU General Public License v3 or later

EAPI=8

inherit desktop unpacker xdg

DESCRIPTION="Local-first creative suite: illustration, comic and book layout, video (binary build)"
HOMEPAGE="https://sloom.studio https://github.com/Es00bac/sloom-studio"
# Unreleased build of sloom-studio-gpl main b44e3a4 (multi-column Flow cards
# 1-4 columns, Dec 2026 model catalog across Google/Vertex Gemini 4, Nano
# Banana 2.1, Omni 1.2 Flash, Gemini 3.8 TTS, OpenAI GPT-6 & GPT-Image 2.6,
# BFL FLUX 3.1, BytePlus Seedream 5.5, ElevenLabs v4, and live Atlas schemas).
# There is no public GitHub release for it, so the archive is cut on qinda and
# published to its distfiles with qinda-sync.
SRC_URI="${PF}.tar.zst"
S="${WORKDIR}/${PF}"

LICENSE="GPL-3+ MIT BSD OFL-1.1 Apache-2.0 LGPL-2.1+"
SLOT="0"
KEYWORDS="-* ~amd64"
IUSE="+globalmenu"
RESTRICT="bindist fetch mirror strip"

RDEPEND="
	!media-gfx/sloom-studio
	app-accessibility/at-spi2-core
	dev-libs/expat
	dev-libs/nss
	media-libs/alsa-lib
	media-libs/mesa
	sys-apps/dbus
	x11-libs/cairo
	x11-libs/gtk+:3
	x11-libs/libdrm
	x11-libs/libxkbcommon
	x11-libs/libXcomposite
	x11-libs/libXdamage
	x11-libs/libXrandr
	x11-libs/pango
	globalmenu? ( kde-plasma/sloom-globalmenu )
"

BDEPEND="$(unpacker_src_uri_depends)"

QA_PREBUILT="opt/sloom-studio/*"

pkg_nofetch() {
	einfo "Cut the archive on qinda from sloom-studio-gpl main b44e3a4:"
	einfo "  npm run build && npm run prepare:font-library"
	einfo "  npx electron-builder --linux dir --publish never"
	einfo "  tar --zstd -cf ${PF}.tar.zst --transform 's|^linux-unpacked|${PF}|' -C release linux-unpacked"
	einfo "then run: qinda-sync publish ${PF}.tar.zst"
}

src_install() {
	insinto /opt/sloom-studio
	doins -r .
	fperms 0755 /opt/sloom-studio/sloom-studio /opt/sloom-studio/chrome_crashpad_handler
	fperms 4755 /opt/sloom-studio/chrome-sandbox
	dosym ../../opt/sloom-studio/sloom-studio /usr/bin/sloom-studio

	newicon -s 256 "${FILESDIR}/sloom-studio-256.png" sloom-studio.png
	newicon -s scalable "${FILESDIR}/sloom-studio.svg" sloom-studio.svg
	domenu "${FILESDIR}/sloom-studio.desktop"
}

pkg_postinst() {
	xdg_pkg_postinst
	elog "Sloom Studio (free software edition). The Tiltmark brush engine is not included;"
	elog "the Image workspace uses the built-in Studio engine."
	elog "On KDE Plasma, add the 'Sloom Studio Global Menu (Universal)' widget to a panel"
	elog "to get the application menu on native Wayland with GPU acceleration intact."
}
