# Installing QindaQt on Gentoo

This installs the QindaQt desktop on a Gentoo system straight from this
repository. Everything is built from source by Portage: `::gentoo` plus this
overlay (repository name `qindaqt`) are the only repositories involved, and the
overlay's source archives come from public GitHub commits whose hashes are pinned
in the Manifests.

## Requirements

- amd64, with a **systemd** stage3. The desktop session, SDDM integration and
  login keyring all assume systemd, so OpenRC systems are not supported. Any
  Gentoo 23.0 systemd stage3 will do; the QindaQt profile inherits
  `default/linux/amd64/23.0/desktop/systemd`.
- A stable `ACCEPT_KEYWORDS="amd64"` system. The overlay's profile accepts `~amd64`
  only for the overlay's own packages and a few carried Plasma 6.6.6 pieces; do
  not set `~amd64` globally.
- Time and disk. The plan is several hundred packages, including Qt 6,
  QtWebEngine and LibreOffice, and about 8 GB of source downloads.

## 1. Add the overlay

```sh
emerge --ask app-eselect/eselect-repository dev-vcs/git
eselect repository add qindaqt git https://github.com/Es00bac/QindaGentoo.git
emaint sync -r qindaqt
```

## 2. Select the profile

```sh
eselect profile list | grep qindaqt
eselect profile set qindaqt:qindaqt/systemd
```

The profile sets the desktop's USE flags, accepts `~amd64` for the overlay's
packages and defines the `@profile` package set (the desktop, the default
applications and their services).

## 3. Accept the licenses

Portage reads per-package license grants only from `/etc/portage`, never from a
profile, so these two have to be granted by you. The rest of the desktop is free
software and needs nothing beyond the default `ACCEPT_LICENSE`.

```sh
# /etc/portage/package.license/qindaqt
x11-themes/qinda-seven all-rights-reserved
app-office/obsidian Obsidian-EULA
```

`qinda-seven` is the appearance pack, whose artwork has no published license grant;
Obsidian is proprietary. The texts are in
`/var/db/repos/gentoo/licenses/` (`all-rights-reserved`, `Obsidian-EULA`); read them
and the packages' `LICENSE` lines before accepting. If you would rather not accept
one of them, install the packages you do want by name instead of `@profile` in
step 5.

## 4. Optional: the Gentoo binary host

Gentoo's own binary packages shorten the build of the `::gentoo` part of the plan
(never the overlay's packages, which are always built here). They need a CPU with
x86-64-v3 (AVX2) and Portage's signature keys; see the Gentoo wiki's "Binary package
guide" for `getuto`. Then:

```sh
# /etc/portage/binrepos.conf
[gentoobinhost]
priority = 9999
sync-uri = https://distfiles.gentoo.org/releases/amd64/binpackages/23.0/x86-64-v3/
```

```sh
emerge --ask --verbose --getbinpkg @profile
```

The QindaQt profile's USE flags differ from Gentoo's default desktop profile, so
Portage still compiles every package whose flags do not match a binary package.
Without the binary host, drop `--getbinpkg`.

## 5. Install

`dev-libs/qindatk` has an optional preview feature (`USE=qindaqt`) that needs the
desktop's libraries at build time, and the desktop needs QindaTK, so a first
install has a dependency cycle that Portage reports as "circular dependencies".
Break it once by building QindaTK without the option, then rebuild it afterwards:

```sh
echo 'dev-libs/qindatk -qindaqt' > /etc/portage/package.use/qindaqt-bootstrap
emerge --ask --verbose @profile

rm /etc/portage/package.use/qindaqt-bootstrap
emerge --ask --oneshot dev-libs/qindatk
```

`@profile` contains the desktop (`gui-wm/qindaqt-desktop`), the compositor
(`gui-wm/qindaqt-kwin`), QindaOffice, the terminal, system monitor, removable-media
and printing components, dictation, SDDM, NetworkManager, PipeWire and the other
packages listed in `profiles/qindaqt/systemd/packages`. To install only the desktop
and what it needs, emerge `gui-wm/qindaqt-desktop` instead (SDDM and the other
`@profile` members are then left out), with the same bootstrap step.

Packages pinned to the Plasma 6.6.6 line (`kde-plasma/kwayland`,
`kde-plasma/layer-shell-qt`) and to `x11-libs/qtermwidget-2.4*` are carried in the
overlay because the desktop is built and tested against exactly those versions;
a later `emerge --update` keeps them there.

If Portage ever says a file "cannot be fetched" and prints a recipe for cutting an
archive by hand, that package still expects a privately prepared source archive.
That is an overlay bug; please report it.

## Optional extras (not part of `@profile`)

Two packages in this overlay are deliberately left out of the default set because
they cannot be installed from public sources alone. Install them by name if you can
supply what they need.

- `sys-boot/qinda-boot` is the themed rEFInd boot menu and Plymouth splash. Its
  artwork is reserved, so it needs the license grant
  `sys-boot/qinda-boot all-rights-reserved` in `/etc/portage/package.license/qindaqt`
  and its recipe is fetch-restricted. Portage prints the GitHub archive URL
  (`https://github.com/Es00bac/QindaBoot/archive/<commit>.tar.gz`) and the file name
  to save it under in `DISTDIR`; download it there, then re-run `emerge`. Afterwards
  `emerge --config sys-boot/qinda-boot` deploys rEFInd and the generated boot entries
  to `$ESP/EFI/qinda`, so read the package notes before running it.
- `www-client/qindafox-bin` is the prebuilt QindaFox browser. Its archive is built from
  `QindaQt_Apps` with `tools/package-gentoo-bin` and is not hosted publicly, so it is
  installable only if you build that archive yourself and place it in `DISTDIR`.

## 6. Log in

Enable the display manager and the network manager the desktop's Network settings
talk to, then reboot or start SDDM:

```sh
systemctl enable sddm.service
systemctl enable NetworkManager.service   # stop whichever network service you used before
systemctl start sddm.service
```

Choose the session **QindaQt (Wayland)** on the SDDM login screen
(`/usr/share/wayland-sessions/qindaqt.desktop`). The profile builds SDDM with its
`qindaqt` USE flag, so a password login through SDDM's PAM stack unlocks the QindaQt
keyring.

## Keeping up to date

```sh
emaint sync -r qindaqt
emerge --ask --update --deep --newuse @world
```

Revisions are cumulative: an older ebuild and its Manifest line are never rewritten,
so a pinned older version stays installable.
