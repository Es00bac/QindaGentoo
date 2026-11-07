# Unattended VNC on the native QindaQt session

The Gentoo 26.04.3 recipe becomes -r1. 26.04.3 matches the installed KDE Gear, Frameworks 6.27
and Qt 6.11.1 set; ::gentoo 26.08.2 needs Qt 6.11.2 and would pull the held @world update.

QindaQt's RemoteDesktop portal asks for a click on every session and refuses persistence, so
stock krfb can never be reached unattended. One downstream patch,
files/krfb-26.04.3-qindaqt-direct.patch (krfb branch qindaqt-direct, commit 8e45ae1f5186, based on
upstream tag v26.04.3; local checkout qinda:~/work_SPaC3/krfb-qindaqt):

- framebuffers/pipewire: when the compositor grants zkde_screencast_unstable_v1, capture the real
  output with stream_output (output named by KRFB_OUTPUT, else the first); otherwise the
  unchanged portal path.
- events/fakeinput: new handler on org_kde_kwin_fake_input v6 (absolute pointer, buttons, wheel,
  keyboard_keysym). Used only while the framebuffer captures an output directly; else xdp/x11.
- org.kde.krfb.desktop: X-KDE-Wayland-Interfaces adds zkde_screencast_unstable_v1. This desktop
  entry is the grant; qindaqt-kwin gates both globals on it.
- KRFB_LISTEN_ADDRESS: bind one IPv4 address and disable the IPv6 listener.

Recipe changes: PATCHES, and plasma-wayland-protocols >= 1.21.0 (fake-input v6).
Requires kde-plasma/kpipewire (6.6.6.1 kept in this overlay for the same Qt hold).
Capture stops while the session is locked (compositor rule); the patch does not change that.

Original recipe SHA256: 3f7abc17af111435ade3e01b52926a9a56125c2b433f8cda480e52be491698a2
Original metadata.xml SHA256: b8ede0c6ea2edcde5e37aba3070e88783f93c41675eeaa65240c97f59748f439 (unchanged)
Patch SHA256: 9729480e69580365d98cbbedc4bd94d58079496abf6d63fbbf5b68104eccff80

Unmodified source: https://download.kde.org/stable/release-service/26.04.3/src/krfb-26.04.3.tar.xz

- Bytes: 1220572
- Existing Gentoo DIST row matched: True (patch dry-run applies cleanly to this archive)

Original copyright and licenses remain in recipe/source/patch. Optional host package: not in
profile packages or metadata/qinda-delivery; install explicitly as kde-apps/krfb::qindaqt.
