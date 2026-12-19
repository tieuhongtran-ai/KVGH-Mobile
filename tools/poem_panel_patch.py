"""MOD-01 source-only patch for the exact original Drive script.bdd.
Requires Python 3 and lz4. Default: validate and transform in memory.
Optional --output-dir writes the two modified Lua sources, not a BDD or APK.
"""
import argparse
import hashlib
from pathlib import Path
import re
import struct
import lz4.block

BDD_SHA = "b41f79aa04d15b78b3ab515e78fcf54910f33cec7842199683123cafee416a1e"
EXPECTED = {
    "ui_primary_uilogic.lua": ("ba064bac206aa7a58bc3d2cdfd7f25ce21ef8226cff13d3f5415816c0980585b",
                               "f7469f7fc8a20205ff0d23356d1ec1bd3ebeceb64cdf117b220027d753096077"),
    "ui_primary_high.lua": ("b613a09c00d258569470e7cc9188223ec90fd1f03302d084f8c44e7958d0c6ac",
                            "84a274d63069f57d2c0c8110ad968400b111b0c27f353b4e4bef0a69ae9cd251"),
}

def digest(raw):
    return hashlib.sha256(raw).hexdigest()

def decompress(raw, size, flags):
    if flags & 63 == 0:
        result = raw
    elif flags & 63 in (2, 3):
        result = lz4.block.decompress(raw, uncompressed_size=size)
    else:
        raise ValueError("Unsupported UnityFS compression")
    if len(result) != size:
        raise ValueError("Block length mismatch")
    return result

def unpack(raw):
    if digest(raw) != BDD_SHA:
        raise ValueError("Unexpected script.bdd SHA-256")
    b = raw[32:]
    if not b.startswith(b"UnityFS\0"):
        raise ValueError("Unexpected UnityFS header")
    p = 12
    for _ in range(2):
        p = b.index(0, p) + 1
    size, compressed, expanded, flags = struct.unpack_from(">QIII", b, p)
    p = (p + 20 + 15) & ~15
    if flags & 128:
        raise ValueError("Unsupported end-of-file block directory")
    info = decompress(b[p:p+compressed], expanded, flags)
    p += compressed
    if flags & 512:
        p = (p + 15) & ~15
    count = struct.unpack_from(">I", info, 16)[0]
    q = 20
    chunks = []
    for _ in range(count):
        u, c, f = struct.unpack_from(">IIH", info, q)
        q += 10
        chunks.append(decompress(b[p:p+c], u, f))
        p += c
    return b"".join(chunks)

def asset(data, name, anchor):
    p = data.index(anchor)
    matches = []
    key = name.encode()
    for match in re.finditer(re.escape(key), data):
        i = match.start()
        if i >= 4 and struct.unpack_from("<I", data, i-4)[0] == len(key):
            q = (i + len(key) + 3) & ~3
            length = struct.unpack_from("<I", data, q)[0]
            if q+4 <= p < q+4+length <= len(data):
                matches.append(data[q+4:q+4+length])
    if len(matches) != 1 or digest(matches[0]) != EXPECTED[name][0]:
        raise ValueError("Original Lua asset mismatch: " + name)
    return matches[0]

REFRESH = '''local function RefreshOfferHudBtn()
    local ob = KH.offerBtn
    if not ob or not JXM.Check(ob) then return end
    KH.vis.offer = true
    KH.offerMode = "poem"
    ob:UILabel_SetText("Thơ vui", "Label (1)")
    if KH.offerCdGo and JXM.Check(KH.offerCdGo) then
        KH.offerCdGo.GO_active = false
        ob:UILabel_SetText("", "lblOfferCd")
    end
    ApplyBadgeDot("offer", 0)
    KvghPackTaskbar()
end
'''.encode()

CLICK = '''KH.offerBtn, KH.offerCdGo = MakeBarIcon("btnOffer", "gs_icon_shop", "Thơ vui", WHITE, function()
            if _G.KvghCloseTopEngPanel then pcall(_G.KvghCloseTopEngPanel) end
            if _G.KvghOpenPoemPanel then _G.KvghOpenPoemPanel() end
        end, "lblOfferCd", actBar)'''.encode()

def span(src, start, end, replacement, inclusive=False):
    if src.count(start) != 1 or src.count(end) != 1:
        raise ValueError("Unexpected Lua anchor count")
    i = src.index(start)
    j = src.index(end, i) + (len(end) if inclusive else 0)
    return src[:i] + replacement + src[j:]

def transform(data, poem):
    logic_name = "ui_primary_uilogic.lua"
    high_name = "ui_primary_high.lua"
    logic = asset(data, logic_name, b"local function EnsureOfferPanel()")
    high = asset(data, high_name, b"local function RefreshOfferHudBtn()")
    marker = b"_G.KvghOpenOfferPanel = OpenOfferPanel"
    if logic.count(marker) != 1:
        raise ValueError("Unexpected original offer export")
    modified_logic = logic.replace(marker, marker + b"\n\n" + poem, 1)
    modified_high = span(high, b"local function RefreshOfferHudBtn()",
                         b"_G.KvghRefreshOfferHudBtn = RefreshOfferHudBtn", REFRESH)
    modified_high = span(modified_high, b'KH.offerBtn, KH.offerCdGo = MakeBarIcon("btnOffer",',
                         b'end, "lblOfferCd", actBar)', CLICK, inclusive=True)
    result = {logic_name: modified_logic, high_name: modified_high}
    for name, raw in result.items():
        if digest(raw) != EXPECTED[name][1]:
            raise ValueError("Patched Lua source mismatch: " + name)
    return result

def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("script_bdd", type=Path)
    parser.add_argument("--output-dir", type=Path)
    args = parser.parse_args()
    poem = (Path(__file__).resolve().parents[1] / "mods/mod01/poem-panel.lua").read_bytes()
    result = transform(unpack(args.script_bdd.read_bytes()), poem)
    for name, raw in result.items():
        print("PASS", name, len(raw), digest(raw))
    if args.output_dir is not None:
        args.output_dir.mkdir(parents=True, exist_ok=True)
        for name, raw in result.items():
            with (args.output_dir / name).open("xb") as f:
                f.write(raw)

if __name__ == "__main__":
    main()
