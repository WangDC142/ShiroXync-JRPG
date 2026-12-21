"""Original Westland songbook. Run with the project build Python and FFmpeg.
Numbers are scale degrees. Phrases are written separately from accompaniment and
the refrain is orchestrated a second time. Tails and room return wrap at the bar line.
"""
from score import *
from math import pi

M={'ion':(0,2,4,5,7,9,11),'dor':(0,2,3,5,7,9,10),'aeo':(0,2,3,5,7,8,10),
   'lyd':(0,2,4,6,7,9,11),'mix':(0,2,4,5,7,9,10),'pent':(0,2,4,7,9,12,14)}

# Degree 1 is the tonic, 8 is the octave, '-' holds a note, '.' is a breath.
BOOK={
'estuary':('blue_pennants',62,'mix',6,.356,'1645142564152465',
'''..3 5-6 | 8-- 6-5 | 4-3 2-1 | 2---.. |
1-3 5-3 | 4-6 8-- | 9-8 6-4 | 5---.. |
6-- 5-3 | 4-3 2-- | .13 5-8 | 7-- 5-. |
2-4 6-5 | 4-2 1-- | 3-2 4-6 | 5---..'''),
'lake':('glass_oars',62,'ion',6,.335,'1645124563412465',
'''35 6- 5- | 2--.32 | 1- 3 5- 6 | 5---.. |
8-7 6-5 | 3-5 2-- | 1-2 4-3 | 2---.. |
6-8 9-8 | 7-5 3-5 | 6-- 5-4 | 3--..2 |
4-3 2-1 | 2-- 3-5 | 63 2- 1- | 2---.5'''),
'mist':('the_white_pines',62,'dor',10,.327,'1416154246132645',
'''..5---22-- | 4----.3-2- | 1------... | ..6--5--3- |
2--.4---3- | 2---..1--2 | 4-----5--6 | 5------... |
.8--6--5-- | 4-----..24 | 5---2----- | ...3---.21 |
.2-4--6--- | 85--3---2- | 1----..2-- | 5-------..'''),
'snow':('two_bells',59,'aeo',8,.362,'1663454126342465',
'''5---3-2- | 1---..34 | 5--6 8-76 | 5-----.. |
4--3 2-1- | 2--3 5--- | 4-5- 3-2- | 1------. |
.23- 4-5- | 6---8--9 | 8---5-3- | 4----.32 |
4-6- 5-4- | 3-2- 1--2 | 3---4--3 | 2----.35'''),
'port':('high_water',60,'dor',6,.379,'1415754316742451',
'''5-- 4-3 | 2-4 3-2 | 1--.35 | 2---.. |
4-- 6-7 | 5-4 2-- | 3-. 4-5 | 3----. |
5-6 8-- | 9-8 6-5 | 7-- 4-3 | 2--..3 |
4-2 1-2 | 3-4 6-4 | 5-- 3-2 | 1----.'''),
'gold':('last_seed',62,'mix',8,.232,'1451645114516245',
'''1-35 6-53 | 4--3 2.12 | 3-2- 5-.2 | 1---..35 |
6-8- 6-53 | 4-3- 2-12 | 5-.5 4-32 | 1-----.. |
5-5- 6-8- | 9--8 65.4 | 5--3 2-.3 | 1-2- 3-5- |
6-5- 3-2- | 4--2 1-23 | 5-6- 4-32 | 2---..35'''),
'crown':('sap_and_star',61,'lyd',7,.357,'1426125634261425',
'''3---5-7 | 6---.54 | 2--3-5- | 6----.. |
..8-75- | 4-3-2-- | .3--6-5 | 2----- . |
..7-8-9 | 8--6-4- | 5---.32 | 1--3--- |
.2-5-7- | 6---4-3 | 2--4-3- | 5----..''')
}
WAYS={'fen':('lake','rushes',1.124,-5),'col':('snow','coal_line',.931,-2),
      'levee':('port','third_dyke',.91,-5),'downs':('gold','windmill_hill',1.132,-2),
      'root':('crown','the_lower_garden',1.146,-5)}
def phrases(s,n):
 a=[''.join(t.split()) for t in s.split('|')]
 assert len(a)==16,(len(a),a)
 for bar in a:assert len(bar)==n,(bar,n)
 return a

def notevoice(k,d,kind):
 t=time(d);f=hz(k)
 if kind=='flute':
  ph=t*f+.019*sine(4.95*t)*np.minimum(t*2.55,1.)-.031*np.exp(-t*31.)
  return (sine(ph)+.16*sine(2.*ph)+.067*sine(3.*ph)+.085*rngband(t,965,4880))*env(t,.061,3.3,.136)
 if kind=='mandola':
  ph=t*f+.022*np.exp(-t*12.)
  x=0.
  for i,g in enumerate([.66,.374,.202,.144,.068,.04],1):
   x+=g*(sine(ph*i)+.612*sine(ph*i*1.00277))*np.exp(-i*t*.55)
  return x*env(t,.003,.69,.09)+rngband(t,860,3370)*env(t,.001,.022)*.209
 if kind=='bowl':
  x=0.
  for multiple,g,decay in [(1.,.772,1.6),(1.001,.215,2.36),(2.013,.239,1.39),(3.82,.071,.633),(5.57,.05,.511)]:
   if f*multiple<13900:x+=g*sine(f*multiple*t)*env(t,.016,decay,.317)
  return x
 if kind=='choir':
  ph=f*t+.024*sine(3.813*t)+.012*sine(.334*t)
  x=0.
  for i in range(1,min(21,int(11700/f))):
   g=.53/i+(.24*np.exp(-((i*f-622)/149)**2)+.16*np.exp(-((i*f-1037)/212)**2)+.051*np.exp(-((i*f-2322)/281)**2))/i**.45
   x+=g*(sine(ph*i)+.43*sine(ph*i*.9973+.11)+.367*sine(ph*i*1.00205+.263))
  return x*env(t,.571,8.1,.362)
 if kind=='free_reed':
  ph=f*t+.013*sine(4.347*t)+.011*sine(.79*t)
  x=0.
  for i,g in enumerate([.71,.329,.168,.136,.063,.04,.025],1):
   x+=g*(sine(i*ph)+.409*sine(i*ph*.9963+.099))
  return x*env(t,.07,3.388,.099)*(.926+.061*sine(t*3.361))
 if kind=='mallet':
  return (sine(f*t)+.256*sine(f*3.02*t)*np.exp(-t*6.)+.131*sine(f*6.21*t)*np.exp(-t*14.))*env(t,.004,.431,.084)
 if kind=='pizz':
  ph=f*t+.026*np.exp(-t*22.)
  return (sine(ph)+.327*sine(2*ph)+.19*sine(3*ph)+.083*sine(5*ph))*env(t,.005,.315,.084)
 return voice(k,d,kind)

def arrange(zone):
 wild=zone in WAYS
 theme,nm,pace,shift=WAYS.get(zone,(zone,'',1.,0))
 title,tonic,mode,meter,dt,changes,raw=BOOK[theme]
 tonic+=shift;dt*=pace
 lead=phrases(raw,meter);palette=M[mode]
 def degree(k):
  q,r=divmod(k-1,7);return tonic+q*12+palette[r]
 nbar=32 if not wild else 24
 song=np.zeros((round(R*dt*meter*nbar),2),'f')
 # Every region uses a different lead instrument, pulse, and phrase lengths.
 main,answer,pluck={
 'estuary':('flute','bowl','harp'),'lake':('flute','harp','harp'),'gold':('mandola','reed','mandola'),
 'snow':('bowl','choir','mallet'),'port':('free_reed','bow','pizz'),
 'mist':('flute','bowl','harp'),'chimes':('harp','bowl','harp'),'crown':('bowl','flute','harp')}[theme]
 if wild:main,answer=answer if answer not in ['choir','bow'] else 'harp',main
 for bar in range(nbar):
  i=bar%16 if not wild else (bar+8)%16
  b=int(changes[i]);base=degree(b)
  start=bar*meter*dt
  refrain=bar>=16;intensity=.94+.088*np.cos(pi*(bar%4)/4.)
  def note(key,when,duration,kind,level,pan=.0):
   if key<28 or key>94:return
   sig=notevoice(key,max(.1,duration*dt),kind)
   put(song,sig,start+dt*when+rng.uniform(-.009,.01),level*intensity*rng.uniform(.947,1.038),pan)
  bass=base-24 if base>=61 else base-12
  note(bass,0,meter*1.07,'bass' if theme!='gold' else 'pizz',.157)
  if theme in ['port','gold','lake'] and bar%4!=3:
   note(bass+7,meter*.5,meter*.54,'pizz',.109,.041)
  middle=[degree(b+u) for u in (0,2,4,6)]
  for j,a in enumerate(middle[:3]):
   if wild and j==1 and bar%4<=1:continue
   if theme=='gold' and j>0 and not refrain:continue
   k=a-12 if a>63 else a
   if theme in ['snow','crown','mist'] and j>0 and bar%4!=2:color='choir'
   else:color='bow'
   note(k-(12 if j==0 else 0),-.31+j*.083,meter+1.969,color,.061 if theme!='gold' else .048,[-.397,.312,.147][j])
  pattern={
   'estuary':(0,-1,2,1,-1,3),'chimes':(0,-1,2,1,-1,3),'lake':(0,1,2,0,3,2),'mist':(0,-1,-1,2,-1,1,-1,-1,3,-1),
   'snow':(0,-1,2,-1,1,-1,2,3),'port':(0,-1,2,1,3,-1),
   'gold':(0,-1,1,2,0,-1,2,1),'crown':(0,-1,2,1,-1,3,-1)}[theme]
  for j,k in enumerate(pattern):
   if k<0 or (wild and (j+bar)%3!=1) or (bar%4==3 and j>meter*.59):continue
   pitch=middle[k]
   if pitch>=72:pitch-=12
   if theme=='gold':pitch-=12
   if refrain and j==2 and theme in ['crown','snow','lake']:pitch+=12
   note(pitch,j,4.4,pluck,.082 if j else .101,-.384)
  if theme=='port':
   for j in [2.,4.]:
    for u in middle[1:3]:note(u-12,j,1.2,'free_reed',.032,-.23)
  if theme=='gold':
   for j in [0,4]:
    t=time(.201);drum=sine(t*(116.-84.*t))*env(t,.002,.05)
    put(song,drum,start+dt*j,.056,-.07)
   for j in [2,6]:
    t=time(.127);tap=rngband(t,3266,8074)*env(t,.004,.035)
    put(song,tap,start+dt*j,.034,.39)
    for pitch in middle[1:3]:note(pitch-12,j,.97,'mandola',.047,.293)
  line=lead[i]
  for j,ch in enumerate(line):
   if ch in '.-':continue
   k=int(ch);length=1
   while j+length<len(line) and line[j+length]=='-':length+=1
   if wild and (bar%8 in [2,3,7] or (length==1 and j>1.5)):continue
   # Second statement passes the phrase to the other bank of the ensemble.
   timbre=answer if refrain and (bar%8)<4 and answer not in ['choir','bow'] else main
   if theme=='gold' and bar%8>=4:timbre='flute' if not wild else 'mandola'
   duration=length+(.38 if timbre in ['flute','reed','free_reed'] else 2.041)
   pitch=degree(k)
   if theme=='crown' and timbre=='bowl':pitch+=12
   if theme=='snow' and timbre=='bowl' and (refrain or i%4==0):pitch+=12
   note(pitch,j,duration,timbre,.163 if timbre!='bowl' else .141,.233)
   if length>=3 and refrain:
    note(degree(k)-12,j+.19,length+1.728,'reed' if theme=='lake' else 'bow',.081,-.241)
   if not wild and j==0 and bar in [0,8,16,28]:
    note(degree(k)+(12 if theme in ['lake','crown','mist'] else -12),-.03,11.7,'bell' if theme=='snow' else 'bowl',.056,-.571)
  if bar%4==3 and bar+1<nbar:
   for j in range(2):
    note(middle[2-j],meter-1.95+j,4.1,pluck,.064,.476)
  if theme=='snow' and bar%8==0:
   note(tonic-12,.0,17.,'bell',.067,-.207)
  if theme=='mist' and bar%4==0:
   note(tonic-12,.79,meter*2.84,'bow',.081,-.523)
 # Prevent harsh transients. Final gain remains well below the combat cues.
 song=room(song)
 master=np.tanh(song*1.032)
 write(master,nm or title,.609 if not wild else .581)


def ambience():
 # Each file uses periodic beds and wrapped transients, with no hard splice at the loop.
 import score
 score.rng=np.random.default_rng(302719)
 local=score.rng
 def track(seconds):
  return np.zeros((round(R*seconds),2),'f')
 def texture(a,b,length):
  t=time(length+.37)
  body=rngband(t,a,b)
  n=int(.37*R)
  cross=np.linspace(0.,1.,n)
  body[:n]=body[:n]*np.sqrt(cross)+body[-n:]*np.sqrt(1.-cross)
  return body[:-n]
 def drop(low,high):
  v=time(local.uniform(.035,.168));f=local.uniform(low,high)
  return (sine(f*(v+.45*v*v))*.42+.48*rngband(v,1100,6500))*env(v,.0016,local.uniform(.008,.047),.016)
 for key in ['monsoon','mountain','blue_hush','lake_reeds','swell','summer_rye','canopy_air','chimneys','millrace']:
  length=24.;t=time(length);s=track(length)
  for j in range(2):
   air=texture(127,824,length);hiss=texture(1500,6580,length)
   gust=.716+.156*sine(t/12.+j*.071)+.071*sine(t/4.+j*.017)+.035*sine(t/3.)
   if key=='monsoon':
    s[:,j]=(texture(437,3780,length)*.236+hiss*.092+air*.647)*gust
   elif key=='mountain':
    s[:,j]=(air*.371+texture(61,348,length)*.842)*gust**1.5+hiss*.009
    s[:,j]+=sine(164*t+.136*sine(t/8.)+.31*j)*.008*gust
   elif key=='blue_hush':
    s[:,j]=(texture(86,365,length)*.446+texture(698,1790,length)*.091)*gust+hiss*.013
   elif key=='lake_reeds':
    s[:,j]=air*.195*gust+hiss*.026+texture(348,2528,length)*.084*(.86+.34*sine(t/3.+j*.132))
   elif key=='swell':
    s[:,j]=(texture(66,619,length)*.767+.16*texture(421,1762,length))*(.764+.221*sine(t/6.+j*.039)+.124*sine(t/4.))
   elif key=='summer_rye':
    s[:,j]=(.081*texture(730,2712,length)+hiss*.068+air*.21)*gust**2
   elif key=='canopy_air':
    s[:,j]=(.221*texture(151,572,length)+hiss*.025+.079*texture(423,1635,length))*gust
   elif key=='chimneys':
    s[:,j]=(.357*texture(47,347,length)+.026*hiss+.09*air)*gust
    s[:,j]+=.031*sine(91*t+.31*j)*(.526+.13*sine(t/8.))
   else:s[:,j]=(texture(290,1015,length)*.41+.12*hiss+.22*texture(83,729,length))*gust
  if key=='monsoon':
   for i in range(1819):put(s,drop(515.,2975.),local.uniform(0,length),local.uniform(.017,.148),local.uniform(-1.,1.))
   u=time(6.16);thunder=rngband(u,36.,191.)*env(u,.25,1.79,.85)
   put(s,thunder,13.912,.611,-.581);put(s,thunder,14.073,.446,.691)
  if key in ['swell','millrace','lake_reeds']:
   for i in range(141 if key!='millrace' else 562):
    put(s,drop(160.,1250.),local.uniform(0,length),local.uniform(.058,.213),local.uniform(-.983,.981))
  if key in ['summer_rye','canopy_air','blue_hush']:
   for i in range(14 if key=='canopy_air' else 6):
    u=time(local.uniform(.053,.314))
    f=local.uniform(2194.,3064.)
    y=sine(f*u+local.uniform(-599.,717.)*u*u+.436*sine(u*14.))*env(u,.033,.146,.081)
    when=local.uniform(0,length)
    for k in range(local.integers(1,4)):
     put(s,y,when+k*.211,local.uniform(.004,.017),np.sin(i))
  if key=='chimneys':
   for i in range(41):
    u=time(.097);v=env(u,.002,.021)*(.14*sine(u*284.)+.32*rngband(u,282,1785))
    put(s,v,local.uniform(0,length),.528,local.uniform(-1.,1.))
  write(s,key,.534)
 u=time(.363)
 y=(rngband(u,447.,3691.)*env(u,.013,.078)+rngband(u,1855.,7483.)*env(u,.058,.091)*.414)
 y+=.179*sine(u*(131-u*78))*env(u,.013,.046)
 write(y,'snow_step',.536)
 u=time(.294)
 y=(rngband(u,116.,902.)*.69+rngband(u,970.,2373.)*.237)*env(u,.007,.053)
 for k in range(6):
  v=drop(850.,2317.)
  i=int(local.uniform(.0,.081)*R)
  y[i:i+len(v)]+=v*.139
 write(y,'wet_step',.581)
 u=time(.711)
 y=rngband(u,63.,1615.)*env(u,.021,.162,.056)
 for k in range(38):
  v=drop(171.,1139.);i=int(local.uniform(.031,.516)*R)
  y[i:i+len(v)]+=v*local.uniform(.036,.242)
 write(y,'oar',.73)
 u=time(8.916)
 y=bronze(hz(50),u)+.31*bronze(hz(57),u)
 v=track(9.3);put(v,y,.0,.82,-.213,False);put(v,y,.32,.27,.367,False)
 write(room(v,False),'vespers',.713)

if __name__=='__main__':
 if len(sys.argv)==1 or 'score' in sys.argv:
  for zone in [*BOOK,*WAYS]:arrange(zone)
 if len(sys.argv)==1 or 'field' in sys.argv:ambience()

