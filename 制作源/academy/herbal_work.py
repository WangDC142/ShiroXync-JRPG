"""Herbal workshop insert. Run herbal_work.py OUT_DIR then herbal_bake.gd."""
from build import *
from smith_displays import block,peg
from smith_station import cap,join
from smith_intake import book as ledger,cash
G=random.Random(812)
shoulders={}
oak='935c39';walnut='65402e';honey='b57b49';green='396452';linen='e4c99a';bronze='be904f'
def spin(x,y,z,rows,t=2,n=12,close=True):
 last=None
 for h,r,c in rows:
  ring=[(x+r*cos(i*tau/n),y+h,z+r*sin(i*tau/n)) for i in range(n)]
  if t==2:
   for pt in ring:shoulders[pt]=(x,z,h/rows[-1][0])
  if last:join(last,ring,c,t)
  last=ring
 if close:cap(ring,c,t)
def bottle(x,y,z,h,k,tag=False):
 c=['346b5b','865122','607849','54696d','ac8255','663c27'][k]
 r=h*([.235,.217,.315,.29,.354,.255][k])
 
 thick=k in [2,3,4]
 neck=.64 if thick else .38
 rows=[(0,.79),(.05,.94),(.16,1),(.57,1),(.68,.91),(.77,neck),(.86,neck),(.87,neck+.11),(.92,neck+.11),(.935,neck)]
 spin(x,y,z,[(a*h,b*r,c if a>.05 else '503d31') for a,b in rows],2,12)
 spin(x,y,z,[(.933*h,r*neck*.84,walnut),(.982*h,r*neck*.94,'ab7947'),(h,r*neck*.85,'cd995f')],1,9)
 if tag:
  for i in range(4):
   def label(j,a):
    u=.815*(j-2)/2
    return (x+1.026*r*sin(u),y+a*h,z+1.026*r*cos(u))
   for a,b,col in [(.231,.505,'dfc89a'),(.49,.51,'987941')]:
    q(label(i,a),label(i+1,a),label(i+1,b),label(i,b),col,6)
  style=(k+round(abs(x)*13))%3
  def ink(u,v):return x+r*u,y+h*v,z+r*(1.043-.49*u*u)
  line(ink(-.08,.269),ink(.045,.438),.0048,green,1,4)
  for j in range([1,2,3][style]):
   sign=(-1)**(style+j);v=.316+j*.043
   q(ink(-.045,v),ink(sign*.215,v+.009),ink(sign*.348,v+.072),ink(sign*.113,v+.059),green if j<2 else '98713d',1)
def pouch(x,y,z,s,c):
 
 spin(x,y,z,[(v*s,r*s,c) for v,r in [(0,.129),(.04,.17),(.15,.18),(.246,.131),(.307,.068),(.356,.11),(.398,.128),(.41,.064)]],4,9)
 spin(x,y,z,[(.286*s,.088*s,bronze),(.318*s,.084*s,'c49b59')],1,10)
 for i in [-1,1]:path([(x,y+.31*s,z+.082*s),(x+i*.057*s,y+.285*s,z+.114*s),(x+i*.075*s,y+(.19+.025*i)*s,z+.183*s)],.011,linen,1,4)
def blade(p,a,L,H,W,col):
 p=V(p);d=V([cos(a),0,sin(a)]);b=V([-sin(a),.17,cos(a)])*W
 def rib(u):return p+d*L*u+V([0,H*u+L*.31*sin(pi*u),0])
 for side in [-1,1]:
  last=p
  for u,v,width in [(0,.32,.81),(.32,.62,1.),(.62,.845,.69),(.845,1.,0.)]:
   edge=rib(v)+width*(b*side-V([0,W*.32,0]))
   A=rib(u);B=rib(v)
   tone=(.88 if side<0 else 1.)*(.75+.26*v)
   if u==0:q(p,edge,B,B,col,8,ao=tone)
   elif v==1:q(A,last,B,B,col,8,ao=tone)
   else:q(A,last,edge,B,col,8,ao=tone)
   last=edge
def plant(x,y,z,s,bloom=0):
 for j in range(10):
  a=j*2.4+G.uniform(-.31,.31)
  blade((x,y,z),a,s*G.uniform(.27,.49),s*(.12+.046*j),s*G.uniform(.081,.136),G.choice(['47744b','668847','3f7052','819953','548153']))
 if bloom:
  for j in range(3):
   a=j*2.17+.7
   tip=V([x+s*.21*cos(a),y+s*G.uniform(.63,.94),z+s*.18*sin(a)])
   p=V([x,y,z]);line(p,tip,.012*s,'729150',1,4)
   for k in range(7):
    v=p+(tip-p)*(.64+k*.056)
    angle=2.4*k+j
    off=V([cos(angle),0,sin(angle)])*s*(.062-.005*k)
    hue=['8b6594','b889b7','c097c3'] if bloom==1 else ['ae7637','d9a552','eacb82']
    r=s*(.047-.0026*k)
    bud=v+off
    for idx in range(5):
     def edge(i):return bud+V([r*cos(i*tau/5),r*1.14,r*sin(i*tau/5)])
     q(v,edge(idx),edge(idx+1),edge(idx+1),hue[(idx+j+k)%3],1)
    cap([edge(i) for i in range(5)],hue[2],1)
def potter(x,y,z,s,clay='ac6541'):
 
 spin(x,y,z,[(a*s,r*s,c) for a,r,c in [(0,.213,walnut),(.048,.23,clay),(.3,.299,clay),(.32,.32,clay),(.383,.32,clay),(.394,.276,'d79e6c'),(.344,.267,walnut),(.339,.26,'453024')]],1,14)
def trailing(x,y,z,h,phase):
 p=V([x,y,z])
 for j in range(7):
  a=phase+.86*j
  v=V([x+.081*sin(a),y-h*(j+1)/7,z+.07*cos(a)+.02*j])
  line(p,v,.011,'5c7440',1,4)
  blade(v,a*.37+pi*(j%2),.213-.013*j,-.105,.077-.004*j,G.choice(['527849','719247','8b9d50','426f44']))
  p=v
def bench(w,d,h,closed=True):
 for s in [-1,1]:
  for k in [-1,1]:
   x=s*(w/2-.115);z=k*(d/2-.113)
   block(x,(h-.129)/2,z,.156,h-.129,.16,walnut,12)
   block(x,.085,z,.175,.155,.18,oak,12)
  block(0,h-.213,s*(d/2-.125),w-.262,.165,.104,walnut)
  block(s*(w/2-.126),h-.232,0,.121,.21,d-.198,oak)
 if closed:
  block(0,h*.46,-.024,w-.34,h-.26,d-.267,'523527')
  n=3 if w<4 else 4;step=(w-.419)/n
  for j in range(n):
   x=(j-(n-1)/2)*step
   block(x,h*.47,d/2-.109,step-.024,h-.392,.094,oak,12)
   block(x,h*.47,d/2-.057,step-.152,h-.531,.024,green if j%2==0 else '477460',4)
   block(x,h*.58,d/2-.036,.166,.067,.035,bronze,13)
   peg(x,h*.58,d/2-.019,.035,.064,bronze)
  block(0,.129,0,w-.12,.111,d-.08,walnut)
 else:
  block(0,.228,0,w-.18,.086,d-.21,oak)
 for j in range(3):block(0,h-.069,(j-1)*d/3,w,.138,d/3-.004,['955f40','a06a40','996139'][j],10,.014)
def rack(w,side,sign):
 block(0,1.864,-.361,w-.089,3.67,.108,'513628',12)
 for s in [-1,1]:
  block(s*(w/2-.067),1.861,0,.132,3.722,.818,oak,12)
  block(s*(w/2-.069),.118,0,.143,.22,.831,walnut,12)
 block(0,.39,.024,w-.21,.736,.716,walnut)
 count=4 if side else 2
 for j in range(count):
  for k in range(2):
   x=(j-(count-1)/2)*(w-.264)/count;y=.245+.314*k
   block(x,y,.379,(w-.264)/count-.026,.293,.093,'835336')
   block(x,y,.43,.19,.086,.021,bronze,13)
   peg(x,y,.438,.032,.043,walnut)
 for j in range(5):
  y=.794+j*.724
  block(0,y,0,w-.13,.105,.839,oak)
  if j==4:continue
  pattern=(j+sign+(2 if side else 0))%4
  for offset in ([-.722,.722] if side else [0]):
   if pattern==2:
    for k in range(2):pouch(offset-.261+k*.433,y+.053,.09,.94 if k else 1.12,['ad885c',green][k])
   else:
    count=[3,2,2,3][pattern]
    for k in range(count):
     style=[[1,1,5],[3,4],[4,2],[0,2,0]][pattern][k]
     bottle(offset+(k-(count-1)*.5)*(.38 if count==3 else .49)+.046*sign,y+.053,G.uniform(-.068,.131),G.uniform(.395,.57),style,(j+k)%3==0)
   pattern=(pattern+1)%4
 block(0,3.761,0,w+.096,.155,.914,walnut)
 block(0,3.852,0,w+.034,.044,.889,honey)
for s,tag in [(-1,'L'),(1,'R')]:
 node('Dispensary_'+tag,1.7*s,0,-4.17);rack(1.61,False,s)
 node('Stock_'+tag,6.81*s,0,-2.86,None,-s*pi/2);rack(3.16,True,s)
 node('Trailing_'+tag,6.74*s,4.32,-2.88,None,-s*pi/2)
 for j in [-1,1]:
  x=j*(1.06 if s<0 else .86)
  potter(x,-.446,.176,.64,'906043');plant(x,-.234,.176,.61)
  line((x,-.231,.176),(x,-.221,.386),.014,'55783d',1,4)
  trailing(x,-.221,.386,.76+.28*j*s,j)
 node('Hanging_Pot_'+str(s),s*3.27,3.67,-2.83)
 potter(0,-.224,0,1.15,'976043');plant(0,.166,0,.87,1 if s==1 else 0)
 for j in range(3):
  a=tau*j/3+.33
  path([(.23*cos(a),-.211,.23*sin(a)),(.367*cos(a),.179,.367*sin(a)),(0,1.,0)],.016,'ac8952',1,5)
 line((0,1,0),(0,3.25,0),.019,walnut,1)
 for i in [-1,1]:
  path([(0,.168,0),(.204*i,.251,.294),(.218*i,.19,.324)],.014,'5c7440',1,4)
  trailing(.218*i,.19,.324,1.03+.26*i*s,i*s)
 node('Vine_Rail_'+str(s),s*3.89,4.836,-4.23)
 block(0,.038,0,2.72,.134,.25,walnut)
 box(0,.107,0,2.61,.021,.198,'4b3426',1)
 for k in [-1,1]:block(k*1.091,-.042,-.134,.108,.235,.343,oak,12)
 for k in range(6):
  x=(k-2.5)*.447
  plant(x,.112,.04,.56)
  if (k+s)%3:trailing(x,.071,.119,.39+.56*abs(x)+.14*s*sin(k),k)
 node('Herb_Planter_'+str(s),s*6.74,0,.522,None,-s*pi/2)
 block(0,.397,0,2.58,.725,.77,walnut)
 for j in range(7):block((j-3)*.357,.416,.381,.348,.66,.053,oak,12)
 for y in [.128,.735]:block(0,y,0,2.635,.096,.838,honey)
 box(0,.787,0,2.467,.026,.69,'483327',1)
 for j in range(4):plant((j-1.5)*.603,.797,.047*(-1)**j,.72+.27*G.random(),[0,1,0,2][j if s==1 else 3-j])
 for k in range(2):
  node(('Cask_' if k==0 else 'Tub_')+tag,s*(6.31 if not k else 5.34),0,3.96 if not k else 4.19)
  h=1.015 if not k else .625
  for i in range(14):
   a=tau*i/14;b=a+tau/14-.012
   def pt(u,v,r):return r*cos(u),h*v,r*sin(u)
   for v,r,V1,r1 in [(0,.364,.5,.426),(.5,.426,1,.394),(1,.394,1,.343),(1,.343,.89,.337)]:
    q(pt(a,v,r),pt(b,v,r),pt(b,V1,r1),pt(a,V1,r1),[oak,'ab7349','97603a'][i%3],12)
  for v,r in [(.142,.395),(.832,.416)]:spin(0,h*v,0,[(0,r,walnut),(.061,r,'52493e')],13,14,False)
  cyl(0,h*.91,0,.34,.033,'493328',1,14)
  if s==1 and not k:
   cyl(0,h*.98,0,.348,.042,honey,10,14)
   pouch(.01,h*.98+.021,.02,1.15,green)
  else:plant(0,h*.91+.012,0,.94 if k else 1.04,1 if s<0 and not k else (2 if s==1 else 0))
for j in range(2):
 node('Herbal_Crate_'+str(j),-5.66+j*1.11,0,3.24)
 for s in [-1,1]:
  block(s*.475,.283,0,.085,.556,.804,walnut,12)
  for k in range(3):block(0,.118+k*.173,s*.396,1.02,.161,.064,oak)
 box(0,.51,0,.881,.039,.747,'493226',1)
 for i in [-1,1]:plant(.218*i,.53,.032*i,.69 if j else .77,1 if j==0 and i<0 else 0)
node('Window_Bench',-4.21,0,-4.02);bench(3.11,1.23,.79,False)
node('Mint_Bench',-4.82,0,1.45);bench(3.18,1.35,.91,False)
node('Drying_Frame',-4.82,.91,1.19)
for s in [-1,1]:
 block(s*1.39,1,0,.095,2,.123,walnut,12)
 block(s*1.39,.079,0,.154,.158,.37,oak)
 line((s*1.39,1.56,0),(s*1.05,1.973,0),.043,oak,10,6)
block(0,1.98,0,3.015,.113,.124,oak)
for j in range(5):
 node('Mint_'+str(j),-5.91+j*.54,2.91,1.19)
 knot=-.227-.056*(j%3)
 path([(0,.035,-.061),(0,.054,.071),(0,knot,.038)],.014,linen,1)
 for k in range(5):
  a=k*2.4+j
  root=V([0,knot,.038]);tip=root+V([.166*cos(a),-G.uniform(.39,.64),.156*sin(a)])
  line((.021*cos(a),knot+.113,.038+.022*sin(a)),tip,.012,'91a05c',1,4)
  for i in range(4):
   v=root+(tip-root)*(.19+.245*i)
   blade(v,a+.78*(-1)**i,.133,-.156,.068,G.choice(['728743','80914e','52784a','75814b','95a460']))
 spin(0,knot-.027,.038,[(0,.059,linen),(.057,.054,'c99d56')],1,9)
for j in range(3):
 node('Planter_'+str(j),-5.84+j*.99,.91,1.82)
 s=[.91,.73,1.02][j]
 potter(0,0,0,s,['ad6842','718263','945438'][j]);plant(0,.339*s,0,s,[0,2,1][j])
node('Service_Counter',.56,0,-1.15);bench(4.78,1.17,1.09)
block(0,1.099,.01,1.407,.018,.78,'426754',4)
ledger();cash()
node('Mortar',-1.51,1.092,-1.1)

spin(0,0,0,[(0,.146,walnut),(.066,.162,'766954'),(.101,.13,'918570'),(.174,.211,'928572'),(.312,.251,'ada08a'),(.342,.244,'cabb9a'),(.342,.202,'cbb99a'),(.213,.151,'625e4d'),(.184,.088,'41492e')],1,14)
line((.009,.185,0),(-.264,.663,0),.053,'ac9773',1,9)
line((-.252,.642,0),(-.277,.688,0),.061,'d3bc92',1,9)
node('Counter_Elixirs',1.57,1.09,-1.1)
pouch(-.138,0,.122,1.128,'8c9a5a');bottle(.175,0,-.174,.532,1,True)
node('Right_Display',4.73,0,1.67);bench(2.99,1.53,1.01)
node('Stock_Elixirs',4.67,1.01,1.7)
block(-.026,.014,0,2.51,.028,1.069,'446653',4)
block(-.203,.094,-.265,1.856,.132,.464,oak)
for i,(x,h,k) in enumerate([(-.876,.564,1),(-.433,.727,0),(.018,.509,3),(.466,.612,5)]):bottle(x,.16,-.243,h,k,i in [0,2])
for i in range(2):pouch(-.78+.441*i,.028,.236,1.06-.14*i,['b09a62','779758'][i])
bottle(.318,.028,.258,.45,2,True)
potter(.986,.028,.073,.82,'99714d');plant(.986,.301,.073,.79,1)
node('Rear_Sideboard',4.5,0,-4.05);bench(3.35,1.21,1.06)
node('Sill_Elixirs',4.41,1.06,-4.07)
for x,h,k in [(-1.19,.56,3),(-.744,.65,5),(-.347,.45,1),(.73,.58,4),(1.21,.51,2)]:bottle(x,0,.026 if k%2 else -.085,h,k,k in [3,1])
pouch(.138,0,.19,1.02,'978659')
# Keep a single opaque surface per module. Project true-length tangent axes before rotating.
scene=World('herbal')
for name,(pos,rot,faces,hit) in groups.items():
 with scene.at(*pos,rot),scene.group(name) as g:
  for pts,col,t,_,__,ao in faces:
   if tuple(pts[2])==tuple(pts[3]) or tuple(pts[0])==tuple(pts[-1]):pts=pts[:3]
   p=np.array(pts);n=np.cross(p[1]-p[0],p[-1]-p[0])
   if np.linalg.norm(n)<1e-7:continue
   n=n/np.linalg.norm(n);axis=V([0,1,0]) if t==12 else V([1,0,0])
   if abs(n@axis)>.96:axis=V([0,0,1]) if abs(n[2])<.96 else V([1,0,0])
   v=np.cross(n,axis);v/=np.linalg.norm(v);u=np.cross(v,n)
   uv=np.stack([p@u,p@v],axis=1)/2.15
   data=g['surfaces']['oak'].data
   start=len(data)
   scene.face(pts,'oak',rgb(col),uv.tolist(),ao=[ao]*len(pts),blend=[(t,shoulders[pt][2] if t==2 else 0.) for pt in pts])
   if t==2 and len(data)>start and abs(n[1])<.99:
    for j,pt in enumerate(pts):
     X,Z,_=shoulders[pt];dx=pt[0]-X;dz=pt[2]-Z
     length=math.hypot(dx,dz)
     mag=math.sqrt(max(0.,1-n[1]**2))/length
     off=start+18*j+3
     for k,val in enumerate(((dx*cos(rot)+dz*sin(rot))*mag,n[1],(dz*cos(rot)-dx*sin(rot))*mag)):data[off+k]=val
records=[]
with (out/'modules.bin').open('wb') as file:
 for name,g in scene.groups.items():
  records.append(dict(name=name,pos=g['pivot'],materials=list(g['surfaces'])))
  for batch in g['surfaces'].values():batch.write(file,g['pivot'],[])
(out/'modules.json').write_text(json.dumps(records))
print('Herbal inserts',len(records))

