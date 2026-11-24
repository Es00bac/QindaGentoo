# SPDX-License-Identifier: GPL-2.0-only
# Copyright 2026 QindaQt contributors
EAPI=8

PYTHON_COMPAT=( python3_{11..15} )

inherit cmake python-single-r1 xdg

DESCRIPTION="QindaStream desktop and Roku player for anime and SolarMovies"
HOMEPAGE="https://anime.nexus https://solarmoviesz.org"
QINDAANIME_COMMIT="8e0f80c6d41fc56c871c147a8ece482c72c5bb0d"
SRC_URI="${PF}.tar.gz"
S="${WORKDIR}/QindaAnime-${QINDAANIME_COMMIT}"
LICENSE="LGPL-3+"
SLOT="0"
KEYWORDS="~amd64"
IUSE="test"
REQUIRED_USE="${PYTHON_REQUIRED_USE}"
RESTRICT="fetch !test? ( test )"
RDEPEND="
	app-misc/ca-certificates
	dev-libs/openssl:0=
	>=dev-libs/qindatk-0.1.0-r18
	>=gui-wm/qindaqt-desktop-0.1.0_pre20261002-r32
	>=dev-qt/qtbase-6.8:6=[dbus,gui,network,opengl,sql,sqlite,ssl]
	>=dev-qt/qtdeclarative-6.8:6=
	>=dev-qt/qtsvg-6.8:6=
	>=dev-qt/qtwebengine-6.8:6=[qml,opengl]
	media-video/mpv:=[libmpv,egl]
	media-libs/libavif:=
	>=media-video/ffmpeg-8.1[x264]
	${PYTHON_DEPS}
"
DEPEND="${RDEPEND}
	>=dev-libs/boost-1.85
"
BDEPEND="${PYTHON_DEPS}
	virtual/pkgconfig
	test? ( >=dev-cpp/nlohmann_json-3.11 )
"
DOCS=( README.md docs/api.md docs/solar.md docs/pornhub.md )

src_configure() {
	local mycmakeargs=( -DBUILD_TESTING=$(usex test) )
	use test && mycmakeargs+=( -DPython3_EXECUTABLE="${PYTHON}" )
	cmake_src_configure
}

src_install() {
	cmake_src_install
	python_fix_shebang "${ED}/usr/bin/anime-nexus-roku-package" "${ED}/usr/bin/anime-nexus-roku-deploy"
	python_fix_shebang "${ED}/usr/share/qindastream/roku"
}

src_test() {
	QT_QPA_PLATFORM=offscreen QT_QUICK_BACKEND=software cmake_src_test
}

pkg_nofetch() {
	einfo "Supply the immutable source archive from QindaAnime commit ${QINDAANIME_COMMIT}."
	einfo "From a synchronized QindaAnime checkout:"
	einfo "git -c tar.umask=022 archive --format=tar --prefix=QindaAnime-${QINDAANIME_COMMIT}/ ${QINDAANIME_COMMIT} | gzip -n > ${PF}.tar.gz"
	einfo "Place ${PF}.tar.gz in Portage's configured distfiles directory."
}
