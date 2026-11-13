# Copyright 2026 QindaQt contributors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

# AGENT-NOTE: model data in the shape of sci-ml/laya-models: a pinned upstream
# revision, one USE flag per checkpoint, one SRC_URI file per file, installed
# below /usr/share/siglip2/NAME. These are Google's SigLIP 2 image-and-text
# embedding checkpoints (Apache-2.0). They put a picture and a sentence in one
# 768-number space, so QQ_SP's visual memory (tools/seen_before.py in the
# Games/QQ_SP data repository) can search every picture the project has made by
# words or by another picture. They load with transformers' AutoModel (the
# fixed-resolution SigLIP 2 checkpoints are model_type "siglip") and run on a
# processor; nothing is downloaded at run time. The version is the date the
# revision was pinned; a new revision is a new version.
# Only the files transformers reads are taken (tokenizer.model, the
# sentencepiece original of tokenizer.json, is not needed by the fast tokenizer).
SIGLIP2_BASE_224_COMMIT="75de2d55ec2d0b4efc50b3e9ad70dba96a7b2fa2"

HF="https://huggingface.co/google/siglip2-base-patch16-224/resolve/${SIGLIP2_BASE_224_COMMIT}"
FILES=( config.json model.safetensors preprocessor_config.json
	special_tokens_map.json tokenizer.json tokenizer_config.json )

# <USE flag>
siglip2_src_uri() {
	local flag=${1} file
	echo "${flag}? ("
	for file in "${FILES[@]}"; do
		echo "${HF}/${file} -> ${PN}-${flag}-${SIGLIP2_BASE_224_COMMIT:0:8}-${file}"
	done
	echo ")"
}

DESCRIPTION="Google SigLIP 2 image and text embedding checkpoints (Apache-2.0)"
HOMEPAGE="https://huggingface.co/google/siglip2-base-patch16-224"
SRC_URI="$(siglip2_src_uri base-224)"
S="${WORKDIR}"

LICENSE="Apache-2.0"
SLOT="0"
KEYWORDS="~amd64"
# base-224 (375M parameters, 1.5 GB, 224 px, 64-token text) is the one the
# visual memory is built on and measured with; indexing 50,000 pictures takes
# hours on a laptop processor, so it is not changed lightly.
IUSE="+base-224"
REQUIRED_USE="|| ( base-224 )"
# Weights: nothing to strip, nothing to build.
RESTRICT="strip"

src_unpack() {
	# Installed from DISTDIR as they are; none is an archive.
	:
}

install_checkpoint() {
	local name=${1} file
	insinto /usr/share/siglip2/${name}
	for file in "${FILES[@]}"; do
		newins "${DISTDIR}/${PN}-${name}-${SIGLIP2_BASE_224_COMMIT:0:8}-${file}" "${file}"
	done
}

src_install() {
	use base-224 && install_checkpoint base-224
}
