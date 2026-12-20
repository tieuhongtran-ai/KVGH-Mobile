"""Replace rejected poem overlay with a diagnostic-only corner control."""
import hashlib
from pathlib import Path
import argparse
ANCHOR="    invoke-virtual {p1}, Lcom/unity3d/player/UnityPlayer;->requestFocus()Z\n"
MAIN_ANCHOR="    :goto_0\n    invoke-direct {p0}, Lcom/chipop/kiemvongoffline/MainActivity;->applyModernFullscreen()V\n"
HOOK="\n    invoke-static {p0}, Lcom/chipop/kiemvongoffline/TestLogOverlay;->install(Landroid/app/Activity;)V\n"
def patch(raw, main=False):
    sha="b31cda8119fe4f80144f059123208cac4c0aae350cc397da84b05ef87b2533c1" if main else "15ee42d2c3f1ffdf25029cf22d8fcfd569501499fd8b29f581e8f069ecfc3ce0"
    if hashlib.sha256(raw).hexdigest()!=sha: raise ValueError("Unknown activity version")
    s=raw.decode("utf-8")
    method=".method private enterGameAuthenticated()V\n" if main else ".method protected onCreate(Landroid/os/Bundle;)V\n"
    anchor=MAIN_ANCHOR if main else ANCHOR
    assert s.count(method)==1
    start=s.index(method); end=s.index(".end method",start)
    body=s[start:end]
    assert body.count(anchor)==1
    result=s[:start]+body.replace(anchor,anchor+HOOK,1)+s[end:]
    assert result.replace(HOOK,"",1)==s
    return result.encode()
if __name__=="__main__":
    p=argparse.ArgumentParser();p.add_argument("original",type=Path);p.add_argument("output",type=Path);p.add_argument("--main",action="store_true");a=p.parse_args()
    with a.output.open("xb") as f:f.write(patch(a.original.read_bytes(),a.main))
    print("PASS diagnostic-only activity hook")
