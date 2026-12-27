"""Bake continuous stone colour and microrelief for smith_floor.gd. Run from project root."""
import numpy as np
from scipy.ndimage import gaussian_filter
from pathlib import Path
rng=np.random.default_rng(907)
z,x=np.indices((576,896))
x=(x+.5-448)/53.3
z=(288-z-.5)/53.3
def field(s):
 a=gaussian_filter(rng.normal(size=x.shape),s)
 return np.clip(a/a.std(),-2.5,2.5)
cloud=field((9,16))
grain=field((1.3,2.8))
grit=field(.41)
fleck=field((.6,1.1))
# Warped cleavage planes, quartz inclusions and shallow mineral pits.
from scipy.ndimage import map_coordinates
iy,ix=np.indices(x.shape)
warp=field((11,19))*3.1+field((3,7))*1.4+grain*.54
def strata(slope,scale):
 src=field((scale,scale*5.6))
 return map_coordinates(src,[iy+slope*ix+warp,ix+cloud*2.3],order=1,mode="reflect")
planes=strata(.31,3.1)
ripple=strata(-.42,1.7)
mask=np.clip(.49+.38*field((12,17)),0,1)
layer=planes*mask+ripple*(1-mask)
flake=field((2.5,3.7))+.34*fleck
quartz=np.exp(-((layer+.27*flake-.48)/.155)**2)*np.clip(cloud+.48,0,1)
pit=np.maximum(fleck+.65*grain-1.65,0)*np.clip(.58-.6*cloud,0,1)
bed=cloud*4.7+np.tanh(1.7*layer)*9.5+np.tanh(flake*1.7)*5.9
bed+=grain*3.6+grit*2.8+quartz*19-pit*19+np.maximum(grit-1.57,0)*12
wear=np.exp(-((x-.24+.19*z+.12*cloud)/2.8)**2-((z-1.65)/3.8)**2)
ash=np.exp(-((x+4.1+.09*cloud)/1.68)**2-((z+3.1+.1*grain)/1.06)**2)
a=1-.17*ash-.11*np.clip((abs(x)-5)/2,0,1)-.09*np.clip((-z-3)/1.5,0,1)
for cx,cz,dx,dz in [(.56,-1.15,2.39,.58),(4.73,1.67,1.49,.76),(4.5,-4.05,1.67,.60),(-4.09,-4.03,1.85,.88),(0,-4.06,2.06,.62),(-2.86,-1.59,.58,.5),(-5.34,4.19,.49,.46),(5.34,4.19,.49,.46)]:
 d=np.hypot(np.maximum(abs(x-cx)-dx,0),np.maximum(abs(z-cz)-dz,0))
 a*=1-.22*np.exp(-(d/.175)**2)-.08*np.exp(-(d/.42)**2)
for cx,cz,r in [(-6.17,.317,.68),(-4.23,1.69,.79),(-6.31,3.96,.5),(6.31,3.96,.5)]:
 a*=1-.29*np.exp(-(np.maximum(np.hypot(x-cx,z-cz)-r,0)/.23)**2)
rgb=np.stack([(127+bed+wear*14+layer*2)*a,(132+bed+wear*10)*a,(141+bed+wear*6-layer*2)*a],axis=-1)
dy,dx=np.gradient(gaussian_filter(bed,.66))
normal=np.stack([128-dx*1.1,128-dy*1.1,np.full_like(dx,254)],axis=-1)
for name,arr in [('stone',rgb),('relief',normal)]:
 np.clip(arr,0,255).astype('uint8').tofile(Path('制作源/academy')/('smith_'+name+'.raw'))

