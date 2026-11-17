# Copyright 2026 QindaQt contributors
# Distributed under the terms of the GNU General Public License v2
EAPI=8
DESCRIPTION="Mozilla Bergamot WASM runtime data for Firefox Translations"
HOMEPAGE="https://github.com/mozilla/translations"
# Exact official Remote Settings records; MPL-2.0 covers the trained weights.
SRC_URI="
	https://firefox-settings-attachments.cdn.mozilla.net/main-workspace/translations-wasm-v2/a76f9efe-b185-4a7f-9c3b-5f5d216d12e6.zst -> firefox-translations-runtime-327fcfc7b7e9d95f.zst
"
S="${WORKDIR}"
LICENSE="MPL-2.0"
SLOT="0"
KEYWORDS="~amd64"
IUSE="+test"
RESTRICT="strip !test? ( test )"
BDEPEND="app-arch/zstd"

src_unpack() {
	# Gecko's payload contract consumes Zstandard blobs. Keep data compressed.
	:
}

src_test() {
	# Portage distdir entries are symlinks; feed verified bytes on stdin.
	# zstd otherwise skips those links (hidden by -q) and exits nonzero.
	local dist compressed size expanded
	while read -r dist compressed size expanded; do
		[[ -n ${dist} ]] || continue
		echo "${compressed}  ${DISTDIR}/${dist}" | sha256sum --check --status || die "compressed checksum"
		zstd -d -c < "${DISTDIR}/${dist}" > "${T}/expanded" || die "Zstandard decode"
		[[ $(stat -c %s "${T}/expanded") == ${size} ]] || die "expanded size"
		echo "${expanded}  ${T}/expanded" | sha256sum --check --status || die "expanded checksum"
		rm -- "${T}/expanded" || die
	done < "${FILESDIR}/checksums"
}

src_install() {
	insinto /usr/share/firefox-translations/engine/4.0
	newins "${DISTDIR}/firefox-translations-runtime-327fcfc7b7e9d95f.zst" "bergamot-translator.wasm.zst"
	insinto /usr/share/firefox-translations/engine/4.0
	newins "${FILESDIR}/engine-4.0-manifest.json" manifest.json
}
