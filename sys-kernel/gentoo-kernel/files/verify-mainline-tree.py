#!/usr/bin/env python3
"""Verify an extracted kernel archive against the signed tag's commit tree.

The ebuild verifies the detached signature over the tag payload first. Git
object hashing then binds that payload to the commit and every source file,
including executable modes and symbolic links. No network or Git checkout is
needed during Portage's unpack phase.
"""

import hashlib
import os
from pathlib import Path
import stat
import sys


def object_id(kind, content):
    return hashlib.sha1(
        kind + b" " + str(len(content)).encode() + b"\0" + content
    ).digest()


def tree_id(directory):
    entries = list(os.scandir(directory))
    entries.sort(key=lambda e: os.fsencode(e.name) + (b"/" if e.is_dir(follow_symlinks=False) else b""))
    content = bytearray()
    for entry in entries:
        metadata = entry.stat(follow_symlinks=False)
        if stat.S_ISDIR(metadata.st_mode):
            mode, digest = b"40000", tree_id(entry.path)
        elif stat.S_ISLNK(metadata.st_mode):
            mode = b"120000"
            digest = object_id(b"blob", os.fsencode(os.readlink(entry.path)))
        elif stat.S_ISREG(metadata.st_mode):
            mode = b"100755" if metadata.st_mode & stat.S_IXUSR else b"100644"
            blob = hashlib.sha1(b"blob " + str(metadata.st_size).encode() + b"\0")
            with open(entry.path, "rb") as source:
                while chunk := source.read(1024 * 1024):
                    blob.update(chunk)
            digest = blob.digest()
        else:
            raise ValueError(f"Unexpected source entry: {entry.path}")
        content.extend(mode + b" " + os.fsencode(entry.name) + b"\0" + digest)
    return object_id(b"tree", content)


def main():
    source, commit_file, tag_file = map(Path, sys.argv[1:])
    commit = commit_file.read_bytes()
    tag = tag_file.read_bytes()
    expected_commit = tag.splitlines()[0].removeprefix(b"object ").decode()
    actual_commit = object_id(b"commit", commit).hex()
    if actual_commit != expected_commit:
        raise ValueError(f"Commit mismatch: {actual_commit} != {expected_commit}")
    expected_tree = commit.splitlines()[0].removeprefix(b"tree ").decode()
    actual_tree = tree_id(source).hex()
    if actual_tree != expected_tree:
        raise ValueError(f"Source tree mismatch: {actual_tree} != {expected_tree}")
    print(f"Verified upstream commit {actual_commit}, source tree {actual_tree}")


if __name__ == "__main__":
    main()
