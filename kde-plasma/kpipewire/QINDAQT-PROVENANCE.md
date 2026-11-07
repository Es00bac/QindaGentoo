# Plasma 6.6.6 PipeWire library kept for krfb

Byte-exact copy of the Gentoo `kde-plasma/kpipewire-6.6.6.1` recipe, which ::gentoo dropped in
commit 17499874c6155584aed4f96f0d0cb32f5ac6a26e. It is retained so `kde-apps/krfb::qindaqt` can be
built against the installed Plasma 6.6.6 / Frameworks 6.27 / Qt 6.11.1 set. The ::gentoo successors
(6.7.5, 6.8.2) require Qt 6.11.2 and would pull the held @world update forward. When that update is
taken, ::gentoo's newer kpipewire supersedes this recipe; nothing here pins it.

Original recipe SHA256 (gentoo f7befbec2756483dff5fb46c95990eec8ef086e0):

- kde-plasma/kpipewire/kpipewire-6.6.6.1.ebuild: ea15e5557859a272bcf856ae7a2eb498ac5462e72fe3fafffcf362c5f3543c99 (unchanged)
- kde-plasma/kpipewire/metadata.xml: 19b75f329efeb13e68547ce3cb77842b85b562b13e9199aee7149437fa5dd8d9 (unchanged)

Unmodified source: https://download.kde.org/stable/plasma/6.6.6/kpipewire-6.6.6.1.tar.xz

- Bytes: 153848
- SHA256: c357ffb467301b650ee77ff670da33a97a4e203557d2f8790e40449a2173ecd8
- Existing Gentoo DIST row matched: True

Original copyright and licenses remain in recipe and source.
