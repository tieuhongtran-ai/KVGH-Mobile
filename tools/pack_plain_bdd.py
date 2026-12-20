"""Repack authorized, unprotected UnityFS BDD TextAssets (Unity 2022 format 22).
Preserves object IDs, metadata and untouched objects. Rejects protected input.
"""
import argparse, hashlib, json, struct
from pathlib import Path
import lz4.block


def align(n, a): return (n+a-1)&~(a-1)
def sha(b): return hashlib.sha256(b).hexdigest()
def dec(b,n,f):
    r=b if (f&63)==0 else lz4.block.decompress(b,uncompressed_size=n) if (f&63) in (2,3) else None
    if r is None or len(r)!=n: raise ValueError('Unsupported block')
    return r

def unpack(raw):
    if not raw.startswith(b'UnityFS\0'+bytes(24)) or raw[32:40]!=b'UnityFS\0':
        raise ValueError('Only plain BDD; protected KVGHLOCK requires authorized exporter')
    b=raw[32:]; q=12
    for _ in range(2): q=b.index(0,q)+1
    total,c,u,flags=struct.unpack_from('>QIII',b,q)
    if total!=len(b) or flags&128 or not flags&64: raise ValueError('Unsupported bundle layout')
    p=align(q+20,16); info=dec(b[p:p+c],u,flags); p+=c
    if flags&512: p=align(p,16)
    n=struct.unpack_from('>I',info,16)[0]; at=20; chunks=[]
    for _ in range(n):
        u,c,f=struct.unpack_from('>IIH',info,at); at+=10
        chunks.append(dec(b[p:p+c],u,f)); p+=c
    if p!=len(b): raise ValueError('Trailing or missing bundle bytes')
    directory=info[at:]
    count,offset,length=struct.unpack_from('>IQQ',directory)
    data=b''.join(chunks)
    if count!=1 or offset!=0 or length!=len(data): raise ValueError('Expected one serialized file')
    return b[:q],flags,info[:16],directory,data

def objects(data):
    if struct.unpack_from('>I',data,8)[0]!=22 or data[16]!=0: raise ValueError('Expected little-endian serialized v22')
    meta,total,base,_=struct.unpack_from('>IQQQ',data,20)
    if total!=len(data) or base<48+meta: raise ValueError('Bad serialized header')
    q=data.index(0,48)+1
    platform,tree,n=struct.unpack_from('<i?i',data,q); q+=9
    if not tree: raise ValueError('Type tree required')
    types=[]
    for _ in range(n):
        cid,_,_=struct.unpack_from('<i?h',data,q); q+=7
        if cid==114: q+=16
        q+=16; nodes,strings=struct.unpack_from('<ii',data,q); q+=8+32*nodes+strings
        deps=struct.unpack_from('<i',data,q)[0]; q+=4+4*deps; types.append(cid)
    count=struct.unpack_from('<i',data,q)[0]; q+=4; rows=[]
    for _ in range(count):
        q=align(q,4); pid,off,size,t=struct.unpack_from('<qQIi',data,q)
        if off+size>len(data)-base or not 0<=t<len(types): raise ValueError('Bad object table')
        rows.append((q,pid,off,size,t,types[t])); q+=24
    if q>base or len({r[1] for r in rows})!=count: raise ValueError('Bad object IDs')
    return base,rows

def text_fields(obj):
    n=struct.unpack_from('<I',obj)[0]; q=align(4+n,4); size=struct.unpack_from('<I',obj,q)[0]
    if q+4+size>len(obj): raise ValueError('Invalid TextAsset')
    return obj[4:4+n].decode('utf-8'),q,size

def replace(data,replacements):
    base,rows=objects(data); head=bytearray(data[:base]); out=bytearray(); seen=set(); old_end=0
    for at,pid,off,size,t,cid in sorted(rows,key=lambda r:r[2]):
        if off<old_end or any(data[base+old_end:base+off]): raise ValueError('Unexpected object padding')
        obj=data[base+off:base+off+size]; old_end=off+size
        if cid==49:
            name,q,n=text_fields(obj)
            if name in replacements:
                if name in seen: raise ValueError('Duplicate TextAsset')
                seen.add(name); payload=replacements[name]
                suffix=obj[align(q+4+n,4):]
                obj=obj[:q]+struct.pack('<I',len(payload))+payload
                obj+=bytes(align(len(obj),4)-len(obj))+suffix
        out+=bytes(align(len(out),8)-len(out)); struct.pack_into('<QI',head,at+8,len(out),len(obj)); out+=obj
    if seen!=set(replacements): raise ValueError('Missing requested assets: '+str(set(replacements)-seen))
    out+=data[base+old_end:]; struct.pack_into('>Q',head,24,base+len(out)); result=bytes(head)+out
    _,new=objects(result); assert [(r[1],r[4],r[5]) for r in rows]==[(r[1],r[4],r[5]) for r in new]
    for a,b in zip(rows,new):
        old=data[base+a[2]:base+a[2]+a[3]]; cur=result[base+b[2]:base+b[2]+b[3]]
        name=text_fields(old)[0] if a[5]==49 else None
        if name not in replacements: assert old==cur
        else:
            _,q,n=text_fields(cur); assert cur[q+4:q+4+n]==replacements[name]
    return result,len(rows)

def pack(raw,replacements):
    prefix,flags,tag,directory,data=unpack(raw); payload,count=replace(data,replacements)
    directory=directory[:12]+struct.pack('>Q',len(payload))+directory[20:]
    chunks=[payload[i:i+131072] for i in range(0,len(payload),131072)]; encoded=[lz4.block.compress(x,store_size=False) for x in chunks]
    info=tag+struct.pack('>I',len(chunks))+b''.join(struct.pack('>IIH',len(a),len(b),2) for a,b in zip(chunks,encoded))+directory
    compressed=lz4.block.compress(info,store_size=False); flags=(flags&~63)|2
    h=prefix+struct.pack('>QIII',0,len(compressed),len(info),flags); h+=bytes(align(len(h),16)-len(h))
    body=h+compressed
    if flags&512: body+=bytes(align(len(body),16)-len(body))
    body+=b''.join(encoded); body=body[:len(prefix)]+struct.pack('>Q',len(body))+body[len(prefix)+8:]
    result=raw[:32]+body
    assert unpack(result)[-1]==payload
    return result,count

def main():
    p=argparse.ArgumentParser(description=__doc__); p.add_argument('input',type=Path); p.add_argument('output',type=Path); p.add_argument('--replace',action='append',default=[],metavar='ASSET=FILE'); a=p.parse_args()
    repl={}
    for item in a.replace:
        name,path=item.split('=',1)
        if name in repl: raise ValueError('Duplicate replacement')
        repl[name]=Path(path).read_bytes()
    result,n=pack(a.input.read_bytes(),repl)
    with a.output.open('xb') as f: f.write(result)
    print(json.dumps({'objects':n,'modified':sorted(repl),'sha256':sha(result),'scope':'plain BDD only; not protected runtime export'}))

if __name__=='__main__': main()
