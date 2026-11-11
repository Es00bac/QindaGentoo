# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8
DESCRIPTION="Official Khronos Vulkan validation layers for Android application debugging"
HOMEPAGE="https://github.com/KhronosGroup/Vulkan-ValidationLayers"
SRC_URI="https://github.com/KhronosGroup/Vulkan-ValidationLayers/releases/download/vulkan-sdk-${PV}/android-binaries-${PV}.tar.gz"
S="${WORKDIR}"
LICENSE="Apache-2.0"
SLOT="0"
KEYWORDS="amd64 arm64"
RESTRICT="strip"
QA_PREBUILT="opt/android-validation-layers/*"

src_install() {
	insinto /opt/android-validation-layers
	doins -r android-binaries-*/.
}
