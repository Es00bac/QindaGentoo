# Copyright 2026 QindaPhotoCraft contributors
# SPDX-License-Identifier: GPL-2.0-only
EAPI=8

PYTHON_COMPAT=( python3_{11..14} )
CRATES="
	adler2@2.0.1
	arrayref@0.3.9
	arrayvec@0.7.8
	autocfg@1.5.1
	base64@0.22.1
	bit_field@0.10.3
	bitflags@1.3.2
	bitflags@2.13.2
	blake3@1.8.7
	bytemuck@1.25.2
	bytemuck_derive@1.12.1
	byteorder-lite@0.1.0
	cc@1.6.0
	cfg-if@1.0.5
	color_quant@1.1.0
	constant_time_eq@0.4.2
	core_maths@0.1.1
	cpufeatures@0.3.1
	crc32fast@1.5.2
	crossbeam-deque@0.8.8
	crossbeam-epoch@0.9.21
	crossbeam-utils@0.8.23
	crunchy@0.2.4
	data-url@0.3.2
	displaydoc@0.2.7
	either@1.19.0
	equivalent@1.0.2
	errno@0.3.14
	euclid@0.22.14
	exr@1.74.2
	fdeflate@0.3.7
	find-msvc-tools@0.1.14
	flate2@1.1.10
	float-cmp@0.9.0
	foldhash@0.1.5
	foldhash@0.2.0
	font-types@0.12.6
	fontconfig-parser@0.5.8
	fontdb@0.23.0
	fontique@0.11.1
	gif@0.13.3
	gif@0.14.2
	half@2.7.1
	harfrust@0.12.0
	hashbrown@0.15.5
	hashbrown@0.17.1
	icu_collections@2.3.0
	icu_locale_core@2.3.0
	icu_locale_fallback@2.3.0
	icu_locale_fallback_data@2.3.0
	icu_normalizer@2.3.0
	icu_normalizer_data@2.3.0
	icu_properties@2.3.0
	icu_properties_data@2.3.0
	icu_provider@2.3.1
	icu_segmenter@2.3.0
	icu_segmenter_data@2.3.0
	image-webp@0.2.4
	image@0.25.10
	imagesize@0.13.0
	indexmap@2.14.2
	itoa@1.0.18
	jpeg-encoder@0.6.1
	kurbo@0.11.3
	lebe@0.5.3
	libc@0.2.190
	libm@0.2.16
	linebender_resource_handle@0.1.1
	linux-raw-sys@0.12.1
	litemap@0.8.3
	log@0.4.34
	memchr@2.8.3
	memmap2@0.9.11
	miniz_oxide@0.8.9
	miniz_oxide@0.9.1
	moxcms@0.8.1
	num-complex@0.4.6
	num-integer@0.1.47
	num-traits@0.2.19
	once_cell@1.21.4
	parlance@0.1.1
	parley@0.11.1
	parley_data@0.11.1
	paste@1.0.15
	pico-args@0.5.0
	png@0.17.16
	png@0.18.1
	potential_utf@0.1.6
	primal-check@0.3.4
	proc-macro2@1.0.107
	pulp-wasm-simd-flag@0.1.1
	pulp@0.22.3
	pxfm@0.1.30
	qoi@0.4.1
	quick-error@2.0.1
	quote@1.0.47
	raw-cpuid@11.6.0
	rayon-core@1.13.0
	rayon@1.12.0
	read-fonts@0.41.0
	reborrow@0.5.5
	resvg@0.45.1
	rgb@0.8.53
	roxmltree@0.20.0
	rustfft@6.4.1
	rustix@1.1.5
	rustybuzz@0.20.1
	ruzstd@0.9.0
	serde@1.0.229
	serde_core@1.0.229
	serde_derive@1.0.229
	serde_json@1.0.151
	shlex@2.0.1
	simd-adler32@0.3.10
	simplecss@0.2.2
	siphasher@1.0.4
	skrifa@0.44.0
	slotmap@1.1.1
	smallvec@1.16.2
	spin@0.9.9
	stable_deref_trait@1.2.1
	strength_reduce@0.2.4
	strict-num@0.1.1
	string-interner@0.19.0
	svgtypes@0.15.3
	syn@2.0.119
	syn@3.0.6
	synstructure@0.14.0
	thiserror-impl@2.0.21
	thiserror@2.0.21
	tiff@0.11.3
	tiny-skia-path@0.11.4
	tiny-skia@0.11.4
	tinystr@0.8.4
	tinyvec@1.13.3
	transpose@0.2.3
	ttf-parser@0.25.1
	twox-hash@2.1.5
	unicode-bidi-mirroring@0.4.0
	unicode-bidi@0.3.18
	unicode-ccc@0.4.0
	unicode-ident@1.0.26
	unicode-properties@0.1.4
	unicode-script@0.5.8
	unicode-vo@0.1.0
	usvg@0.45.1
	utf8_iter@1.0.4
	version_check@0.9.5
	wasmi@2.0.0
	wasmi_collections@2.0.0
	wasmi_core@2.0.0
	wasmi_ir@2.0.0
	wasmparser@0.228.0
	weezl@0.1.12
	windows-link@0.2.1
	windows-sys@0.61.2
	writeable@0.6.4
	xmlwriter@0.1.0
	yoke-derive@0.8.4
	yoke@0.8.3
	zerocopy-derive@0.8.62
	zerocopy@0.8.62
	zerofrom-derive@0.1.8
	zerofrom@0.1.8
	zerotrie@0.2.5
	zerovec-derive@0.11.6
	zerovec@0.11.8
	zlib-rs@0.6.8
	zmij@1.0.23
	zune-core@0.4.12
	zune-core@0.5.3
	zune-inflate@0.2.54
	zune-jpeg@0.4.21
	zune-jpeg@0.5.15
"

inherit cargo cmake python-any-r1 xdg

DESCRIPTION="Native QindaTK image editing powered by the PhotoCraft Rust engine"
HOMEPAGE="https://github.com/storytold/photocraft"
# -r2: from public sources only. The r1 archive was a hand-cut bundle of the QindaPhotocraft commit, the
# third_party/photocraft submodule commit and 174 vendored crates. Those are now fetched directly: GitHub's
# commit archive of QindaPhotocraft 7b9f8951463a80293447e6265b8d54f48a1e8e06 (not recorded
# in r1; identified because the r1 tree is exactly this commit plus the items below), the archive of
# https://github.com/storytold/photocraft at the submodule commit decc7715b956ef6c227dd6506379d54b46f341f9
# (its tree is identical to the r1 archive's third_party/photocraft), and the 174 crates of
# native/engine/Cargo.lock from crates.io, vendored by cargo.eclass in place of the old native/engine/vendor
# directory. The only things r1 held that are not fetched are the generated .cargo/config.toml and
# THIRD_PARTY_NOTICES.json, which this recipe recreates.
QINDAPHOTOCRAFT_COMMIT="7b9f8951463a80293447e6265b8d54f48a1e8e06"
PHOTOCRAFT_COMMIT="decc7715b956ef6c227dd6506379d54b46f341f9"
SRC_URI="
	https://github.com/Es00bac/QindaPhotocraft/archive/${QINDAPHOTOCRAFT_COMMIT}.tar.gz -> ${PF}.gh.tar.gz
	https://github.com/storytold/photocraft/archive/${PHOTOCRAFT_COMMIT}.tar.gz
		-> photocraft-${PHOTOCRAFT_COMMIT}.gh.tar.gz
	${CARGO_CRATE_URIS}
"
S="${WORKDIR}/QindaPhotocraft-${QINDAPHOTOCRAFT_COMMIT}"
LICENSE="MIT Apache-2.0 BSD-2 BSD IJG Unicode-3.0 ZLIB"
SLOT="0"
KEYWORDS="~amd64"
IUSE="test"
RESTRICT="!test? ( test )"

RDEPEND="
    >=dev-libs/qindatk-0.1.0
    >=dev-libs/qindatk-raster-0.1.0
    >=dev-qt/qtbase-6.8:6[gui]
    >=dev-qt/qtdeclarative-6.8:6
    >=dev-qt/qtsvg-6.8:6
"
DEPEND="${RDEPEND}"
BDEPEND="
    ${PYTHON_DEPS}
    || ( >=dev-lang/rust-bin-1.95 >=dev-lang/rust-1.95 )
    app-alternatives/ninja
    virtual/pkgconfig
    test? ( >=dev-lang/python-3.11 )
"

src_prepare() {
    # GitHub's commit archive holds an empty directory where the submodule goes.
    if [[ -d third_party/photocraft ]]; then
        rmdir third_party/photocraft || die "third_party/photocraft is not empty"
    fi
    mv "${WORKDIR}/photocraft-${PHOTOCRAFT_COMMIT}" third_party/photocraft || die "photocraft archive missing"
    cmake_src_prepare
}

src_configure() {
    local mycmakeargs=(
        -DBUILD_TESTING=$(usex test)
        -DPHOTOCRAFT_ENGINE_BINARY="${BUILD_DIR}/cargo/desktop/qindaphotocraft-engine"
    )
    cmake_src_configure
}

src_compile() {
    # Crates are locked (native/engine/Cargo.lock) and vendored by cargo.eclass into ${ECARGO_VENDOR}.
    # Cargo and CMake keep host parallelism; no builds run on qinda here.
    CARGO_NET_OFFLINE=true CARGO_HOME="${ECARGO_HOME}" cargo build --offline --frozen \
        --profile desktop --manifest-path native/engine/Cargo.toml \
        --target-dir "${BUILD_DIR}/cargo" || die "Rust engine build failed"
    cmake_src_compile
}

src_test() {
    QT_QPA_PLATFORM=offscreen QT_QUICK_BACKEND=software cmake_src_test
}

src_install() {
    cmake_src_install
    # The notices list that tools/make-dist.py wrote into the old archive, recreated from the vendored crates.
    "${EPYTHON}" - "${ECARGO_VENDOR}" "${T}/THIRD_PARTY_NOTICES.json" <<'PY' || die "notices generation failed"
import json, pathlib, sys, tomllib
notices = []
for path in sorted(pathlib.Path(sys.argv[1]).glob("*/Cargo.toml")):
    metadata = tomllib.loads(path.read_text())["package"]
    notices.append({"name": metadata["name"], "version": metadata["version"],
                    "license": metadata.get("license", ""), "repository": metadata.get("repository", "")})
pathlib.Path(sys.argv[2]).write_text(json.dumps(notices, indent=2) + "\n")
PY
    dodoc README.md "${T}/THIRD_PARTY_NOTICES.json"
    docinto licenses
    dodoc LICENSE third_party/photocraft/{LICENSE-APACHE,LICENSE-MIT,NOTICE,ATTRIBUTION.md}
    local crate file
    for crate in "${ECARGO_VENDOR}"/*; do
        docinto "licenses/$(basename "${crate}")"
        for file in "${crate}"/{LICENSE*,COPYING*,NOTICE*}; do
            [[ -f ${file} ]] && dodoc "${file}"
        done
    done
}
