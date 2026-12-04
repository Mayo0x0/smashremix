#!/usr/bin/env python3
"""Rebuild K76's Tag Tug CSS title file from upstream file 0012 and editable art.
The historical VPK token schedule is preserved as structured compression metadata,
not compressed payload bytes. Literals come from the reconstructed asset; every
back-reference is checked. A different asset needs a newly generated schedule.
"""
from pathlib import Path
import sys,struct,hashlib,json
HERE=Path(__file__).resolve().parent
ROOT=HERE.parents[3]
sys.path.insert(0,str(ROOT/'scripts'))
from SSB import VPK

class BitWriter:
    def __init__(self): self.data=bytearray(); self.used=0
    def write(self,value,width):
        assert 0<=value<1<<width
        for bit in range(width-1,-1,-1):
            if self.used==0:self.data.append(0)
            self.data[-1]|=((value>>bit)&1)<<(7-self.used)
            self.used=(self.used+1)%8

def encode_tree(writer,tokens):
    """Emit the native VPK postfix tree and return leaf-index paths/widths."""
    stack=[]
    for index,width in enumerate(tokens):
        if width is None:
            writer.write(1,1);right,left=stack.pop(),stack.pop();stack.append((left,right))
        else:
            writer.write(0,1);writer.write(width,8);stack.append((index,width,'leaf'))
    assert len(stack)==1;writer.write(1,1)
    paths={}
    def walk(node,prefix):
        if len(node)==3:paths[node[0]]=(prefix,node[1]);return
        walk(node[0],prefix+(0,));walk(node[1],prefix+(1,))
    walk(stack[0],());return paths

def encode(data,recipe):
    assert recipe['format']=='vpk0' and recipe['sample_length']==0
    writer=BitWriter();writer.write(0,8)
    distances=encode_tree(writer,recipe['distance_tree']);lengths=encode_tree(writer,recipe['length_tree'])
    def field(paths,index,value):
        path,width=paths[index]
        for bit in path:writer.write(bit,1)
        writer.write(value,width)
    pos=0
    for token in recipe['tokens']:
        if isinstance(token,int):
            for value in data[pos:pos+token]:writer.write(0,1);writer.write(value,8)
            pos+=token
        else:
            di,dist,li,count=token
            assert 0<dist<=pos and 0<count and pos+count<=len(data)
            assert all(data[i]==data[i-dist] for i in range(pos,pos+count)), (pos,dist,count)
            writer.write(1,1);field(distances,di,dist);field(lengths,li,count);pos+=count
    assert pos==len(data)
    result=b'vpk0'+struct.pack('>I',len(data))+writer.data
    assert len(result)<=recipe['packed_size']
    return result.ljust(recipe['packed_size'],b'\0')

def build():
    rom=(ROOT/'roms/original.z64').read_bytes()
    table=struct.unpack_from('>I',rom,0x41F08)[0]
    n=(struct.unpack_from('>H',rom,0x527EA)[0]<<16)+struct.unpack_from('>h',rom,0x527FA)[0]
    offset,reloc,packed_words,external,decoded_words=struct.unpack_from('>I4H',rom,table+18*12)
    assert offset>>31 and reloc==158 and external==0xffff
    start=table+(n+1)*12+(offset&0x7fffffff)
    data=bytearray(VPK.dec_file(rom[start:start+packed_words*4]))
    assert len(data)==decoded_words*4==12592
    assert hashlib.sha256(data).hexdigest()=='c80fb28ae61b87f51a24aaca1c76c296e2a06734d676c33f9ab235949246754d'
    # New CSS title: 48x11 I4, 48-pixel stride, native odd-row word exchange.
    rows=(HERE/'css_title.i4.txt').read_text().splitlines()
    assert len(rows)==11 and all(len(r)==48 for r in rows)
    bitmap=bytearray()
    for y,text in enumerate(rows):
        row=bytes.fromhex(text)
        if y&1:row=b''.join(row[x+4:x+8]+row[x:x+4] for x in range(0,len(row),8))
        bitmap.extend(row)
    assert hashlib.sha256(bitmap).hexdigest()=='293f02ee4532fe6b7e0f36a260588b30a46061fe7322b2a8c9c344f1a3a689af'
    pixel_offset=len(data);descriptor=pixel_offset+len(bitmap);footer=descriptor+16
    struct.pack_into('>H',data,len(data)-12,(descriptor+8)//4)
    data.extend(bitmap);width,stride,height=48,48,11
    data.extend(struct.pack('>HHIIHH',width,stride,0,((footer+52)//4<<16)|(pixel_offset//4),height,0))
    data.extend(struct.pack('>16I',0,(width<<16)|height,0x3F800000,0x3F800000,0,0x02201234,0xFFFFFFFF,0,0,1,0x00010024,(height<<16)|height,0x04000000,0xFFFF0000|descriptor//4,0,0))
    assert len(data)==12936
    assert hashlib.sha256(data).hexdigest()=='0df319423e70adef1cb3e3855aff00f31904971d25c61ccc030bcb65731db47a'
    packed=encode(data,json.loads((HERE/'compression_recipe.json').read_text()))
    assert hashlib.sha256(packed).hexdigest()=='4c80d87e4947c9d0cd5aca99d3d500a073d987541d673d39ebb5ee4e69987f22'
    assert bytes(VPK.dec_file(packed))==data
    out=ROOT/'build/tag_tug_css_file_0012.vpk';out.parent.mkdir(exist_ok=True);out.write_bytes(packed)
    return out
if __name__=='__main__':print(build())
