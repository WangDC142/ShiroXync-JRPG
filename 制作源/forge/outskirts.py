"""Beyond the footpaths: continuous relief, intertidal margins and windbreaks.
Generated last so that these details cannot shift the deterministic locations of
treasure, inhabitants, encounter groups or other interactive assemblies.
"""
from province import *

def marsh_edge(g,seg,high,water,style='fen',reach=1.):
 """Sweep a broken upper lip, middle slope and submerged toe outwards.
 Segments run clockwise when viewed from the soil, not from the channel.
 """
 x,z,u,v=seg;L=hypot(u-x,v-z);nx=(z-v)/L;nz=(u-x)/L
 r=g.r
 count=max(2,ceil(L/.705))
 phases=[r.uniform(.0,tau) for i in range(3)]
 def nod(t):
  a=mix(x,u,t);b=mix(z,v,t)
  dist=t*L;gulf=1.109+.356*sin(dist*.779+phases[0])+.349*sin(dist*.391+phases[2])+.177*sin(dist*2.13+phases[1])
  width=(.68+gulf)*reach
  # Preserve the space underneath a pier or stair landing. A little reed can still grow on its sides.
  for f in g.info['floors']:
   if f[0]-.15<a+nx*.32<f[2]+.15 and f[1]-.15<b+nz*.32<f[3]+.15:
    width*=.089;break
  return a,b,width
 def level(t):
  a,b,s=nod(t)
  q=lambda d,h:(a+nx*s*d,h,b+nz*s*d)
  return [q(-.029,high-.024),q(.22,high-.067-.03*sin(t*13)),q(.64,mix(high,water,.47+.11*cos(7.1*t))),q(1.05,water-.466)]
 for i in range(count):
  t=i/count;tt=(i+1)/count;pp=level(t);qq=level(tt)
  for j in range(3):
   mat=('duff' if style=='sea' else 'moss') if j==0 else 'schist'
   tone=['b6b483','969682','959586'][j] if style!='sea' else ['a0af91','738876','748286'][j]
   corners=[pp[j],qq[j],qq[j+1],pp[j+1]]
   g.face(corners,mat,tone,[(s*.35-.13*h,d*.35-.223*h) for s,h,d in corners],ao=[.91,.91,.87-j*.061,.87-j*.061])
  xx,zz,w=nod((i+r.uniform(.17,.827))/count)
  if w<.3:continue
  if i%3!=1:
   a=r.uniform(.31,.89)*reach
   rock(g,xx+nx*w*.742,water-.19,zz+nz*w*.742,a,max(.417,(high-water)*r.uniform(.31,.827)),a*.83,'91a08b' if style!='sea' else '81908d',layers=2,count=6,moss=.39)
  if i%3!=0 or style=='fen':
   shrub(g,xx+nx*w*.165,high-.12,zz+nz*w*.165,r.uniform(.49,1.048),r.choice(['briar','fern','lupine','daisy']) if style=='fen' else r.choice(['fern','briar','fiddle']) if i%7 else 'reedbed')
  if r.random()<(.77 if style=='fen' else .27):
   for s in (.884,1.172):
    shrub(g,xx+nx*w*s,water-.086,zz+nz*w*s,r.uniform(.752,1.765),'reedbed')
def cove(g):
 """Erode only the edges open to the water. Interior links share a flat threshold."""
 with g.group('WaterMeadows',folder='Waterworks',double=True):
  for k,x,z,u,v,h,mat in g.info.get('terrain',[]):
   if g.key=='fen' and k not in ['FerryBank','TernIsle','Heron','OldBlind','Willows','Nest','LiftBank','NorthBank','GateWalk','EastRamp','LockFoot']:continue
   if g.key=='levee' and k not in ['Reach','Haul','HighShelf']:continue
   if g.key=='lake' and k!='HearthIsle':continue
   for seg in [(x,v,u,v),(u,v,u,z),(u,z,x,z),(x,z,x,v)]:
    if k=='NorthBank' and seg[1]==z and seg[3]==z:continue
    marsh_edge(g,seg,h,g.info['water'],'sea' if g.key=='levee' else 'fen',1.648 if g.key=='levee' else (.647 if g.key=='lake' else .97))

def col_relief(g):
 """Green lower flanks run beyond the former square snow sheet, then rise in spurs.
 A terminal moraine sits behind the coal road. The cold verge stays north of the pass.
 """
 def rise(x,z):
  edge=max(abs(x)-32,z-21,0.)
  h=1.967 if z<2.85 else -.13
  h+=.019*edge+.073*edge*(.5+.5*cos(.27*x+.15*z))
  h+=ramp(.2,7.6,edge)*(.18*sin(z*.559+x*.313)+.208*cos(x*.472)+.51)
  return h
 def relief(x,z,y,b,a):
  f=rise(x,z)
  if z<3.:f-=.46+.474*ramp(-3,2.98,z)
  return f,.96,.84
 field(g,'Southern_Foothills',-71,-9.933,71,57,-.129,'duff',False,1.253,'b5ba98',base=1.85,custom=relief)
 for s in [-1,1]:
  x0,x1=((-56,-32.77) if s<0 else (32.341,56))
  forest(g,'Mid_Flank',(x0,3.246,x1,31.8),lambda x,z:rise(x,z)-.221,148,'fir',(3.135,7.712),gap=1.484)
  forest(g,'Moraine',(x0,-10.29,x1,2.09),lambda x,z:rise(x,z)-.442,72,'fir',(3.577,8.114),avoid=1.27,gap=1.234)
  with g.group('Stone_Spurs',folder='Ravine',double=True):
   for i in range(18):
    xx=s*g.r.uniform(33.4,41.4);zz=g.r.uniform(-8.5,21.8)
    if g.closest(xx,zz)<1.932:continue
    rock(g,xx,rise(xx,zz)-.771,zz,g.r.uniform(1.64,3.35),g.r.uniform(1.287,3.611),g.r.uniform(1.4,3.18),'98a390',moss=.73)
 forest(g,'Subalpine_Scrub',(-46.5,24.74,49.,38.72),lambda x,z:rise(x,z)-.163,267,'fir',(3.458,6.486),[(-9.46,23.8,4.382)],gap=1.438)
 # A trail disappears into the trees at the southern edge.
 for s in [-1,1]:
  border(g,(-10.287+s*3.397,23.746,-10.24+s*3.891,31.31),-.14,'fir',m=1.21)
def west_hills(g):
 """The great autumn lake continues into land beyond the ring road."""
 def bank(x,z,y,b,a):
  q=max(abs(x)-37.,z-31.,-z-27.,0.)
  h=-.48+saturate(q/5.)*(.48+.394*cos(x*.291+z*.42)+.552*sin(z*.25-x*.12))+.152*q
  return h,1.,.916
 def saturate(t):return max(0.,min(1.,t))
 for s in [-1,1]:
  x0,x1=(-66.1,-37.17) if s<0 else (37.17,66.)
  field(g,'Ridge_Pasture',x0,-35.6,x1,47.,-.31,'moss',False,1.63,'9fb185',base=1.,custom=bank)
  forest(g,'Outer_Orchard',(x0,-32.6,x1,39.7),lambda x,z:bank(x,z,0,0,0)[0],183,'fen',(3.36,7.37),[(-39,-4.41,5.811),(-44,-5.81,4.921)],avoid=1.54,gap=1.861)
 field(g,'Back_Orchard',-38.6,31.64,38.6,49.,-.14,'moss',False,1.55,'a99469',base=1.,custom=bank)
 forest(g,'Far_Groves',(-43.5,28.64,42.7,41.33),lambda x,z:bank(x,z,0,0,0)[0],168,'fen',(3.37,6.154),[(1.31,29.44,4.75)],gap=1.836)
 # Hem the far northern quay with orchards, retaining the millrace.
 for a,b in [(-38.,-2.452),(4.27,38.)]:
  field(g,'North_Shoal',a,-46.611,b,-27.421,-.371,'moss',False,1.25,'a8b684',base=1.91,custom=bank)
  forest(g,'North_Groves',(a,-38.,b,-24.),lambda x,z:bank(x,z,0,0,0)[0],61,'fen',(4.11,8.78),[(14.1,-25.,5.1)],avoid=1.74,gap=1.43)
 # Outgoing road surfaces share their edge with the village pavement,
 # then narrow to a trail on higher ground and turn out of sight.
 def climb(x,z,h,b,a):
  t=ramp(.0,10.7,max(-z-28.,-x-38.))
  return .02+2.84*t+.181*sin(x*.77-z*.46)*t,b,a
 field(g,'Hills_Road',7.36,-43.971,21.12,-28.,.016,'lakepath',False,.687,'d6c9ad',custom=climb)
 field(g,'Dike_Road',-53.776,-13.721,-38.,1.18,.016,'lakepath',False,.682,'d6c9ad',custom=climb)
 for x1,z1,x2,z2 in [(7.7,-39.989,19.14,-28.447),(-52.141,-12.6,-38.33,.36)]:
  forest(g,'Orchard_Gate',(x1,z1,x2,z2),lambda x,z:climb(x,z,0.,0.,0.)[0],42,'fen',(3.93,7.611),avoid=1.603,gap=1.48,keep=[(-39.,-4.11,5.91)])
 cove(g)
def wooded_sills(g):
 # The pine gorge is open-ended. Continue each bank past the nearest camera frustum.
 for a,b in [(-55.,-5.29),(5.21,55.)]:
  def shoulder(x,z,y,blend,ao):
   t=x*.171+z*.46
   return -.318+.06*max(0.,z-27.)+.174*sin(t)+.098*cos(x*.43-z*.39),1.,.796
  field(g,'FernSill',a,25.7,b,51.,-.27,'duff',False,1.517,'9ba889',base=1.54,custom=shoulder)
  forest(g,'Outer_Wood',(a,27.17,b,42.7),-.31,187,'fir',(4.03,8.716),[(-19.41,25.7,3.11)],gap=1.513)
def sea_cliffs(g):
 cove(g)
 r=g.r
 for a,b,k in [(18.23,41.54,-7.35),(23.26,43.18,5.318)]:
  with g.group('Maritime_Stack',folder='Ravine',double=True):
   for i in range(9):
    x=b+r.uniform(-1.493,4.383)
    z=k+(i if k>0. else -i)*2.51
    if g.closest(x,z)<2.613:continue
    h=r.uniform(3.785,7.76)
    rock(g,x,-.39,z,r.uniform(1.681,4.435),h,r.uniform(2.58,4.386),'8a958e',layers=3,moss=.41)
 forest(g,'Storm_Twisted',(33.46,-26.74,37.99,-7.37),3.854,19,'sea',(4.334,8.981),avoid=2.76,gap=1.149)
 forest(g,'Windfall',(34.83,1.716,42.17,22.142),1.798,27,'sea',(3.173,6.58),avoid=1.47,gap=1.747)
 forest(g,'South_Thorns',(15.128,22.153,36.08,24.437),1.84,22,'sea',(1.866,3.629),gap=1.218)
 with g.group('Breakwater_Scree',folder='Floodworks',double=True):
  for i in range(33):
   xx=15.226+r.random()*20.7;zz=24.875+r.random()*3.24
   rock(g,xx,-.414,zz,r.uniform(.829,2.615),r.uniform(1.756,3.477),r.uniform(.916,2.761),'94a59c',layers=2,moss=.48)
def fringe(g):
 old=g.r
 g.r=random.Random(159*sum(map(ord,g.key))+781)
 if g.key=='col':col_relief(g)
 elif g.key=='mist':wooded_sills(g)
 elif g.key=='fen':cove(g)
 elif g.key=='levee':sea_cliffs(g)
 g.r=old
