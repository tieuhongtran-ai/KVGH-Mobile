"""Read-only DATA v1.1 archive preflight; no extraction, APK, or game security changes."""
import hashlib
import json
import sys
import zipfile
from pathlib import Path, PurePosixPath

ROOT = Path(__file__).resolve().parents[1]
cfg = json.loads((ROOT / "config/data-release-v1.1.json").read_text())
manifest = {}
for line in (ROOT / "config/full-staging-manifest.tsv").read_text().splitlines():
    name, size, sha = line.split("\t")
    assert name not in manifest
    manifest[name] = (int(size), sha)
assert sum(n.startswith("patch/") for n in manifest) == 71
assert sum(n.startswith("audio/") for n in manifest) == 452
assert len(manifest) == 523
mod = cfg["expected_mod_script"]
assert "patch/script.bdd" not in manifest
manifest["patch/script.bdd"] = (mod["bytes"], mod["sha256"])

def verify_file(path, spec):
    with path.open("rb") as f:
        h = hashlib.file_digest(f, "sha256").hexdigest()
    assert path.stat().st_size == spec["bytes"] and h == spec["sha256"], "Archive hash or size mismatch"

def inventory(path, is_base):
    found = {}
    names = set()
    script_candidates = []
    with zipfile.ZipFile(path) as z:
        for e in z.infolist():
            if e.is_dir():
                continue
            n = e.filename
            assert not n.startswith("/") and "\\" not in n and not any(p in ("", ".", "..") for p in n.split("/")), "Unsafe ZIP path"
            if n.startswith(cfg["archive_root"]):
                n = n[len(cfg["archive_root"]):]
            if n.startswith("files/"):
                n = n[6:]
            assert n not in names, "Duplicate ZIP path: " + n
            names.add(n)
            leaf = PurePosixPath(n).name.lower()
            if is_base and ("script" in leaf or e.file_size == mod["bytes"]):
                # Only print paths and checksums, never script contents.
                if e.file_size <= 16 * 1024 * 1024:
                    with z.open(e) as f:
                        candidate_sha = hashlib.file_digest(f, "sha256").hexdigest()
                else:
                    candidate_sha = "NOT_HASHED_OVERSIZE"
                script_candidates.append({"zip_path":e.filename,"normalized_path":n,
                    "bytes":e.file_size,"sha256":candidate_sha,
                    "exact_mod":candidate_sha == mod["sha256"] and e.file_size == mod["bytes"]})
            if is_base and (leaf.startswith("script.bdd") or leaf == "script_locked.kvgh"):
                assert n == "patch/script.bdd", "Unexpected extra script version: " + n
            if n in manifest:
                with z.open(e) as f:
                    found[n] = (e.file_size, hashlib.file_digest(f, "sha256").hexdigest())
                assert found[n] == manifest[n], "Resource digest mismatch: " + n
    if is_base:
        print("SCRIPT_CANDIDATES " + json.dumps(script_candidates, ensure_ascii=False), flush=True)
        print("PATCH_BDD_PATHS " + json.dumps(sorted(n for n in names if n.lower().endswith(".bdd")), ensure_ascii=False), flush=True)
    return found

base, supplement = map(Path, sys.argv[1:])
verify_file(base, cfg)
print("PASS v1.1 archive SHA256 and size", flush=True)
b = inventory(base, True)
patch = {n for n in manifest if n.startswith("patch/")}
assert patch <= b.keys(), "Missing required patch files: " + str(sorted(patch - b.keys()))
print("PASS 71 required BDD + exact MOD01 script, no duplicate script paths", flush=True)
verify_file(supplement, cfg["audio_supplement"])
a = inventory(supplement, False)
audio = {n for n in manifest if n.startswith("audio/")}
assert audio <= (b.keys() | a.keys()), "Missing required audio: " + str(sorted(audio - (b.keys() | a.keys())))
assert audio <= a.keys(), "Audio supplement incomplete"
print(json.dumps({"status":"PASS","release":"data-v1.1","base_required_patches":71,"mod_script":"PASS","audio_in_base":len(audio & b.keys()),"audio_verified_with_supplement":452,"required_resources":524,"scope":"archive verification only; game runtime not tested","apk_built":False}), flush=True)
