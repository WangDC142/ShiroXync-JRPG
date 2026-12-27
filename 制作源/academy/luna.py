"""Luna's home. The door stays at z=5, the upper landing opens to the rear."""
from deep import *
upper=shop=='loft'
plum='63527e';linen='f3d7ad';teal='386969'
def shell12():
 shell()
 for name in ['Rear_Wall','Rear_Gable']:move(name,0,0,-2)
 for name,(p,a,faces,h) in list(groups.items()):
  if name in ('Floor_Oak','Entry_Apron','Threshold'):continue
  dx=.5/7.7 if name.startswith('SideWall') else .5/7.6
  groups[name]=((p[0]*(1-dx),p[1],p[2]),a,faces,h)
  for i,(pts,c,t,u,v,ao) in enumerate(list(faces)):
   zs=[pt[2] for pt in pts]
   long=name.startswith(('SideWall','Truss','Ceiling_Return','Roof_'))
   span=long and max(zs)-min(zs)>9
   pts=[(x*(1-dx),y,z-2 if span and z<0 else z) for x,y,z in pts]
   faces[i]=(pts,c,t,u,v,ao)
   if long and max(zs)<-3.9:faces.append(([(x,y,z-2) for x,y,z in pts],c,t,u,v,ao))
 groups.pop('Floor_Oak')
 if upper:groups.pop('Threshold')
 node('Floor_Oak')
 for j in range(30):
  z=-6.8+.4*j
  zones=[(-7.14,7.14)] if not upper or not 6<=j<20 else [(-7.14,4.23),(6.27,7.14)]
  for x,end in zones:
   box((x+end)/2,-.173,z,end-x,.212,.4,'301c16')
   while x<end-.001:
    w=min(R.uniform(2.43,4.09),end-x)
    box(x+w*.5,-.049,z,max(.001,w-.009),.098,.393,R.choice(['9e5a36','ae6a40','a15d37','94512e']))
    if w>.32:
     for k in [-1,1]:cyl(x+.074,.001,z+k*.12,.014,.005,dark,3,6)
    x+=w
 for s in [-1,1]:
  tag='L' if s<0 else 'R'
  window('Side_Window_'+tag,s*6.79,.18,-s*pi/2)
  lantern(tag+'Rear',s*3.14,4.397,-4.478)
  lantern(tag+'Front',s*5.875,3.96,2.189)
  node('Skirting_'+tag,s*6.86,0,0)
  for j in range(19):box(0,.629,-6.418+j*.61,.137,1.239,.588,wood)
  for y in [.109,1.22]:box(-s*.065,y,-.886,.163,.094,11.81,dark)
  node('Window_Box_'+tag,s*6.505,1.29,.18,None,-s*pi/2)
  box(0,0,0,2.478,.39,.459,wood)
  for j in range(5):leaves((j-2)*.465,.157,0,.651)
  for i in [-1,1]:ivy(.889*i,.111,.226,.685,.845)
  node('Rear_Brace_'+tag,s*6.78,0,-5.77)
  for k in [-1,1]:line((0,3.837,0),(0,5.217,k*1.008),.121,dark,0,4)
 if not upper:
  for key in list(groups):
   if key.startswith(('Roof_','Rear_Gable','Ceiling_Return','Truss_')):groups.pop(key)
  # Clip gable-only beams above the flat ceiling on the lower storey.
  faces=groups['Rear_Wall'][2]
  faces[:]=[([(x,min(y,5.57),z) for x,y,z in pts],c,t,u,v,ao) for pts,c,t,u,v,ao in faces if min(vtx[1] for vtx in pts)<5.57]
  for name,(p,a,faces,h) in list(groups.items()):
   if name.startswith('Lantern_'):
    faces[:]=[([(x,min(y,5.485-p[1]),z) for x,y,z in pts],c,t,u,v,ao) for pts,c,t,u,v,ao in faces if min(pt[1] for pt in pts)+p[1]<5.485]
  node('Roof_UpperFloor')
  box(-1.525,5.686,-1,11.51,.198,12.26,dark)
  box(6.775,5.686,-1,1.01,.198,12.26,dark)
  for z,d in [(-5.864,2.528),(3.066,4.132)]:box(5.25,5.686,z,2.04,.198,d,dark)
  for j in range(7):
   z=-6.79+j*1.922
   if -4.6<z<1:box(-1.495,5.442,z,11.45,.28,.251,wood)
   else:box(0,5.442,z,14.43,.28,.251,wood)
  node('Lintel')
  box(0,5.326,-6.51,14.102,.326,.382,dark)
  for s in [-1,1]:
   for j in range(6):
    z=-6.56+j*2.22
    box(s*6.779,5.261,z,.68,.433,.335,trim)
    line((s*6.826,3.976,z),(s*5.611,5.443,z),.154,dark,0,4)
   box(s*6.789,5.379,-1,.573,.348,12.01,dark)
def staircase():
 node('Stairwell' if upper else 'Stairs',5.25,0,-1.8,(2.069,5.622))
 # Sixteen risers. Both scenes use the same run and the same top nosing.
 for j in range(16):
  z=2.625-j*.35;h=(j+1)*.35-(5.6 if upper else 0)
  box(0,h-.186,z,1.981,.356,.352,dark)
  box(0,h-.043,z+.012,2.011,.091,.378,trim)
  box(0,h+.009,z+.012,1.126,.021,.377,teal,4)
  box(0,h-.156,z+.205,1.126,.34,.02,teal,4)
  for s in [-1,1]:box(s*.516,h+.023,z,.024,.012,.354,cream,4)
  if not upper:
   if j>0:box(0,(h-.36)/2,z,1.964,h-.36,.35,wood)
   for s in [-1,1]:
    if j%2==0 and j<=12:box(s*.932,h+.429,z,.091,.869,.098,dark)
 if upper:
  for s in [-1,1]:
   for j in range(10):
    z=2.754-j*.602
    box(s*1.024,.519,z,.11,1.038,.113,wood)
    if j in (0,9):oval(s*1.024,1.128,z,.121,.148,.121,gold,3)
   for y in [.103,1.034]:box(s*1.024,y,0,.157,.111,5.68,trim)
  for j in range(5):box((j-2)*.412,.519,2.749,.079,1.038,.086,wood)
  box(0,1.034,2.749,2.098,.116,.166,trim)
  box(0,-2.882,2.821,2.023,5.721,.069,dark)
  for s in [-1,1]:box(1.028*s,-2.882,0,.074,5.716,5.606,dark)
  node('Landing',5.25,.024,-4.828)
  box(0,0,0,1.993,.042,.413,dark)
  for s in [-1,1]:
   line((0,.039,.123),(.286*s,.039,-.084),.026,'ffcf68',6)
   box(0,.029,s*.186,1.964,.018,.021,brass,3)
  for s in [-1,1]:
   node('Landing_Light_'+str(s),5.25+s*1.023,1.292,-4.463)
   cyl(0,0,0,.118,.29,'ffc46b',7,8)
   for y in [-.177,.177]:cyl(0,y,0,.161,.081,brass,3,8)
   node('Guide_'+str(s),5.25+s*.918,0,-4.423)
   for j in range(5):box(0,-.35*j+.019,j*.35,.107,.036,.284,gold,6)


 else:
  for s in [-1,1]:
   line((s*.932,1.222,2.625),(s*.932,5.422,-1.575),.079,trim,0,8)
   oval(s*.932,1.297,2.625,.119,.142,.119,gold,3)
  for j in range(3):
   z=.427-j*.929;h=1.21+j*.906
   box(-.992,h*.55,z,.064,h,.832,dark)
   for y in [.133,h]:box(-1.044,y,z,.082,.068,.816,trim)
   oval(-1.069,h*.61,z+.269,.058,.054,.054,gold,3)
def mat(name,x,z,w,d,col):
 node(name,x,.017,z)
 box(0,0,0,w,.024,d,col,4)
 for s in [-1,1]:
  for i in [.089,.207]:
   box(s*(w/2-i),.016,0,.032,.009,d-2*i,cream,4)
   box(0,.016,s*(d/2-i),w-2*i,.009,.032,cream,4)
  for j in range(20):box((j-9.5)*w/21,.001,s*(d/2+.056),.069,.013,.126,linen,4)
  for k in [-1,1]:star(s*(w/2-.406),.029,k*(d/2-.406),.164,gold,True)
 ornate(0,.03,0,min(w,d)*.309,True)
def candle(name,x,y,z):
 node(name,x,y,z)
 cyl(0,.048,0,.189,.076,brass,3)
 cyl(0,.214,0,.086,.321,cream,1)
 oval(0,.463,0,.052,.124,.053,'ffce74',7)
def cushions(x,y,z,c):
 oval(x,y,z,.439,.152,.344,c,4)
 oval(x,y+.057,z,.374,.128,.291,cream,4)
def parlour():
 before=set(groups);hearth()
 for key in set(groups)-before:move(key,-.559,0,-1.635)
 window('Casement',-.603,-6.555)
 node('Bell_Hook',-.603,4.431,-6.196)
 box(0,0,0,.816,.122,.482,wood)
 line((0,.013,.198),(0,-.506,.198),.022,brass)
 box(0,-.518,.198,.692,.068,.124,gold,3)
 for k in [-1,1]:
  node('Sill_Plant_'+str(k),-.603+1.011*k,1.512,-6.075)
  pot(0,0,0,.767)
  ivy(.064,0,.127,.742,.991)
 table('Window_Seat',-.602,-6.053,2.742,.873,.587,True)
 for k in [-1,1]:cushions(k*.614,.702,0,teal)
 node('Mantel_Clock',-4.647,3.548,-4.862)
 box(0,.419,0,.886,.891,.288,dark)
 circle(0,.434,.179,.341,.04,gold)
 for i in range(12):
  a=i*pi/6;oval(.279*cos(a),.436+.279*sin(a),.18,.021,.021,.021,cream)
 line((0,.432,.195),(.167,.603,.195),.019,gold)
 line((0,.432,.195),(-.121,.555,.195),.022,cream,1)
 for s in [-1,1]:candle('Wax_'+str(s),-4.647+s*.984,3.549,-4.847)
 table('Letter_Desk',2.478,-5.82,2.589,1.234,1.012,True)
 node('Snow_Letter',2.259,1.036,-5.684)
 box(0,0,0,.824,.033,.57,cream,1)
 for s in [-1,1]:line((s*.411,.022,-.278),(0,.022,.061),.009,'a27457',1)
 star(0,.027,.031,.108,'698898',True)
 for j in range(2):
  x=.499+.279*j
  for k in [-1,1]:q((x,.034,.133),(x+k*.192,.211,.034),(x,.114,-.149),(x,.034,.133),linen,1)
 candle('Writing_Light',1.461,1.013,-5.966)
 shelf('Letters',5.238,-6.23,0)
 dining('Family',-3.916,-.722)
 mat('Parlour_Rug',.196,1.556,3.31,4.638,teal)
 table('Hall_Bench',4.875,3.935,3.137,.953,.598)
 node('Satchel',5.568,.618,3.935)
 box(0,.425,0,.959,.829,.628,'884a2c',4)
 box(0,.666,.343,1.01,.419,.111,'a16037',4)
 for k in [-1,1]:
  box(k*.293,.433,.419,.093,.674,.052,dark)
  frame(k*.293,.493,.464,.155,.144,.031,gold,3)
 circle(0,.848,0,.217,.042,dark,0,False,.63)
 star(0,.65,.412,.141,gold)
 node('Winter_Boots',4.007,.611,3.933)
 for k in [-1,1]:
  x=k*.227
  cyl(x,.367,-.081,.165,.618,'743f2c',4,10,.191)
  oval(x,.165,.109,.19,.155,.316,dark,0)
  cyl(x,.684,-.081,.212,.126,linen,4)
  cyl(x,.754,-.081,.133,.019,dark)
  for j in range(3):box(x,.292+.109*j,.111,.164,.028,.033,trim)
 table('Flower_Chest',-5.023,3.967,2.924,1.006,.826,True)
 pot(-.79,.83,.017,1.195)
 for j in range(3):book(.463,.846+.139*j,0,.914,.614,.114,[teal,red,blue][j])
 for s in [-1,1]:
  node('Climbing_'+str(s),s*6.537,4.998,-4.169,None,-s*pi/2)
  for j in range(3):ivy(j*.702-.74,0,.138,.919,R.uniform(1.,2.21))
 node('Snowflake_Sampler',2.316,3.364,-6.498)
 box(0,0,0,2.027,1.744,.124,dark)
 box(0,0,.088,1.808,1.541,.063,teal,4)
 frame(0,0,.144,1.796,1.522,.044,trim)
 for j in range(6):
  a=j*pi/3
  def point(t,d=0):return t*cos(a)-d*sin(a),t*sin(a)+d*cos(a),.149
  line(point(0),point(.619),.022,cream,1)
  for k in [-1,1]:line(point(.336),point(.491,.152*k),.019,cream,1)
 star(0,0,.172,.224,gold)
 node('Folded_Scarf',4.841,.627,3.978)
 for i in range(3):box(0,.049+.083*i,0,.47,.078,.621,red if i!=1 else cream,4)
 box(0,-.168,.452,.413,.421,.049,red,4)
 for i in range(6):box(i*.067-.167,-.427,.447,.032,.129,.021,cream,4)
 node('Breakfast_Basket',-5.968,0,1.407,(1.017,1.014))
 cyl(0,.391,0,.426,.779,trim,0,12,.525)
 for j in range(6):cyl(0,.106+.124*j,0,.458+.014*j,.037,dark,0,12)
 for j in range(4):loaf((j-1.5)*.207,.754,0,.761)
 node('Mantel_Garland',-4.649,3.597,-4.587)
 for k in [-1,1]:ivy(k*1.338,.117,0,.691,1.216)
 node('Napkin',-3.954,1.024,.051)
 box(0,0,0,.378,.009,.223,linen,1)
 star(0,.018,0,.062,red,True,1)
def moon(x,y,z,r,flat=False):
 def pt(u,v):return (x+u*r,y,z+v*r) if flat else (x+u*r,y+v*r,z)
 def arc(i,inner):
  a=pi*(.36+1.28*i/36)
  return pt(cos(a)+(.583*sin(pi*i/36) if inner else 0),sin(a))
 for i in range(36):q(arc(i,0),arc(i+1,0),arc(i+1,1),arc(i,1),'ffdb81',6)
 star(x+.48*r,y,z,.24*r,gold,flat)
def bedroom():
 node('Moon_Window',0,3.829,-6.485)
 for i in range(64):
  a=i*tau/64;b=a+tau/64
  q((0,0,0),(1.77*cos(a),1.77*sin(a),0),(1.77*cos(b),1.77*sin(b),0),(1.77*cos(b),1.77*sin(b),0),teal,5)
 for r,d,col,t in [(1.842,.132,dark,0),(1.69,.044,gold,3),(1.34,.052,brass,3),(1.24,.022,cream,1)]:
  circle(0,0,.088,r,d,col,t,N=64)
 for i in range(24):
  a=i*pi/12
  line((1.338*cos(a),1.338*sin(a),.067),(1.741*cos(a),1.741*sin(a),.067),.037,dark,0)
  if i%2==0:star(1.512*cos(a+.131),1.512*sin(a+.131),.134,.129,cream)
 moon(.018,0,.135,.883)
 for i in range(7):
  a=i*tau/7;star(1.024*cos(a),1.024*sin(a),.14,.083,cream)
 node('Four_Poster',-4.195,0,-3.638,(3.226,4.511))
 box(0,.408,0,3.095,.58,4.353,dark)
 box(0,.653,0,3.233,.164,4.451,trim)
 box(0,.894,0,3.04,.389,4.211,linen,4)
 box(0,1.13,-2.104,3.132,1.822,.15,wood)
 frame(0,1.468,-2.006,2.754,.86,.089,trim)
 for s in [-1,1]:
  for k in [-1,1]:
   box(s*1.527,1.846,k*2.137,.159,3.692,.162,dark)
   for y in [.269,.886,3.388,3.634]:box(s*1.527,y,k*2.137,.218,.103,.212,brass,3)
   oval(s*1.527,3.788,k*2.137,.142,.193,.142,gold,3)
  box(s*1.515,3.52,0,.151,.171,4.322,trim)
  box(0,3.52,s*2.137,3.164,.145,.135,trim)
  oval(s*.679,1.205,-1.48,.643,.191,.442,'fff0d4',4)
  for k in [-1,1]:
   for j in range(5):
    u=s*(1.533-.124*j);v=k*2.086
    line((u,3.536,v),(s*1.509,2.01,v+.036*j),.128,plum if j%2 else '756391',4)
    line((s*1.509,2.01,v+.036*j),(u,1.028,v),.117,plum,4)
   box(s*1.493,2.01,k*2.086+.074,.307,.123,.392,gold,3)
 for j in range(15):
  x=(j-7)*.202
  oval(x,3.508-.279*cos(x),2.166,.158,.177,.106,plum,4)
  if j%2==1:oval(x,3.306-.279*cos(x),2.176,.039,.072,.032,gold,3)
 node('Moon_Quilt',-4.195,1.095,-3.048)
 box(0,0,0,3.049,.209,3.01,'42466f',4)
 for s in [-1,1]:
  box(1.496*s,-.193,0,.105,.536,3.011,plum,4)
  box(1.282*s,.114,0,.049,.014,2.962,gold,3)
  box(0,.113,1.284*s,2.636,.014,.037,gold,3)
  for j in [-1,0,1]:star(.976*s,.123,j*.931,.155,cream,True)
 box(0,-.172,1.487,3.047,.549,.085,plum,4)
 box(0,-.346,1.545,2.984,.035,.015,gold,3)
 for j in range(7):star((j-3)*.404,-.12,1.549,.119,cream)
 moon(0,.125,0,.804,True)
 box(0,.114,-1.364,3.101,.149,.312,linen,4)
 table('Sky_Desk',0,-5.524,3.217,1.241,1.04)
 node('Journal',0,1.048,-5.438);openbook(0,0,0,1.292,.854)
 for j in range(3):book(-1.066,.023+.146*j,-.082,.63,.693,.114,[red,teal,plum][j])
 candle('Study_Candle',1.27,1.048,-5.691)
 node('Ink',.819,1.051,-5.393)
 cyl(0,.142,0,.134,.263,blue,4,8,.093)
 line((0,.219,0),(.267,.85,.067),.017,cream,1)
 oval(.212,.708,.056,.087,.218,.044,'fff1c8',1)
 shelf('Star',-6.255,2.519,pi/2)
 shelf('Sky',2.979,-6.232,0)
 table('Low_Case',-4.389,4.426,2.757,.837,.794,True)
 pot(-.734,.8,0,.95)
 for j in range(4):book(.518,.82+.127*j,0,.854,.547,.103,[red,teal,plum,blue][j])
 mat('Star_Rug',-.118,.314,4.169,5.156,'414469')
 node('Armchair',-3.702,0,1.37,(1.949,1.842))
 for s in [-1,1]:
  for k in [-1,1]:box(s*.681,.281,k*.653,.146,.562,.149,dark)
  oval(s*.814,.853,0,.229,.362,.924,plum,4)
 box(0,.521,0,1.739,.449,1.606,wood)
 oval(0,.777,0,.876,.233,.873,'78638b',4)
 oval(0,1.258,-.689,.928,.949,.297,plum,4)
 circle(0,1.446,-.451,.515,.023,gold,3,False,.931)
 star(0,1.553,-.365,.304,cream)
 node('Maple_Book',-3.694,.987,1.613)
 openbook(0,0,0,1.069,.647);star(.265,.147,.05,.157,'b73d23',True,1)
 node('Telescope',3.415,0,2.531,(1.514,1.484))
 for j in range(3):
  a=j*tau/3
  line((0,1.448,0),(.836*cos(a),.048,.836*sin(a)),.071,wood,0)
  line((0,.984,0),(.456*cos(a),.683,.456*sin(a)),.027,brass)
 oval(0,1.47,0,.194,.214,.177,brass,3)
 def point(t):return t*.777,1.734+t*.554,-t*.423
 for a,b,r,c in [(-.97,-.357,.092,brass),(-.357,.491,.147,blue),(.491,1.13,.192,brass),(.99,1.21,.233,dark)]:
  line(point(a),point(b),r,c,3,12)
  line(point(b-.047),point(b+.036),r+.027,gold,3,12)
 oval(*point(1.229),.165,.165,.165,'7aaabe',5)
 table('Travel_Trunk',5.359,4.397,2.257,.897,.744,True)
 book(-.426,.768,0,.914,.641,.126,blue);pot(.692,.756,0,.754)
 for s in [-1,1]:
  node('Stars_'+str(s),s*2.319,5.557,-5.809)
  for j in range(4):
   x=s*.38*j;h=.454+.363*(j%3)
   line((x,0,0),(x,-h,0),.012,gold)
   star(x,-h,0,.167 if j%2 else .219,gold,False,6)
  box(s*.583,.019,0,1.623,.079,.077,wood)
  for x in [0,1.126*s]:line((x,.017,0),(x,1.456,0),.021,brass)
 for k in [-1,1]:
  node('Night_Drape_'+str(k),k*1.929,4.976,-6.183)
  for i in range(5):
   u=k*.093*i
   line((u,0,0),(k*.303,-1.874,.08*i),.107,plum if i%2 else '54476f',4)
   line((k*.303,-1.874,.08*i),(u,-3.143,.071*i),.109,plum,4)
  box(k*.303,-1.874,.152,.255,.122,.566,gold,3)
 node('Lunar_Atlas',5.372,3.33,-6.473)
 box(0,0,0,2.033,1.557,.124,blue,4)
 frame(0,0,.083,2.034,1.589,.076,trim)
 pts=[(-.817,.227,.097),(-.534,-.227,.097),(-.147,.063,.097),(.339,-.413,.097),(.511,.091,.097),(.812,.338,.097)]
 path(pts,.014,gold)
 for pt in pts:star(*pt,.121,cream)
 node('Bedside',-5.958,0,-.743,(.911,.929))
 cyl(0,.49,0,.374,.98,dark);cyl(0,1.,0,.493,.117,trim)
 candle('Bed_Light',-5.957,1.059,-.746)
 node('Knitting',-2.354,0,2.192,(.68,.68))
 cyl(0,.299,0,.294,.588,wood,0,10,.342)
 for i in range(3):oval((i-1)*.157,.601,.083*(-1)**i,.159,.183,.172,[red,plum,cream][i],4)
 for k in [-1,1]:line((0,.526,0),(k*.256,1.084,0),.017,trim,0)
 node('Blanket',-3.659,1.346,-4.536)
 for j in range(4):star(j*.113,.004,0,.047,gold,True)
shell12()
staircase()
if upper:bedroom()
else:parlour()
export()


