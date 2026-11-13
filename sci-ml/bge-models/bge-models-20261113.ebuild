# Copyright 2026 QindaQt contributors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

# AGENT-NOTE: model data in the shape of sci-ml/laya-models and sci-ml/siglip2-models: pinned upstream revisions,
# one USE flag per checkpoint, one SRC_URI file per file, installed below /usr/share/bge/NAME. These are the BAAI
# General Embedding English v1.5 checkpoints (MIT): they turn a passage of text, or a question with the model's
# search prefix, into a vector, so QQ_SP's visual memory can search the project's plans, lane notes, COLAB entries and
# commit subjects by meaning ("have we already planned this?"). A SigLIP text tower only takes a short sentence;
# these take whole passages (512 tokens). They load with transformers' AutoModel (CLS pooling, normalised) on a
# processor; nothing is downloaded at run time. The version is the date the revisions were pinned.
BGE_BASE_COMMIT="a5beb1e3e68b9ab74eb54cfd186867f64f240e1a"
BGE_SMALL_COMMIT="5c38ec7c405ec4b44b94cc5a9bb96e735b38267a"

FILES=( config.json model.safetensors special_tokens_map.json tokenizer.json tokenizer_config.json vocab.txt )

# <USE flag> <upstream repository> <commit>
bge_src_uri() {
	local flag=${1} repo=${2} commit=${3} file
	echo "${flag}? ("
	for file in "${FILES[@]}"; do
		echo "https://huggingface.co/${repo}/resolve/${commit}/${file} -> ${PN}-${flag}-${commit:0:8}-${file}"
	done
	echo ")"
}

DESCRIPTION="BAAI bge English v1.5 text embedding checkpoints (MIT)"
HOMEPAGE="https://huggingface.co/BAAI/bge-base-en-v1.5"
SRC_URI="
	$(bge_src_uri base-en BAAI/bge-base-en-v1.5 ${BGE_BASE_COMMIT})
	$(bge_src_uri small-en BAAI/bge-small-en-v1.5 ${BGE_SMALL_COMMIT})
"
S="${WORKDIR}"

LICENSE="MIT"
SLOT="0"
KEYWORDS="~amd64"
# base-en (109M parameters, 438 MB, 768 numbers) is the default the visual memory is measured with; small-en
# (33M, 133 MB, 384 numbers) is the quick alternative.
IUSE="+base-en small-en"
REQUIRED_USE="|| ( base-en small-en )"
RESTRICT="strip"

src_unpack() {
	# Installed from DISTDIR as they are; none is an archive.
	:
}

install_checkpoint() {
	local name=${1} commit=${2} file
	insinto /usr/share/bge/${name}
	for file in "${FILES[@]}"; do
		newins "${DISTDIR}/${PN}-${name}-${commit:0:8}-${file}" "${file}"
	done
}

src_install() {
	use base-en && install_checkpoint base-en "${BGE_BASE_COMMIT}"
	use small-en && install_checkpoint small-en "${BGE_SMALL_COMMIT}"
}
