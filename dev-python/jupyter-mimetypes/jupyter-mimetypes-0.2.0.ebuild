# Copyright 2026 QindaQt contributors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

DISTUTILS_USE_PEP517=hatchling
PYTHON_COMPAT=( python3_{12..14} )

inherit distutils-r1 optfeature pypi

DESCRIPTION="Serialize and deserialize Python objects across Jupyter kernels by MIME type"
HOMEPAGE="
	https://github.com/datalayer/jupyter-mimetypes
	https://pypi.org/project/jupyter-mimetypes/
"
# PyPI publishes only a wheel and upstream has no release tag for 0.2.0.
SRC_URI="$(pypi_wheel_url)"
S=${WORKDIR}

LICENSE="BSD"
SLOT="0"
KEYWORDS="~amd64"
RESTRICT="test"

# pyarrow is imported lazily, only to move pandas DataFrames; the pickle
# path that google-colab-cli relies on needs nothing beyond the stdlib.
RDEPEND="dev-python/typing-extensions[${PYTHON_USEDEP}]"

src_unpack() {
	if [[ ${PKGBUMPING} == ${PVR} ]]; then
		unzip "${DISTDIR}/${A}" || die
	fi
}

python_compile() {
	distutils_wheel_install "${BUILD_DIR}/install" \
		"${DISTDIR}/${A}"
}

pkg_postinst() {
	optfeature "pandas DataFrame transfer" "dev-python/pandas dev-python/pyarrow"
}
