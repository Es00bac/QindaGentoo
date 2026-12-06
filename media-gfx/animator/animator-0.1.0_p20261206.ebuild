# Copyright 2026 QindaQt contributors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

PYTHON_COMPAT=( python3_{12..14} )
# store.py keeps the studio in SQLite; hi3d.py talks to its service over HTTPS.
PYTHON_REQ_USE="sqlite,ssl"
inherit desktop python-single-r1 xdg

DESCRIPTION="Agent-operated animation studio with an Electron desktop app"
HOMEPAGE="https://github.com/Es00bac/Animator"
# Pinned snapshot of the public main branch (the live animator-9999 ebuild is kept for developers):
# the public GitHub archive of one commit, so anyone can install it. electron/package.json
# reports 0.1.0.
ANIMATOR_COMMIT="429bf0a6886365c954d8e1ce62d7308716e192b9"
SRC_URI="https://github.com/Es00bac/Animator/archive/${ANIMATOR_COMMIT}.tar.gz -> ${PF}.gh.tar.gz"
S="${WORKDIR}/Animator-${ANIMATOR_COMMIT}"

# The Electron major the desktop shell runs on: the dev-util/electron-bin slot
# and the /usr/bin/electron-<slot> launcher it provides.
ELECTRON_SLOT=44

# The recipe's license is unchanged: all-rights-reserved. The public repository now carries a
# COPYING file (GPL-3); adopting it here is the owner's decision, so this snapshot does not.
LICENSE="all-rights-reserved"
SLOT="0"
KEYWORDS="~amd64"
RESTRICT="bindist mirror"
REQUIRED_USE="${PYTHON_REQUIRED_USE}"

# compose.py exports mp4 through ffmpeg's libx264; preview.py writes JPEG and
# vector.py draws text with Pillow, so PNG (zlib), JPEG and TrueType are needed.
RDEPEND="
	${PYTHON_DEPS}
	$(python_gen_cond_dep '
		dev-python/numpy[${PYTHON_USEDEP}]
		dev-python/pillow[jpeg,truetype,zlib,${PYTHON_USEDEP}]
	')
	dev-util/electron-bin:${ELECTRON_SLOT}
	media-video/ffmpeg[x264]
"
BDEPEND="${PYTHON_DEPS}"

# Everything src_install takes from electron/ (the desktop shell lives in the
# Animator repository and is added there separately from this recipe).
ANIMATOR_SHELL_FILES=(
	main.cjs preload.cjs package.json run.sh animator.desktop icons/animator.svg
	icons/animator-{16,32,48,64,128,256,512}.png
)

src_prepare() {
	default

	local file missing=()
	for file in "${ANIMATOR_SHELL_FILES[@]}"; do
		[[ -f electron/${file} ]] || missing+=( "electron/${file}" )
	done
	if (( ${#missing[@]} )); then
		eerror "Animator commit ${ANIMATOR_COMMIT} lacks files this package installs:"
		for file in "${missing[@]}"; do
			eerror "    ${file}"
		done
		die "electron/ is incomplete in the Animator source"
	fi
}

src_install() {
	local file root=/usr/share/animator size

	# animator/ is the Python package (with director_prompt.md), web/ the browser
	# interface it serves, electron/ the desktop shell. config.ROOT is the directory
	# that holds animator/ and web/, so the three stay together.
	insinto "${root}"
	doins -r animator web electron
	# doins drops the executable bit git tracks (electron/run.sh, for one).
	while IFS= read -r -d '' file; do
		fperms 0755 "${root}/${file}"
	done < <(find animator web electron -type f -perm -u+x -print0)
	python_optimize "${ED}${root}"

	# electron/run.sh carries the launch rules: --ozone-platform=x11 on the command line (Electron 38+ picks
	# Wayland before the app's own code runs, and QindaQt's global menu bar takes Electron menus only from X11
	# windows) and the GTK_MODULES crash guard the other Electron launchers here use.
	newbin - animator <<-EOF
		#!/bin/sh
		ANIMATOR_ROOT=${root} ELECTRON=/usr/bin/electron-${ELECTRON_SLOT} exec ${root}/electron/run.sh "\$@"
	EOF

	domenu electron/animator.desktop
	newicon -s scalable electron/icons/animator.svg animator.svg
	for size in 16 32 48 64 128 256 512; do
		newicon -s ${size} electron/icons/animator-${size}.png animator.png
	done

	dodoc README.md
	dodoc -r docs
}

pkg_postinst() {
	xdg_pkg_postinst

	elog "Installed Animator commit ${ANIMATOR_COMMIT}."
	elog "Start it from the application menu or with 'animator'. Studio data lives in"
	elog "~/.local/share/animator (or \$ANIMATOR_HOME)."
	elog "Directing the studio needs the Codex CLI (draws the images) and the Claude"
	elog "Code CLI (the director); dev-util/codex-bin and dev-util/claude-code package"
	elog "them in this overlay. They are not dependencies: install the ones you use."
}
