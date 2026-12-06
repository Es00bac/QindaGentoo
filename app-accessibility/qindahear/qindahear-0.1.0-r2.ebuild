# Copyright 2026 QindaHear contributors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit cmake xdg

DESCRIPTION="Native microphone sound amplifier with speech denoising and per-ear EQ"
HOMEPAGE="https://github.com/Es00bac/QindaGentoo"
# Source: QindaHear commit 2171bad475afd95779f0f0c6e35cdebcbab9d885.
# r1 reuses the exact original source bytes; only the DSP linkage changes.
# r2: the same commit, fetched from its public GitHub archive instead of a hand-cut tarball. The
# unpacked tree is identical to the old archive's, and the build reads no Git metadata.
QINDAHEAR_COMMIT="2171bad475afd95779f0f0c6e35cdebcbab9d885"
SRC_URI="https://github.com/Es00bac/QindaHear/archive/${QINDAHEAR_COMMIT}.tar.gz -> ${PF}.gh.tar.gz"
S="${WORKDIR}/QindaHear-${QINDAHEAR_COMMIT}"

LICENSE="GPL-3+"
SLOT="0"
KEYWORDS="~amd64"
IUSE="test"
RESTRICT="!test? ( test )"

RDEPEND="
	>=dev-qt/qtbase-6.5:6=[gui,widgets]
	media-libs/libpulse
	>=media-libs/rnnoise-0.4
	sci-libs/fftw:3.0=
"
DEPEND="${RDEPEND}"
BDEPEND="virtual/pkgconfig"

src_configure() {
	local mycmakeargs=(
		-DBUILD_TESTING=$(usex test)
		-DBUILD_SHARED_LIBS=OFF
	)
	cmake_src_configure
}

src_test() {
	QT_QPA_PLATFORM=offscreen cmake_src_test
}
