# Copyright 2026 QindaQt contributors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

# AGENT-NOTE: Versilian Studios' VSCO 2 Community Edition orchestral samples
# (SFZ + FLAC/WAV), CC0. The in-house game score renderer (QindaQt Origin,
# tools/score) reads SFZ files from /usr/share/sounds/vsco2-ce, so the
# tree is installed as upstream lays it out. The tag is 1.1.0.
DESCRIPTION="VSCO 2 Community Edition: CC0 orchestral sample library (SFZ)"
HOMEPAGE="https://github.com/sgossner/VSCO-2-CE"
SRC_URI="https://github.com/sgossner/VSCO-2-CE/archive/refs/tags/${PV}.tar.gz -> ${P}.tar.gz"
S="${WORKDIR}/VSCO-2-CE-${PV}"

LICENSE="CC0-1.0"
SLOT="0"
KEYWORDS="~amd64"
# Samples: nothing to strip or scan; the archive is 2.3 GB, do not mirror it.
RESTRICT="mirror strip binchecks"

src_install() {
	local dest=/usr/share/sounds/vsco2-ce
	dodir "${dest%/*}"
	rm -rf "${S}/.git" "${S}/.gitignore" "${S}/.gitattributes" || die
	# A move, not doins -r: upstream is 2.3 GB.
	mv "${S}" "${ED}${dest}" || die
}
