EAPI=8

PYTHON_COMPAT=( python3_{13,14} )

inherit python-single-r1 systemd

DESCRIPTION="Private two-camera recorder, relay, and browser viewer"
HOMEPAGE="https://tailscale.com/"
SRC_URI="${PF}.tar.xz"

LICENSE="all-rights-reserved"
SLOT="0"
KEYWORDS="~amd64"
IUSE="backup"
REQUIRED_USE="${PYTHON_REQUIRED_USE}"
RESTRICT="fetch mirror"

RDEPEND="
	${PYTHON_DEPS}
	media-video/ffmpeg[x264]
	net-misc/openssh
	backup? ( net-misc/rclone )
"

src_install() {
	newbin sec_cam.py sec-cam
	python_fix_shebang "${ED}/usr/bin/sec-cam"
	insinto /usr/share/sec-cam
	doins viewer.html
	systemd_douserunit systemd/*.service
}
