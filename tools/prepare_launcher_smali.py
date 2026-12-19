"""Prepare one optional data-import hook for the pinned, authorized launcher.
Does not alter authentication, entitlement, manifest verification, or native guards.
"""
import argparse
import hashlib
from pathlib import Path

EXPECTED = "34a4e0df3d2ca44e4c4f7533bce08da63b98696a41bd2ecba62fd3968504b7c9"
METHOD = ".method private download(Lcom/chipop/kiemvongoffline/ChainManifest;Ljava/util/List;)V\n"
ANCHOR = "    move-object/from16 v2, p2\n\n"
HOOK = """    # Optional authorized DATA import; original downloader remains authoritative.
    iget-object v0, v1, Lcom/chipop/kiemvongoffline/LaunchFlow;->store:Lcom/chipop/kiemvongoffline/ChainStore;

    new-instance v3, Ljava/io/File;

    iget-object v4, v0, Lcom/chipop/kiemvongoffline/ChainStore;->stateDir:Ljava/io/File;

    const-string v5, "release-import"

    invoke-direct {v3, v4, v5}, Ljava/io/File;-><init>(Ljava/io/File;Ljava/lang/String;)V

    iget-object v4, v0, Lcom/chipop/kiemvongoffline/ChainStore;->stageExt:Ljava/io/File;

    iget-object v5, v0, Lcom/chipop/kiemvongoffline/ChainStore;->stageInt:Ljava/io/File;

    invoke-static {v3, v4, v5, v2}, Lcom/chipop/kiemvongoffline/ReleaseLauncherHook;->stageIfImported(Ljava/io/File;Ljava/io/File;Ljava/io/File;Ljava/util/List;)Z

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
    patched = method.replace(ANCHOR, ANCHOR + HOOK, 1)
    result = source[:start] + patched + source[end:]
    if result.count(HOOK) != 1 or result.replace(HOOK, "", 1) != source:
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
    print("Prepared one method insertion; original preserved. Not assembled or signed.")

if __name__ == "__main__":
    main()
