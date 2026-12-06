"""Offline Thunderstore/Gale archive validation; does not install or upload."""
import json
import re
import struct
import sys
import zipfile


def validate(path):
    with zipfile.ZipFile(path) as archive:
        names = archive.namelist()
        manifest = json.loads(archive.read("manifest.json"))
        if not re.fullmatch(r"[a-zA-Z0-9_]{1,128}", manifest["name"]):
            raise ValueError("Invalid package name")
        version = manifest["version_number"]
        if not re.fullmatch(r"\d+\.\d+\.\d+", version):
            raise ValueError("Invalid package version")
        if not isinstance(manifest["description"], str) or len(manifest["description"]) > 250:
            raise ValueError("Invalid description")
        png = archive.read("icon.png")
        if png[:8] != b"\x89PNG\r\n\x1a\n" or png[12:16] != b"IHDR" or struct.unpack(">II", png[16:24]) != (256, 256):
            raise ValueError("Icon must be a 256x256 PNG")
    print(f"Validated {manifest['name']} {version}: {len(names)} archive entries, package metadata and icon.")


if __name__ == "__main__":
    if len(sys.argv) != 2:
        raise SystemExit("Usage: validate-package.py <package.zip>")
    validate(sys.argv[1])
