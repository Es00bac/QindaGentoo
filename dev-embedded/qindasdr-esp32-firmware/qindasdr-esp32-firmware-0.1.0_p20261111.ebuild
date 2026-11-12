# Copyright 2026 QindaSDR contributors
# Distributed under the terms of the GNU General Public License v2
EAPI=8
inherit ninja-utils toolchain-funcs

DESCRIPTION="Passive ESP32-S3 Wi-Fi and Bluetooth Remote ID receiver for QindaSDR"
HOMEPAGE="https://github.com/Es00bac/QindaGentoo"
QINDASDR_COMMIT="70394ab7221acd3309187337a2e0bb55c49b3c18"
ODID_COMMIT="849c03adbe0cdd68997a462fafab397edcfe53f3"
SRC_URI="${PF}.tar.xz"
S="${WORKDIR}/QindaSDR-firmware-${PV}"
LICENSE="LGPL-3+ Apache-2.0"
SLOT="0"
KEYWORDS="~amd64"
IUSE="test"
RESTRICT="fetch !test? ( test )"
BDEPEND="=dev-embedded/esp-idf-5.5.6 dev-build/cmake ${NINJA_DEPEND}"

pkg_nofetch() {
    einfo "Fetch the immutable firmware source archive from qinda with qinda-sync."
    einfo "QindaSDR ${QINDASDR_COMMIT}; OpenDroneID ${ODID_COMMIT}."
}
src_prepare() {
    default
    cd "${S}/vendor/opendroneid" || die
    eapply "${S}/firmware/patches/opendroneid-esp32-format.patch"
}
src_configure() {
    # Host -march/-mtune flags are inapplicable to the ESP32 cross compiler.
    # MAKEOPTS is deliberately inherited without modification.
    unset CFLAGS CXXFLAGS CPPFLAGS LDFLAGS
    export IDF_PATH=/usr/share/esp-idf IDF_PYTHON_ENV_PATH= IDF_COMPONENT_MANAGER=0
    export ODID_SOURCE_DIR="${S}/vendor/opendroneid/libopendroneid"
    export PATH="/opt/xtensa-esp-elf/bin:${PATH}"
    cmake -S "${S}/firmware" -B "${S}/build" -G Ninja -DIDF_TARGET=esp32s3 || die
}
src_compile() {
    eninja -C "${S}/build"
}
src_test() {
    "$(tc-getCC)" -DODID_DISABLE_PRINTF -I"${S}/firmware/main" -I"${ODID_SOURCE_DIR}" \
        "${S}/firmware/tests/frames_test.c" "${S}/firmware/main/rid_frames.c" \
        "${ODID_SOURCE_DIR}/opendroneid.c" "${ODID_SOURCE_DIR}/wifi.c" \
        -lm -o "${T}/frames-test" || die
    "${T}/frames-test" || die
}
src_install() {
    local base=/usr/share/qindasdr/firmware/esp32s3
    insinto "${base}"
    doins build/qindasdr_receiver.bin build/flash_args build/flasher_args.json
    insinto "${base}/bootloader"
    doins build/bootloader/bootloader.bin
    insinto "${base}/partition_table"
    doins build/partition_table/partition-table.bin
    cd "${ED}${base}" || die
    sha256sum qindasdr_receiver.bin bootloader/bootloader.bin partition_table/partition-table.bin > SHA256SUMS || die
    dodoc "${S}/firmware/README.md"
    newdoc "${S}/LICENSE" LICENSE.QindaSDR
    newdoc "${S}/vendor/opendroneid/LICENSE" LICENSE.OpenDroneID
}
pkg_postinst() {
    elog "Firmware for ESP32-S3 with 16 MB flash is in /usr/share/qindasdr/firmware/esp32s3."
    elog "Installation does not flash a device. Verify a full flash backup before replacement."
    elog "The native USB console reports live IDs to QindaSDR's Drone IDs tab."
}
