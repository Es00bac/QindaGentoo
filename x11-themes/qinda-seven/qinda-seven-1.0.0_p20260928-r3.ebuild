# Copyright 2026 QindaQt contributors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit cmake

DESCRIPTION="Seven QindaQt themes with paired decorations and KDE color schemes"
HOMEPAGE="https://github.com/Es00bac/QindaQt"
# AGENT-CONTRACT: this is one exact, committed QindaThemes source; never package an
# uncommitted working tree.
# r3: the same commit as r2, fetched from the public GitHub archive instead of a file://
# git-r3 checkout that exists only on the desktop. The license below is unchanged.
QINDA_THEMES_COMMIT="7387de435541c29db07a455fb045ab1c8946a953"
SRC_URI="https://github.com/Es00bac/QindaThemes/archive/${QINDA_THEMES_COMMIT}.tar.gz -> ${PF}.gh.tar.gz"
S="${WORKDIR}/QindaThemes-${QINDA_THEMES_COMMIT}"

# The source pack has no license grant. Do not assign one on the artist's behalf.
LICENSE="all-rights-reserved"
SLOT="0"
KEYWORDS="~amd64"

RDEPEND=">=gui-wm/qindaqt-desktop-0.1.0_pre20260921
	x11-themes/qinda-icons"

# AGENT-GUARD: x11-themes/qinda-icons owns the icon families; installing them
# here too makes the two packages collide.
src_configure() {
	local mycmakeargs=(
		-DQINDA_THEMES_INSTALL_APPEARANCES=ON
		-DQINDA_THEMES_INSTALL_ICONS=OFF
	)
	cmake_src_configure
}
