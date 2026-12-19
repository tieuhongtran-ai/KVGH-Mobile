"""Recover only missing audio from the original resource packs, checking every byte.
Creates a separate supplemental ZIP; does not modify original DATA or APK.
"""
import hashlib
import json
from pathlib import Path
import re
import sys
import time
import urllib.request
import zipfile

ROOT = Path(__file__).resolve().parents[1]
PIN = "6468622dad46bd40e95d58236be82c9e3c320b83f37a89a19c578e7b8e8c0179"
BASE = "https://github.com/chipop-code/kvgh-android-releases/releases/download/mobile-res-v3/"
def sha(b):
    return hashlib.sha256(b).hexdigest()

def spans(rows):
    result = []
    for row in sorted(rows, key=lambda r:r["offset"]):
        start, end = row["offset"], row["offset"]+row["size"]
        if result and start-result[-1][1] <= 131072 and end-result[-1][0] <= 8*1024*1024:
            result[-1][1] = max(result[-1][1],end)
            result[-1][2].append(row)
        else:
            result.append([start,end,[row]])
    return result

def fetch_range(url,start,end,total):
    last = None
    for attempt in range(3):
        try:
            req=urllib.request.Request(url,headers={"Range":f"bytes={start}-{end-1}","Accept-Encoding":"identity","User-Agent":"KVGH-Resource-Check"})
            with urllib.request.urlopen(req,timeout=90) as resp:
                if resp.status != 206 or resp.headers.get("Content-Range") != f"bytes {start}-{end-1}/{total}":
                    raise ValueError("Original host did not return the requested byte range")
                b=resp.read(end-start+1)
            if len(b)!=end-start:
                raise ValueError("Incorrect range length")
            return b
        except (OSError,ValueError) as exc:
            last=exc
            if attempt<2: time.sleep(2*(attempt+1))
    raise RuntimeError(f"Cannot read range {start}-{end-1}: {last}")

def main():
    out=Path(sys.argv[1])
    if out.exists(): raise SystemExit("Output already exists")
    manifest=json.loads((ROOT/"config/audio-source-manifest.json").read_text())
    packs=manifest["packs"]
    rows=[r for p in packs for r in p["files"]]
    if len(rows)!=452 or len({r["path"] for r in rows})!=452 or sum(r["size"] for r in rows)!=37153695:
        raise ValueError("Unexpected audio manifest")
    canonical="".join(f'{r["path"]}\t{r["size"]}\t{r["sha256"]}\n' for r in sorted(rows,key=lambda r:r["path"]))
    if sha(canonical.encode())!=PIN: raise ValueError("Manifest digest mismatch")
    for p in packs:
        if not re.fullmatch(r"v3-[1-8]",p["id"]) or p["url"]!=BASE+"kvgh_res_pack_"+p["id"][-1]+".bin":
            raise ValueError("Unexpected pack source")
        for r in p["files"]:
            if not re.fullmatch(r"audio/[A-Za-z0-9_. -]+\.(ogg|wav)",r["path"]) or ".." in r["path"] or r["offset"]<0 or r["size"]<=0 or r["offset"]+r["size"]>p["size"]:
                raise ValueError("Unexpected resource path or bounds")
    tmp=out.with_suffix(".part")
    if tmp.exists(): raise SystemExit("Temporary output already exists")
    errors=[]
    try:
        with zipfile.ZipFile(tmp,"x",compression=zipfile.ZIP_STORED) as z:
            for p in packs:
                for start,end,subset in spans(p["files"]):
                    try:
                        data=fetch_range(p["url"],start,end,p["size"])
                    except (OSError,RuntimeError,ValueError) as exc:
                        errors.append(f'{p["id"]} {start}-{end-1}: {exc}')
                        continue
                    for r in subset:
                        b=data[r["offset"]-start:r["offset"]-start+r["size"]]
                        if len(b)!=r["size"] or sha(b)!=r["sha256"]:
                            errors.append("Hash mismatch: "+r["path"])
                            continue
                        z.writestr("files/"+r["path"],b)
                    print(f'{p["id"]}: range processed, {len(subset)} files',flush=True)
        if errors:
            print("\n".join(errors),file=sys.stderr)
            raise RuntimeError("Audio recovery incomplete")
        with zipfile.ZipFile(tmp) as z:
            if len(z.namelist())!=452 or set(z.namelist())!={"files/"+r["path"] for r in rows}:
                raise ValueError("Output inventory mismatch")
            for r in rows:
                b=z.read("files/"+r["path"])
                if len(b)!=r["size"] or sha(b)!=r["sha256"]:
                    raise ValueError("Output verification failed: "+r["path"])
        tmp.rename(out)
        print("PASS: 452/452 audio files, all SHA-256 match",flush=True)
        with out.open("rb") as f:
            print("ZIP SHA-256:",hashlib.file_digest(f,"sha256").hexdigest(),flush=True)
    finally:
        if tmp.exists():tmp.unlink()
if __name__=="__main__":main()
