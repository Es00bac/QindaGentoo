# Linux 7.3.1 for qinda-top

This recipe supplies kernel.org's stable Linux 7.3.1 through Portage while
Gentoo's 2026-10-30 repository still stops at 7.2.13. It is based on
`gentoo-kernel-7.2.13.ebuild`, with the upstream 7.3 base and complete 7.3.1
stable patch, Gentoo's 7.2.13 distribution patches, and its 7.2.10 Fedora
configuration. Kconfig updates the configuration for 7.3. Only amd64 is
keyworded. This is an optional kernel, not a desktop profile dependency.

The existing `kernel-build` and `kernel-install` eclasses retain distribution
kernel integration, initramfs generation, external-module headers, and boot
loader hooks. Existing kernel command lines and module settings remain host
configuration. On qinda-top these include `i8042.reset=1` and the RTL8852BE
ASPM/power-saving workarounds. The current kernel stays installed as a boot
fallback.

## CVE-2026-98432

The Linux kernel security team's [CVE record](https://git.kernel.org/pub/scm/linux/security/vulns.git/plain/cve/published/2026/CVE-2026-98432.mbox)
identifies upstream commit `e3f33b0a1d89d738e2b913dab519226eaf76e15b` as
the fix, first included in 7.3. Both `inet_sock_destruct()` in
`net/ipv4/af_inet.c` and `tcp_v4_reqsk_destructor()` in
`net/ipv4/tcp_ipv4.c` must free the options with `kfree_rcu()`. This is
already part of 7.3.1; no additional security patch is necessary. The old
6.18.48 fallback predates the fix (the 6.18 branch was fixed in 6.18.56).
Installing a new kernel does not patch the running kernel: rebooting into
the new version is required.

## Verification

The source and stable update are pinned by the Manifest. `USE=verify-sig`
also verifies kernel.org's signed checksums with the Portage-managed kernel
signing keys. `USE=test` with `FEATURES=test` runs Gentoo's QEMU boot test
before installation. The laptop's external v4l2loopback module must be
rebuilt against the new headers; `USE=dist-kernel` enables future automatic
rebuilds.

## qinda-top installation, 2026-10-30

The full Portage build and its QEMU boot test passed. All nine Gentoo patches
applied without modification. Installed packages are `gentoo-kernel-7.3.1`,
`virtual/dist-kernel-7.3.1`, `linux-firmware-20261019`, and
`v4l2loopback-0.15.4`. The kernel release is `7.3.1-gentoo-dist`.

Final verification checked the following:

- The EFI boot image matches the installed kernel image byte for byte.
- The Qinda menu and systemd-boot select 7.3.1 and retain the 6.18.48 entry.
- Twelve required modules have the new kernel's version magic, and the
  attached PCI/USB devices retain module coverage across 23 device entries.
- The existing RTL8852BE configuration is present in the new initramfs.
- Both CVE-2026-98432 fix sites are present. The stable update and all nine
  Gentoo patches leave those two files unchanged from the signed 7.3 base.

The installed image's SHA-256 is
`8beb3c595e7232c675cdc438026e8c8e2729733bc1e38a9d73a578ae16e8e7d3`.
The full receipts are in
`~/.local/state/kernel-upgrade-20261030/verification.json` on qinda-top,
with a copy under `~/.local/state/qinda-top-kernel-upgrade-20261030/` on qinda.
The original boot files are backed up on qinda-top at
`/var/lib/kernel-upgrade/20261030-7.3.1/boot-before.tar`.

The full debug build exceeded the initial 29 GiB of space available to
unprivileged processes. Its follow-up virtual package hit ENOSPC after the
kernel had installed. The completed build tree was cleaned and the remaining
packages installed successfully; approximately 27 GiB was free afterward.
Archive source evidence before installation: the eclass removes source files
that are not needed by the installed external-module build support.

`/usr/src/linux` now selects the new source-built kernel. The world atom is
the unpinned `sys-kernel/gentoo-kernel`, with package-scoped `~amd64` acceptance
for it and `virtual/dist-kernel`, so normal Portage updates can follow newer
upstream stable releases. Kernel source signature verification and automatic
external-module rebuilds are enabled.

`pkgcheck` completed with advisory notes for the single-provider virtual and
newer Python compatibility in the inherited eclass. This host uses Python
3.14. Native boot adoption remains pending: the running kernel at handoff is
6.18.48, and the security fix takes effect after rebooting into 7.3.1.

## Linux 7.4-rc2, 2026-11-11

The optional `gentoo-kernel-7.4_rc2` recipe is based on Gentoo's current
7.3.4 distribution recipe, with the 7.3.1 Gentoo patchset and Fedora 7.3.1
configuration updated by Kconfig for 7.4. It pins Torvalds's upstream commit
`7475ea8b58616b33c04afb976cf0fbaad9dd63fb` from the signed `v7.4-rc2` tag.
Only amd64 is keyworded. Existing kernel versions are retained.

Kernel.org's snapshot HTTP endpoint refused this environment's requests, so
the archive comes from Torvalds's official GitHub mirror at the exact commit.
`USE=verify-sig` verifies Linus's tag signature with Portage's kernel signing
keys. The verifier checks the commit object's hash against that signed tag
and reconstructs the Git tree hash from every extracted file, executable
mode and symlink before applying any patches. The archive is also pinned in
the Portage Manifest. The signature metadata was obtained using a shallow,
object-filtered fetch of the signed upstream tag.

Install `sys-kernel/qinda-top-kernel-config` before the laptop build to pin
its hardware and hotplug requirements without reducing broad distribution
support. The existing eclasses provide initramfs generation, external-module
rebuilds and kernel-install boot hooks. Installation verification is recorded below.

The Gentoo legacy-Bluetooth patch is rebased for the 7.4 conversion of
`hci_conn.flags` from a scalar to a bitmap array; its bit-operation argument
uses `conn->flags` instead of `&conn->flags`. The compatibility behavior is
unchanged. The other eight distribution patches apply unchanged.

The 7.4 RC replaces the old Binder configuration with Rust Binder, and folds
Kysona support into HID_PULSAR. The laptop fragment preserves these features
under their new names. Optional USE=rust declares the matching Rust sources,
Clang and bindgen build dependencies; it is enabled for qinda-top. Removed
upstream internal symbols are not forced back into the configuration.

The installed virtual is `virtual/dist-kernel-7.4.0_rc2-r1`, mapping to the
source package `gentoo-kernel-7.4_rc2`. The explicit `.0` is required because
linux-mod-r1 checks the full x.y.z prefix when validating external modules.
It matches the actual kernel release `7.4.0-rc2-gentoo-dist` and keeps automatic
external-module dependency tracking consistent without rebuilding the kernel.

## qinda-top installation, 2026-11-11

The source build, all 5,103 kernel modules, and Gentoo's QEMU boot smoke test
passed. Installed packages are `gentoo-kernel-7.4_rc2`,
`virtual/dist-kernel-7.4.0_rc2-r1`, `qinda-top-kernel-config-1.0.0-r1`, and
`v4l2loopback-0.15.4` rebuilt for `7.4.0-rc2-gentoo-dist`. The external module's
version metadata and dependency subslot match; the version-tracking warning
is resolved. Matching Rust 1.97.1 standard-library sources and bindgen 0.73.2
are installed through Portage for the RC's Rust drivers.

Final checks passed for all 142 pinned configuration requirements, all 136
previously resolvable device aliases, every one of the 172 previously loaded
modules, and all 5,103 expected kernel module files. Device-alias changes only
add an AMD audio provider; no previous provider was lost. The SEMICO keyboard's
USB and HID aliases resolve to built-in usbhid and hid_generic. All 16 firmware
files observed in use by the laptop and connected hardware are present.

The installed kernel image and EFI image match the built image's SHA-256:
`c9e0aaecad8aaa70fc43d59132807013d39c0bc6f7565c37f80eeec8b6e4e3c9`.
Both Qinda and systemd-boot default to the new kernel and retain 7.3.1 and
6.18.48 fallbacks. The generated initramfs includes AMD early microcode,
Barcelo graphics firmware, new-kernel modules, and the existing RTL8852BE
stability configuration. The i8042 reset command-line workaround is retained.

Verification receipts are saved on qinda-top under
`~/.local/state/kernel-upgrade-20261111/`. Native boot adoption is pending:
the running kernel remains 7.3.1 until the user restarts. The keyboard had
already recovered on 7.3.1 after a user-confirmed 30-second full unplug; that
recovery is not attributed to this upgrade.
