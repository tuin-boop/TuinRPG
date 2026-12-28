from pathlib import Path
import struct
p=Path(__file__).parent
text='namespace="ZDoom";\n'
points=[(-1024,-512),(-1024,1024),(1024,1024),(1024,-512)]
for x,y in points:text+=f'vertex {{x={x};y={y};}}\n'
text+='sector {heightfloor=0;heightceiling=256;texturefloor="FLOOR0_1";textureceiling="CEIL3_5";lightlevel=192;}\n'
for i in range(4):
 text+='sidedef {sector=0;texturemiddle="STONE2";}\n'
 text+=f'linedef {{v1={i};v2={(i+1)%4};sidefront={i};blocking=true;}}\n'
text+='thing {x=0;y=-128;angle=90;type=1;skill1=true;skill2=true;skill3=true;skill4=true;skill5=true;single=true;coop=true;}\n'
lumps=[('OLTEST',b''),('TEXTMAP',text.encode()),('ENDMAP',b'')]
body=b'';directory=b''
for name,data in lumps:
 directory+=struct.pack('<ii8s',12+len(body),len(data),name.encode().ljust(8,b'\0'));body+=data
(p/'maps').mkdir(exist_ok=True)
(p/'maps/OLTEST.wad').write_bytes(struct.pack('<4sii',b'PWAD',len(lumps),12+len(body))+body+directory)
