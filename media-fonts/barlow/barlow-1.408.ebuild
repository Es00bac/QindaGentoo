# Copyright 2026 QindaQt contributors
# Distributed under the terms of the GNU General Public License v2

EAPI=8
inherit font

DESCRIPTION="Barlow, a slightly rounded low-contrast grotesk (normal, semi condensed, condensed)"
HOMEPAGE="https://github.com/jpt/barlow"
SRC_URI="https://github.com/jpt/barlow/archive/refs/tags/v${PV}.tar.gz -> ${P}.tar.gz"
S="${WORKDIR}/${P}"

LICENSE="OFL-1.1"
SLOT="0"
KEYWORDS="~amd64"

# AGENT-NOTE: the QindaQt Qind Qompany set (ADR-0455) uses Barlow as its
# signage face for the tape clock, workspace rungs and chapter card, and falls
# back to the theme family when it is missing. gui-wm/qindaqt-desktop pulls
# this in so the signage renders the same on every host.
FONT_S="${S}/fonts/ttf"
FONT_SUFFIX="ttf"
DOCS=( AUTHORS.txt CONTRIBUTORS.txt README.md )
