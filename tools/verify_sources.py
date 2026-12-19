"""Read-only source verification. Run: python tools/verify_sources.py /path/to/downloads"""
import argparse
import hashlib
import json
from pathlib import Path

def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("directory", type=Path)
    args = parser.parse_args()
    manifest = json.loads((Path(__file__).resolve().parents[1] / "config/source-manifest.json").read_text(encoding="utf-8"))
    failures = 0
    for entry in manifest["files"]:
        path = args.directory / entry["name"]
        try:
            if not path.is_file():
                raise ValueError("missing file")
            if path.stat().st_size != entry["bytes"]:
                raise ValueError("size mismatch")
            with path.open("rb") as f:
                digest = hashlib.file_digest(f, "sha256").hexdigest()
            if digest != entry["sha256"]:
                raise ValueError("SHA-256 mismatch")
            print("PASS", entry["name"])
        except (OSError, ValueError) as exc:
            failures += 1
            print("FAIL", entry["name"], str(exc))
    print(f"{len(manifest['files']) - failures}/{len(manifest['files'])} PASS")
    return int(failures > 0)

if __name__ == "__main__":
    raise SystemExit(main())
