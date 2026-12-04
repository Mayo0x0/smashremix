#!/usr/bin/env python3
"""Rebuild the exact K76 Tag Tug menu file 0006 from its upstream asset + new art.
No K76 ROM, retained parent ROM or extracted original file is needed at build time.
This is transitional asset preparation, not yet the upstream SSB packing workflow.
"""
from pathlib import Path
import sys,struct,hashlib
HERE=Path(__file__).resolve().parent
ROOT=HERE.parents[3]
sys.path.insert(0,str(ROOT/'scripts'))
from SSB import VPK

def build():
    # Native file table: each entry is 12 bytes, offsets are relative to data.
    rom=(ROOT/'roms/original.z64').read_bytes()
    table=struct.unpack_from('>I',rom,0x41F08)[0]
    n=(struct.unpack_from('>H',rom,0x527EA)[0]<<16)+struct.unpack_from('>h',rom,0x527FA)[0]
    offset,reloc,packed_words,external,decoded_words=struct.unpack_from('>I4H',rom,table+6*12)
    assert offset>>31 and reloc==334 and external==0xffff
    start=table+(n+1)*12+(offset&0x7fffffff)
    data=bytearray(VPK.dec_file(rom[start:start+packed_words*4]))
    assert len(data)==decoded_words*4==37880
    assert hashlib.sha256(data).hexdigest()=='2771c22d5ee17cef56ae0f8e97fa7b20f0b004193ec291f9b7465575fda767c4'
    # The new 148x23 title has a 160-pixel stride. Each byte packs two
    # intensities. Odd rows exchange adjacent 32-bit words for N64 layout.
    rows=(HERE/'menu_title.i4.txt').read_text().splitlines()
    assert len(rows)==23 and all(len(r)==160 for r in rows)
    bitmap=bytearray()
    for y,text in enumerate(rows):
        row=bytes.fromhex(text)
        if y&1:row=b''.join(row[x+4:x+8]+row[x:x+4] for x in range(0,len(row),8))
        bitmap.extend(row)
    assert hashlib.sha256(bitmap).hexdigest()=='96211377185f09bb5ef592c4dc23d244ca739abec72118495ad81599097c55af'
    pixel_offset=len(data); descriptor=pixel_offset+len(bitmap); footer=descriptor+16
    # Link the existing relocation list to the appended bitmap descriptor.
    struct.pack_into('>H',data,len(data)-12,(descriptor+8)//4)
    data.extend(bitmap)
    width,stride,height=148,160,23
    data.extend(struct.pack('>HHIIHH',width,stride,0,((footer+52)//4<<16)|(pixel_offset//4),height,0))
    # Native sprite footer: preserve original K76 fields and texture format.
    data.extend(struct.pack('>16I',0,(width<<16)|height,0x3F800000,0x3F800000,0,0x02201234,0xFFFFFFFF,0,0,1,0x00010024,(height<<16)|height,0x04000000,0xFFFF0000|descriptor//4,0xDF000000,0))
    assert len(data)==39800
    assert hashlib.sha256(data).hexdigest()=='210f1baf7f7c179a0266c217c4aafd8afdc7e45c232b0f46552b812b3b80f724'
    out=ROOT/'build/tag_tug_menu_file_0006.bin';out.parent.mkdir(exist_ok=True);out.write_bytes(data)
    return out
if __name__=='__main__':print(build())
