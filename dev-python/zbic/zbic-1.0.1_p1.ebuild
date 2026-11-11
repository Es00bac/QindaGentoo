# Copyright 2026 QindaQt contributors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

DISTUTILS_EXT=1
DISTUTILS_USE_PEP517=setuptools
PYTHON_COMPAT=( python3_{12..14} )
PYPI_PV=1.0.1.post1

inherit distutils-r1 pypi

DESCRIPTION="ZBIC decompressor for Nintendo Switch program modules"
HOMEPAGE="https://github.com/kinnay/zbic https://pypi.org/project/zbic/"
LICENSE="GPL-2"
SLOT="0"
KEYWORDS="~amd64"
