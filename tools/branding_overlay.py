"""Build a branding-only resource overlay for the verified original APK.
Usage: python tools/branding_overlay.py input.apk icon.webp output.zip
Requires Pillow. Does not modify or sign the input APK.
"""
import argparse
import hashlib
import io
import struct
import zipfile
from PIL import Image, ImageOps

EXPECTED = "7b52de8675c871bf80112f3d3e5dd2e3ef2e5fa0caa9a33917265f420655698e"
OLD = "Kiếm Võng Giang Hồ"
NEW = "Hiệp Khách Giang Hồ"

def length(n):
    if not 0 <= n <= 32767:
        raise ValueError("Unsupported string length")
    return bytes([n]) if n < 128 else bytes([128 | (n >> 8), n & 255])

def read_length(data, p):
    v = data[p]
    return (((v & 127) << 8) | data[p+1], p+2) if v & 128 else (v, p+1)

def pool_values(data):
    off = 12
    kind, hs, size, count, styles, flags, start, style_start = struct.unpack_from("<HHIIIIII", data, off)
    if (kind, hs, styles, flags, style_start) != (1, 28, 0, 256, 0):
        raise ValueError("Unexpected Android resource string pool")
    vals = []
    for i in range(count):
        pos = off + start + struct.unpack_from("<I", data, off+hs+4*i)[0]
        _, pos = read_length(data, pos)
        n, pos = read_length(data, pos)
        vals.append(data[pos:pos+n].decode("utf-8"))
    return size, vals

def rename_table(data):
    size, old = pool_values(data)
    if old.count(OLD) != 1:
        raise ValueError("Expected exactly one old launcher name")
    vals = [NEW if x == OLD else x for x in old]
    strings = bytearray()
    offsets = []
    for value in vals:
        raw = value.encode("utf-8")
        offsets.append(len(strings))
        strings += length(len(value.encode("utf-16le"))//2)+length(len(raw))+raw+b"\0"
    strings += b"\0"*((-len(strings))%4)
    start = 28+4*len(vals)
    pool = struct.pack("<HHIIIIII",1,28,start+len(strings),len(vals),0,256,start,0)
    pool += struct.pack("<"+"I"*len(vals),*offsets)+strings
    result = bytearray(data[:12]+pool+data[12+size:])
    struct.pack_into("<I",result,4,len(result))
    if pool_values(result)[1] != vals:
        raise ValueError("Resource readback mismatch")
    return bytes(result)

def main():
    p=argparse.ArgumentParser(description=__doc__)
    p.add_argument("apk")
    p.add_argument("icon")
    p.add_argument("output")
    a=p.parse_args()
    with open(a.apk,"rb") as f:
        if hashlib.file_digest(f,"sha256").hexdigest()!=EXPECTED:
            raise ValueError("Input APK SHA-256 mismatch")
    from pathlib import Path
    if Path(a.output).resolve() in (Path(a.apk).resolve(),Path(a.icon).resolve()):
        raise ValueError("Output must not overwrite input")
    with zipfile.ZipFile(a.apk) as src, Image.open(a.icon) as image:
        overlay={"resources.arsc":rename_table(src.read("resources.arsc"))}
        for name in src.namelist():
            if name.startswith("res/mipmap-") and name.endswith(".png"):
                with Image.open(io.BytesIO(src.read(name))) as original:
                    size=original.size
                resized=ImageOps.fit(image.convert("RGBA"),size,Image.Resampling.LANCZOS)
                out=io.BytesIO()
                resized.save(out,format="PNG")
                overlay[name]=out.getvalue()
        if len(overlay)!=16:
            raise ValueError("Unexpected icon inventory")
        with zipfile.ZipFile(a.output,"x",zipfile.ZIP_DEFLATED) as dest:
            for name,data in overlay.items():
                dest.writestr(name,data)
        with zipfile.ZipFile(a.output) as dest:
            if dest.testzip() is not None:
                raise ValueError("Overlay CRC failure")
            for name in dest.namelist():
                if name.endswith(".png"):
                    with Image.open(io.BytesIO(dest.read(name))) as x, Image.open(io.BytesIO(src.read(name))) as y:
                        if x.size!=y.size:
                            raise ValueError("Icon size mismatch: "+name)
    print("PASS: 16 resource entries; unsigned resource overlay only")

if __name__=="__main__":
    main()
