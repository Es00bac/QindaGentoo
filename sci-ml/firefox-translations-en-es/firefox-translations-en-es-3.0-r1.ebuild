# Copyright 2026 QindaQt contributors
# Distributed under the terms of the GNU General Public License v2
EAPI=8
DESCRIPTION="Mozilla English and Spanish neural models for Firefox Translations"
HOMEPAGE="https://github.com/mozilla/translations"
# Exact official Remote Settings records; MPL-2.0 covers the trained weights.
SRC_URI="
	https://firefox-settings-attachments.cdn.mozilla.net/main-workspace/translations-models-v2/1d705201-9be0-40c4-a0b4-18d1e3973777.zst -> firefox-translations-en-es-ce7ba731d3352d7e.zst
	https://firefox-settings-attachments.cdn.mozilla.net/main-workspace/translations-models-v2/b2b5907b-8759-4cc8-a721-89c283e6e45b.zst -> firefox-translations-en-es-76b9ef220b22cec3.zst
	https://firefox-settings-attachments.cdn.mozilla.net/main-workspace/translations-models-v2/51318160-1249-451f-80fb-12e61f8c1def.zst -> firefox-translations-en-es-0dd2945dc8a5bbcc.zst
	https://firefox-settings-attachments.cdn.mozilla.net/main-workspace/translations-models-v2/64f16997-3cf3-4cc8-a069-b143760b1173.zst -> firefox-translations-en-es-5c3aae52d8fddeb2.zst
	https://firefox-settings-attachments.cdn.mozilla.net/main-workspace/translations-models-v2/fccccf6a-6d29-407d-82a5-0cf73b23d892.zst -> firefox-translations-en-es-7d1a512f3d3c420a.zst
"
S="${WORKDIR}"
LICENSE="MPL-2.0"
SLOT="0"
KEYWORDS="~amd64"
IUSE="+test"
RESTRICT="strip !test? ( test )"
BDEPEND="app-arch/zstd"
RDEPEND="~sci-ml/firefox-translations-runtime-4.0"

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
	insinto /usr/share/firefox-translations/pairs/en-es
	newins "${DISTDIR}/firefox-translations-en-es-ce7ba731d3352d7e.zst" "model.enes.intgemm.alphas.bin.zst"
	insinto /usr/share/firefox-translations/pairs/en-es
	newins "${DISTDIR}/firefox-translations-en-es-76b9ef220b22cec3.zst" "vocab.enes.spm.zst"
	insinto /usr/share/firefox-translations/pairs/en-es
	newins "${DISTDIR}/firefox-translations-en-es-0dd2945dc8a5bbcc.zst" "lex.50.50.enes.s2t.bin.zst"
	insinto /usr/share/firefox-translations/pairs/es-en
	newins "${DISTDIR}/firefox-translations-en-es-5c3aae52d8fddeb2.zst" "lex.50.50.esen.s2t.bin.zst"
	insinto /usr/share/firefox-translations/pairs/es-en
	newins "${DISTDIR}/firefox-translations-en-es-76b9ef220b22cec3.zst" "vocab.esen.spm.zst"
	insinto /usr/share/firefox-translations/pairs/es-en
	newins "${DISTDIR}/firefox-translations-en-es-7d1a512f3d3c420a.zst" "model.esen.intgemm.alphas.bin.zst"
	insinto /usr/share/firefox-translations/pairs/en-es
	newins "${FILESDIR}/pairs-en-es-manifest.json" manifest.json
	insinto /usr/share/firefox-translations/pairs/es-en
	newins "${FILESDIR}/pairs-es-en-manifest.json" manifest.json
}
