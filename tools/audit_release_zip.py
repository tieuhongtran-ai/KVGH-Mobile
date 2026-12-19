"""Read-only audit of the pinned release ZIP. No APK build, no extraction."""
import argparse
import hashlib
import json
from pathlib import Path
import zipfile

PATCH_NAMES = "exprolesmesh guires exprolesanim models particles smodels audio audiosound common expscnmat scenes_copy_baling scenes_copy_songjin_ready scenes_copy_songjin_xiao scenes_maze_wuling scenes_world_bianjing scenes_world_daoxiangcun exprolescloth expscnmesh scenes scenes_copy_shamo scenes_world_baling scenes_world_chengdu scenes_world_linanfu scenesnav scenes_copy_fengxiangzhanchang scenes_copy_linhaiduchuan scenes_field_codiahoason scenes_field_taohuayuan scenes_maze_baishui scenes_maze_chiyoudong scenes_maze_diancang scenes_maze_jiguan scenes_maze_jinguang scenes_maze_shamomigong kvgh_maps_50_51_52_mat kvgh_maps_50_51_52_nav kvgh_maps_53_54_55_mat kvgh_maps_53_54_55_nav kvgh_maps_53_54_55_ui scenes_copy_shilianguta scenes_field_changbaishan scenes_field_chientruong1 scenes_field_huvo scenes_maze_binghedong scenes_maze_huolang scenes_maze_longyandong scenes_maze_qianxunta scenes_maze_xiangshui scenes_maze_yangjiaodong scenes_maze_yaowangdong kvgh_maps_50_51_52_ui scenes_copy_baihutang scenes_field_changbaishanjiao scenes_field_chientruong2 scenes_field_hoitruongliendau scenes_field_mogaoku scenes_maze_furongdong scenes_maze_luohantang scenes_maze_shanbaodong scenes_maze_xuanyuandong scenes_maze_yuhuadong scenes_field_lacdiep scenes_field_linhaixueyuan scenes_field_linyuguan scenes_field_qingchengshan scenes_maze_daqiudong scenes_maze_longgongdong scenes_maze_qinhuangling scenes_maze_tietamigong scenes_maze_xiangyang scenes_world_yonglezhen".split()
EXPECTED_PATCH = "bc1b3a4bb005ce5c676fc7ce161ec27370f46114987a6bb7ce2d6a65d08bd0de"
EXPECTED_AUDIO = "6468622dad46bd40e95d58236be82c9e3c320b83f37a89a19c578e7b8e8c0179"

def digest_rows(rows):
    return hashlib.sha256("".join(f"{p}\t{s}\t{h}\n" for p,(s,h) in sorted(rows.items())).encode()).hexdigest()

def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("zip", type=Path)
    args = parser.parse_args()
    cfg = json.loads((Path(__file__).resolve().parents[1]/"config/data-release.json").read_text())
    with args.zip.open("rb") as src:
        sha = hashlib.file_digest(src, "sha256").hexdigest()
    if args.zip.stat().st_size != cfg["bytes"] or sha != cfg["sha256"]:
        raise SystemExit("FAIL: whole archive size or SHA-256 mismatch")
    print("PASS: release size and SHA-256")
    root = cfg["archive_root"]
    expected = {"patch/"+n+".bdd" for n in PATCH_NAMES}
    patch, audio, other, bad = {}, {}, {}, []
    with zipfile.ZipFile(args.zip) as z:
        seen = set()
        for entry in z.infolist():
            if entry.is_dir():
                continue
            name = entry.filename
            if name.startswith(root):
                name = name[len(root):]
            if not name.startswith("files/"):
                continue
            name = name[6:]
            if not (name.startswith("patch/") and name.endswith(".bdd") or name.startswith("audio/") and name.endswith((".ogg",".wav"))):
                continue
            if any(p in ("", ".", "..") for p in name.split("/")) or "\\" in name or name in seen:
                bad.append("Invalid or duplicate resource path")
                continue
            seen.add(name)
            with z.open(entry) as f:
                row = (entry.file_size, hashlib.file_digest(f,"sha256").hexdigest())
            if name in expected:
                patch[name]=row
            elif name.startswith("audio/"):
                audio[name]=row
            else:
                other[name]=row
    checks = {
        "path_safety": not bad,
        "original_patch_71": len(patch)==71 and digest_rows(patch)==EXPECTED_PATCH,
        "original_audio_452": len(audio)==452 and digest_rows(audio)==EXPECTED_AUDIO,
        "mod_script": other.get("patch/script.bdd")== (cfg["expected_mod_script"]["bytes"],cfg["expected_mod_script"]["sha256"]),
        "settings_present": "patch/settings.bdd" in other,
    }
    print(json.dumps({"checks":checks,"patch_found":len(patch),"audio_found":len(audio),"extra_bdd_count":len(other),"missing_patch":sorted(expected-patch.keys()),"scope":"archive only; not a runtime or license test"},ensure_ascii=False,indent=2))
    if not all(checks.values()):
        raise SystemExit(1)
if __name__=="__main__":
    main()
