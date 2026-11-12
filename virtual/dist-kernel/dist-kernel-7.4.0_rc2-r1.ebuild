# Copyright 2021-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

DESCRIPTION="Virtual to depend on any Distribution Kernel"
SLOT="0/${PVR}"
KEYWORDS="~amd64"

# linux-mod-r1 checks the complete x.y.z prefix of the installed virtual.
# The source recipe uses upstream's two-component release-candidate name.
RDEPEND="~sys-kernel/gentoo-kernel-7.4_rc2"
