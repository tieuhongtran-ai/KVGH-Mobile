"""Rename the already verified plain MOD01 ZIP member; preserve all member payloads."""
import hashlib
import json
import subprocess
import sys
import zipfile
from pathlib import Path

source=Path(sys.argv[1])
cfg=json.loads(Path("config/data-release-v1.1.json").read_text())
old=cfg["archive_root"]+"files/patch/HKGH-MOD01-in-place-audit-script.bdd"
new=cfg["archive_root"]+cfg["expected_mod_script"]["path"]
def sha(path):
    with path.open("rb") as f: return hashlib.file_digest(f,"sha256").hexdigest()
assert source.stat().st_size==cfg["bytes"] and sha(source)==cfg["sha256"],"Input archive mismatch"
def catalog(z):
    names=z.namelist()
    assert len(names)==len(set(names)),"Duplicate ZIP paths"
    return {i.filename:(i.CRC,i.file_size,i.compress_size,i.compress_type) for i in z.infolist()}
def verify_mod(z,name):
    i=z.getinfo(name)
    with z.open(i) as f: h=hashlib.file_digest(f,"sha256").hexdigest()
    assert i.file_size==cfg["expected_mod_script"]["bytes"] and h==cfg["expected_mod_script"]["sha256"],"Wrong MOD01 bytes"
with zipfile.ZipFile(source) as z:
    before=catalog(z)
    assert old in before and new not in before,"Expected single misnamed MOD01"
    verify_mod(z,old)
# zipnote only renames a ZIP entry, preserving compressed payloads.
notes=subprocess.check_output(["zipnote",str(source)])
needle=("@ "+old+"\n").encode("utf-8")
assert notes.count(needle)==1,"Ambiguous ZIP member"
notes=notes.replace(needle,needle+("@="+new+"\n").encode("utf-8"),1)
subprocess.run(["zipnote","-w",str(source)],input=notes,check=True)
with zipfile.ZipFile(source) as z:
    after=catalog(z)
    expected=dict(before)
    expected[new]=expected.pop(old)
    assert after==expected,"ZIP members unexpectedly changed"
    verify_mod(z,new)
newhash=sha(source)
print(json.dumps({"renamed_from":old,"renamed_to":new,"members_preserved":len(after),"bytes":source.stat().st_size,"sha256":newhash,"mod_sha256":cfg["expected_mod_script"]["sha256"]}),flush=True)
cfg["sha256"]=newhash
cfg["bytes"]=source.stat().st_size
Path("config/data-release-v1.1.json").write_text(json.dumps(cfg,indent=2)+"\n")
