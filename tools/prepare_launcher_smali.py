"""Prepare the release-only data transport for the pinned, authorized launcher.
Does not alter authentication, entitlement, manifest verification, or native guards.
"""
import argparse
import hashlib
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
    marker = "    .line 322\n    :cond_0\n"
    if method.count(marker) != 1 or method.count("ChainDownloader;->fetch(") != 1:
        raise ValueError("Unexpected stock download flow")
    # Keep the original empty-list fast path; replace only the resource transfer.
    patched = method[:method.index(marker)] + marker + HOOK + "    return-void\n"
    result = source[:start] + patched + source[end:]
    if result.count(HOOK) != 1 or "ChainDownloader;->fetch(" in patched:
        raise ValueError("Legacy transfer remains")
    if result[:start] != source[:start] or result[start+len(patched):] != source[end:]:
        raise ValueError("Unexpected unrelated change")
    return result.encode("utf-8")

def main():
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument("original", type=Path)
    p.add_argument("output", type=Path)
    a = p.parse_args()
    data = prepare(a.original.read_bytes())
    with a.output.open("xb") as f:
        f.write(data)
    print("Prepared release-only transfer method; stock caller and commit preserved. Not assembled or signed.")

if __name__ == "__main__":
    main()
