# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

DESCRIPTION="Distribution kernel hardware requirements for qinda-top (Lenovo 82XM)"
HOMEPAGE="https://www.kernel.org/"
S=${WORKDIR}
LICENSE="GPL-2"
SLOT="0"
KEYWORDS="~amd64"

RDEPEND="
	sys-kernel/linux-firmware
	virtual/udev
	sys-kernel/installkernel[dracut,systemd-boot]
"

src_install() {
	insinto /etc/kernel/config.d
	doins "${FILESDIR}/90-qinda-top.config"
}
