# SPDX-License-Identifier: GPL-2.0-or-later
"""Verify and stage the exact r65 binary package into Portage's empty image."""

from hashlib import file_digest, sha256
from pathlib import Path
import shutil
import sys
import tempfile

import portage
from portage.gpkg import gpkg

archive, image, scratch = map(Path, sys.argv[1:])
assert image.is_absolute() and image.resolve() != Path("/")
assert not image.exists() or not any(image.iterdir())

with archive.open("rb") as source:
    digest = file_digest(source, "sha256").hexdigest()
assert digest == "e48727904809d92c00889bbd0ce03ff58d6a0441ef4f7563c6bcab95731b81d6"

# Reuse the r23 checkpoint's sandbox-local copy of the public verification key.
with tempfile.TemporaryDirectory(prefix="r65-public-gpg-", dir=scratch) as directory:
    key_home = Path(directory)
    for name in ("pubring.kbx", "trustdb.gpg"):
        shutil.copyfile(Path("/etc/portage/gnupg") / name, key_home / name)

    settings = portage.config()
    settings["BINPKG_GPG_VERIFY_GPG_HOME"] = str(key_home)
    settings["GPG_VERIFY_USER_DROP"] = ""
    settings["GPG_VERIFY_GROUP_DROP"] = ""
    settings.features.discard("binpkg-ignore-signature")
    settings.features.add("binpkg-request-signature")
    package = gpkg(settings, gpkg_file=str(archive), verify_signature=True)
    recipe = "qindaqt-desktop-0.1.0_pre20261002-r65.ebuild"
    metadata = package.get_metadata([recipe, "PF", "SLOT"])
    assert sha256(metadata[recipe]).hexdigest() == (
        "9c93eb2d68dc14634d4c26d80385df9aef5023d89cf9a200372ecf5fbf1f7530")
    assert metadata["PF"].strip() == b"qindaqt-desktop-0.1.0_pre20261002-r65"
    assert metadata["SLOT"].strip() == b"0/1"
    package.decompress(str(image))
    assert package.signature_exist is True

print("Staged the verified signed r65 image", flush=True)
