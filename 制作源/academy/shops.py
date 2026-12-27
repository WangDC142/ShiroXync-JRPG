"""Three artisan interiors. Run shops.py output_dir shop_id, then bake.gd with KIT_NAME=shop_id."""
from build import *
shop=sys.argv[2]
sage='466f58'; cream='ffe3af'; red='9b4430'; iron='46505b';steel='c1d3d4';rust='a65e38'
accent=dict(herbal=sage,bakery=red,smith='344356',mill='3e6667',inn='883d32',home='3a6868',loft='464573')[shop]
def oval(x,y,z,a,b,c,col,t=1,n=10):
 def point(i,j):
  u=i*tau/n;v=(j/6-.5)*pi
  return x+a*cos(u)*cos(v),y+b*sin(v),z+c*sin(u)*cos(v)
 for j in range(6):
  for i in range(n):q(point(i,j),point(i,j+1),point(i+1,j+1),point(i+1,j),col,t)
def window(name,x,z,rot=0):
 node(name,x,2.98,z,None,rot)
 box(0,0,0,2.32,2.84,.09,'ffffff',5)
 frame(0,0,.08,2.45,2.97,.17,dark)
 frame(0,0,.15,2.24,2.76,.055,trim)
 for i in range(-2,3):box(.38*i,0,.13,.085 if i==0 else .035,2.8,.08,dark)
 for j in range(-2,3):box(0,j*.47,.14,2.32,.049,.08,wood)
 box(0,-1.55,.16,2.84,.16,.51,wood)
 for s in (-1,1):
  for j in range(4):
   a=s*(1.2-.099*j)
   line((a,1.48,.24),(s*1.22,-.28,.27+j*.018),.118,accent,4)
   line((s*1.22,-.28,.27),(a,-1.37,.22),.108,accent,4)
  box(s*1.22,-.28,.31,.36,.11,.22,gold,3)
def table(name,x,z,w,d,h=1.03,closed=False):
 node(name,x,0,z,(w,d))
 for s in [-1,1]:
  for k in [-1,1]:
   u=s*(w/2-.14);v=k*(d/2-.14)
   box(u,h*.45,v,.17,h*.9,.17,dark)
   for y in [.14,h-.22]:box(u,y,v,.213,.09,.213,trim)
  box(0,h-.22,s*(d/2-.12),w-.17,.21,.11,wood)
 box(0,h-.09,0,w+.08,.18,d,wood)
 box(0,h-.14,d/2,w+.1,.03,.055,brass,3)
 if closed:
  box(0,h*.45,0,w-.2,h*.88,d-.19,dark)
  count=round(w/1.25);step=(w-.31)/count
  for j in range(count):
   u=(j-(count-1)/2)*step
   box(u,h*.47,d/2-.06,step-.05,h*.65,.11,accent,4)
   frame(u,h*.47,d/2+.01,step-.11,h*.62,.052,trim)
   star(u,h*.47,d/2+.056,.131,gold)
  box(0,.114,0,w,.18,d,wood)
def bottle(x,y,z,h,c):
 r=h*.226
 cyl(x,y+.32*h,z,r,.64*h,c,11,8)
 cyl(x,y+.72*h,z,r,.16*h,c,11,8,r*.47)
 cyl(x,y+.87*h,z,r*.47,.17*h,c,11,8)
 cyl(x,y+.97*h,z,r*.57,.11*h,trim,0,8)
 cyl(x,y+.37*h,z,r*1.029,.24*h,cream,1,8)
 cyl(x,y+.79*h,z,r*.62,.055*h,gold,3,8)
def rack(name,x,z,w,rot=0):
 node(name,x,0,z,(.86,w) if rot else (w,.86),rot)
 box(0,1.86,-.36,w,3.72,.12,dark)
 for s in [-1,1]:box(s*(w/2-.073),1.86,0,.15,3.72,.85,wood)
 for j in range(5):
  y=.89+j*.704
  box(0,y,0,w,.113,.86,wood)
  box(0,y,.432,w,.028,.023,trim)
  if j<4:
   for k in range(6):
    u=(k-2.5)*(w-.31)/6
    if shop=='herbal':
     bottle(u,y+.059,.055,R.uniform(.39,.625),R.choice([sage,'3b796e','993f35','78537c','c48a42']))
    elif shop=='bakery':loaf(u,y+.061,.04,.83)
    else:
     box(u,y+.22,.023,.28,.32,.47,iron if k%2 else '937357',3)
     box(u,y+.224,.261,.225,.065,.029,gold,3)
 for j in range(4):
  u=(j-1.5)*(w-.26)/4
  box(u,.44,.04,(w-.31)/4,.74,.79,wood)
  cyl(u,.44,.46,.073,.093,brass,3)
 box(0,3.81,0,w+.19,.18,1.,dark)
 box(0,3.91,0,w+.1,.063,.96,trim)
def loaf(x,y,z,s=1):
 oval(x,y+.147*s,z,.22*s,.16*s,.369*s,'dc8939',1)
 for j in [-1,0,1]:
  line((x-.129*s,y+.26*s,z+(.124*j-.044)*s),(x+.126*s,y+.26*s,z+(.124*j+.044)*s),.027*s,cream,1)
def barrel(name,x,z,h=1.24):
 node(name,x,0,z,(1.,1.))
 for j in range(12):
  a=j*pi/6;b=a+pi/6-.015
  def pt(u,v,r):return r*cos(u),v,r*sin(u)
  for v,r,k,l in [(0,.435,h/2,.51),(h/2,.51,h,.435)]:
   q(pt(a,v,r),pt(b,v,r),pt(b,k,l),pt(a,k,l),wood if j%2 else trim)
 for v,r in [(.1,.46),(.32,.498),(.73,.497),(.91,.46)]:cyl(0,h*v,0,r,.072,iron,3)
 cyl(0,h-.036,0,.439,.07,wood)
def rug():
 node('Runner',0,0,2.04)
 box(0,.018,0,2.72,.022,4.14,accent,4)
 for s in [-1,1]:
  for t in [0,.11]:
   box(s*(1.26-t),.034,0,.029,.008,4.-2*t,cream,4)
   box(0,.034,s*(1.985-t),2.53-2*t,.008,.038,cream,4)
  for j in range(17):box((j-8)*.15,.018,s*2.12,.063,.02,.139,cream,4)
 for j in range(-1,2):
  path([(0,.042,j+.38),(.43,.042,j),(0,.042,j-.38),(-.43,.042,j),(0,.042,j+.38)],.021,gold,3)
  star(0,.045,j,.19,cream,True)
def common():
 shell()
 if shop=='smith':
  groups.pop('Floor_Oak')
  node('Floor_Slate')
  box(0,-.117,0,15.6,.2,10.2,'322e31',1)
  for j in range(12):
   for i in range(15):
    box((i-7)*1.07+(j%2)*.38,-.054,(j-5.5)*.835,1.057,.107,.823,R.choice(['90877f','827e7b','a59d92','8d8884']),10)
 else:rug()
 for s in [-1,1]:
  tag='L' if s<0 else 'R'
  window('Side_Window_'+tag,7.28*s,.18,-s*pi/2)
  lantern(tag+'Rear',s*5.55,4.257,-2.974)
  lantern(tag+'Front',s*6.244,3.921,1.904)
  rack('Stock_'+tag,s*6.81,-2.86,3.16,-s*pi/2)
  barrel('Cask_'+tag,s*6.31,3.96)
  barrel('Tub_'+tag,s*5.34,4.19,.89)
  if shop=='herbal':pot(0,.9,0,.84)
  if shop=='herbal' or s==1:window('Rear_Window_'+tag,s*4.13,-4.596)
  if shop=='herbal':
   node('Trailing_'+tag,s*6.74,4.32,-2.88,None,-s*pi/2)
   for j in range(3):ivy(j-1,0,.46,1.27,R.uniform(1.3,2.2))
 table('Service_Counter',.56,-1.15,4.78,1.17,1.09,True)
 node('Ledger',-.75,1.092,-1.19);openbook(0,0,0,.98,.67)
 node('Cash_Box',2.39,1.09,-1.24)
 box(0,.19,0,.68,.38,.54,dark);box(0,.39,0,.71,.065,.56,trim)
 for i in [-1,1]:box(i*.24,.21,0,.057,.437,.583,brass,3)
 box(0,.23,.292,.12,.136,.054,gold,3)
 table('Right_Display',4.73,1.67,2.99,1.53,1.01,True)
 table('Rear_Sideboard',4.5,-4.05,3.35,1.21,1.06,True)
def leaves(x,y,z,s,down=1):
 for j in range(9):
  a=j*2.4;dx=cos(a)*s;dz=sin(a)*s;h=R.uniform(.45,.92)*s*down
  mid=(x+.28*dx,y+.64*h,z+.28*dz)
  tip=(x+.5*dx,y+h,z+.5*dz)
  u=(mid[0]+.13*dz,mid[1],mid[2]-.13*dx);v=(mid[0]-.13*dz,mid[1],mid[2]+.13*dx)
  q((x,y,z),u,tip,v,R.choice(['6c944f','43794b','90a65a','4c7960']),1)
  line((x,y,z),tip,.012,'aab96a',1,4)
def herbal():
 node('Botanical_Oculus',0,3.82,-4.56)
 for j in range(48):
  a=tau*j/48;b=a+tau/48
  q((0,0,0),(1.62*cos(a),1.62*sin(a),0),(1.62*cos(b),1.62*sin(b),0),(1.62*cos(b),1.62*sin(b),0),sage,5)
 for r,col,d in [(1.65,dark,.14),(1.49,gold,.042),(1.245,brass,.035)]:circle(0,0,.086,r,d,col)
 for j in range(12):
  a=pi*j/6
  line((1.23*cos(a),1.23*sin(a),.08),(1.5*cos(a),1.5*sin(a),.08),.035,brass)
 line((0,-1.25,.1),(0,.91,.1),.049,gold)
 for s in [-1,1]:
  for j in range(3):circle(s*(.387-.047*j),-.52+j*.54,.14,.43-.054*j,.045,gold,3,False,.394,s*.67,20)
 rack('Dispensary_L',-1.7,-4.17,1.61);rack('Dispensary_R',1.7,-4.17,1.61)
 table('Window_Bench',-4.21,-4.02,3.11,1.23,.79)
 node('Tabby',-4.05,.8,-3.88)
 oval(0,.08,0,.758,.105,.462,'774a39',4)
 oval(.086,.317,0,.544,.324,.356,'cf7135')
 oval(-.297,.399,.189,.342,.279,.3,'ed9845')
 for s in [-1,1]:
  cyl(-.297+s*.199,.669,.166,.137,.284,'db8037',1,5,.019)
  oval(-.297+s*.112,.355,.462,.102,.076,.054,cream)
  line((-.296+s*.066,.458,.481),(-.297+s*.192,.43,.44),.018,ink,1)
  oval(-.283+s*.139,.203,.379,.127,.081,.1,cream)
 oval(-.297,.365,.516,.041,.027,.02,dark)
 for i in range(3):line((-.391+.092*i,.644,.307),(-.391+.092*i,.541,.443),.024,'98461e',1)
 path([(.45,.4,.07),(.637,.276,.198),(.511,.21,.339),(.132,.21,.379)],.085,'c5672e',1,9)
 table('Mint_Bench',-4.82,1.45,3.18,1.35,.91)
 node('Drying_Frame',-4.82,.91,1.19)
 for s in [-1,1]:box(s*1.39,1.01,0,.092,2.02,.115,dark)
 box(0,1.98,0,3.03,.103,.113,trim)
 for j in range(5):
  node('Mint_'+str(j),-5.91+j*.54,2.91,1.19)
  line((0,0,0),(0,-.27,0),.019,cream,1)
  leaves(0,-.225,0,.8,-1)
  cyl(0,-.29,0,.063,.087,brass,3)
 for j in range(3):
  node('Planter_'+str(j),-5.84+j*.99,.91,1.82)
  cyl(0,.147,0,.264,.294,rust,1,10,.334);leaves(0,.289,0,.792)
 for name,x,y,z in [('Counter',1.57,1.09,-1.1),('Stock',4.67,1.01,1.7),('Sill',4.41,1.06,-4.07)]:
  node(name+'_Elixirs',x,y,z)
  for j in range(3 if name=='Counter' else 7):
   bottle((j-(1 if name=='Counter' else 3))*.311,0,.172*(-1)**j,R.uniform(.45,.87),R.choice(['418e81','8d4c64','679457','ad6e30']))
  if name!='Counter':pot(1.24,0,-.19,1.19);pot(-1.17,0,-.13,.87)
 for s in [-1,1]:
  node('Hanging_Pot_'+str(s),s*3.27,3.67,-2.83)
  for i in [-1,1]:line((i*.34,0,0),(0,1.09,0),.019,brass)
  line((0,1.09,0),(0,3.25,0),.025,brass)
  cyl(0,0,0,.189,.39,rust,1,10,.41);leaves(0,.17,0,.85)
  for i in [-1,1]:ivy(.22*i,.17,.29,.62,1.44)
def hearth():
 smith=shop=='smith'
 node('Chimney',-4.09,0,-4.03,(3.71,1.77))
 stone='827772' if smith else 'be8660'
 box(0,2.32,-.3,3.62,4.64,1.22,stone,10)
 box(0,5.41,-.32,1.93,2.13,1.16,stone,10)
 for j in range(11):
  for i in range(6):
   u=(i-2.5)*.597
   if abs(u)<1.26 and 2<=j<=6:continue
   box(u,j*.393+.212,.417,.58,.377,.247,R.choice([stone,'68615d' if smith else 'ac5d3c','928681' if smith else 'c47c50']),10)
 for h,w in [(.27,3.87),(.824,3.91),(3.43,3.94),(4.51,3.78),(4.73,2.63)]:
  box(0,h,.21,w,.194,1.54 if h<1 else 1.02,iron if smith else 'd8b684',10)
 box(0,1.79,.368,2.33,1.77,.113,'27171c',1)
 for i in range(15):
  a=pi*i/15+.012;b=pi*(i+1)/15-.012
  def p(r,u,z):return r*cos(u),1.81+r*sin(u),z
  c='b2a18a' if i%2 else '978470'
  q(p(1.09,a,.76),p(1.47,a,.76),p(1.47,b,.76),p(1.09,b,.76),c,10)
  for r in (1.09,1.47):q(p(r,a,.41),p(r,a,.76),p(r,b,.76),p(r,b,.41),c,10)
  q((0,1.81,.445),p(1.11,a,.445),p(1.11,b,.445),p(1.11,b,.445),'281719',1)
 for s in [-1,1]:
  for i in range(3):box(s*1.285,1.06+i*.31,.579,.38,.298,.39,'a89b87',10)
 for j in range(9):
  x=(j-4)*.215
  node('Coal_'+str(j),-4.09+x,.975,-3.35)
  oval(0,0,0,.159,.111,.21,'fa5b1c',12)
  node('Fire_'+str(j),-4.09+x,1.,-3.435+.054*(j%2))
  h=R.uniform(.53,1.46)
  for k in range(2):
   r=.192-.077*k
   cyl(0,h*(.36-.094*k),.097*k,r,h*(.79-.21*k),'ffb138' if k else 'ef571b',12,6,.016)
 node('Fire_Dogs',-4.09,1.05,-3.118)
 for j in range(8):box((j-3.5)*.261,.09,0,.047,.32,.052,iron,3)
 box(0,.17,0,2.17,.061,.063,iron,3)
def bakery():
 hearth()
 node('Wheat_Sign',0,3.82,-4.54)
 box(0,0,0,4.28,2.34,.18,dark);box(0,0,.104,4.02,2.15,.053,red,4)
 frame(0,0,.17,3.95,2.04,.058,gold,3)
 for s in [-1,1]:
  for j in range(5):
   line((s*(.81+j*.194),-.51+j*.22,.22),(s*(1.14+j*.159),-.466+j*.236,.22),.053,gold)
   line((s*(.81+j*.194),-.51+j*.22,.22),(s*(.79+j*.194),-.242+j*.22,.22),.052,gold)
  line((s*.52,-.84,.21),(s*1.74,.557,.21),.037,cream,1)
 oval(0,.02,.224,.87,.49,.183,'e99c46')
 for j in [-1,0,1]:line((j*.32-.106,-.17,.39),(j*.32+.094,.307,.389),.043,cream,1)
 table('Kneading_Table',0,-4.05,4.14,1.21,1.04)
 table('Pies',-4.42,2.17,3.25,1.52,1.02,True)
 node('Cloth',-4.42,1.025,2.17)
 box(0,0,0,2.06,.021,1.57,cream,4);box(0,-.214,.78,2.04,.434,.038,cream,4)
 for j in range(11):box((j-5)*.19,-.213,.807,.044,.43,.012,red,4)
 for j in [-1,0,1]:
  node('Apple_Pie_'+str(j),-4.42+j*.974,1.047,2.17+.12*(1-abs(j)))
  cyl(0,.052,0,.42,.096,'81543a',1,24,.469)
  cyl(0,.131,0,.417,.103,'cb602a',1,24)
  circle(0,.179,0,.397,.063,'efaf56',1,True,N=24)
  for k in range(-3,4):
   u=k*.104;r=sqrt(.158-u*u)
   line((r,.212,u),(-r,.212,u),.024,'ffbe64',1,5)
   line((u,.183,-r),(u,.183,r),.024,'f6ab4c',1,5)
 for tag,x,y,z,w in [('Bread',4.67,1.01,1.68,3),('Fresh',4.42,1.06,-4.09,3),('Dough',0,1.04,-4.08,4),('Rolls',1.49,1.09,-1.12,1)]:
  for j in range(w):
   node(tag+str(j),x+(j-(w-1)/2)*.967,y,z)
   box(0,.048,0,.93,.094,1.01,trim)
   for s in [-1,1]:loaf(s*.208,.102,0,.91)
   if j%2==0:loaf(0,.34,0,.88)
 for j in range(3):
  node('Flour_Sack_'+str(j),5.56+j*.531,0,3.06,(.61,.65))
  cyl(0,.49,0,.334,.96,'dcc5a1',4,10,.307);cyl(0,1.01,0,.31,.164,cream,4,10,.121)
  cyl(0,1.15,0,.106,.19,cream,4,10,.221);cyl(0,1.092,0,.144,.057,red,4)
def sword(name,x,y,z,angle=0,size=1.):
 node(name,x,y,z)
 def p(u,v,d=0):return (u*cos(angle)-v*sin(angle))*size,(v*cos(angle)+u*sin(angle))*size,d
 for s in [-1,1]:
  c=steel if s>0 else '76899d'
  q(p(0,0,.049),p(s*.116,0),p(s*.086,1.54),p(0,1.89,.049),c,13)
  line(p(s*.114,0),p(s*.086,1.54),.014,'e5edf2',13)
  line(p(0,0,.065),p(s*.381,.079,.065),.053,gold)
  oval(*p(s*.374,.079,.067),.058,.065,.063,brass,3)
 line(p(0,-.552),p(0,0),.067,'6e3622',0)
 for i in range(5):line(p(-.062,-.101*i,.05),p(.062,-.101*i-.052,.05),.014,gold)
 oval(*p(0,-.562),.088,.11,.093,gold,3)
 oval(*p(0,0,.092),.098,.111,.054,'a13821',1)
def shield(name,x,y,z,s):
 node(name,x,y,z)
 pts=[(-.84,.94),(0,1.07),(.84,.94),(.76,-.24),(.51,-.69),(0,-1.11),(-.51,-.69),(-.76,-.24)]
 for i,(a,b) in enumerate(pts):
  u,v=pts[(i+1)%8]
  q((0,0,.23),(a*s,b*s,0),(u*s,v*s,0),(u*s,v*s,0),accent if i%2 else '465a70',4)
  line((a*s,b*s,0),(u*s,v*s,0),.064,gold)
  oval(a*s,b*s,.058,.069,.069,.059,steel,3)
 star(0,0,.251,.61*s,gold);oval(0,0,.291,.142,.142,.094,iron,3)
def smithy():
 hearth()
 node('Armory',0,3.246,-4.51)
 for j in range(13):box((j-6)*.339,0,0,.326,3.74,.132,dark if j%2 else wood)
 frame(0,0,.121,4.461,3.8,.153,iron,3)
 for s in [-1,1]:sword('Greatsword_'+str(s),s*1.13,2.36,-4.218,s*.86,1.89)
 shield('Crest',0,3.51,-3.89,1.098)
 table('Toolbench',0,-4.06,4.12,1.25,1.03,True)
 node('Anvil_Stump',-4.23,0,1.69,(2.21,1.17))
 cyl(0,.4,0,.662,.8,wood,0,12,.603)
 for h in [.143,.679]:cyl(0,h,0,.657,.083,iron,3)
 node('Anvil',-4.23,.8,1.69)
 for y,w,h,d in [(.081,1.29,.162,.78),(.217,.89,.154,.652),(.395,.641,.37,.504),(.62,1.13,.201,.64),(.806,1.62,.22,.742)]:
  box(0,y,0,w,h,d,iron if y<.8 else '849098',13)
 for i in range(8):box(-.81-i*.081,.78+i*.014,0,.09,.27-i*.029,.67-i*.079,steel,13)
 node('Repair_Hammer',-4.18,1.73,1.66)
 line((-.41,.057,-.09),(.689,.092,.36),.065,trim,0)
 box(-.37,.121,-.1,.31,.242,.481,iron,13)
 line((.47,-1.71,.61),(.89,.24,.174),.053,trim,0)
 for j in range(5):
  sword('Blade_'+str(j),3.63+.54*j,1.87,-3.83,-.117,1.05+.12*(j%3))
  sword('Short_'+str(j),3.57+.545*j,1.43,1.68,-.192,.56+.059*(j%3))
 for tag,x,y,z in [('Back',4.78,1.061,-3.79),('Front',4.74,1.016,1.69)]:
  node('Stand_'+tag,x,y,z)
  for i in [-1,1]:box(i*1.41,.37,0,.131,.74,.43,dark)
  for h in [.082,.63]:box(0,h,.121,2.94,.124,.137,trim)
 for i in range(3):
  node('Ingot_'+str(i),1.32+.098*i,1.09+.102*i,-1.12)
  box(0,.053,0,.71,.105,.394,'8392a3',13)
 for i in [-1,1]:shield('Buckler_'+str(i),i*6.38,1.7,3.681,.569)

def craft():
 if shop=='herbal':
  node('Mortar',-1.51,1.092,-1.1)
  cyl(0,.172,0,.144,.341,'968571',10,12,.279)
  cyl(0,.349,0,.227,.017,'443933',1)
  line((0,.289,0),(-.273,.734,0),.064,'cbbca5',10)
  for s in [-1,1]:
   node('Vine_Rail_'+str(s),s*3.89,4.836,-4.23)
   for j in range(4):ivy((j-1.5)*.701,.23,.071*j,.99,R.uniform(.59,1.51))
   node('Herb_Planter_'+str(s),s*6.74,.0,.522,(.91,2.65),-s*pi/2)
   box(0,.405,0,2.61,.81,.818,dark)
   for y in [.137,.71]:box(0,y,0,2.73,.087,.9,trim)
   for j in range(5):
    leaves(.511*(j-2),.811,0,1.29)
    ivy(.511*(j-2),1.93,.17,.56,1.25,9)
  for j in range(2):
   node('Herbal_Crate_'+str(j),-5.66+j*1.11,0,3.24,(1.04,.85))
   box(0,.31,0,1.05,.62,.87,wood)
   for y in [.18,.479]:box(0,y,.442,1.06,.048,.054,dark)
   for i in range(3):leaves(.29*(i-1),.64,.02,.773)
 elif shop=='bakery':
  node('Valance',4.13,4.64,-4.17)
  for j in range(11):
   x=(j-5)*.271;c=cream if j%2 else red
   q((x-.136,.09,-.32),(x-.136,-.26,.42),(x+.136,-.26,.42),(x+.136,.09,-.32),c,4)
   box(x,-.35,.42,.272,.19,.04,c,4);oval(x,-.453,.42,.136,.116,.024,c,4)
  for j in [-1,1]:
   node('Sheaf_'+str(j),j*6.29,1.24,3.96)
   for k in range(19):
    a=2.4*k;h=R.uniform(1.18,1.94);x=cos(a)*R.uniform(.12,.417);z=sin(a)*.3
    line((0,0,0),(x,h,z),.016,'be883a',1,4)
    for m in range(4):oval(x*(1-.061*m),h-.071*m,z,.047,.089,.042,'e5b857',1,5)
   cyl(0,.47,0,.142,.156,red,4)
  node('Oven_Peel',-5.77,0,-2.72)
  line((-.18,.01,.13),(.25,3.02,-.226),.064,trim,0)
  oval(.25,3.01,-.217,.376,.551,.069,trim,0)
  node('Prep_Board',-.34,1.048,-3.97)
  box(0,.092,0,1.76,.18,.93,trim)
  oval(0,.21,.06,.59,.078,.34,cream)
  line((-.62,.338,-.12),(.62,.338,-.12),.073,dark,0)
  line((-.418,.338,-.12),(.418,.338,-.12),.138,wood,0,12)
  for tag in ['Dough1','Dough2']:groups.pop(tag)
  node('Fruit_Crate',-2.79,0,-1.52,(1.19,.936))
  box(0,.422,0,1.19,.846,.936,wood)
  for i in range(4):
   for j in range(3):
    x=(i-1.5)*.267;z=(j-1)*.281
    oval(x,.92,z,.15,.151,.146,R.choice(['a93020','c14521','df9137']))
    line((x,1.043,z),(x+.031,1.109,z),.017,dark,0)
 else:
  node('Forge_Hood',-4.09,0,-3.09)
  for j in range(9):
   box(0,3.39+j*.19,-.049*j,3.94-.283*j,.216,.613,iron if j%3 else '675045',3)
  for s in [-1,1]:
   line((s*1.83,3.34,.351),(s*.69,4.989,-.069),.059,brass)
   for j in range(7):oval(s*(.173+j*.246),3.4,.28,.055,.055,.052,'bf976b',3)
  for s in [-1,1]:
   node('Chain_'+str(s),-4.09+s*1.62,3.26,-2.645)
   for j in range(14):circle(0,-.147*j,0,.054 if j%2 else .038,.018,'998c74',3,False,1.79 if j%2 else 2.59,0,10)
  node('Water_Tub',-6.17,0,.317,(1.41,1.41))
  cyl(0,.442,0,.627,.884,wood,0,16,.739)
  for y in [.15,.73,.914]:cyl(0,y,0,.664+.131*y,.076,iron,3,16)
  cyl(0,.959,0,.674,.027,'396378',11,20)
  for r in [.252,.408,.57]:circle(0,.978,0,r,.011,'83a3a3',1,True,N=21)
  node('Tool_Rail',-6.855,2.04,.349,None,pi/2)
  box(0,.4,0,2.53,.168,.171,dark)
  for i in [-1,0,1]:
   box(.73*i,.057,.122,.092,1.34,.097,trim)
   box(.73*i,.597,.13,.543,.231,.325,iron,13)
  node('Coals',-2.858,0,-1.59,(1.18,1.02))
  box(0,.378,0,1.18,.756,1.02,dark)
  for j in range(24):oval(R.uniform(-.469,.469),R.uniform(.731,.931),R.uniform(-.384,.384),.158,.136,.153,'34313a',10,6)
  for j in range(3):
   node('Tongs_'+str(j),-.828+.61*j,1.046,-3.906)
   for s in [-1,1]:line((-.16*s,.036,-.46),(.16*s,.036,.448),.043,steel,13)

if __name__=='__main__':
 common()
 {'herbal':herbal,'bakery':bakery,'smith':smithy}[shop]()
 craft()
 if shop=='smith':
  from smith_forge import forge
  forge()
  from smith_station import station
  station()
  from smith_displays import displays
  displays()
  from smith_intake import intake
  intake()
  from smith_trophy import trophy
  trophy()
  from smith_entry import entry
  entry()
 export()





