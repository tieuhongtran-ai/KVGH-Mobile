"""Insert independent cosmetic UI only, preserving Unity activity initialization."""
import argparse
import hashlib
from pathlib import Path

SHA = "15ee42d2c3f1ffdf25029cf22d8fcfd569501499fd8b29f581e8f069ecfc3ce0"
METHOD = ".method protected onCreate(Landroid/os/Bundle;)V\n"
ANCHOR = "    invoke-virtual {p1}, Lcom/unity3d/player/UnityPlayer;->requestFocus()Z\n"
HOOK = "\n    invoke-static {p0}, Lcom/chipop/kiemvongoffline/PoemOverlay;->install(Landroid/app/Activity;)V\n"

def patch(raw):
    if hashlib.sha256(raw).hexdigest() != SHA:
        raise ValueError("Unknown Unity activity version")
    s=raw.decode("utf-8")
    if s.count(METHOD)!=1:
        raise ValueError("Unexpected lifecycle method")
    start=s.index(METHOD)
    end=s.index(".end method",start)
    body=s[start:end]
    if body.count(ANCHOR)!=1:
        raise ValueError("Unity view initialization anchor changed")
    result=s[:start]+body.replace(ANCHOR,ANCHOR+HOOK,1)+s[end:]
    if result.replace(HOOK,"",1)!=s:
        raise ValueError("Unrelated changes")
    return result.encode("utf-8")

if __name__=="__main__":
    p=argparse.ArgumentParser()
    p.add_argument("original",type=Path)
    p.add_argument("output",type=Path)
    a=p.parse_args()
    with a.output.open("xb") as f:
        f.write(patch(a.original.read_bytes()))
    print("PASS independent cosmetic panel hook; stock Unity initialization unchanged")
