"""Offline evidence check for the X9XD4002 backup. Reads only the three supplied files."""
from hashlib import sha256
from pathlib import Path
from struct import unpack_from
from uuid import UUID
from zlib import crc32
import json
import sys


def require(condition, message):
    if not condition:
        raise ValueError(message)


def analyze(rom, spi, nv):
    require(len(rom) == 0x800000 and len(spi) == 0x1000000, 'size mismatch')
    require(rom[0x80000:] == spi[0x880000:] and b'X9XD4002' in rom, 'code or ID mismatch')
    require(unpack_from('<I', spi, 16)[0] == 0x0FF0A55A, 'descriptor signature')
    regions = ((unpack_from('<I', spi, 20)[0] >> 16) & 255) * 16
    require(unpack_from('<I', spi, regions+4)[0] == 0x0fff0800, 'BIOS region mismatch')
    name_size, size = unpack_from('<II', nv)
    pos = name_size+8
    require((name_size, size, len(nv)) == (22, 0x17ec, 6178), 'unexpected .nv format')
    require(nv[8:pos].decode('utf-16le') == 'IntelSetup\0', 'variable name')
    require(UUID(bytes_le=nv[pos:pos+16]) == UUID('ec87d643-eba4-4bb5-a1e5-3f3e36b20da9'),
            'variable GUID')
    require(crc32(nv[:-4]) == unpack_from('<I', nv, len(nv)-4)[0], 'variable CRC')
    payload = nv[pos+20:-4]
    require(payload in rom[:0x80000] and payload in spi[0x800000:0x880000], 'variable absent')
    # Only this build has been audited. Do not infer field positions on a different PE.
    guid = UUID('6540f933-425f-464b-b4ad-b93a6ed0a8f5').bytes_le
    require(rom[0x5c4780:0x5c4790] == guid, 'OcInit FFS GUID')
    pe = rom[0x5c47b4:0x5c47b4+9824]
    digest = sha256(pe).hexdigest()
    require(digest == 'fe142b302812a60830c3e059933547641c534c8ca27113a2a8637e77862c7dde',
            'unreviewed OcInit')
    disp = lambda off: unpack_from('<i', pe, off)[0]
    gate = disp(0x3ac) - disp(0x381)
    ratio = disp(0xc09) - disp(0xbd3)
    require((gate, ratio) == (0x163f, 0x1661), 'unexpected EBP displacements')
    return dict(ocinit_sha256=digest, setup_length=len(payload),
                oc_feature=payload[gate], core_max_oc_ratio=payload[ratio],
                config_tdp=payload[0x1630], config_tdp_level=payload[0x1631],
                dmi_peg=payload[0x1301], adjust_pll=payload[0x17c1],
                xe_limits=unpack_from('<24H', payload, 0x16e7))


if __name__ == '__main__':
    if len(sys.argv) != 4:
        sys.exit('Usage: python check_xd4_firmware.py BIOS.rom SPI.bin IntelSetup.nv')
    print(json.dumps(analyze(*(Path(p).read_bytes() for p in sys.argv[1:])), indent=2))
