"""Herbal-only timber, woven runner and structural insert."""
from build import *
from scipy.ndimage import gaussian_filter,map_coordinates
shell(True)
for name in list(groups):
 if name not in ['Rear_Wall','Rear_Gable','SideWall_-1','SideWall_1','Truss_-1','Truss_1','Ceiling_Return_-1','Ceiling_Return_1','Roof_Slope_-1','Roof_Slope_1']:del groups[name]
# Tie above the two plant hangers, seated on the paired rafters.
import build
# Stop the two horizontal rails within their uprights.
faces=groups['Rear_Wall'][2]
for i,(pts,col,t,u,v,ao) in enumerate(faces):
 if col==dark and all(abs(y-5.49)<.071 for x,y,z in pts):
  faces[i]=([(math.copysign(max(2.53,abs(x)),x),y,z) for x,y,z in pts],col,t,u,v,ao)
build.buf=groups['Truss_1'][2]
box(0,6.989,-2.83,7.09,.201,.218,dark)
for s in [-1,1]:
 box(s*7.18,4.874,0,.243,.608,10.312,dark)
 for station in [-3.282,3.425]:box(s*7.228,4.46,station,.164,.524,3.417,dark)
 box(s*3.27,6.893,-2.83,.206,.126,.188,wood)
 cyl(s*3.27,6.834,-2.83,.048,.079,brass,3,8,.076)
 line((s*3.36,6.976,-2.83),(s*3.36,6.976,-2.647),.089,dark,0,4)

 school_lantern(('L' if s==-1 else 'R')+'Rear',s*5.55,4.257,-2.974)
 school_lantern(('L' if s==-1 else 'R')+'Front',s*6.244,3.921,1.904)
 build.buf=groups['Truss_1'][2]
node('Botanical_Oculus',0,3.82,-4.56)
def loop(x,y,r,ratio=1,angle=0,n=64):
 return [(x+r*(cos(a)*cos(angle)-ratio*sin(a)*sin(angle)),y+r*(cos(a)*sin(angle)+ratio*sin(a)*cos(angle))) for a in np.arange(n)*tau/n]
rim=loop(0,0,1.62)
for i in range(len(rim)):
 q((0,0,0),(*rim[i-1],0),(*rim[i],0),(*rim[i],0),'466f58',5)
for r,width,color,t in [(1.65,.14,dark,0),(1.49,.042,gold,3),(1.245,.035,brass,3)]:
 window_sweep(loop(0,0,r),.086,width,color,t,8)
for j in range(12):
 a=pi*j/6
 line((1.23*cos(a),1.23*sin(a),.08),(1.5*cos(a),1.5*sin(a),.08),.035,brass)
line((0,-1.25,.11),(0,.93,.11),.045,gold)
for s in [-1,1]:
 for j in range(3):
  r=.43-.054*j
  window_sweep(loop(s*(.387-.047*j),-.52+j*.54,r,.394,s*.67,28),.14,.041,gold,3,6)
  line((0,-.813+j*.57,.125),(s*(.387-.047*j),-.52+j*.54,.14),.017,brass)
node('Floor_Oak')
box(0,-.089,0,15.6,.152,10.2,'663f2b',ao=.69)
rng=random.Random(741)
z=-5.015
for row in range(23):
 d=(5.015-z)/(23-row)+rng.uniform(-.038,.038) if row!=22 else 5.015-z
 x=-7.7
 while x<7.699:
  w=rng.uniform(2.53,4.58) if x>-7.69 else rng.uniform(1.03,3.52)
  if x+w>6.58:w=7.7-x
  a=x+.005;b=x+w-.005;k=z+.008;l=z+d-.008
  col=rng.choice(['ab7248','ae7749','a66b43','ac7147','b47a49'])
  upper=[(a+.008,0,l-.008),(b-.008,0,l-.008),(b-.008,0,k+.008),(a+.008,0,k+.008)]
  low=[(a,-.014,l),(b,-.014,l),(b,-.014,k),(a,-.014,k)]
  q(*upper,col)
  for i in range(4):q(upper[i-1],low[i-1],low[i],upper[i],col,ao=.83)
  x+=w
 z+=d
node('Runner',0,0,2.04)
from smith_displays import block
block(0,.003,0,2.72,.006,4.14,'426849',4,.002)
for s in [-1,1]:
 for j in range(39):
  x=(j-19)*.066
  box(x,.0025,(2.079+rng.uniform(0,.011))*s,.055,.004,rng.uniform(.04,.062),'b29a66',4)
export()
# A seamless fibre field without board seams or nails. Long axis is U.
rng=np.random.default_rng(719)
Y,X=np.indices((192,384))
def grain(a,b):
 n=gaussian_filter(rng.standard_normal(X.shape),(a,b),mode='wrap')
 return n/n.std()
warp=grain(12,38)*1.35+grain(4,19)*.53
streak=map_coordinates(grain(.64,12),[Y+warp,X],mode='grid-wrap',order=1)
g=grain(4.2,29)*4.7+streak*5.4+grain(.48,1.28)*2.4+grain(1.9,7)*2.4
for x,y in [(44,147),(211,46),(340,101)]:
 a=((X-x+192)%384-192)/16;b=((Y-y+96)%192-96)/3.8
 r=np.hypot(a,b)
 g-=np.exp(-r*r*.73)*(12+7*np.cos(7*r))
woodtex=np.stack([170+g,118+g*.91,75+g*.76],2)
np.clip(woodtex,0,255).astype('uint8').tofile(out/'grain.raw')
# Single woven surface. Central sprig with paired sage leaves and a double selvage.
Y,X=np.indices((640,416));x=(X-207.5)/152.94;z=(Y-319.5)/154.59
rgb=np.zeros((640,416,3))+[44,91,69]
def dye(mask,c):rgb[mask]=c
d=np.minimum(1.36-abs(x),2.07-abs(z))
dye(d<.052,[30,61,46]);dye((d>.044)&(d<.078),[205,174,108])
dye((d>.11)&(d<.188),[66,118,87]);dye((d>.194)&(d<.21),[193,176,122])
dye((d>.24)&(d<.252),[109,145,101])
for side in [-1,1]:
 for j in range(13):
  v=z-(j-6)*.278;u=x-side*1.211
  dye((abs(u)<.031*(1-abs(v)/.084)),[189,168,109])
def sprig(cx,cy,scale,sg):
 U=(x-cx)/scale;V=(z-cy)/scale*sg
 stem=.079*np.sin(V*2.42)
 dye((abs(U-stem)<.019)&(abs(V)<1.28),[181,165,103])
 for j in range(4):
  for side in [-1,1]:
   y0=.98-j*.54+.063*side
   a=(U-.079*np.sin(y0*2.42))*side;b=y0-V
   L=[.59,.78,.71,.51][j]
   t=(a*.833+b*.552)/L;v=b*.833-a*.552-.056*np.sin(t*pi)
   ok=(t>0)&(t<1)
   leaf=ok&(abs(v)<(.158 if j in [1,2] else .125)*np.maximum(0,np.sin(t*pi))**.78)
   dye(leaf,[154,177,111] if (side+j)%2 else [124,157,97])
   dye(leaf&(v>0),[100,141,87]);dye(leaf&(abs(v)<.011)&(t<.86),[218,194,131])
 dye(((U+.01)/.112)**2+((V+1.296)/.246)**2<1,[192,179,109])
sprig(0,0,1.02,1)
noise=rng.normal(size=x.shape)*2.4+2.3*np.sin(X*pi*.5)+1.7*np.cos(Y*2.7)
np.clip(rgb+noise[:,:,None],0,255).astype('uint8').tofile(out/'rug.raw')



