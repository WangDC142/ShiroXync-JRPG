"""Mirror Lake joinery. Long eaves, open loggias and round windows above stone boat slips."""
from province import *

def lake_house(g,name,x,y,z,w,d,h,rise,a,red,style,sign='',smoke=True,block=True):
 # Lower the eaves in relation to the long duck-tail roof. The colonnade is supported by corbels.
 g.info.setdefault('houses',[]).append([x,z])
 stone='bbb59e';timber='ad7554' if style%2==0 else '916b51'
 with g.at(x,y,z,a),g.group('Boatworks_'+name,folder='Houses',double=True):
  if block:g.block(0,0,w+.17,d+.23)
  if not block:g.box(0,-1.42,0,w+.18,2.92,d+.21,'wall','8e9281')
  H=3.68+min(1.56,max(.1,(h-3.49)*1.22))
  g.box(0,.282,0,w+.09,.719,d+.15,'wall',stone,.56)
  g.box(0,(H+.54)*.5,0,w,H-.54,d,'wash','f9efda')
  for yy,width,th in [(.602,.22,.177),(2.72,.26,.168),(H-.144,.26,.25)]:g.box(0,yy,0,w+width,th,d+width,'cedar',timber)
  f=d*.5
  for s in [-1,1]:
   with g.at(s*w*.5,0,0,s*pi/2):
    for i in range(4):
     xx=mix(-d*.47,d*.47,i/3)
     g.box(xx,H*.5,0,.159,H,.195,'cedar',timber)
    for i in [-1,1]:g.card('lakewin',d*.236*i,1.042,.117,d*.442,1.207)
    g.box(0,H+.498,0,d*.62,.092,.151,'cedar','965944')
   for x1 in [s*(w*.5-.093),s*w*.214]:
    g.box(x1,H*.5,f+.032,.181,H,.227,'cedar',timber)
    g.box(x1,.37,f+.066,.303,.713,.32,'wall','c5ba9e')
    g.beam((x1,H-.89,f+.078),(x1-.648*s,H-.196,f+.087),.124,.137,'cedar',timber)
   g.card('lakewin',s*w*.344,.941,f+.101,w*.288,1.311)
   g.glow(s*w*.344,1.63,f+.22,2.18,.81)
   g.box(s*w*.344,.954,f+.229,w*.279,.144,.417,'cedar','bd8e60')
   for i in range(4):shrub(g,s*w*.344+(i-1.5)*.331,1.041,f+.317,.47,'daisy' if i%2==1 else 'poppy')
  g.card('lakedoor',0,.117,f+.149,2.15,2.546)
  for i in [0,1]:
   level=.116+i*.107;offset=.644-.353*i
   g.box(0,level*.5-.023,f+offset,2.43-.239*i,level+.046,.647,'step','dcc9ad')
   if block:g.doorstep(0,level,f+offset,2.43-.239*i,.647)
  g.glow(0,2.112,f+.31,2.8,1.063)
  # The loft runs parallel to the lakeshore. A roof of fired pan tiles is carried above an open arcade.
  if H>4.011:
   for n in [-1,0,1]:
    g.card('lakewin',n*w*.29,2.92,f+.141,w*.269,1.068)
   g.box(0,2.798,f+.414,w*.943,.225,1.01,'cedar',timber,bottom=True)
   for i in range(15):
    xx=mix(-w*.45,w*.45,i/14)
    g.box(xx,3.184,f+.87,.089,.666,.093,'cedar','bf8a5c')
    if i%7==0:
     g.box(xx,(H+2.81)*.5,f+.87,.141,H-2.71,.144,'cedar',timber)
     g.beam((xx,2.16,f+.038),(xx,2.734,f+.832),.159,.187,'cedar',timber)
   for hh in [2.97,3.539]:g.box(0,hh,f+.865,w*.949,.101,.163,'cedar','b67751')
   g.card('lakeflag',w*.392,1.703,f+.963,.735,1.54)
  else:
   g.card('lakeflag',0,2.616,f+.177,.858,1.049)
   g.box(0,2.78,f+.366,2.88,.14,.74,'cedar','c2825a')
  # Hipped roof: long ridge, short end slopes and a second raised lantern roof.
  a1=w*.5+.544;b1=d*.5+(.991 if H>4.011 else .736);k=w*.244;rise=rise*.745
  def patchface(points,n=1):
   g.face(points,'lacquer','c4a99c',[(0,1.21),(a1*.867,1.21),(a1*.729,0),(a1*.147,0)] if len(points)==4 else [(0,1.2),(b1*.966,1.2),(b1*.48,0)])
  for s in [-1,1]:
   patchface([(-a1,H,s*b1),(a1,H,s*b1),(k,H+rise,0),(-k,H+rise,0)][::s])
   patchface([(s*a1,H,b1),(s*a1,H,-b1),(s*k,H+rise,0)][::s])
   g.box(0,H-.11,s*b1,a1*2+.14,.196,.192,'cedar','9f6648')
   g.box(s*a1,H-.11,0,.165,.203,b1*2,'cedar','996449')
   for t in [-1,1]:
    g.beam((s*a1,H+.026,t*b1),(s*k,H+rise,0),.159,.146,'lacquer','fecca8')
    g.ball(s*a1,H+.067,t*b1,.116,'metal','b78f57',8)
    g.beam((s*w*.46,H-.77,t*d*.49),(s*a1,H-.181,t*b1),.133,.161,'cedar',timber)
  g.box(0,H+rise+.07,0,k*2+.69,.176,.253,'lacquer','ffc192')
  if style%3!=2:
   with g.at(0,H+.027,f*.754):
    g.box(0,.466,0,1.747,.911,1.41,'wash','efead2')
    cheek(g,0,0,0,1.863,1.581,.932,.695,'wash','lacquer','f2dfc1',timber,'cead90',scale=.64)
    g.card('porthole',0,.103,.788,.967,.947)
  if sign:bracket(g,-w*.448,2.83,f+.981,sign)
  if smoke:chimney(g,-w*.363,H-.027,-d*.212,.55,rise+.32)
def lake_belfry(g,x,y,z):
 # Open-sided harbour tower, low enough for the road behind it to remain readable.
 with g.at(x,y,z),g.group('BellIsle_Stonebase',folder='Houses',double=True):
  g.block(0,0,3.727,3.44)
  g.box(0,1.05,0,3.49,2.36,3.22,'wall','cbc4ae')
  for yy in [.09,2.24]:g.box(0,yy,0,3.864,.226,3.596,'fanset','d7c8a2')
  g.card('lakedoor',0,.146,1.654,1.859,2.)
  g.box(0,.076,1.898,2.167,.157,.71,'step','d4c2a7')
  g.doorstep(0,.154,1.898,2.167,.71)
  for s in [-1,1]:
   for t in [-1,1]:
    g.box(s*1.424,3.662,t*1.287,.259,2.951,.273,'cedar','8c6044')
    g.beam((s*1.424,4.19,t*1.287),(s*.688,4.91,t*1.287),.151,.143,'cedar','ad8760')
    g.box(s*1.424,2.47,t*1.287,.388,.27,.394,'metal','a08c5f')
   g.card('lakeflag',s*1.445,2.526,1.529,.661,2.112)
   g.box(0,4.949,s*1.266,3.897,.217,.243,'cedar','99734b')
   g.box(s*1.424,4.949,0,.271,.223,3.761,'cedar','ae8050')
   g.card('lamp',s*1.271,1.247,1.804,.423,.69)
   g.glow(s*1.271,1.623,1.84,2.,1.172)
  with g.group('BellIsle_Bronze',(0,4.946,.3),role='towerbell',folder='Houses'):
   for yy,rr,h,rt in [(2.73,.968,.143,.83),(2.873,.83,.363,.624),(3.233,.624,.762,.543),(3.995,.543,.23,.151),(4.217,.126,.722,.1)]:
    g.cylinder(0,yy,.33,rr,h,'copper','efc272',rt,18)
   g.ball(0,2.685,.33,.179,'metal','d5ae6e')
   g.cylinder(0,3.101,.33,.723,.066,'metal','f7d983',sides=16)
  for i in range(4):
   with g.at(0,0,0,i*pi*.5):
    g.face([(-2.321,4.94,2.321),(2.321,4.94,2.321),(.973,5.927,.973),(-.973,5.927,.973)],'lacquer','e8c4aa',[(0,.757),(2.1,.757),(1.57,0),(.53,0)])
    g.face([(-.973,5.927,.973),(.973,5.927,.973),(0,7.096,0)],'lacquer','dab094')
    g.beam((-2.33,4.94,2.33),(-.973,5.927,.973),.182,.155,'cedar','cc9867')
    g.beam((-.973,5.927,.973),(0,7.13,0),.129,.111,'metal','ba8856')
    g.box(0,4.884,2.321,4.828,.106,.153,'cedar','bb7b55')
  g.ball(0,7.15,0,.192,'metal','e4bb60',9,1.53)
  g.cylinder(0,7.28,0,.058,.793,'metal','ae925e')
  g.card('sailflag',-.319,7.292,0,.719,.73)


def lake_loft(g,name,x,y,z,w,d,h,a,style,walk=True):
 """The lakeside drying shed opens on two storeys. Sawtooth monitor roofs
 bring cool north light to the dye vats, the loft has a projecting hand crane."""
 with g.at(x,y,z,a),g.group('Riverside_'+name,folder='Houses',double=True):
  f=d*.5;H=h+.136;C='926043';sm=style==2
  if walk:
   g.block(0,0,w+.13,d+.171);g.info.setdefault('houses',[]).append([x,z])
  else:g.box(0,-1.231,0,w+.033,2.492,d+.18,'wall','9d917f')
  g.box(0,.216,0,w+.132,.578,d+.133,'wall','bdab93')
  g.box(0,H*.5+.186,0,w,H-.436,d,'wash','e5debe' if not sm else 'edd2ad')
  for dh in [.537,H-.156,2.648]:
   g.box(0,dh,0,w+.194,.182,d+.196,'cedar',C)
  for i in [-2,-1,1,2]:
   u=w*(.479 if abs(i)==2 else .196)*(1 if i>0 else -1)
   g.box(u,H*.5,f+.056,.152,H,.204,'cedar',C)
   g.box(u,.288,f+.071,.256,.682,.27,'wall','d0c09d')
  for s in [-1,1]:
   g.card('lakewin',s*w*.339,.967,f+.124,w*.252,1.193)
   g.glow(s*w*.339,1.574,f+.283,2.446,.828)
   for j in range(2):
    with g.at(s*w*.5,0,(j-.5)*d*.571,s*pi*.5):
     g.card('lakewin',0,1.041,.103,d*.429,1.37)
     g.box(0,2.511,.217,d*.473,.104,.482,'cedar','a86e45')
   g.beam((s*w*.208,2.727,f+.047),(s*w*.465,H-.132,f+.071),.133,.168,'cedar','b88b62')
  g.box(0,1.331,f+.095,w*.357,2.365,.116,'cedar','4e3f3d')
  for i in range(2):
   s=-1 if not i else 1
   g.box(s*w*.091,1.36,f+.158,w*.176,2.215,.107,'cedar','c08756')
   for v in [.421,2.319,1.866]:
    g.box(s*w*.091,v,f+.232,w*.185,.072,.107,'metal','644733')
   g.beam((s*w*.167,.427,f+.257),(s*.081,1.817,f+.259),.122,.096,'cedar','e0ab73')
   g.ball(s*.188,1.282,f+.332,.079,'metal','e4b867')
  g.box(0,.073,f+.367,w*.434,.146,.826,'fanset','ccbda4')
  if walk:g.doorstep(0,.146,f+.367,w*.434,.826)
  if style==0:
   # Raised clerestory and separate flanking roofs of a loom house.
   for s in [-1,1]:
    g.face([(s*(w*.5+.638),H-.188,f+.563),(s*(w*.5+.638),H-.188,-f-.53),(s*w*.163,H+1.163,-f-.53),(s*w*.163,H+1.163,f+.563)],'lacquer','b09383',[(0.,1.4),(2.516,1.4),(2.516,0.),(.0,.0)])
    g.box(s*(w*.5+.598),H-.28,.0,.17,.183,d+1.246,'cedar',C)
    g.face([(s*w*.51,H-.134,f+.04),(s*w*.157,H-.134,f+.04),(s*w*.157,H+1.109,f+.04)],'wash','eee1ca')
    g.beam((s*(w*.5+.67),H-.194,f+.575),(s*w*.151,H+1.149,f+.575),.181,.187,'cedar','c88c5d')
   g.box(0,H+.863,-.014,w*.391,1.897,d+.74,'wash','efe9d1')
   g.box(0,H+1.491,.0,w*.419,.152,d+.868,'cedar','b16f4b')
   for j in [-1,0,1]:
    for s in [-1,1]:
     with g.at(s*w*.203,H+1.101,j*d*.301,s*pi/2):g.card('lakewin',0,0,.018,1.319,.714)
   cheek(g,0,H+1.77,0,w*.427,d+.743,.19,1.013,'wash','lacquer','e6ddb6','895b3a','b98364',scale=.636)
   g.card('porthole',0,H+.53,f+.421,1.21,1.183)
   g.box(0,H+.384,f+.419,1.757,.207,.323,'cedar',C)
   g.box(0,2.826,f+.396,w+.539,.237,.846,'cedar','956044')
   # Graded lengths of indigo fabric from the shaded drying loft.
   for i in [-2,-1,1,2]:
    xx=(1 if i>0 else -1)*(.718+abs(i)*.681)
    L=1.394 if abs(i)==1 else 2.121
    fabric='heron' if i<0 or name=='Loft09' else 'sackcloth'
    # Each length winds over a real drying bar. The selvages curl away from the wall.
    for j in range(6):
     for m in range(5):
      def fold(a,b):
       return (xx+.633*(a-.5)+.032*b*sin(i*2.24),2.779-b*L+.031*b*sin(a*4.6),f+.857+.044*cos(a*9.41+i)+.062*b*b+.073*sin(pi*b))
      a=j/6;b=(j+1)/6;c=m/5;d=(m+1)/5
      tile=.493 if fabric=='heron' else .764
      length=1.0 if abs(i)==2 else .571
      g.face([fold(a,d),fold(b,d),fold(b,c),fold(a,c)],fabric,'e0e3e6' if fabric=='heron' else 'e7b58f',[(a*tile,d*length),(b*tile,d*length),(b*tile,c*length),(a*tile,c*length)])
    for k in (-1,1):g.box(xx+k*.192,2.737,f+.912,.068,.176,.092,'cedar','bb8a56')
   g.card('lakeflag',0,2.794,f+.176,.952,1.178)
  else:
   # Sawn end gable on ferryman's lodgings, wraparound loggia on the customs office.
   roof='slate' if sm else 'lacquer'
   cheek(g,0,H-.228,0,w+.24,d+.331,.327,2.148 if sm else 2.743,'wash',roof,'e5e0d3','a2704a','909590' if sm else 'b89684',scale=.78)
   g.box(0,H-.041,f+.316,w+.533,.257,.48,'cedar','a87556')
   g.card('lakewin',0,H+.19,f+.293,2.031,1.339)
   g.box(0,H+.241,f+.412,2.273,.126,.358,'cedar','a57d56')
   for s in [-1,1]:
    g.beam((s*w*.419,H+.047,f+.341),(s*w*.191,H+1.319,f+.328),.143,.16,'cedar','a0694b')
    if H>4.16:g.card('lakewin',s*w*.245,2.836,f+.144,1.614,1.073)
   if sm:
    for s in [-1,1]:
     g.box(s*w*.436,1.423,f+1.128,.151,2.869,.184,'cedar','91644c')
     if walk:g.block(s*w*.436,f+1.128,.198,.208)
     g.beam((s*w*.436,2.159,f+1.12),(s*(w*.436-.692),2.828,f+1.12),.124,.152,'cedar','b5855a')
    g.face([(-w*.541,2.863,f+1.376),(w*.541,2.863,f+1.376),(w*.541,3.421,f-.16),(-w*.541,3.421,f-.16)],'lacquer','b48b78')
    g.box(0,2.811,f+1.268,w*1.09,.173,.219,'cedar','8e6042')
    g.card('lakeflag',w*.373,1.187,f+1.41,.712,1.596)
   else:
    g.box(0,H+1.704,f+.932,.142,.156,1.849,'cedar','764e38')
    g.beam((0,H+.954,f+.426),(0,H+1.661,f+1.696),.117,.12,'cedar','94603a')
    g.pole((0,H+1.732,f+1.469),(0,H+.471,f+1.469),.027,.031,'canvas','906639')
    g.card('cog',0,H+1.416,f+1.624,.442,.444)
    g.card('lakeflag',0,H-.826,f+1.522,.886,1.363)



def mill_head(g,x,y,z,r,a,rate,side):
 """Slotted bronze hubs, mill race and drive casing into the bank.
 An underground countershaft keeps the lake road free between weir and workshop."""
 with g.at(x,y,z,a):
  with g.group('Mill_Flume',folder='Waterworks',double=True):
   g.pole((0,0,-1.12),(0,0,-2.04),.316,.316,'metal','ae7c4a',12)
   for d in [-1.484,-1.826]:g.pole((0,0,d),(0,0,d-.119),.393,.392,'copper','cd995e',14)
   g.box(0,-.385,-1.946,1.488,1.78,.632,'granite','978f7e')
   g.box(0,.512,-1.943,1.647,.093,.7,'ivory','c3bb9d')
   g.pole((0,.032,.943),(0,.032,1.368),.206,.199,'metal','c69c54',10)
   g.pole((0,.026,1.293),(0,.026,1.42),.135,.135,'metal','f7dd82',8)
   for s in (-1,1):
    g.pole((s*.817,-1.74,.885),(s*.817,-1.401,.885),.211,.181,'metal','c18c54',7)
    g.beam((s*.211,-.184,1.089),(s*.837,-1.435,1.089),.069,.058,'metal','c3a461')
   # The wooden headrace is at the same height as the first spline of the cascade.
   u=r-.228;v=-1.12+1.81-y
   for s in (-1,1):
    g.box(u+.375*s,v+.022,-1.44,.119,.325,1.655,'cedar','9b6746')
    g.box(u+.379*s,v+.135,-1.41,.125,.111,1.672,'metal','c7a164')
   g.box(u,v-.138,-1.433,.863,.124,1.64,'cedar','976840')
   g.box(u,v-.011,-1.436,.645,.063,1.524,'seafoam','9ab7bb')
   g.box(u,v-.543,-1.814,.996,.826,.627,'rock','857c62')
  with g.group('Mill_Rose',pivot=(0,0,1.207),axis=turn(Z,a),role='wheel',speed=rate,folder='Waterworks',double=True):
   # The gearing sits clear of the fixed oak trestle.
   for i in range(16):
    t=i*tau/16;T=(i+1)*tau/16
    def p(b,j):return (j*cos(b),j*sin(b),1.207)
    g.beam(p(t,.421),p(T,.421),.094,.113,'metal','c39850')
    g.beam(p(t,.446),p(t,.531),.071,.121,'metal','d3a55d')
    if i%2==0:g.beam(p(t,.168),p(t,.397),.086,.081,'copper','e0b781')
   g.pole((0.,0.,1.142),(0.,0.,1.298),.237,.21,'copper','c39d6a',10)



def netyard(g,x,y,z):
 """The west ferry's drying yard. Cork floats and sinkers share a sagging mesh;
 a boat under repair stands on two short stocks south of the line."""
 g.info.setdefault('silhouette',[]).append(['nets',x,z,2.32])
 with g.at(x,y,z,-.096),g.group('Fishers_Drying_Yard',folder='Quays',double=True):
  for s in [-1,1]:
   g.pole((s*2.174,-.023,-.271),(s*2.213,1.892,-.123),.097,.068,'cedar','bb8e52',8)
   g.pole((s*2.21,1.799,-.133),(s*2.215,1.919,-.128),.104,.088,'metal','cb9750',9)
   g.block(s*2.17,-.159,.258,.294)
   g.beam((s*2.163,.06,-.716),(s*2.207,.923,-.196),.104,.131,'oak','8c684e')
   g.beam((s*2.172,.06,.352),(s*2.207,.923,-.196),.104,.137,'oak','93663c')
  g.block(0,-.126,4.37,.244)
  def pt(t,d):
   return (mix(-2.219,2.219,t),1.719-.344*sin(pi*t)-1.096*d-.134*sin(pi*d)*sin(pi*t),-.163+.116*d+.1*sin(pi*3*t)*d)
  for i in range(16):
   t=i/16;T=(i+1)/16
   for d in (.0,1.):
    g.beam(pt(t,d),pt(T,d),.045,.05,'cedar','e1bd7b')
    k=pt(t,d)
    g.ball(*k,.082 if not d else .056,'copper' if d else 'silkwood','c2af80' if not d else '949078',6,1.156)
   for j in range(3):
    h=j/3;h1=(j+1)/3
    for a,b in [(h,h1),(h1,h)]:g.beam(pt(t,a),pt(T,b),.024,.023,'canvas','8a9589' if i%2 else 'bfb58b')
  for i in (2,5,7,10,11,14):
   xx,hh,zz=pt((i+.56)/16,.095)
   with g.at(xx,hh,zz+.103,.103*sin(i)):
    g.cylinder(0,-.434,0,.021,.623,'oak','c79c69',.014,6)
    g.pole((0,-.383,0),(.041,-.714,.016),.109,.016,'metal','abbfb6',8)
    g.pole((0,-.383,0),(.018,-.183,.024),.109,.012,'metal','74a1a1',8)
    g.face([(.013,-.212,.011),(-.087,-.096,.016),(.108,-.099,.018)],'metal','ce8059')
    g.ball(.029,-.591,.066,.024,'oak','44353a',6)
  # A beached clinker-built skiff. Rail, strakes and keel follow one hull curve.
  with g.at(-.52,.0,1.417,.118):
   g.block(0,0,4.197,1.284)
   for s in (-1,1):
    g.box(1.128*s,.179,0,.172,.351,1.489,'cedar','967251')
    for i in range(16):
     def hull(t,b):
      sheer=(abs(t*2-1))**2.7
      return ((t-.5)*4.033,.369+.57*b+.242*sheer,(.041+.593*(1.-sheer))*(1.-.86*b*b)*s)
     a=i/16;b=(i+1)/16
     for j in range(3):
      t=j/3;u=(j+1)/3
      g.face([hull(a,t),hull(b,t),hull(b,u),hull(a,u)],'cedar',['6a5139','986e4a','bb8551'][j],[(a*2.,.0),(b*2.,.0),(b*2.,.22),(a*2.,.22)])
     if s==1:g.beam(hull(a,1.),hull(b,1.),.12,.109,'cedar','724431')
     g.beam(hull(a,0.),hull(b,0.),.08,.087,'metal','ba8648')
     if i in (1,5,9,14):
      for j in range(3):g.beam(hull(a,j/3),hull(a,(j+1)/3),.057,.066,'oak','c5a366')
  for i in range(2):
   with g.at(1.876+i*.597,0.,1.341+.431*i,.13):
    g.block(.0,.0,.603,.679)
    g.cylinder(0,.026,0,.372,.561,'basket','cd9958',.317,10)
    for h in [.086,.47]:g.cylinder(0,h,0,.382-h*.077,.049,'oak','927254',sides=10)
    g.cylinder(0,.583,0,.263,.031,'metal','4d5040',sides=10)
    for j in range(3):g.ball((j-1)*.128,.611,.042*sin(j),.104,'metal','9caeaa',7,.71)



def cordage(g,x,y,z):
 # An old foot capstan and the laid-out lengths of rope break up the yard,
 # with all tall fixtures to the sides of the trail to the dyke.
 g.info.setdefault('silhouette',[]).append(['capstan',x,z,1.281])
 with g.at(x,y,z,.06),g.group('Ropewalk_Winch',folder='Quays',double=True):
  g.block(0,0,2.647,2.543)
  g.cylinder(0,-.17,0,1.331,.426,'wall','b9b69f',1.241,14)
  g.cylinder(0,.245,0,1.036,.121,'cedar','a68a62',.95,14)
  g.cylinder(0,.36,0,.829,.76,'cedar','8e7757',.607,12)
  for i in range(6):
   g.cylinder(0,.364+.093*i,0,.866-i*.029,.083,'canvas','cead74',.851-i*.029,14)
  g.cylinder(0,1.086,0,.883,.146,'oak','9e653e',.848,14)
  g.cylinder(0,1.231,0,.513,.167,'metal','b89866',.426,12)
  for i in range(6):
   with g.at(0,0,0,tau*i/6.):
    g.beam((.0,1.146,.417),(.0,1.219,1.527),.123,.102,'cedar','c29565')
    g.pole((.0,1.206,1.309),(.0,1.217,1.444),.814*.112,.09,'metal','ce9c4e',8)
  g.beam((-.53,.52,.394),(-1.111,.115,1.369),.072,.059,'canvas','c69b63')
  for j in range(3):
   for k in range(13):
    def q(t):
     return (-.935+(.578-j*.081)*cos(t*tau/13),.071+.041*j,1.763+(.52-j*.083)*sin(t*tau/13))
    g.beam(q(k),q(k+1),.074,.085,'canvas','c2a877')
  for s in [-1,1]:
   a=1.844*s
   g.cylinder(-.419,-.21,a,.176,.972,'cedar','85654b',.136,9)
   g.cylinder(-.419,.639,a,.17,.076,'metal','a48f66',.19,9)
   g.block(-.419,a,.339,.339)
   g.card('lupine',-.819,.0,a,1.067,.802,'dbd5ae')

