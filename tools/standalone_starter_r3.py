"""Standalone test economy patch. Does not enable dev/GM, VIP or payment entitlements."""
import argparse
import ast
import copy
import hashlib
from pathlib import Path
import zipfile

EXPECTED = "f56cb50e965213f8eca4e40722c0cdb3147d18687ebbe9ac639eea3b321775df"
OLD = '''        if PROFILE == "offline" and not ONLINE_PUBLIC and is_dev_build():
            conn.execute("UPDATE characters SET money=?, gold=?, gold_bind=?, extra_json=? WHERE char_id=?",
                         (1500000000, 1500000000, 1500000000, json.dumps({"khi_van_pts": 1500000000}), cid))'''
NEW = '''        if PROFILE == "offline" and not ONLINE_PUBLIC and (
            is_dev_build() or (os.environ.get("KVGH_MOBILE_RUNTIME", "").strip() == "1"
                               and os.environ.get("KVGH_ANDROID_ALONE", "").strip() == "1")
        ):
            # Custom economy for new standalone offline characters only; keep original GM, VIP and payment checks.
            conn.execute("UPDATE characters SET money=?, gold=?, gold_bind=?, extra_json=? WHERE char_id=?",
                         (1500000000, 1500000000, 1500000000, json.dumps({"khi_van_pts": 1500000000}), cid))
            print("[HKGH-MOD03] Initialized standalone offline starter economy", flush=True)'''
def patch(source, dest):
    if hashlib.sha256(source.read_bytes()).hexdigest()!=EXPECTED:
        raise ValueError("Unexpected R2 payload")
    with zipfile.ZipFile(source) as src, zipfile.ZipFile(dest,"x") as out:
        for e in src.infolist():
            b=src.read(e.filename)
            if e.filename=="Server/database.py":
                s=b.decode("utf-8").replace("\r\n","\n")
                if s.count(OLD)!=1:
                    raise ValueError("Unexpected source anchor")
                s=s.replace(OLD,NEW,1)
                ast.parse(s)
                compile(s,e.filename,"exec")
                b=(s.replace("\n","\r\n") if b"\r\n" in b else s).encode("utf-8")
            out.writestr(copy.copy(e),b)
    with zipfile.ZipFile(source) as src, zipfile.ZipFile(dest) as out:
        assert out.testzip() is None
        assert src.namelist()==out.namelist()
        assert [n for n in src.namelist() if src.read(n)!=out.read(n)]==["Server/database.py"]

if __name__=="__main__":
    p=argparse.ArgumentParser()
    p.add_argument("source",type=Path)
    p.add_argument("dest",type=Path)
    a=p.parse_args()
    patch(a.source,a.dest)
