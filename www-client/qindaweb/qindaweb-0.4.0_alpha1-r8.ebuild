# SPDX-License-Identifier: GPL-2.0-only
# Copyright 2026 QindaQt contributors
EAPI=8
PYTHON_COMPAT=( python3_{12..14} )
inherit cmake optfeature python-single-r1 xdg

DESCRIPTION="Native QindaTK Gecko browser with tablet controls and Qinda integration"
HOMEPAGE="https://github.com/Es00bac/QindaQt"
# r7: 63 audited bug fixes (owned GTK file-upload dialog & modal adoption,
# stuck Alt/modifier repair on focus loss & agent input, reload/teardown crash
# & orphan-process fixes, Ctrl+Shift+H / Bare mode & shortcut recording fixes,
# queued handoff dialog, downloads/places/logins/site/protection hardening,
# and headless --help/--version). Retains r6 native AltGr and all r1-r6 work.
# Routine test binaries are enabled by default; FEATURES=test runs them.
# r8: QindaWeb from the public GitHub archive (branch feature/daily-driver) instead of a
# file:// git-r3 checkout that exists only on the developers' machines.
# The public history was rewritten to remove personal data, so the commit differs from
# the hub's 2e0264b7cffa while the code is the same: the unpacked trees differ only in recorded
# evidence files under docs/ and sample ebuilds under packaging/. Nothing in the build
# reads Git metadata.
QINDAWEB_COMMIT="4019c50b5abd984785a693a3132c1e7e47087203"
SRC_URI="https://github.com/Es00bac/QindaWeb/archive/${QINDAWEB_COMMIT}.tar.gz -> ${PF}.gh.tar.gz"
S="${WORKDIR}/QindaWeb-${QINDAWEB_COMMIT}"

LICENSE="GPL-3+ LGPL-2+ MIT"
SLOT="0"
KEYWORDS="~amd64"
IUSE="+test"
REQUIRED_USE="${PYTHON_REQUIRED_USE}"
RESTRICT="!test? ( test )"

# Public native SDKs only.
# Engine pin: the bridge (data/bridge/*.sys.mjs) and the launcher are qualified
# against qindafox-bin 155.0.1 only; unknown engine versions run Degraded.
# The browser launches /opt/qindafox/firefox first, so stock firefox is not an
# accepted alternative here. Moving QindaFox to the ESR base is a pending owner
# decision; when it is taken, change this atom after the engine harness (P2)
# qualifies the new runtime. Any -rN of 155.0.1 satisfies the pin.
#
# dev-python/adblock serves only the built-in request interceptor
# (data/blocker_worker.py). REMOVE it, with the interceptor, in work package F6.
RDEPEND="
	${PYTHON_DEPS}
	$(python_gen_cond_dep '
		>=dev-python/adblock-0.6.0-r1[${PYTHON_USEDEP}]
	')
	>=dev-libs/qindatk-0.1.0-r26:0/18[qindaqt,widgets]
	dev-libs/wayland
	x11-libs/libxkbcommon
	>=dev-qt/qtbase-6.11:6=[dbus,gui,network,opengl,ssl,wayland,widgets]
	>=dev-qt/qtdeclarative-6.11:6=
	=dev-qt/qtwayland-6.11.1-r8:6=[qml]
	>=dev-qt/qtwebsockets-6.11:6=
	>=gui-wm/qindaqt-desktop-0.1.0_pre20261002-r56:=
	kde-plasma/kwayland:6
	sys-apps/bubblewrap
	sys-apps/dbus
	sys-auth/polkit
	=www-client/qindafox-bin-155.0.1*
"
DEPEND="${RDEPEND}"
BDEPEND="app-alternatives/ninja dev-util/wayland-scanner virtual/pkgconfig"

src_configure() {
	local mycmakeargs=(
		-DBUILD_TESTING=$(usex test)
		-DQINDAWEB_PYTHON="${PYTHON}"
		-DPython3_EXECUTABLE="${PYTHON}"
		-DQINDAWEB_REQUIRE_DESKTOP_SDK=ON
	)
	cmake_src_configure
}

src_test() {
	local test_tmp
	test_tmp=$(mktemp -d /tmp/qindaweb-test.XXXXXX) || die
	addwrite "${test_tmp}"
	TMPDIR="${test_tmp}" XDG_RUNTIME_DIR="${test_tmp}" \
		QT_QPA_PLATFORM=offscreen QT_QUICK_BACKEND=software cmake_src_test
	rm -rf "${test_tmp}" || die
}

src_install() {
	cmake_src_install

	# The launcher refuses a bridge module directory that group or others can
	# write, so fail the merge rather than ship one.
	local bridge="${ED}/usr/share/qindaweb/bridge"
	[[ -f ${bridge}/Bridge.sys.mjs ]] || die "engine bridge modules were not installed"
	if [[ -n $(find "${bridge}" -perm /022 -not -type l -printf x -quit) ]]; then
		die "bridge modules must not be group- or world-writable"
	fi
}

pkg_postinst() {
	xdg_pkg_postinst
	elog "QindaWeb drives www-client/qindafox-bin 155.0.1 through the engine bridge."
	elog "Close all QindaWeb windows and reopen to load this version."
	elog "Ctrl+Shift+N opens a private window; Ctrl+O opens a file; F11 toggles fullscreen."
	elog "Container tabs, splits and detached DevTools use the public QindaQt SDK."
	elog "Browser UI fonts follow QindaQt font settings and accessibility text scaling."
	elog "Downloads can ask for a native save destination; bookmarks support tags and keywords."
	elog "Agent typing supports native AltGr levels; dead-key composition and IME remain open."
	elog "The optional page assistant stays off until its endpoint and model are configured."
	elog "Physical pen/touch, IME and other production qualification remain open."
	# AdGuard is the owner's system-wide blocker. This package never edits its
	# configuration, installs its certificate or enables its service.
	optfeature "system-wide ad and tracker filtering (start and configure it yourself)" \
		net-misc/adguard-cli-bin
}
