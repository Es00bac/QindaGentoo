# Copyright 2026 QindaSDR contributors
# Distributed under the terms of the GNU General Public License v2
EAPI=8

DESCRIPTION="Official ESP-SDR ESP32-S3 raw I/Q receiver firmware"
HOMEPAGE="https://github.com/ESPARGOS/esp-sdr"
SRC_URI="${PF}.tar.xz"
S="${WORKDIR}/${P}"
LICENSE="GPL-3"
SLOT="0"
KEYWORDS="~amd64"
RESTRICT="fetch"

# Official workflow 42597022429, artifact 13664192025; archive SHA256
# fe76650fa2c5266dd89cb569fdf73c0eefcfaa31b0ebff918f34f2caec1a1ffd.
# Firmware commit a8eaac1758d7567be9d6e82698f36f025573cb62.
# ESP-IDF commit 25fe69f946311abdaf9ad56591f25fedbc20ac98.
# This package preserves the upstream binary bytes and their per-part hashes.
pkg_nofetch() {
	einfo "Fetch the immutable official firmware bundle from qinda with qinda-sync."
}
src_install() {
	insinto /usr/share/qindasdr/firmware/esp-sdr
	doins manifest.json build-info.json PROVENANCE.json flash_args flash_command.txt
	doins -r esp32s3
	dodoc LICENSE README.md
}
pkg_postinst() {
	elog "ESP-SDR images: /usr/share/qindasdr/firmware/esp-sdr."
	elog "ESP32-S3 boards with at least 2 MB flash; native USB recommended."
	elog "Installing never flashes a device. Preserve and verify the existing flash first."
}
