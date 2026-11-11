# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8
DOTNET_PKG_COMPAT="10.0"
NUGETS="
	microsoft.netcore.app.runtime.linux-bionic-arm64@${PV}
	microsoft.netcore.app.runtime.nativeaot.linux-bionic-arm64@${PV}
	microsoft.netcore.app.host.linux-bionic-arm64@${PV}
"
inherit dotnet-pkg-base

DESCRIPTION="Android Bionic ARM64 runtime packs for .NET native compilation"
HOMEPAGE="https://github.com/dotnet/runtime"
SRC_URI="${NUGET_URIS}"
S="${WORKDIR}"
LICENSE="MIT"
SLOT="${PV}"
KEYWORDS="amd64 arm64"

src_unpack() { :; }

src_install() {
	local nuget
	for nuget in ${NUGETS}; do
		nuget_donuget "${DISTDIR}/${nuget/@/.}.nupkg"
	done
}
