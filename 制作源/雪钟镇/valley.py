"""Snowfields, moraine and the carved frozen channel. Generates a 16-region Terrain3D height source."""
from streets import *
from scipy.ndimage import zoom
from scipy.interpolate import RegularGridInterpolator
def sm(t):
 a=np.clip(t,0,1);return a*a*(3-2*a)
def terrain():
 global field
 z,x=np.mgrid[-128:128:.25,-128:128:.25].astype('f')
 rng=np.random.default_rng(461274)
 def fb(k):return zoom(rng.standard_normal((k,k)).astype('f'),1024/k,order=3)
 a,b,c,d,e=fb(19),fb(38),fb(75),fb(176),fb(384)
 def peak(x0,z0,w,l,h,lean=0):
  return h*np.maximum(0.,1-np.hypot((x-x0+(z-z0)*lean)/w,(z-z0)/l))**1.17
 # flank slopes; a narrow view trough to the north continues past the cut
 radial=np.hypot((x+2)/62,(z+1)/56)
 side=np.maximum(abs(x)*.958-48, -z-39)
 side=np.maximum(side,z-60)
 ridge=2.35+np.maximum(0,side)*.434 + 2.4*a+1.19*b+.49*c+.175*d+.066*e
 for p in [(-67,-41,37,34,16,.23),(-28,-74,31,39,27,-.12),(-4,-85,25,36,33,.45),(31,-76,45,33,19,-.62),(58,-39,31,30,17,-.35),(66,5,25,32,13,.2),(-70,19,28,23,18,.3),(-88,-34,26,35,18,0),(-68,60,24,18,13,0),(39,62,27,26,12,.4)]:
  ridge+=peak(*p)
 river_x=-15.65+.051*(z+10)+2.7*np.sin(z*.095+.12)+.38*b
 rn=abs(x-river_x)
 cross=abs(z-32.32-2.26*np.sin((x+4)*.087)-b*.47)
 across=np.maximum(cross-5.5,-x-13)
 river=np.minimum(np.maximum(rn-4.1,z-31.61),across)
 icy=1.-sm((river+.48)/5.25)
 # valley side channels stay below the datum even where the road lies directly above
 mask=np.zeros(x.shape,bool);Y=np.zeros_like(x)-2.85
 for _,g,h in sorted(levels,key=lambda k:k[2]):
  draw=sh.contains_xy(g.buffer(.05),x,z)
  Y[draw]=h-.355;mask|=draw
 far,ii=edt(~mask,return_indices=True)
 nearby=Y[ii[0],ii[1]]
 far*=.25
 base=nearby-1.12*sm(far/(1.0+.22*np.maximum(-1,b)))+.19*b+.079*c+.047*d
 ridge=base+(ridge-base)*sm((far-.03)/10.5)
 # broad raised residential shoulders and glacier, cut down along the free channel
 ridge+=.53*sm(far/3)*np.sin(x*.21-z*.04)
 ridge=np.maximum(ridge,1.22+.26*a+.31*c)
 ridge=ridge*(1-icy)+icy*(-1.16+.09*d)
 # leave a real low bank on both sides of the mill and a sloping pass in the south
 riverline=road([(-15.3,-59),(-15.4,-35),(-15.6,-7),(-16,11),(-15,20),(-9,28),(0,32),(28,32),(55,29),(97,26)],11.5)
 channel=sh.contains_xy(riverline,x,z)
 gap=edt(~channel)*.25
 limit=-.98+sm((gap-.15)/5.12)*10.62+np.maximum(0,gap-5)*1.96
 limit+=sm(gap/5.2)*(.73*b+.335*c+.11*d)+sm((gap-5.)/3.88)*1.68*a
 ridge=np.minimum(ridge,limit)
 ridge=np.minimum(ridge,2.91+np.maximum(0,np.abs(x-11-5*np.sin((z-64)*.092))-3.1)*1.72+np.maximum(0,65-z)*2.1+np.maximum(0,z-70)*.26+.125*c)
 # Feather the road/rock contact. No hill may project through a walkable top.
 ridge=np.where(mask,np.minimum(ridge,Y),ridge)
 for name,x0,z0,x1,z1,w,h,H,n,pa in flights:
  dd=sh.contains_xy(cutline(x0,z0,x1,z1,w+.9).buffer(.33),x,z)
  ridge[dd]=np.minimum(ridge[dd],h-.39)
 # Keep the two approach spans and the carved shore free.
 for geom in [box(-21.31,5.27,-8.05,11.53),box(2.17,25.89,9.83,38.89),bank.buffer(.16),box(-14.1,-7.72,-8.4,17.78)]:
  ridge[sh.contains_xy(geom,x,z)]=-1.21
 # A broad, snow-filled berm at the bases suppresses razor-thin seams.
 field=ridge.astype('<f4')
 field.tofile(OUT/'雪谷高程.raw')
 return field
def altitude(x,z):
 return float(field[min(1023,max(0,round(512+z*4))),min(1023,max(0,round(512+x*4)))])
def pine(n,x,y,z,h,variant=0):
 # Irregular basal skirts, pockets of shadow and alternating snow-caught boughs.
 r=h*pick(.143,.208);turn=pick(-pi,pi)
 n.tube(x,y+h*.294,z,.041*h,.014*h,h*.688,'Bark',7)
 ct=4 if h>=4.5 else 3
 for j in range(ct):
  frac=j/ct;half=1-frac*.765;rr=r*half
  base=y+h*(.171+.619*frac);ht=h*(.402-.132*frac)
  if j==ct-1:ht=y+h-base
  seg=9 if h>=3.9 else 7
  turn+=1.33
  edge1=[];under=[];fringe=[];upper=[]
  for k in range(seg):
   a=2*pi*k/seg+turn;u=cos(a);v=sin(a)
   rad=rr*pick(.8,1.09);b=base+h*pick(-.048,.037)
   edge1.append((x+u*rad,b,z+v*rad))
   under.append((x+u*rad*.18,base+h*.03,z+v*rad*.18))
   fringe.append((x+u*rad*.938,b+h*pick(.037,.087),z+v*rad*.938))
   upper.append((x+u*rad*.52,base+ht*.526,z+v*rad*.52))
  tip=(x+h*.009,base+ht,z-h*.007)
  for k in range(seg):
   n.face('Fir',[edge1[k-1],edge1[k],under[k]])
   n.face('Fir',[edge1[k-1],under[k],under[k-1]])
   n.face('Fir',[edge1[k-1],fringe[k-1],fringe[k],edge1[k]])
   n.face('Powder' if k%3 else 'HardSnow',[fringe[k-1],upper[k-1],upper[k]])
   n.face('Powder' if k%3 else 'HardSnow',[fringe[k-1],upper[k],fringe[k]])
   n.face('HardSnow',[upper[k-1],tip,upper[k]])
def wilds():
 terrain()
 footprints=sh.union_all([g for _,g,_ in levels])
 trees={};outcrops={};locations=[]
 def group(arr,x,z,pre,pr):
  key=(int(x//pr),int(z//pr))
  if key not in arr:arr[key]=woods.child('%s_%s_%s'%(pre,*key))
  return arr[key]
 # Fir stands form overlapping wedges around the town; keep the fixed camera's southern trough open.
 for i in range(1820):
  x=pick(-86,84);z=pick(-74,72)
  if z>35 and -17<x<32:continue
  if z>52 and -42<x<49:continue
  if -22<x<-10 and z<0:continue
  if z<-32 and -3<x<16 and rand.random()<.73:continue
  h=altitude(x,z)
  if h<.49 or h>25 or footprints.distance(P(x,z))<2.15:continue
  if math.sin(x*.21+z*.14)+sin(x*.34-z*.116)<-.45 and rand.random()<.82:continue
  if any((x-r)**2+(z-q)**2<5.21 for r,q in locations):continue
  size=pick(3.17,9.68)
  if z>18:size*=.73
  locations.append((x,z))
  pine(group(trees,x,z,'Firs',23),x,h-.61,z,size)
  if len(locations)>=365:break
 # A distant chain of pointed summits beyond the north ridge.
 for i in range(34):
  x=-127+i*7.76;z=pick(-113,-78);h=altitude(x,z)
  boulder(group(outcrops,x,z,'Massif',30),x,h*.44,z,pick(9,17),pick(26,58),pick(9,16),True)
 for i in range(420):
  x=pick(-75,76);z=pick(-64,55)
  if footprints.distance(P(x,z))<2.2 or altitude(x,z)<.45 or z>35 and -18<x<29:continue
  w=pick(1.7,4.82);h=pick(1.49,6.67)
  boulder(group(outcrops,x,z,'Erratics',23),x,altitude(x,z)-.51,z,w,h,w*pick(.62,1.22),True)
 # Frozen cataract, split basalt cheeks and a fan of icicles above the river
 for j in range(30):
  x=pick(-21.7,-10.7);z=pick(-42,-37.6);h=pick(5.6,10.4)
  rock.tube(x,h*.47,z,pick(.49,1.33),pick(.39,.88),h,'Hoar' if j%3 else 'Ice',7)
  drift(shore,x,h*.944,z,1.8,.7,1.43)
 for j in range(31):
  s=rand.choice([-1,1]);x=-16.12+s*pick(4.55,6.65);z=pick(-44,-27)
  boulder(rock,x,-.41,z,pick(1,2.56),pick(4.5,11.11),2.26)
 for i in range(200):
  t=pick(0,1)
  p=rand.choice([bank,market,core,gate,garden])
  a=p.exterior.interpolate(t,normalized=True)
  if a.y>26 and 2<a.x<10 or (5.3<a.y<11.4 and -22<a.x<-7):continue
  if altitude(a.x,a.y)>1.52:continue
  boulder(rock,a.x,-.14,a.y,pick(.39,1.56),pick(.42,1.47),pick(.41,1.4))
 # hand-placed fore- and mid-ground accents, kept out of route widths
 local=woods.child('GardenFirs')
 for x,z,h,s in [(-49.1,-25.03,WEST,6.76),(-39.9,-28.36,WEST,8.64),(-24.27,-21.48,WEST,7.33),(-21.96,-14.82,WEST,4.48),(-25.77,-29.01,WEST,5.7),(-39.11,-9.79,WEST,2.98),(-51.59,4.11,MAIN,4.32),(-27.13,2.15,MAIN,5.2),(-32.12,14.33,MAIN,4.31),(-25.75,16.7,MAIN,3.81),(-48.61,15.11,MAIN,5.37),(-40.44,-4.4,MAIN,4.66),(-6.93,-21.13,HIGH,7.12),(-5.79,-26.36,HIGH,6.3),(-5.7,-14.02,HIGH,4.71),(15.89,-19.35,HIGH,6.12),(18.11,-29.05,HIGH,6.66),(31.09,-23.56,HIGH,5.47),(41,-18.2,HIGH,7.1),(33.7,-11.19,HIGH,3.09),(8.1,-48.5,HIGH,5.7),(27.4,-3.02,MAIN,4.21),(12.41,1.86,MAIN,3.88),(44.32,5.04,MAIN,3.74),(47.3,9.62,MAIN,6.8),(22.7,14.13,MAIN,4.38),(12.34,17.45,MAIN,3.91),(-4.92,16.99,MAIN,4.84),(-6.82,13.65,MAIN,3.68),(10.99,24.1,MAIN,3.4),(-2.21,41.36,MAIN,6.8),(1.41,42.22,MAIN,3.5),(14.32,42.54,MAIN,5.26),(18.47,45.16,MAIN,7.7),(-7.42,53.63,MAIN,6.2),(1.56,57.23,MAIN,4.45),(13.56,57.47,MAIN,5.7)]:
  pine(local,x,h-.06,z,s);circle_block(x,z,max(.24,s*.061),h)
  drift(shore,x,h,z,s*.213,.34,s*.194)
 # softened edges on the village side of quays and stone plinths
 for name,g,h in levels:
  for i in range(int(g.length*.64)):
   c=g.exterior.interpolate(pick(0,g.length))
   if any(road(path,w+.92).contains(c) for y,path,w in paving if abs(y-h)<.08):continue
   if any(math.hypot(c.x-x,c.y-z)<r+.42 for y,x,z,r in plazas):continue
   if c.y>25 and 2<c.x<10 or 5.35<c.y<11.47 and -22<c.x<-7:continue
   drift(shore,c.x,h-.034,c.y,pick(.5,1.84),pick(.16,.56),pick(.36,1.24),rand.choice(['Powder','HardSnow']))
 for l in lots:
  for a,b,c,d in l['slabs'][:1]:
   x,z,y=l['x'],l['z'],l['y']-.304
   for xx in (a+.38,c-.38):
    for i in range(3):
     u=x+xx+pick(-.66,.66);v=z+d+pick(.12,.49)
     if abs(u-l['front'][0])<l['gateWidth']*.5+.81:continue
     drift(shore,u,y-.026,v,pick(.46,1.18),pick(.22,.52),pick(.46,.95))
 
 # Break up the low rectangular shoulder where the river leaves the playable ravine.
 # The far bank recedes in three bends. Snow rests on the windward shelves.
 for j in range(84):
  x=pick(49.5,107.5)
  z=19.3-(x-49.5)*.053+3.19*sin(x*.143+1.23)+pick(-5.6,2.8)
  w=pick(1.31,4.5)
  boulder(group(outcrops,x,z,'EastBank',23),x,max(-.6,altitude(x,z)-1.3),z,w,pick(2.2,7.7),w*pick(.72,1.31))
  if j%2==0:pine(group(trees,x,z,'Farside',23),x,altitude(x,z)-.42,z-1.73,pick(4.11,7.72))
 for j in range(37):
  x=pick(51.5,93.8);z=26+sin(x*.17)*2.18+pick(-3.2,2.7)
  boulder(rock,x,-.46,z,pick(.74,1.74),pick(.74,2.8),pick(1.4,3.17))
 for j in range(43):
  x=pick(-36,-6);z=pick(29,43)
  if x> -14 and z<39 or x>-18 and z<32:continue
  if altitude(x,z)>.15:pine(group(trees,x,z,'SoftRidge',18),x,altitude(x,z)-.51,z,pick(2.5,5.87))
 for j in range(46):
  a=pick(-18.8,20.7);s=rand.choice([-1,1]);x=-15.99+s*pick(3.4,4.08);z=a
  if -7.8<z<4.5 or 5.<z<12.3 or s>0 and z>-9.6:continue
  boulder(rock,x,-.39,z,pick(.48,1.26),pick(.63,1.6),pick(.55,1.8))
 # The raised path continues into the pines outside the gate. The boundary remains an authored exit.
 branch=woods.child('FogpineBeyond')
 spline=[(10,65),(10.83,68),(12.3,71.6),(15.33,75.),(16.99,79.6),(15.01,86.),(11.6,91.7)]
 for j,(a,b) in enumerate(zip(spline,spline[1:])):
  u,v=unit(a,b)
  lo=3.571 if j==0 else y1
  y1=max(3.48+.31*j,altitude(*b)+.53)
  for k in [-1,1]:
   x,z=a[0]-v*k*2.13,a[1]+u*k*2.13
   X,Z=b[0]-v*k*2.13,b[1]+u*k*2.13
   branch.face('Rock',[(x,-2,z),(x,lo,z),(X,y1,Z),(X,-2,Z)])
   for l in [.1,.78]:
    q=x+(X-x)*l-2.6*v*k;r=z+(Z-z)*l+u*k*2.6
    pine(branch,q,altitude(q,r)-.58,r,pick(4.16,6.9))
  branch.beam(vec(a,lo-.07),vec(b,y1-.07),.132,4.05,'Path')
 print('Forest stands',len(locations),'height range',round(float(field.min()),3),round(float(field.max()),2))
