"""Extend the timber shell behind the original threshold. All distances are metres."""
from shops import *
def move(name,dx,dy,dz):
 (x,y,z),a,f,h=groups[name]
 groups[name]=((x+dx,y+dy,z+dz),a,f,h)
def shell13():
 shell()
 for key in ['Rear_Wall','Rear_Gable']:move(key,0,0,-3)
 for key,(p,a,faces,h) in list(groups.items()):
  if not key.startswith(('SideWall_','Truss_','Ceiling_Return_','Roof_')):continue
  for i,(pts,c,t,u,v,ao) in enumerate(list(faces)):
   zs=[pt[2] for pt in pts]
   if max(zs)-min(zs)>9:
    faces[i]=([(x,y,z-3 if z<0 else z) for x,y,z in pts],c,t,u,v,ao)
   elif max(zs)<-3.9:
    faces.append(([(x,y,z-3) for x,y,z in pts],c,t,u,v,ao))
 node('Rear_Floor',0,0,-6.5)
 box(0,-.174,0,15.6,.21,3.0,'301c16')
 for i in range(8):
  z=(i-3.5)*.375;x=-7.64
  while x<7.63:
   w=min(7.64-x,R.uniform(2.3,4.6))
   box(x+w/2,-.049,z,w-.008,.098,.369,R.choice(['a56238','ae683e','995532','a86136','a05b35']))
   x+=w
 for s in [-1,1]:
  tag='L' if s<0 else 'R'
  window('Side_Window_'+tag,7.28*s,.18,-s*pi/2)
  lantern(tag+'Rear',s*5.55,4.257,-2.974)
  lantern(tag+'Front',s*6.244,3.921,1.904)
  lantern(tag+'Bay',s*2.433,4.66,-6.11)
  node('Brace_'+tag,s*7.27,0,-6.21)
  for k in [-1,1]:line((0,3.59,0),(0,5.28,k*1.33),.122,dark,0,4)
def sack(name,x,z,s=1):
 node(name,x,0,z,(s*.79,s*.79))
 for y,r,u,h in [(.163,.344,.423,.326),(.621,.423,.338,.59),(1.,.338,.12,.17),(1.147,.12,.228,.136)]:
  cyl(0,y*s,0,r*s,h*s,'e1c496',4,12,u*s)
 cyl(0,1.083*s,0,.146*s,.064*s,dark)
 for k in [-1,1]:box(k*.142*s,.603*s,.365*s,.033*s,.42*s,.028*s,sage,4)
 line((0,.427*s,.41*s),(0,.765*s,.369*s),.017,brass)
 for j in range(3):
  for k in [-1,1]:line((0,(.486+j*.076)*s,.407*s),(k*.09*s,(.552+j*.076)*s,.386*s),.024,brass)
def mill():
 window('River_Window',-4.42,-7.62)
 window('Grain_Window',4.2,-7.62)
 node('Race',-4.45,0,-5.59,(5.11,4.28))
 box(0,.149,0,5.11,.28,4.23,'615748',10)
 for k in [-1,1]:
  for j in range(7):box(k*2.396,.286,(j-3)*.607,.31,.57,.594,'a8a093',10)
  for j in range(8):box((j-3.5)*.556,.298,k*1.96,.54,.596,.31,'b2a490',10)
 node('Flume',-6.33,0,-6.05,(1.07,3.09))
 for s in [-1,1]:
  box(s*.439,1.734,0,.15,3.46,.214,dark)
  box(s*.437,3.61,0,.147,.548,3.39,wood)
 box(0,3.424,0,1.07,.166,3.39,dark)
 for i in [-1,1]:box(0,3.54,i*1.39,1.11,.093,.139,brass,3)
 node('Axle_Seat',-4.45,0,-2.663,(1.11,.78))
 for j in range(5):box(0,.193+j*.381,0,1.04-j*.092,.367,.66,'8e8373',10)
 box(0,1.939,0,.872,.236,.747,dark)
 for s in [-1,1]:box(s*.336,2.141,0,.114,.458,.602,brass,3)
 node('Rear_Bearing',-4.45,0,-7.16)
 box(0,1.065,0,.946,2.13,.581,dark)
 line((0,2.12,0),(0,2.12,1.64),.172,wood,0,12)
 for k in [-1,1]:
  node('Mill_Base_'+str(k),k*1.42,0,-3.63,(2.25,2.4))
  cyl(0,.39,0,1.108,.763,dark,0,20)
  for y in [.12,.641]:cyl(0,y,0,1.144,.077,brass,3,20)
  cyl(0,.902,0,1.041,.289,'918675',10,24)
  node('Runner_'+str(k),k*1.42,1.062,-3.63)
  cyl(0,.179,0,1.032,.352,'c1b39d',10,32)
  for j in range(16):
   a=j*pi/8
   line((.279*cos(a),.359,.279*sin(a)),(.995*cos(a+.34),.359,.995*sin(a+.34)),.016,'6d6055',1)
  cyl(0,.62,0,.152,.63,dark)
  node('Hopper_'+str(k),k*1.42,0,-3.63)
  for s in [-1,1]:
   box(s*.937,1.35,0,.153,2.69,.198,dark)
   box(s*.937,2.576,0,.224,.088,.239,gold,3)
  box(0,2.389,0,2.25,.205,.229,wood)
  cyl(0,2.235,0,.173,1.018,wood,0,8,.812)
  cyl(0,2.791,0,.834,.099,trim,0,8)
  cyl(0,2.851,0,.734,.055,'daaf61',1,8)
  for j in range(24):
   a=j*2.4;r=R.uniform(.02,.643)
   oval(r*cos(a),2.886,r*sin(a),.085,.053,.077,'ffdc87',1,5)
 node('Overhead_Drive',-1.53,0,-3.68)
 box(.31,3.483,-.231,6.62,.208,.192,dark)
 for x in [.11,2.95]:
  cyl(x,2.991,0,.115,.463,iron,3)
  cyl(x,3.092,0,.344,.132,trim)
 for x in [-2.92,3.38]:
  box(x,2.91,0,.171,.73,.294,wood)
  box(x,3.397,-.12,.267,.411,.457,brass,3)
 for i in range(3):
  barrel('Grain_Cask_'+str(i),3.7+i*1.16,-6.737,1.21+.16*(i%2))
 for i in range(4):sack('Stored_'+str(i),3.15+.947*i,-5.58,.98+.13*(i%2))
 table('Dispatch',4.46,1.77,3.32,1.45,.857,True)
 for i in range(3):
  key='Flour_'+str(i);sack(key,3.54+.942*i,1.73,.839+.13*(i%2));move(key,0,.858,0)
  p,a,f,h=groups[key];groups[key]=p,a,f,None
 for i in range(3):sack('Parcel_'+str(i),6.398,1.22+i*.964,.91+.08*i)
 table('Weighing_Bench',-4.858,1.61,3.35,1.396,.986)
 node('Weighing_Scale',-4.557,.989,1.59)
 cyl(0,.049,0,.408,.097,brass,3);cyl(0,.677,0,.059,1.29,gold,3)
 box(0,1.24,0,1.683,.066,.099,brass,3)
 for k in [-1,1]:
  cyl(k*.749,.46,0,.211,.134,gold,3,12,.36)
  for j in [-1,1]:line((k*.749,1.24,0),(k*.749+j*.313,.511,0),.013,gold)
 node('Tally',-5.94,.989,1.61);openbook(0,0,0,.917,.71)
 for i in range(3):barrel('Dispatch_Cask_'+str(i),-6.41+1.124*i,3.94,1.16-.13*i)
 for s in [-1,1]:
  node('Sheaves_'+str(s),s*6.73,0,-1.33,(.858,1.09))
  for j in range(41):
   x=R.uniform(-.468,.468);z=R.uniform(-.391,.391);h=R.uniform(1.441,2.45)
   line((x*.47,0,z*.44),(x,h,z),.028,'d8a34f',1,4)
   line((x,h,z),(x*1.189,h+.361,z),.057,'f3c469',1,5)
  cyl(0,.726,0,.377,.128,red,4)
 node('Granary_Sign',0,4.227,-7.55)
 circle(0,0,0,1.238,.123,dark,0);circle(0,0,.026,1.116,.048,gold)
 for j in range(10):
  a=pi*j/5;line((0,0,0),(1.13*cos(a),1.13*sin(a),0),.059,wood,0)
 circle(0,0,.05,.367,.072,brass);star(0,0,.1,.276)
def dining(tag,x,z):
 node('Table_'+tag,x,0,z,(2.34,2.09))
 cyl(0,.089,0,.59,.176,dark);cyl(0,.516,0,.196,.927,wood)
 cyl(0,.907,0,1.114,.163,trim,0,24);cyl(0,.991,0,1.083,.042,accent,4,24)
 circle(0,1.019,0,.975,.018,gold,3,True)
 node('Tea_'+tag,x,1.02,z)
 oval(0,.241,0,.341,.248,.328,'d67737',3)
 cyl(0,.469,0,.182,.063,brass,3);oval(0,.547,0,.078,.068,.078,gold,3)
 circle(-.323,.264,0,.179,.031,gold,3)
 path([(.233,.187,0),(.442,.272,0),(.542,.459,0)],.069,gold,3)
 for s in [-1,1]:
  cyl(.37*s,.034,.549,.215,.054,cream,1)
  cyl(.37*s,.134,.549,.103,.165,cream,1,12,.152)
  cyl(.37*s,.218,.549,.124,.012,'853622',1)
  circle(.37*s+.144,.132,.549,.053,.016,cream,1)
  cyl(.655*s,.029,-.273,.269,.046,cream,1)
  cyl(.655*s,.099,-.273,.212,.105,'d98637',1)
  for j in range(6):oval(.655*s+.121*cos(j*pi/3),.169,-.273+.121*sin(j*pi/3),.063,.059,.061,'9a2836',1,6)
 for i,(dx,dz) in enumerate([(-1.37,0),(1.37,0),(0,-1.33)]):
  node('Chair_'+tag+str(i),x+dx,0,z+dz,(.646,.631),-pi/2 if dx>0 else (pi/2 if dx<0 else 0))
  for s in [-1,1]:
   for k in [-1,1]:box(s*.269,.334,k*.227,.086,.668,.086,dark)
   box(s*.269,.956,-.264,.092,.896,.092,wood)
  box(0,.59,0,.739,.151,.698,wood)
  box(0,.705,0,.681,.096,.66,red,4)
  box(0,1.166,-.259,.591,.348,.099,accent,4)
  box(0,1.406,-.264,.754,.114,.147,trim)
  star(0,1.176,-.202,.123)
def inn():
 rug()
 before=set(groups)
 hearth()
 for name in set(groups)-before:move(name,-1.098,0,.146)
 node('Mantel',-5.188,3.575,-3.288)
 for i in [-1,0,1]:
  cyl(i*.678,.245,0,.081,.494,cream,1)
  oval(i*.678,.553,0,.045,.098,.042,gold,7)
 node('Gallery',1.21,0,-6.762)
 box(0,2.847,0,11.63,.257,2.356,dark)
 box(0,2.948,1.171,11.79,.114,.126,trim)
 for i in range(4):
  u=-5.521+i*3.571
  box(u,1.39,.9,.272,2.78,.298,dark)
  for h in [.174,2.576]:box(u,h,.9,.414,.26,.414,trim)
  for s in [-1,1]:line((u,1.966,.9),(u+.722*s,2.707,.9),.129,wood,0,4)
 for j in range(25):
  u=-5.637+j*.393
  box(u,3.406,1.043,.122 if j%4==0 else .067,.859,.129,wood)
  if j%4==0:oval(u,3.957,1.043,.101,.126,.101,brass,3)
 box(-.922,3.841,1.043,9.596,.113,.169,trim)
 for j in range(3):
  x=-2.719+3.269*j
  node('Guest_Door_'+str(j),x,2.977,-7.569)
  box(0,1.18,0,1.736,2.36,.153,dark)
  for k in range(7):box((k-3)*.217,1.107,.091,.207,2.21,.057,wood)
  frame(0,1.157,.156,1.72,2.314,.146,trim)
  for y in [.229,1.929]:box(0,y,.172,1.568,.114,.047,iron,3)
  oval(.543,1.012,.245,.079,.079,.076,gold,3)
  for k in range(j+1):box((k-.5*j)*.113,1.584,.213,.045,.311,.047,gold,3)
  node('Amber_Drape_'+str(j),x-1.273,5.353,-7.33)
  box(0,-1.036,0,.501,2.071,.081,red,4)
  for s in [-1,1]:box(s*.214,-1.036,.052,.028,2.071,.024,gold,3)
  star(0,-.992,.065,.213)
 node('Stairs',5.97,0,-3.051,(1.925,5.098))
 for j in range(15):
  h=(j+1)*.198;z=2.373-j*.339
  box(0,h/2,z,1.932,h,.339,dark)
  box(0,h-.043,z+.021,2.019,.092,.386,trim)
  if j%2==0:
   for s in [-1,1]:box(.938*s,h+.432,z,.108,.877,.108,wood)
 for s in [-1,1]:
  line((.938*s,1.074,2.376),(.938*s,3.851,-2.376),.078,trim,0,8)
  oval(.938*s,1.161,2.376,.132,.151,.132,gold,3)
 table('Reception',-.455,-2.88,4.684,1.267,1.117,True)
 node('Register',-1.615,1.121,-2.88);openbook(0,0,0,1.081,.759)
 node('Desk_Bell',.828,1.118,-2.72)
 cyl(0,.056,0,.27,.105,dark);oval(0,.134,0,.225,.163,.226,gold,3);cyl(0,.311,0,.049,.099,gold,3)
 node('Keys',.532,1.424,-6.113)
 box(0,0,0,3.12,1.986,.164,dark);frame(0,0,.123,2.996,1.843,.116,trim)
 for i in range(6):
  for j in [-.363,.399]:
   x=(i-2.5)*.457
   circle(x,j+.121,.167,.109,.024,gold,3,N=12)
   line((x,j+.019,.181),(x,j-.261,.181),.028,gold)
   box(x+.048,j-.2,.181,.123,.057,.061,gold,3)
 table('Guest_Chest',3.546,-5.073,1.479,.926,.939,True)
 pot(0,.939,0,1.)
 node('Guest_Key',3.171,.949,-4.793)
 circle(0,.037,0,.114,.026,gold,3,True);line((0,.038,0),(.342,.038,0),.033,gold)
 dining('West',-4.611,1.057);dining('East',4.376,1.722)
 for k in [-1,1]:
  table('Welcome_'+str(k),5.597*k,4.452,2.613,.754,.926,True)
  pot(.789*k,.926,0,.994)
  for j in range(3):book(-.421*k,.958+.134*j,0,.831,.543,.117,[sage,red,blue][j])
 node('Chandelier',-.407,4.93,-1.668)
 line((0,0,0),(0,3.021,0),.049,brass)
 circle(0,0,0,1.047,.066,brass,3,True)
 for i in range(8):
  a=i*pi/4;x=1.04*cos(a);z=1.04*sin(a)
  if i%2==0:line((0,1.046,0),(x,0,z),.026,gold)
  cyl(x,.093,z,.124,.124,gold,3);cyl(x,.259,z,.078,.273,cream,1)
  oval(x,.472,z,.051,.123,.051,'ffb950',7)
  oval(x,-.178,z,.057,.124,.057,gold,3)
def finish_mill():
 # A 16-tooth pinion meshes with the 32-tooth drive wheel.
 node('Pinion',-2.574,3.146,-3.69)
 for i in range(16):
  a=i*pi/8;b=a+pi/8
  def p(r,t,z):return r*cos(t),r*sin(t),z
  for r in [.49,.626]:line(p(r,a,.03),p(r,b,.03),.077,trim,0,6)
  line(p(.594,a,.03),p(.793,a,.03),.087,gold,3,5)
  if i%4==0:line(p(0,a,.03),p(.571,a,.03),.083,wood,0)
 circle(0,0,.093,.581,.029,gold)
 line((0,0,-.252),(0,0,.394),.149,iron,3,12)
 node('Countershaft',-2.574,3.146,-3.342)
 line((-.172,0,0),(4.426,0,0),.093,iron,3,12)
 for x in [0,1.154,3.994]:
  for j in range(10):
   a=j*pi/5
   line((x,.08*cos(a),.08*sin(a)),(x,.294*cos(a),.294*sin(a)),.041,brass,3)
  for u in [-.094,.094]:line((x+u-.045,0,0),(x+u+.045,0,0),.169,trim,0,12)
 for k in [-1,1]:
  node('Spindle_'+str(k),1.42*k,3.038,-3.544)
  cyl(0,0,0,.346,.099,brass,3,16)
  for i in range(12):
   a=i*pi/6
   line((.224*cos(a),.078,.224*sin(a)),(.36*cos(a),.078,.36*sin(a)),.035,trim,0,5)
  node('Chute_'+str(k),k*1.42,0,-2.414)
  for s in [-1,1]:line((s*.18,1.082,-.29),(s*.18,.683,.48),.048,dark,0)
  q((-.18,1.082,-.29),(.18,1.082,-.29),(.18,.683,.48),(-.18,.683,.48),trim)
  node('Flour_Bin_'+str(k),1.42*k,0,-1.774,(.943,.863))
  box(0,.279,0,.944,.556,.866,wood)
  for y in [.102,.486]:box(0,y,0,.984,.064,.91,dark)
  oval(0,.56,0,.459,.107,.413,cream,1)
  for s in [-1,1]:box(s*.449,.544,0,.072,.169,.892,trim)
  for s in [-1,1]:box(0,.544,s*.415,.942,.169,.072,trim)
 node('Gear_Post',-2.591,0,-3.255,(.328,.387))
 box(0,1.579,0,.221,3.158,.242,dark)
 for y in [.217,2.907,3.372]:box(0,y,0,.367,.163,.339,brass,3)
 node('Gear_Apron',-4.45,2.12,-2.269)
 circle(0,0,0,.26,.039,brass,3)
 for k in [-1,1]:
  node('Grain_Banner_'+str(k),k*1.76,4.393,-7.51)
  box(0,0,0,.812,2.389,.064,accent,4)
  for s in [-1,1]:
   box(s*.371,0,.04,.029,2.36,.03,gold,3)
   for j in range(5):line((0,-.521+.227*j,.05),(s*.228,-.304+.227*j,.05),.044,gold)
  line((0,-.839,.047),(0,.68,.047),.024,cream,1)
def finish_inn():
 for s in [-1,1]:
  node('Amber_Sconce_'+str(s),s*2.977,2.12,-5.582)
  box(0,0,0,.314,.632,.21,dark)
  cyl(0,0,.161,.154,.342,'ffb545',7,8)
  for y in [-.218,.218]:cyl(0,y,.161,.198,.086,brass,3,8)
  node('Parlour_Rug_'+str(s),-4.611 if s<0 else 4.376,.016,1.057 if s<0 else 1.722)
  cyl(0,0,0,1.979,.021,'6e3432',4,32)
  for r in [1.66,1.85]:circle(0,.014,0,r,.018,'d49b52',4,True,N=32)
  for i in range(16):
   a=i*pi/8;star(1.751*cos(a),.024,1.751*sin(a),.087,gold,True)
 node('Stair_Runner',5.97,0,-3.051)
 for j in range(15):
  h=(j+1)*.198;z=2.373-j*.339
  box(0,h+.011,z+.02,1.096,.019,.385,red,4)
  box(0,h-.084,z+.22,1.096,.201,.017,red,4)
  for s in [-1,1]:box(.497*s,h+.026,z+.02,.037,.012,.382,gold,3)
  box(0,h-.152,z+.239,1.173,.032,.022,brass,3)
 node('Amber_Sign',-.412,2.491,-5.342)
 box(0,0,0,2.239,.637,.128,dark)
 frame(0,0,.081,2.147,.566,.049,gold,3)
 for s in [-1,1]:
  line((s*.28,0,.081),(s*.896,0,.081),.019,gold)
  star(s*.743,0,.109,.148,gold)
 star(0,0,.116,.239,gold)
if __name__=='__main__':
 shell13()
 {'mill':mill,'inn':inn}[shop]()
 {'mill':finish_mill,'inn':finish_inn}[shop]()
 export()



