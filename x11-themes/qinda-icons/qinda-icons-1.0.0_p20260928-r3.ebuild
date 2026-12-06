# Copyright 2026 QindaQt contributors
# Distributed under the terms of the GNU General Public License v2
EAPI=8
inherit cmake xdg
DESCRIPTION="Seven Qinda icon families, including the true-color Qinda Native, for apps, places, file types and actions"
HOMEPAGE="https://github.com/Es00bac/QindaQt"
# r3: the same QindaThemes commit as r2, fetched from the public GitHub archive instead of a
# file:// git-r3 checkout that exists only on the desktop.
QINDA_THEMES_COMMIT="ec9320a0a6b3ffa6ccb0f51e83342f7395d73ef7"
SRC_URI="https://github.com/Es00bac/QindaThemes/archive/${QINDA_THEMES_COMMIT}.tar.gz -> ${PF}.gh.tar.gz"
S="${WORKDIR}/QindaThemes-${QINDA_THEMES_COMMIT}"
LICENSE="GPL-3+"
SLOT="0"
KEYWORDS="~amd64"
RDEPEND="x11-themes/hicolor-icon-theme"
src_configure() {
    local mycmakeargs=(
        -DQINDA_THEMES_INSTALL_APPEARANCES=OFF
        -DQINDA_THEMES_INSTALL_ICONS=ON
    )
    cmake_src_configure
}
