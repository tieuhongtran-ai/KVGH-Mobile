"""Prepare the release-only data transport for the pinned, authorized launcher.
Does not alter authentication, entitlement, manifest verification, or native guards.
"""
import argparse
import hashlib
import json
from pathlib import Path

EXPECTED = "34a4e0df3d2ca44e4c4f7533bce08da63b98696a41bd2ecba62fd3968504b7c9"
METHOD = ".method private download(Lcom/chipop/kiemvongoffline/ChainManifest;Ljava/util/List;)V\n"
ANCHOR = "    move-object/from16 v2, p2\n\n"
HOOK = """    # Verified release import only; original ChainStore commit remains authoritative.
    const-string v3, "Dang tai va giai nen DATA"

    const-string v4, "GitHub Release - xac minh SHA-256"

    const/4 v5, -0x1

    invoke-direct {v1, v3, v4, v5}, Lcom/chipop/kiemvongoffline/LaunchFlow;->work(Ljava/lang/String;Ljava/lang/String;I)V

    iget-object v0, v1, Lcom/chipop/kiemvongoffline/LaunchFlow;->store:Lcom/chipop/kiemvongoffline/ChainStore;

    new-instance v3, Ljava/io/File;

    iget-object v4, v0, Lcom/chipop/kiemvongoffline/ChainStore;->stateDir:Ljava/io/File;

    const-string v5, "release-import"

    invoke-direct {v3, v4, v5}, Ljava/io/File;-><init>(Ljava/io/File;Ljava/lang/String;)V

    iget-object v4, v0, Lcom/chipop/kiemvongoffline/ChainStore;->stageExt:Ljava/io/File;

    iget-object v5, v0, Lcom/chipop/kiemvongoffline/ChainStore;->stageInt:Ljava/io/File;

    invoke-static {v3, v4, v5, v2}, Lcom/chipop/kiemvongoffline/ReleaseLauncherHook;->stageAutomatically(Ljava/io/File;Ljava/io/File;Ljava/io/File;Ljava/util/List;)Z

"""

def prepare(raw):
    if hashlib.sha256(raw).hexdigest() != EXPECTED:
        raise ValueError("Unexpected launcher bytes; stop rather than patch an unknown version")
    source = raw.decode("utf-8")
    if source.count(METHOD) != 1:
        raise ValueError("Unexpected method count")
    start = source.index(METHOD)
    end = source.index(".end method", start)
    method = source[start:end]
    if method.count(ANCHOR) != 1 or ".locals 17" not in method:
        raise ValueError("Unexpected registers or insertion anchor")
    marker = "    .line 330\n    :cond_1\n"
    if method.count(marker) != 1 or method.count("ChainDownloader;->fetch(") != 1:
        raise ValueError("Unexpected stock download flow")
    # Keep stock empty-list and metered-network consent. Show full ZIP budget.
    prefix = method[:method.index(marker)]
    remaining = "    invoke-direct {v1, v2}, Lcom/chipop/kiemvongoffline/LaunchFlow;->remaining(Ljava/util/List;)J\n\n    move-result-wide v3\n"
    if prefix.count(remaining) != 1:
        raise ValueError("Unexpected metered consent anchor")
    cfg = json.loads((Path(__file__).resolve().parents[1] / "config/data-release.json").read_text())
    if cfg.get("archive_verification", {}).get("conclusion") != "success":
        raise ValueError("DATA archive has not passed verification")
    budget = int(cfg["bytes"]) + int(cfg["audio_supplement"]["bytes"]) + int(cfg.get("delta_supplement",{}).get("bytes",0))
    if not 0 < budget < (1 << 63):
        raise ValueError("Invalid release download size")
    prefix = prefix.replace(remaining, f"    const-wide v3, {budget:#x}\n", 1)
    prefix = prefix.replace(r"Tho\u00e1t ra gi\u1eefa ch\u1eebng kh\u00f4ng m\u1ea5t ph\u1ea7n \u0111\u00e3 t\u1ea3i.", r"ZIP ch\u01b0a t\u1ea3i xong s\u1ebd c\u1ea7n t\u1ea3i l\u1ea1i.")
    patched = prefix + marker + HOOK + "    return-void\n"
    result = source[:start] + patched + source[end:]
    if result.count(HOOK) != 1 or "ChainDownloader;->fetch(" in patched:
        raise ValueError("Legacy transfer remains")
    if result[:start] != source[:start] or result[start+len(patched):] != source[end:]:
        raise ValueError("Unexpected unrelated change")
    commit_method = ".method private commit(Lcom/chipop/kiemvongoffline/ChainManifest;[BLcom/chipop/kiemvongoffline/ChainStore$Code;)V\n"
    if result.count(commit_method) != 1:
        raise ValueError("Unexpected commit method")
    cstart = result.index(commit_method)
    cend = result.index(".end method", cstart)
    commit = result[cstart:cend]
    cleanup_anchor = "    invoke-virtual {p2, p1}, Lcom/chipop/kiemvongoffline/ChainStore;->cleanStage(Ljava/util/List;)V\n"
    cleanup = """ 
    # Delete only the downloaded ZIPs after the stock commit and stage cleanup.
    iget-object v0, p0, Lcom/chipop/kiemvongoffline/LaunchFlow;->store:Lcom/chipop/kiemvongoffline/ChainStore;

    iget-object p1, v0, Lcom/chipop/kiemvongoffline/ChainStore;->stateDir:Ljava/io/File;

    new-instance p2, Ljava/io/File;

    const-string p3, "release-import"

    invoke-direct {p2, p1, p3}, Ljava/io/File;-><init>(Ljava/io/File;Ljava/lang/String;)V

    invoke-static {p2}, Lcom/chipop/kiemvongoffline/ReleaseLauncherHook;->cleanupAfterCommit(Ljava/io/File;)V
"""
    if commit.count(cleanup_anchor) != 1:
        raise ValueError("Unexpected post-commit cleanup anchor")
    patched_commit = commit.replace(cleanup_anchor, cleanup_anchor + cleanup, 1)
    result = result[:cstart] + patched_commit + result[cend:]
    return result.encode("utf-8")

def main():
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument("original", type=Path)
    p.add_argument("output", type=Path)
    a = p.parse_args()
    data = prepare(a.original.read_bytes())
    with a.output.open("xb") as f:
        f.write(data)
    print("Prepared release-only transfer and post-commit ZIP cleanup; stock consent and installer preserved. Not assembled or signed.")

if __name__ == "__main__":
    main()
