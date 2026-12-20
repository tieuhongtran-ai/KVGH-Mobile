"""Prepare R4 local-test economy and sanitized runtime diagnostics. No entitlement changes."""
import argparse, ast, copy, hashlib, zipfile
from pathlib import Path
EXPECTED="eb940aa1f7137bf8ba5abbf41f2e50e2ebfaa9bfdab37f70102cdae17a4a0343"
OLD='''        if PROFILE == "offline" and not ONLINE_PUBLIC and (
            is_dev_build() or (os.environ.get("KVGH_MOBILE_RUNTIME", "").strip() == "1"
                               and os.environ.get("KVGH_ANDROID_ALONE", "").strip() == "1")
        ):'''
NEW='''        _hkgh_local_test = (
            PROFILE == "offline" and not ONLINE_PUBLIC
            and not is_lan_lockout_for_db()
            and (is_dev_build() or (
                os.environ.get("KVGH_MOBILE_RUNTIME", "") == "1"
                and __import__("gamedata").BIND_HOST == "127.0.0.1"))
        )
        if _hkgh_local_test:'''
BOOT='''    import database
    from hkgh_r4_diag import event as _hkgh_event
    _hkgh_event("BOOT", profile="offline" if gamedata.PROFILE == "offline" else "other",
                public=int(gamedata.ONLINE_PUBLIC), mobile=1, dev=int(gamedata.is_dev_build()))
    _hkgh_event("DB_LOADED", revision=getattr(database, "HKGH_TEST_REVISION", "stock"))'''
DIAG='''# R4 diagnostic events contain only whitelisted status fields, no identifiers.
import os
_ALLOWED = {"BOOT", "DB_LOADED", "CREATE_RESULT"}
def event(kind, **fields):
    if kind not in _ALLOWED:
        return
    try:
        if any(not str(v).replace("_","").isalnum() for v in fields.values()):
            return
        root = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
        path = os.path.join(root,"hkgh_r4_events.log")
        with open(path, "w" if kind == "BOOT" else "a", encoding="ascii") as f:
            f.write(kind+" "+" ".join(k+"="+str(v) for k,v in fields.items())+"\\n")
    except Exception:
        pass
'''
def once(s,a,b):
    if s.count(a)!=1: raise ValueError("Unexpected source anchor")
    return s.replace(a,b,1)
def patch(src,dst):
    if hashlib.sha256(src.read_bytes()).hexdigest()!=EXPECTED: raise ValueError("Wrong R3 input")
    with zipfile.ZipFile(src) as z, zipfile.ZipFile(dst,"x") as out:
        for e in z.infolist():
            b=z.read(e.filename)
            if e.filename=="Server/database.py":
                s=b.decode("utf-8").replace("\r\n","\n")
                s=once(s,OLD,NEW)
                s=once(s,'import random\n','import random\nHKGH_TEST_REVISION = "R4"\n')
                anchor='        created_char = dict(conn.execute("SELECT * FROM characters WHERE char_id=?", (cid,)).fetchone())'
                s=once(s,anchor,anchor+'''
        try:
            from hkgh_r4_diag import event as _hkgh_event
            _hkgh_event("CREATE_RESULT", applied=int(_hkgh_local_test),
                        money=int(created_char.get("money",0)), gold=int(created_char.get("gold",0)),
                        gold_bind=int(created_char.get("gold_bind",0)),
                        khi_van=int(json.loads(created_char.get("extra_json") or "{}").get("khi_van_pts",0)))
        except Exception:
            pass''')
                ast.parse(s); compile(s,e.filename,"exec")
                b=(s.replace("\n","\r\n") if b"\r\n" in b else s).encode()
            elif e.filename=="Server/mobile_server_boot.py":
                s=b.decode("utf-8").replace("\r\n","\n")
                s=once(s,"    import database",BOOT)
                ast.parse(s); compile(s,e.filename,"exec")
                b=(s.replace("\n","\r\n") if b"\r\n" in b else s).encode()
            out.writestr(copy.copy(e),b)
        compile(DIAG,"hkgh_r4_diag.py","exec")
        out.writestr("Server/hkgh_r4_diag.py",DIAG,compress_type=zipfile.ZIP_DEFLATED)
    with zipfile.ZipFile(src) as z,zipfile.ZipFile(dst) as out:
        assert out.testzip() is None
        assert set(out.namelist())-set(z.namelist())=={"Server/hkgh_r4_diag.py"}
        assert set(z.namelist())<=set(out.namelist())
        assert {n for n in z.namelist() if z.read(n)!=out.read(n)}=={"Server/database.py","Server/mobile_server_boot.py"}
    print("PASS R4 local-only test economy and sanitized diagnostics")
if __name__=="__main__":
    p=argparse.ArgumentParser();p.add_argument("source",type=Path);p.add_argument("dest",type=Path)
    a=p.parse_args();patch(a.source,a.dest)
