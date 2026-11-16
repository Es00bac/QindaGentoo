# SPDX-License-Identifier: GPL-2.0-only
# Copyright 2026 QindaQt contributors
EAPI=8
PYTHON_COMPAT=( python3_{12..14} )
inherit cmake git-r3 optfeature python-single-r1 xdg

DESCRIPTION="Native QindaTK Gecko browser with tablet controls and Qinda integration"
HOMEPAGE="https://github.com/Es00bac/QindaQt"
EGIT_REPO_URI="file:///home/cabewse/git/QindaWeb.git"
# Owner-requested development snapshot; known qualification gaps are recorded
# in docs/coordination.md. Keep the qualified 0.3 r6 recipe available.
EGIT_BRANCH="wip/daily-driver-next"
EGIT_COMMIT="b4024c65d6bea9760fd8041669d402997cb01a13"

LICENSE="GPL-3+ LGPL-2+ MIT"
SLOT="0"
KEYWORDS="~amd64"
IUSE="test"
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
	>=dev-libs/qindatk-0.1.0-r25:0/18[qindaqt,widgets]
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
	elog "Container tabs and splits use the installed public QindaQt SDK."
	elog "Physical pen/touch, IME and other production qualification remain open."
	# AdGuard is the owner's system-wide blocker. This package never edits its
	# configuration, installs its certificate or enables its service.
	optfeature "system-wide ad and tracker filtering (start and configure it yourself)" \
		net-misc/adguard-cli-bin
}
