"""Apply the source-level hook only to a complete authorized launcher project.
Does not patch protected BDDs, signing, licensing, or bytecode.
"""
import argparse
from pathlib import Path
import shutil

ANCHOR = """    private void download(ChainManifest chainManifest, List<ChainManifest.Entry> list) throws Exception {
        if (list.isEmpty()) {
            return;
        }
"""
INSERT = """        ReleaseLauncherHook.stageAutomatically(new File(this.store.stateDir, "release-import"),
                this.store.stageExt, this.store.stageInt, list);
"""

def main():
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument("java_package_dir", type=Path)
    p.add_argument("output_dir", type=Path)
    args = p.parse_args()
    src = args.java_package_dir
    for n in ("LaunchFlow.java", "ChainDownloader.java", "MainActivity.java", "ChainStore.java", "ChainManifest.java"):
        body = (src/n).read_text(encoding="utf-8")
        if "Method not decompiled" in body or "Method dump skipped" in body:
            raise SystemExit("BLOCKED: incomplete recovered source: "+n)
    body = (src/"LaunchFlow.java").read_text(encoding="utf-8")
    if body.count(ANCHOR)!=1 or body.count("downloader(meter).fetch(chainManifest, list);")!=1:
        raise SystemExit("BLOCKED: unexpected launcher version")
    if "ReleaseLauncherHook.stageAutomatically" in body:
        raise SystemExit("Hook already present")
    if args.output_dir.exists():
        raise SystemExit("Output exists")
    args.output_dir.mkdir(parents=True)
    (args.output_dir/"LaunchFlow.java").write_text(body.replace("downloader(meter).fetch(chainManifest, list);", INSERT.strip(), 1),encoding="utf-8")
    mods=Path(__file__).resolve().parents[1]/"mods/mod02"
    for n in ("ReleaseLauncherHook.java","ReleaseZipSource.java","ChainReleaseImport.java"):
        shutil.copy2(mods/n,args.output_dir/n)
    print("Prepared source-only launcher patch; integrate with authorized source and file-picker flow.")
if __name__=="__main__":
    main()
