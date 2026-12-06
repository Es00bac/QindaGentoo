# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

# Carried from ::gentoo, where 6.6.6 has been removed (only 6.7.x and 6.8.x remain).
# QindaQt's desktop is built and tested against the Plasma 6.6.6 line and pins
# =kde-plasma/layer-shell-qt-6.6.6*, so the unmodified Gentoo ebuild is kept here. Only KEYWORDS
# changed: the overlay profile accepts ~amd64 for this exact version.

EAPI=8

KFMIN=6.22.0
QTMIN=6.10.1
inherit ecm plasma.kde.org

DESCRIPTION="Qt component to allow applications make use of Wayland wl-layer-shell protocol"

LICENSE="LGPL-3+"
SLOT="6"
KEYWORDS="~amd64"
IUSE=""

# slot op: various private QtWaylandClient headers
RDEPEND="
	>=dev-libs/wayland-1.15
	>=dev-qt/qtbase-${QTMIN}:6=[gui,wayland]
	>=dev-qt/qtdeclarative-${QTMIN}:6
	x11-libs/libxkbcommon
"
DEPEND="${RDEPEND}
	dev-libs/wayland-protocols
"
BDEPEND="
	dev-util/wayland-scanner
	virtual/pkgconfig
"
