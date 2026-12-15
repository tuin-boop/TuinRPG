"""Small real door-and-lift map for route learning and pursuit tests."""
from pathlib import Path
import struct

root = Path(__file__).resolve().parent
xs = [0, 256, 288, 544, 672, 800, 928, 1408, 1664]
ys = [0, 64, 96, 160, 192, 256]
cells = {}
for x in range(len(xs)-1):
    for y in range(5):
        sector = 0 if x == 0 else 1 if x == 1 and y == 2 else 2 if x == 2 else 3 if x == 3 and 1 <= y <= 3 else 4 if x in (4,5) else 5 if x == 7 else None
        if sector is not None:
            cells[x, y] = sector

edges = {}
for (x, y), sector in cells.items():
    corners = [(xs[x], ys[y]), (xs[x], ys[y+1]), (xs[x+1], ys[y+1]), (xs[x+1], ys[y])]
    for a, b in zip(corners, corners[1:] + corners[:1]):
        edges.setdefault(tuple(sorted([a, b])), []).append((a, b, sector))

vertices, sides, lines = [], [], []
def vertex(p):
    if p not in vertices:
        vertices.append(p)
    return vertices.index(p)

for entries in edges.values():
    a, b, sector = entries[0]
    portal_line = a[0] == b[0] == 800 and min(a[1],b[1]) == 96
    if len(entries) == 2 and entries[1][2] == sector and not portal_line:
        continue
    front = len(sides)
    sides.append((sector, len(entries) == 1))
    back = -1
    if len(entries) == 2:
        back = len(sides)
        sides.append((entries[1][2], False))
    line_id = 1002 if portal_line else 1000 if a[0] == b[0] == 256 and min(a[1], b[1]) == 96 else 1001 if a[0] == b[0] == 544 and min(a[1], b[1]) == 96 else 0
    lines.append((vertex(a), vertex(b), front, back, line_id))

text = ['namespace = "ZDoom";']
for x, y in vertices:
    text.append(f'vertex {{ x={x}; y={y}; }}')
for index in range(6):
    floor = 128 if index in (3, 4, 5) else 0
    ceiling = 0 if index == 1 else 256 if index in (3, 4, 5) else 128
    text.append(f'sector {{ heightfloor={floor}; heightceiling={ceiling}; texturefloor="FLOOR0_1"; textureceiling="CEIL3_5"; lightlevel=192; id={1 if index==3 else 0}; }}')
for sector, wall in sides:
    text.append(f'sidedef {{ sector={sector}; texturemiddle="{"STARTAN3" if wall else "-"}"; texturetop="STARTAN3"; texturebottom="STARTAN3"; }}')
for v1, v2, front, back, line_id in lines:
    text.append(f'linedef {{ v1={v1}; v2={v2}; sidefront={front}; sideback={back}; twosided={str(back>=0).lower()}; blocking={str(back<0).lower()}; id={line_id}; playeruse={str(line_id in (1000,1001)).lower()}; playercross={str(line_id==1002).lower()}; repeatspecial={str(line_id in (1000,1001)).lower()}; }}')
text.append('thing { x=96; y=128; angle=0; type=1; skill1=true; skill2=true; skill3=true; skill4=true; skill5=true; single=true; coop=true; dm=true; }')
text.append('thing { x=1460; y=128; angle=0; type=14; id=77; skill1=true; skill2=true; skill3=true; skill4=true; skill5=true; single=true; coop=true; dm=true; }')

lumps = [('TPNAV', b''), ('TEXTMAP', '\n'.join(text).encode()), ('ENDMAP', b'')]
payload = bytearray(b'PWAD' + struct.pack('<ii', len(lumps), 0))
directory = bytearray()
for name, data in lumps:
    directory += struct.pack('<ii8s', len(payload), len(data), name.encode().ljust(8, b'\0'))
    payload += data
struct.pack_into('<i', payload, 8, len(payload))
payload += directory
(root / 'maps').mkdir(exist_ok=True)
(root / 'maps' / 'TPNAV.wad').write_bytes(payload)
