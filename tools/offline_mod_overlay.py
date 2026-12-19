"""Create offline UI and authorized-dev starting balance source overlay.
Usage: python tools/offline_mod_overlay.py input.apk output.zip
No APK signing, entitlement changes, or edits to existing saves.
"""
import argparse
import ast
import hashlib
import io
import json
import zipfile
from pathlib import Path

APK_SHA = "7b52de8675c871bf80112f3d3e5dd2e3ef2e5fa0caa9a33917265f420655698e"
CAP = 2_000_000_000

def once(s, old, new):
    if s.count(old) != 1:
        raise ValueError("Unexpected source anchor: " + old[:100])
    return s.replace(old, new, 1)

def offer_payload(s):
    anchor = "    " + '"""' + "Tạo payload STC 2270 " + chr(96) + "type='kvgh_unlock'" + chr(96) + ' (< 1ms, KHÔNG gọi HTTP đồng bộ).' + '"""' + "\n"
    s = once(s, anchor, anchor +
             '    from gamedata import PROFILE as _mod_profile\n'
             '    hide_offers = _mod_profile == "offline" and not ONLINE_PUBLIC\n')
    s = once(s, '"timed_offers": [] if is_guest_lan else', '"timed_offers": [] if (hide_offers or is_guest_lan) else')
    s = once(s, '"has_any_offer": 0 if (is_guest_lan or (in_lan and not sess_locked))', '"has_any_offer": 0 if (hide_offers or is_guest_lan or (in_lan and not sess_locked))')
    s = once(s, '"countdown_rem_sec": 0 if (is_guest_lan or (in_lan and not sess_locked))', '"countdown_rem_sec": 0 if (hide_offers or is_guest_lan or (in_lan and not sess_locked))')
    return once(s, '"open_offer_panel": 1 if open_offer_panel else 0,', '"open_offer_panel": 1 if (open_offer_panel and not hide_offers) else 0,')

def game_notices(s):
    s = once(s, '            if combo_active:\n                self.send_hud(', 
             '            if PROFILE == "offline" and not ONLINE_PUBLIC:\n'
             '                self.send_hud(f"[c=ffcc00]Đại hiệp đã đạt giới hạn Cấp {st[\'cap\']}.[c]")\n'
             '            elif combo_active:\n                self.send_hud(')
    return once(s, '                                        "[c=00ffcc]Mở khóa Đẳng Cấp (29.000đ) để nhận trọn toàn bộ kinh nghiệm ngay![c]"',
                '                                        + ("" if PROFILE == "offline" and not ONLINE_PUBLIC else "[c=00ffcc]Mở khóa Đẳng Cấp (29.000đ) để nhận trọn toàn bộ kinh nghiệm ngay![c]")')

def starter_balances(s):
    return once(s, '        cid = cur.lastrowid\n        try:\n            if valid_specs:',
                '        cid = cur.lastrowid\n'
                '        if PROFILE == "offline" and not ONLINE_PUBLIC and is_dev_build():\n'
                '            conn.execute("UPDATE characters SET money=?, gold=?, gold_bind=?, extra_json=? WHERE char_id=?",\n'
                '                         (1500000000, 1500000000, 1500000000, json.dumps({"khi_van_pts": 1500000000}), cid))\n'
                '        try:\n            if valid_specs:')

def cap_boss_points(s):
    return once(offer_payload(s), 'new_pts = max(0, cur_pts + add_pts)', 'new_pts = min(2_000_000_000, max(0, cur_pts + add_pts))')

def cap_escort_points(s):
    return once(s, 'extra["khi_van_pts"] = max(0, int(extra.get("khi_van_pts", 0) or 0)) + kv',
                'extra["khi_van_pts"] = min(2_000_000_000, max(0, int(extra.get("khi_van_pts", 0) or 0)) + kv)')

def cap_mail_points(s):
    return once(s, 'extra["khi_van_pts"] = max(0, int(extra.get("khi_van_pts", 0) or 0)) + pts["khi_van"]',
                'extra["khi_van_pts"] = min(2_000_000_000, max(0, int(extra.get("khi_van_pts", 0) or 0)) + pts["khi_van"])')

def shop_response(s):
    s = game_notices(s)
    old = '''            except InventoryError as e:
                self.send_hud(f"[c=ff4444]{e}[c]")
            if req_id is not None:
                resp_pkt = {"rst": 0, "ret": 0}'''
    new = '''            except InventoryError as e:
                self.send_hud(f"[c=ff4444]{e}[c]")
                if req_id is not None:
                    self.send_stc(2215, {"rst": -1, "ret": -1}, FMT_LUA, req_id=req_id)
                return
            if req_id is not None:
                resp_pkt = {"rst": 0, "ret": 0}'''
    return once(s, old, new)

TRANSFORMS = {"Server/npc_and_gm.py": cap_boss_points, "Server/game_server.py": shop_response,
              "Server/database.py": starter_balances, "Server/van_tieu.py": cap_escort_points,
              "Server/mail_panel.py": cap_mail_points}

def make_overlay(apk, output):
    apk, output = Path(apk), Path(output)
    with apk.open("rb") as f:
        if hashlib.file_digest(f, "sha256").hexdigest() != APK_SHA:
            raise ValueError("Wrong source APK")
    if output.resolve() == apk.resolve():
        raise ValueError("Cannot overwrite source")
    with zipfile.ZipFile(apk) as a, zipfile.ZipFile(io.BytesIO(a.read("assets/kvgh_py_env.zip"))) as original:
        changes = {}
        for name, transform in TRANSFORMS.items():
            raw = original.read(name)
            before = raw.decode("utf-8").replace("\r\n", "\n")
            after = transform(before)
            ast.parse(after, filename=name)
            compile(after, name, "exec")
            if b"\r\n" in raw:
                after = after.replace("\n", "\r\n")
            changes[name] = after.encode("utf-8")
        with zipfile.ZipFile(output, "x", zipfile.ZIP_DEFLATED) as dest:
            for name, raw in changes.items():
                dest.writestr(name, raw)
    with zipfile.ZipFile(output) as dest:
        if dest.testzip() is not None:
            raise ValueError("Overlay CRC failure")
    return list(changes)

if __name__ == "__main__":
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument("apk")
    p.add_argument("output")
    args = p.parse_args()
    print("Overlay:", make_overlay(args.apk, args.output))
