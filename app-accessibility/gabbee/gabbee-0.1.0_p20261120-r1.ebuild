# Copyright 2026 QindaQt contributors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

DISTUTILS_USE_PEP517=setuptools
PYTHON_COMPAT=( python3_{12..14} )
DISTUTILS_SINGLE_IMPL=1

inherit desktop distutils-r1 optfeature xdg

DESCRIPTION="Push-to-talk dictation, QindaQt Voice1, and bounded desktop recovery"
HOMEPAGE="https://github.com/Es00bac/gabbee"
# 0.1.0_p20261120: the optional voice assistant (src/gabbee/assistant). With
# GABBEE_ASSISTANT=1 the command shortcut understands ordinary phrasing through
# the signed-in Codex CLI (dev-util/codex-bin, found on PATH at run time, not a
# dependency) or the Claude API (dev-python/anthropic from ::guru, an optfeature
# because this overlay's only master is ::gentoo). Off by default. Pairs with
# desktop r58, whose WindowManagement1 has DescribeScene and rename-tab
# (ADR-0462); against an older desktop it degrades to "this window" commands.
# Carries everything in p20261002-r9 (shortcut Session recovery, 6c50876).
# AGENT-GUARD: this is an immutable pin. Bump the package version with it.
# p20261120-r1: the same gabbee commit, fetched from the public GitHub archive instead of
# file:// git-r3 checkouts that exist only on the developers' machines. The build does not
# read Git metadata (static version, no setuptools-scm).
GABBEE_COMMIT="2701fd4997a6b29083d2fe5c46cec51eecc23965"
SRC_URI="https://github.com/Es00bac/gabbee/archive/${GABBEE_COMMIT}.tar.gz -> ${PF}.gh.tar.gz"
S="${WORKDIR}/gabbee-${GABBEE_COMMIT}"

LICENSE="GPL-3+"
SLOT="0"
KEYWORDS="~amd64"
IUSE="+qindaqt +ibus sound +whisper"
# AGENT-GUARD: physical QindaQt login may choose offline speech before the
# keyring unlocks. Voice1 eagerly constructs that provider on activation.
REQUIRED_USE="qindaqt? ( whisper )"

RDEPEND="
	${PYTHON_DEPS}
	$(python_gen_cond_dep '
		dev-python/pyqt6[dbus,gui,network,widgets,${PYTHON_USEDEP}]
		dev-python/python-dotenv[${PYTHON_USEDEP}]
		dev-python/requests[${PYTHON_USEDEP}]
		dev-python/websockets[${PYTHON_USEDEP}]
		>=dev-python/secretstorage-3.3[${PYTHON_USEDEP}]
		>=dev-python/jeepney-0.9[${PYTHON_USEDEP}]
		dev-python/dbus-python[${PYTHON_USEDEP}]
		dev-python/pygobject[${PYTHON_USEDEP}]
	')
	app-accessibility/at-spi2-core[introspection]
	media-video/pipewire[extra]
	gui-apps/wl-clipboard
	ibus? ( app-i18n/ibus[introspection] )
	qindaqt? (
		net-misc/openssh
		sys-apps/systemd
	)
	sound? ( media-libs/libcanberra )
	whisper? (
		dev-python/faster-whisper[${PYTHON_SINGLE_USEDEP}]
		app-accessibility/faster-whisper-models
	)
"
BDEPEND="test? ( ${RDEPEND} )"

distutils_enable_tests pytest

python_test() {
	local -x DBUS_SESSION_BUS_ADDRESS="unix:path=/nonexistent"
	local -x QT_QPA_PLATFORM=offscreen
	epytest
}

src_install() {
	distutils-r1_src_install

	newicon -s 256 gabbee.png gabbee.png
	if use ibus; then
		insinto /usr/share/ibus/component
		doins share/ibus/component/gabbee.xml
	fi
	domenu share/applications/gabbee-bar.desktop

	if use qindaqt; then
		insinto /usr/share/dbus-1/services
		doins share/dbus-1/services/org.qindaqt.Voice1.service

		# AGENT-CONTRACT: install recovery as a desktop facility for every user,
		# rather than relying on one account's ~/.config setup script. The timer
		# is statically enabled; the watchdog itself proves a physical QindaQt
		# session before it activates or restarts anything.
		insinto /usr/lib/systemd/user
		doins "${FILESDIR}"/gabbee-voice-watchdog.service
		doins share/systemd/user/gabbee-voice-watchdog.timer
		dodir /usr/lib/systemd/user/timers.target.wants
		dosym ../gabbee-voice-watchdog.timer \
			/usr/lib/systemd/user/timers.target.wants/gabbee-voice-watchdog.timer

		local unit
		for unit in xdg-desktop-portal.service; do
			insinto "/usr/lib/systemd/user/${unit}.d"
			doins "share/systemd/user/${unit}.d/90-gabbee-physical-session.conf"
		done
	fi

	dodoc README.md HANDOFF.md docs/recovery-operations.md docs/voice-assistant.md
}

pkg_postinst() {
	xdg_pkg_postinst
	if use qindaqt; then
		elog "The bounded QindaQt recovery timer is installed for every user."
		elog "It monitors Voice1, Audio1, Clipboard1, Display1, Network1, Bluetooth1,"
		elog "Power1, Settings1 and portals with bounded recovery and incident reports."
	fi
	elog "The voice assistant is off by default. To let the command shortcut"
	elog "understand ordinary phrasing, add GABBEE_ASSISTANT=1 to Gabbee's"
	elog "environment file and read /usr/share/doc/${PF}/voice-assistant.md,"
	elog "which says what is sent to the model provider."
	optfeature "the Claude API as the voice assistant's interpreter (GABBEE_ASSISTANT_PROVIDER=anthropic)" \
		dev-python/anthropic
	if use ibus; then
		elog "Run 'gabbee-install-ibus --setup' once to register the IBus engine."
	fi
}
