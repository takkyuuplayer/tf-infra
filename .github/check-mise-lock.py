import base64
import os
from pathlib import Path
import re
import tomllib


def version(value):
    if not re.fullmatch(r"[0-9]+\.[0-9]+\.[0-9]+", value):
        raise ValueError(f"Unexpected version: {value}")
    return tuple(map(int, value.split(".")))


path = Path("mise.lock")
current = tomllib.loads(path.read_text())
content = base64.b64decode(os.environ["LOCK"], validate=True)
updated = tomllib.loads(content.decode())

for name in ("awscli", "terraform"):
    old, = current["tools"][name]
    new, = updated["tools"][name]
    if version(new["version"]) < version(old["version"]):
        raise ValueError(f"{name} downgrade")
    if old["version"] == new["version"]:
        continue

    for platform in ("platforms.linux-x64", "platforms.macos-arm64"):
        checksum = new[platform]["checksum"]
        if not re.fullmatch(r"sha256:[0-9a-f]{64}", checksum):
            raise ValueError(f"Invalid checksum for {name} on {platform}")
        old[platform]["checksum"] = checksum
        old[platform]["url"] = old[platform]["url"].replace(old["version"], new["version"])
    old["version"] = new["version"]

if current != updated:
    raise ValueError("Only version bumps and their matching URLs and checksums are allowed")
path.write_bytes(content)
