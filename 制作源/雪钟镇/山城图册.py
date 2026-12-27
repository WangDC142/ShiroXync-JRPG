from layout import *
s=['<svg xmlns="http://www.w3.org/2000/svg" width="1680" height="1104" viewBox="-95 -52.115 186 122.23">','<rect x="-95" y="-53" width="186" height="125" fill="#22384a"/>']
def poly(pts,col,edge='#a1b5bb',w=.18):
 s.append('<polygon points="'+' '.join('%.2f,%.2f'%tuple(p) for p in pts)+f'" fill="{col}" stroke="{edge}" stroke-width="{w}"/>')
def line(pts,col,w):
 s.append('<polyline points="'+' '.join('%.2f,%.2f'%tuple(p) for p in pts)+f'" fill="none" stroke="{col}" stroke-width="{w}" stroke-linejoin="round" stroke-linecap="round"/>')
import random
rng=random.Random(761)
for i in range(630):
 x=rng.uniform(-95,91);z=rng.uniform(-52,70)
 line([(x,z),(x+.7,z-.3),(x+1.5,z)],'#395368',.13)
for i in range(175):
 x=rng.uniform(-90,89);z=rng.uniform(-49,64);r=rng.uniform(.7,2.4)
 poly([(x-r,z),(x,z-r*2.1),(x+r,z)],'#36586a','#517586',.15)
line([(-16,-54),(-13,-26),(-17,2),(-16,13),(-19,31),(-22,55),(-25,72)],'#38637b',9)
for name,g,h in levels:
 poly(list(g.exterior.coords),{.66:'#506b76',3.6:'#788d9b',8.1:'#a7b6bd',6.4:'#95aeb3'}[h])
for h,pts,w in paving+[(3.6,[(6,26),(6,39)],5.6),(3.6,[(-21,8.4),(-8,8.4)],4.8)]:
 line(pts,'#534e41',w*.64+.35);line(pts,'#c6ac77',w*.64)
for _,x,z,X,Z,w,*other in flights:
 line([(x,z),(X,Z)],'#7a694c',w)
 for i in range(13):
  u=x+(X-x)*i/12;v=z+(Z-z)*i/12
  d=w*.47
  line([(u-d,v),(u+d,v)] if x==X else [(u,v-d),(u,v+d)],'#e6cb91',.16)
for lot in lots:
 for a,b,c,d in lot['slabs']:
  a+=lot['x'];c+=lot['x'];b+=lot['z'];d+=lot['z'];m=(b+d)*.5
  poly([(a,b),(c,b),(c,d),(a,d)],'#314661','#f1dfb6',.23)
  poly([(a,b),(c,b),(c-1,m),(a+1,m)],'#58708c' if lot['building']!=7 else '#5a989e','#cfcabb',.14)
  line([(a+1,m),(c-1,m)],'#f2ce83',.17)
for x,z,r in [(6,9,5.5),(33,13,3.2)]:
 s.append(f'<circle cx="{x}" cy="{z}" r="{r}" stroke="#f7d293" stroke-width=".41" fill="#996847"/>')
 for k in range(8):
  a=k*pi/4;line([(x+cos(a)*r*.3,z+sin(a)*r*.3),(x+cos(a)*r*.85,z+sin(a)*r*.85)],'#ffd492',.2)
s.append('</svg>')
(PROJ/'界面/地图图册/snowbell.svg').write_text('\n'.join(s),'utf8')

