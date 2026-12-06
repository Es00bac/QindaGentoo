# Copyright 2026 QindaTK contributors
# SPDX-License-Identifier: GPL-2.0-only
EAPI=8

inherit multilib

DESCRIPTION="Native raster viewport and document-coordinate stylus input for QindaTK"
HOMEPAGE="https://github.com/Es00bac/QindaTK"
# -r1: the same QindaTK commit as 0.1.0, fetched from the public GitHub archive instead of
# a file:// git-r3 checkout that exists only on the developers' machines. The unpacked tree
# is identical to the hub's; only modules/QindaTK/Raster, its tests and docs/raster.md are used.
QINDATK_COMMIT="2f88e364aa63f0004ce21f2bac48f65a717b848c"
SRC_URI="https://github.com/Es00bac/QindaTK/archive/${QINDATK_COMMIT}.tar.gz -> ${PF}.gh.tar.gz"
S="${WORKDIR}/QindaTK-${QINDATK_COMMIT}"
LICENSE="LGPL-3+"
SLOT="0"
KEYWORDS="~amd64"
IUSE="test"
RESTRICT="!test? ( test )"
RDEPEND=">=dev-libs/qindatk-0.1.0"
DEPEND="${RDEPEND}"
BDEPEND="test? ( dev-qt/qtdeclarative:6 )"

src_test() {
    QT_QPA_PLATFORM=offscreen QT_QUICK_BACKEND=software \
        /usr/$(get_libdir)/qt6/bin/qmltestrunner -input tests/raster -import modules \
        || die "Raster view tests failed"
}

src_install() {
    insinto "/usr/$(get_libdir)/qt6/qml/QindaTK/Raster"
    doins modules/QindaTK/Raster/{qmldir,*.qml}
    dodoc docs/raster.md
}
