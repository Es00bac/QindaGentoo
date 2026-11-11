# qinda-top distribution-kernel configuration

Optional hardware requirements for the Lenovo IdeaPad Slim 3 15ABR8 (DMI 82XM).
Install on qinda-top before building a distribution kernel. The kernel-build
eclass merges /etc/kernel/config.d/90-qinda-top.config after the distribution
configuration; Kconfig then resolves dependencies and renamed options.

The fragment preserves the running 7.3.1 kernel's choices for boot-critical
storage, USB/HID, devtmpfs, firmware loading, PCI hotplug, USB-C/DisplayPort,
AMD graphics and power management, Realtek Wi-Fi/Bluetooth/card reader,
I2C input, camera, audio, laptop controls, and common external devices.
It does not trim the broad distribution-driver configuration. Existing kernel
command lines, udev rules, module options and user settings remain host config.
