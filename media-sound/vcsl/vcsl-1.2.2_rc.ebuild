# Copyright 2026 QindaQt contributors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

# AGENT-NOTE: Versilian Community Sample Library (percussion, idiophones, odd
# instruments), CC0. The game score renderer (tools/score) reads it from
# /usr/share/sounds/vcsl. Upstream tag v1.2.2-RC.
MY_PV="${PV/_rc/-RC}"

DESCRIPTION="Versilian Community Sample Library: CC0 percussion and world-instrument samples"
HOMEPAGE="https://github.com/sgossner/VCSL"
SRC_URI="https://github.com/sgossner/VCSL/archive/refs/tags/v${MY_PV}.tar.gz -> ${P}.tar.gz"
S="${WORKDIR}/VCSL-${MY_PV}"

LICENSE="CC0-1.0"
SLOT="0"
KEYWORDS="~amd64"
RESTRICT="mirror strip binchecks"

src_install() {
	local dest=/usr/share/sounds/vcsl
	dodir "${dest%/*}"
	rm -rf "${S}/.git" "${S}/.gitignore" "${S}/.gitattributes" || die
	mv "${S}" "${ED}${dest}" || die
}
