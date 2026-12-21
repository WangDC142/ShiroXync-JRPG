"""Engraved area charts. Geometry is read from each level, in true world units.
The renderer draws the character, objective, events and all labels at runtime.
"""
import json,random,math
from pathlib import Path
ROOT=Path(__file__).resolve().parents[2]/'world'
OUT=ROOT/'charts'
OUT.mkdir(exist_ok=True)
def build(area):
 plan=json.loads((ROOT/'scenes'/(area+'.json')).read_text(encoding='utf8'))
 ext='chart' in plan
 village=area=='town'
 built=area in ('town','lake','chimes','crown','port','gold','snow')
 unit=1680/plan.get('chart',[0,0,56,36.8])[2]
 ox,oy=((-.55,.55) if village else (0.,-4.2))
 if ext:ox,oy=plan['chart'][:2]
 r=random.Random(41249+int(village))
 lines=['<svg xmlns="http://www.w3.org/2000/svg" width="1680" height="1104" viewBox="0 0 1680 1104">']
 emit=lines.append
 def pt(x,y):return (round(840+(x-ox)*unit,2),round(552+(y-oy)*unit,2))
 def path(points,stroke='#968358',w=.05,fill='none',alpha=1.,close=False):
  points=[pt(*p) for p in points]
  p='M'+' L'.join('%g,%g'%p for p in points)+(' Z' if close else '')
  emit(f'<path d="{p}" fill="{fill}" stroke="{stroke}" stroke-width="{w*unit:.3f}" opacity="{alpha:.3f}" stroke-linecap="round" stroke-linejoin="round"/>')
 def poly(points,fill,stroke='none',w=.07,alpha=1.):
  path(points,stroke,w,fill,alpha,True)
 def box(x,y,X,Y,fill,stroke='none',w=.04,alpha=1.):poly([(x,y),(X,y),(X,Y),(x,Y)],fill,stroke,w,alpha)
 def circle(x,y,radius,fill,stroke='none',w=.04,alpha=1.):
  x,y=pt(x,y)
  emit(f'<circle cx="{x}" cy="{y}" r="{radius*unit:.2f}" fill="{fill}" stroke="{stroke}" stroke-width="{w*unit:.3f}" opacity="{alpha:.2f}"/>')
 def pine(x,y,k,fill='#33554e'):
  poly([(x,y-1.16*k),(x-.42*k,y-.36*k),(x-.20*k,y-.36*k),(x-.58*k,y+.13*k),(x+.58*k,y+.13*k),(x+.22*k,y-.36*k),(x+.39*k,y-.36*k)],fill,'#152f31',.05)
  path([(x-.45*k,y+.06*k),(x,y-.11*k),(x+.17*k,y)],'#8c936d',.041,alpha=.65)
  path([(x,y+.23*k),(x,y-.8*k)],'#293c38',.07)
 def ripples(x,y,u,col):
  path([(x-u,y),(x-.61*u,y-.07),(x-.17*u,y+.045),(x+.42*u,y-.055),(x+u,y)],col,.044,alpha=.61)
 # River, bathed in two different inks under the light.
 sea=area in ('town','passage','fen','estuary','lake','chimes','port','levee')
 box(-60,-39,60,39,{'snow':'#405266','gold':'#4d4933','downs':'#524a36','root':'#193833','crown':'#133b34','mist':'#243c41','col':'#303941'}.get(area,'#153b42'))

 banks=(1.23,7.93) if village else (-3.81,5.83)
 for i in range(560 if sea else 0):
  x=r.uniform(-56,56);y=r.uniform(-37,37) if area=='chimes' else r.uniform(-26,26)
  ripples(x,y,r.uniform(.19,.68),r.choice(['#41787a','#315c63','#5b8984']))
 for s,edge in enumerate(banks if village or not ext else []):
  for j in range(4):
   path([(edge+(1 if s==0 else -1)*(.13+.156*j+.064*math.sin(t*.897+j)),t*.43-25) for t in range(110)],'#487a79',.048,alpha=.79-j*.16)
 if area=='crown':
  for i in range(300):
   x=r.uniform(-35.,35.);y=r.uniform(-23,23);k=r.uniform(.55,2.31)
   for dx,dy,s in [(-.6,.36,.78),(.54,.27,.746),(.0,-.44,1.)]:
    circle(x+dx*k,y+dy*k,k*s,'#1b403b','#3e6650',.075,.86)
   path([(x-.52*k,y+.59*k),(x,y-.46*k),(x+.45*k,y-.34*k)],'#607b56',.063,alpha=.9)
 if area in ('snow','mist','root','downs'):
  for i in range(713):
   x=r.uniform(-36,36);y=r.uniform(-25,25)
   ripples(x,y,r.uniform(.19,.68),'#7390a8' if area=='snow' else '#518383')
 for cx,cz,rx,rz in plan.get('islets',[]):
  ptlist=[]
  for j in range(28):
   a=j*math.tau/28
   k=.95+.058*math.sin(5*a+.72)+.043*math.cos(9*a-.3)
   ptlist.append((cx+rx*k*math.cos(a),cz+rz*k*math.sin(a)))
  poly(ptlist,'#405846','#8c8b63',.078)
  for j in range(7):
   a=j*2.39;pine(cx+rx*.47*math.cos(a),cz+rz*.51*math.sin(a),.78,'#85764c' if j%2 else '#47674a')
 # Draw the raised terraces before game routes.
 for fl in plan['floors']:
  x,y,X,Y,h,H,axis,kind,opt=fl
  if kind not in ('ground','earth'):continue
  high=h>1.52
  fill=('#5c6b59' if high else '#4b5c4e') if village else ('#53644e' if high else '#485a48')
  if h>4:fill='#626c55'
  if h<-.5:fill='#46594e'
  if ext and not village:fill={'port':'#53575a','levee':'#525c57','snow':'#8395a2','mist':'#3d5c59','gold':'#948049','downs':'#85703f','root':'#38604a','crown':'#446953','col':'#657370'}.get(area,'#53654f') if not high else {'snow':'#9caab2','crown':'#507851','col':'#899695','port':'#6e6862'}.get(area,'#63765b')
  if not built and 'banks' not in opt:
   pts=[]
   for (x0,y0),(x1,y1) in [((x,y),(X,y)),((X,y),(X,Y)),((X,Y),(x,Y)),((x,Y),(x,y))]:
    n=max(2,int(math.hypot(x1-x0,y1-y0)/.5))
    for i in range(n):
     t=i/n;pts.append((x0+(x1-x0)*t+r.uniform(-.23,.23),y0+(y1-y0)*t+r.uniform(-.19,.19)))
  elif 'banks' in opt:
   pts=[(a,z) for z,a,b in opt['banks']]+[(b,z) for z,a,b in opt['banks'][::-1]]
  else:pts=[(x,y),(X,y),(X,Y),(x,Y)]
  poly([(u+.11,v+.24) for u,v in pts],'#112e32','#103037',.18)
  poly(pts,fill,'#a39a74',.077)
  if high:
   for i in range(int((X-x)*3.4)):
    u=x+.16+i/3.4
    path([(u,Y-.1),(u-.121,Y-.403-r.random()*.18)],'#a09e73',.051,alpha=.68)
  for _ in range(int((X-x)*(Y-y)*.72)):
   u=r.uniform(x+.1,X-.1);v=r.uniform(y+.09,Y-.09)
   if 'banks' in opt:
    from island import edges
    l,rgt=edges(opt['banks'],v)
    if not l<u<rgt:continue
   path([(u-.184,v+.07),(u+.08,v-.075)],r.choice(['#819075','#ac9f6a','#25433e']),r.uniform(.028,.065),alpha=.447)
 def clear_at(x,y,margin):
  for nodes,w in plan['paths']:
   for (a,b),(c,d) in zip(nodes,nodes[1:]):
    t=max(0.,min(1.,((x-a)*(c-a)+(y-b)*(d-b))/max(.0001,(c-a)**2+(d-b)**2)))
    if (x-a-t*(c-a))**2+(y-b-t*(d-b))**2<(w+margin)**2:return False
  return not any(abs(x-u)<w+margin and abs(y-v)<h+margin for u,v,w,h,t in plan['blocks'])
 for x,y,X,Y,far in plan.get('crops',[]):
  if far:continue
  for i in range(round((X-x)/1.18)):
   u=x+.627+i*1.18
   for j in range(round((Y-y)/1.48)):
    v=y+.744+j*1.48+.21*(i%2)
    if abs(u)>32.57 or abs(v)>21.21 or not clear_at(u,v,.257):continue
    path([(u-.23,v+.517),(u+.076,v-.371)],'#ecd88d',.088,alpha=.884)
    for s in [-1,1]:
     path([(u-.061,v+.021),(u+.303*s,v-.223)],'#ecba60',.12,alpha=.86)
     path([(u-.119,v+.213),(u+.28*s,v+.084)],'#c99d50',.112,alpha=.97)
 # Clumps follow the baked reed distribution. Keep the navigation ink legible.
 for x,y,k in plan.get('marsh',[]):
  for n in [-1,0,1]:
   u=x+n*.19
   path([(u,y+.18),(u+.055,y-.08),(u+.14+n*.06,y-.23*k)],'#b9bf78',.065,alpha=.77)
   circle(u+.14+n*.06,y-.23*k,.073,'#eed8a3',alpha=.88)
 for x,y,k,style in plan.get('groves',[]):
  if style in ('maple','ginkgo','green'):
   circle(x,y,k*.653,{'maple':'#ae6144','ginkgo':'#b18a40','green':'#215747'}[style],'#b6a974',.077)
   circle(x-.2*k,y-.26*k,k*.41,'#648448' if style=='green' else '#be8443','#d0ad70',.044)
  else:pine(x,y,max(.75,k),('#638288' if area=='snow' else '#244a44'))
 def inside(f,x,y):
  if not (f[0]<=x<=f[2] and f[1]<=y<=f[3]):return False
  if 'banks' in f[8]:
   from island import edges
   a,b=edges(f[8]['banks'],y)
   return a<=x<=b
  return True
 def segments(p):
  if village or not ext:return [p]
  # Clip ink strokes against the same surfaces the actor samples.
  parts=[];line=[]
  for A,B in zip(p,p[1:]):
   steps=max(1,math.ceil(math.dist(A,B)/.27))
   for i in range(steps+1):
    x,y=[a+(b-a)*i/steps for a,b in zip(A,B)]
    if any(inside(f,x,y) for f in plan['floors']):
     line.append((x,y))
    elif line:
     if len(line)>1:parts.append(line)
     line=[]
  if len(line)>1:parts.append(line)
  return parts
 for p,width in [(seg,w) for route,w in plan['paths'] for seg in segments(route)]:
  if area in ('fen','estuary'):
   path(p,'#2c4141',width*1.61,alpha=.83)
   path(p,'#bf9965',width*1.39)
   path(p,'#896b4a',width*1.16)
   if len(p)>2 and any(f[8].get('planks') and inside(f,*p[len(p)//2]) for f in plan['floors']):
    distance=0
    for a,b in zip(p,p[1:]):
     d=math.dist(a,b)
     distance+=d
     if d<.001 or distance<.62:continue
     distance=0
     dx=(b[1]-a[1])/d*width*.54;dy=(a[0]-b[0])/d*width*.54
     path([(b[0]-dx,b[1]-dy),(b[0]+dx,b[1]+dy)],'#d5b67e',.071)
    continue
  path(p,'#243d39',width*.77,alpha=.68)
  path(p,'#927e56',width*.61)
  path(p,'#cdaf76',width*.43,alpha=.91)
  path(p,'#e2ce97',.052,alpha=.75)
 # Roof signs follow the district's real craft. A seed pod may own three colliders.
 glyphs=plan.get('silhouette',[])+[['petal',x,y,k] for x,y,k,royal in plan.get('buds',[])]
 # Buildings align with footprint sizes and actual yaw.
 for x,y,w,h,theta in plan['blocks']:
  if any(math.hypot(x-u,y-v)<.45 for k,u,v,q in glyphs):continue
  if built and min(w,h)>1.69:
   def q(u,v):return (x+u*math.cos(theta)+v*math.sin(theta),y-u*math.sin(theta)+v*math.cos(theta))
   ps=[q(-w,-h),q(w,-h),q(w,h),q(-w,h)]
   poly([(u+.217,v+.317) for u,v in ps],'#273833')
   tones={'snow':('#577492','#445776','#d3deea'),'port':('#426f71','#315057','#a8c4af'),'lake':('#a75f47','#844437','#d5b581'),'gold':('#a04b36','#743e33','#ddb271')}.get(area,('#8f6552','#75503d','#d0af79'))
   if village and w>5 and x<-24:tones=('#397e82','#224e66','#e9c77e')
   poly(ps,'#62483a',tones[2],.102)
   poly([q(-w,-h),q(w,-h),q(w-h*.47,0),q(-w+h*.47,0)],tones[0],tones[2],.045)
   poly([q(-w,h),q(w,h),q(w-h*.47,0),q(-w+h*.47,0)],tones[1],tones[2],.05)
   path([q(-w+h*.47,0),q(w-h*.47,0)],'#ebc284',.104)
   for j in range(5):
    z=-w+h*.57+j*(2*w-1.14*h)/4
    path([q(z,-h+.06),q(z,0),q(z,h-.06)],'#362b28',.036,alpha=.55)
   if village and w>5 and x<-24:
    poly([q(-1.8,-h),q(1.8,-h),q(1.8,h),q(-1.8,h)],'#295569','#e8bf7e',.085)
    path([q(0,-h),q(0,h)],'#eccb87',.11)
    circle(x,y,.72,'#163e51','#f3d995',.09)
    for a in range(4):
     u=math.cos(a*math.pi/4)*.53;v=math.sin(a*math.pi/4)*.53
     path([(x-u,y-v),(x+u,y+v)],'#f7da8d',.09)
  elif not built and abs(x-ox)<(34 if ext else 24.17) and abs(y-oy)<(22 if ext else 15.8) and .38<w<2.6:
   k=min(1.41,w*.92)
   if h>.62 and r.random()<.61:pine(x,y,k,r.choice(['#385b4e','#304d44','#425945']))
   else:
    poly([(x-k*.93,y+.41*k),(x-.69*k,y-.16*k),(x+.17*k,y-.46*k),(x+.77*k,y-.16*k),(x+k,y+.33*k)],'#3a4d43','#84906e',.04)
    path([(x-.66*k,y+.14*k),(x+.17*k,y-.46*k),(x+.34*k,y-.23*k)],'#97a37f',.045)
 for kind,x,y,radius in glyphs:
  if kind=='bells':
   for k in [5.83,4.6,3.39,2.17,1.07]:
    poly([(x+k*math.sin((i+.5)*math.pi/4),y+k*math.cos((i+.5)*math.pi/4)) for i in range(8)],'#9c4431','#ffcc79',.217)
   circle(x,y,.59,'#ffe695')
   continue
  k=radius
  if kind=='wain':
   box(x-3.385,y-2.703,x+3.385,y+2.703,'#976538','#ecc681',.131)
   box(x+.924,y-2.607,x+3.312,y+2.607,'#74633f','#f1b868',.127)
   path([(x-1.137,y-2.805),(x-1.137,y+2.805)],'#ffdb90',.231)
   for sign in [-1,1]:circle(x-1.11+sign*.913,y+1.878,.47,'#77583c','#f2c776',.11)
   continue
  if kind=='hoist':
   for dx,dy in [(-4.879,1.979),(4.144,2.085)]:
    path([(x,y),(x+dx*.72,y+dy*.72)],'#57432c',.773)
    path([(x,y),(x+dx*.72,y+dy*.72)],'#e5be80',.492)
   box(x-1.846,y-1.616,x+1.846,y+1.616,'#965531','#edc684',.119)
   poly([(x,y-1.618),(x+1.844,y-1.618),(x+1.844,y+1.618),(x,y+1.618)],'#c18c44','#eec071',.073)
   path([(x,y-1.784),(x,y+1.813)],'#f5dca6',.168)
   circle(x,y+.421,.491,'#884e2e','#f9d577',.121)
   continue
  if kind=='steamerinn':
   hull=[(x+v,y+t) for v,t in [(-2.88,-1.25),(-2.154,-1.94),(2.155,-1.94),(2.88,-1.24),(2.88,1.24),(2.156,1.94),(-2.154,1.94),(-2.88,1.25)]]
   poly(hull,'#467a76','#e6c78b',.122)
   box(x-2.09,y-1.43,x+2.09,y+.87,'#3c535c','#bed2ba',.114)
   for k0 in range(5):box(x-1.95+k0*.78,y+1.306,x-1.17+k0*.78,y+2.389,'#bb6348' if k0%2==0 else '#f5e0aa')
   for s in [-1,1]:circle(x+1.493*s,y-.38,.298,'#76533c','#f1bd79',.082)
   continue
  if kind=='capstan':
   circle(x,y,k,'#b77d46','#eed196',.083)
   circle(x,y,.36*k,'#8f5b46','#e1c690',.07)
   for j in range(4):
    t=j*math.pi*.5+.34
    path([(x+math.sin(t)*.33,y+math.cos(t)*.33),(x+math.sin(t)*1.48,y+math.cos(t)*1.48)],'#d5b681',.134)
   continue
  if kind=='nets':
   path([(x-k,y),(x+k,y)],'#dbbc7d',.116)
   for s in [-1,1]:circle(x+s*k,y,.174,'#d6bc87')
   poly([(x-k,y+1.44),(x-.47*k,y+.92),(x+.35*k,y+.92),(x+.7*k,y+1.43),(x+.31*k,y+1.93),(x-.43*k,y+1.93)],'#865b38','#e2b87b',.09)
   continue
  if kind=='loom':
   for side in [-1,1]:
    poly([(x,y-2.71),(x+3.93*side,y-2.87),(x+3.48*side,y),(x+3.97*side,y+2.85),(x,y+2.54)],'#d6c6ae' if side<0 else '#99869a','#f1d698',.147)
    path([(x,y+2.08),(x+1.741*side,y+2.07),(x+3.97*side,y+2.35)],'#28665e',.417)
    path([(x,y-2.4),(x+3.55*side,y)],'#7d564a',.091)
   circle(x,y,.57,'#dab66c','#70452d',.113)
   continue
  if kind=='cradles':
   box(x-2.13,y-1.9,x+2.116,y+1.97,'#40775b','#ceb37a',.13)
   for s in [-1,1]:
    circle(x+s*1.08,y,1.036,'#765591','#fbe4a4',.081)
    circle(x+s*1.08,y,.399,'#cab7c9','#dabb72',.047)
   continue
  if kind=='church':
   box(x-4.76,y-5.24,x+4.76,y+4.68,'#354a62','#c4d1d1',.164)
   box(x-7.09,y-.62,x+7.09,y+2.41,'#556682','#c4d1d1',.121)
   for s in [-1,1]:
    poly([(x,y-5.18),(x+4.67*s,y-5.18),(x+4.67*s,y+4.58),(x,y+3.12)],'#5d7893' if s==-1 else '#3e5971','#d8e0d8',.086)
    u=x+5.77*s;v=y+3.447
    box(u-1.68,v-1.83,u+1.68,v+1.69,'#263e52','#dde6dc',.14)
    poly([(u-1.54,v),(u,v-1.64),(u+1.53,v),(u,v+1.56)],'#688298','#cddfcf',.1)
    circle(u,v,.34,'#eac580')
   continue
  if kind=='glass':
   box(x-3.561,y-2.411,x+3.561,y+2.411,'#689b98','#cbe5dc',.187)
   for j in range(-4,5):path([(x+j*.751,y-2.267),(x+j*.751,y+2.267)],'#d1e3cc',.096)
   path([(x-3.516,y),(x+3.515,y)],'#fff0c2',.197)
   continue
  palette={'scoop':('#76533d','#b54d33','#fae3a2'),'petal':('#336548','#437957','#d6be79'),'sun':('#91543c','#cc7241','#ffde83'),'silo':('#96553e','#874932','#dabc7b'),'mill':('#c5b089','#977956','#f3d9a1'),'hut':('#b28146','#d1a053','#f9d497'),'beacon':('#774846','#c47863','#ffeaad')}.get(kind)
  if not palette:continue
  col,light,line=palette
  circle(x+.136,y+.231,k,'#263830')
  circle(x,y,k,col,line,.128)
  def radial(a,t):return (x+math.sin(a)*k*t,y+math.cos(a)*k*t)
  if kind=='petal':
   for i in range(9):
    angle=i*math.tau/9
    poly([radial(angle,.05),radial(angle-.321,.624),radial(angle,.98),radial(angle+.32,.625)],light,line,.057)
  if kind=='scoop':
   for i in range(4):
    a=i*math.tau/4
    poly([radial(a,.21),radial(a,.68),radial(a+.69,1.19),radial(a+.95,1.12),radial(a+.53,.61)],light,line,.108)
  if kind=='mill':
   for i in range(4):
    angle=i*math.tau/4+.66
    poly([radial(angle,.15),radial(angle,1.556),radial(angle+.305,1.508),radial(angle+.28,.36)],'#eadab6','#5c4738',.094)
  if kind=='sun':
   for i in range(12):
    a=i*math.tau/12
    path([radial(a,.347),radial(a,.83)],line,.142)
  if kind=='beacon':
   for t in [.88,.67,.51]:circle(x,y,k*t,col if t==.67 else '#c8b997',line,.065)
  if kind in ('silo','hut'):
   for t in [.76,.472]:circle(x,y,k*t,light,line,.069)
  circle(x,y,k*.199,line,'#443726',.065)
 if village:
  for x,h,y,k in plan['leaf']:
   if y>11.1 or y<-14.1 or x<-38.2 or x>23.5:continue
   for off in [-.316,.271,0.]:
    circle(x+off,y+(0 if off else -.47),min(1.,k*.413),r.choice(['#83563a','#7e6641','#977143']),'#af8b59',.056,.84)
  for x,y,w in [(-7.416,1.376,3.46),(-13.243,1.23,3.32),(12.298,-4.985,3.32)]:
   for j in range(7):
    box(x-w*.5+j*w/7,y-.57,x-w*.5+(j+1)*w/7,y+.63,'#b88456' if j%2 else '#e3c488','#634d32',.03)
 elif area=="passage":
  for x in [-1.056,-.62,-.14,.21,.53,.97,1.42,1.83,2.31,2.86,3.12]:
   path([(x,-14.01),(x+.3,-11.67),(x+r.uniform(-.19,.19),-9.59)],'#82b6ae',.12,alpha=.69)
   ripples(x,-9.54+r.uniform(-.39,.39),.43,'#bfdbbe')
  for x,y in [(12.829,-16.108),(-17.59,-8.24),(20.32,-2.742)]:
   for u in [x-2.15,x+2.15]:
    box(u-.54,y-.62,u+.54,y+.62,'#596559','#baa77b',.12)
   path([(x-2.15,y-.49),(x-1.52,y-1.53),(x,y-1.85),(x+1.52,y-1.53),(x+2.15,y-.49)],'#b29f73',.17)
 for fl in plan['floors']:
  x,y,X,Y,h,H,axis,kind,opt=fl
  if kind not in ('arch','stairs','pier','sling'):continue
  if opt.get('planks'):continue
  if kind=='pier' and X-x<1.:continue
  box(x,y,X,Y,'#71583c' if kind!='stairs' else '#696452','#d6b47c',.102)
  n=opt.get('n',max(3,int((X-x)*2.31)))
  for i in range(1,n):
   if kind in ('sling','arch'):
    u=x+(X-x)*i/n
    path([(u,y+.107),(u,Y-.107)],'#b69b6b',.078)
   else:
    v=y+(Y-y)*i/n
    path([(x+.076,v),(X-.076,v)],'#b5ab89',.086)
  if kind in ('sling','arch'):
   for u in [x,X]:
    for v in [y,Y]:circle(u,v,.163,'#e2c285','#462e22',.063)
 if area=='lake':
  for x,y in [(-3.64,21.72),(30.7,-11.51),(-35.28,5.83)]:
   poly([(x-.83,y-1.22),(x,y-3.4),(x+.83,y-1.18),(x+.81,y+1.2),(x,y+3.36),(x-.89,y+1.2)],'#8c6541','#ebc88d',.09)
   box(x-.69,y-1.42,x+.69,y+1.42,'#d8b779','#543b2b',.087)
  for x,radius in [(16.76,2.427),(22.26,1.845)]:
   circle(x,11.42,radius*.67,'#83583b','#dca565',.12)
   for k in range(8):
    a=k*math.pi/4;path([(x,11.42),(x+.63*radius*math.cos(a),11.42+.63*radius*math.sin(a))],'#d6af70',.075)
  for y in [-8.6,.92,10.54]:
   for k in range(8):
    x=8.22+.51*k;path([(x,y),(x+.09,y+.73),(x-.12,y+1.28)],'#86cbc3',.116)
 if area=='port':
  for row in plan.get('floodline',[]):
   name,x,y,X,Y,lo,hi=row
   if name.startswith('Drowned'):
    box(x,y,X,Y,'#28464b','#7e9891',.089)
    path([(x+.1,y+.09),((x+X)/2,y+1.),(X-.1,y+.09)],'#72918b',.117)
    path([((x+X)/2,y+1.),((x+X)/2,Y-1.)],'#739591',.089)
    path([(x+.1,Y-.09),((x+X)/2,Y-1.),(X-.1,Y-.09)],'#72918b',.117)
    for k in range(1,6):
     t=k/6
     path([(x+.13,y+(Y-y)*t),(X-.13,y+(Y-y)*t)],'#527470',.062)
  for key in plan.get('quays',[]):
   x,y=key['wet']
   circle(x,y,.46,'#779eb0','#c9e7da',.11)
   path([(x-.23,y),(x,y+.21),(x+.23,y)],'#fcf3c8',.09)
 for sap in plan.get('crests',[]):
  x,y,sz=sap
  circle(x,y,sz,'#234337','#668863',.07)
  circle(x-.14*sz,y-.13*sz,sz*.61,'#3d6443','#90a36b',.07)
 # Edge grain and fine, restrained map grid.
 for i in range(-7,8):
  path([(ox-36,oy+i*5),(ox+36,oy+i*5)],'#eddcb3',.022,alpha=.138)
  path([(ox+i*5,oy-24),(ox+i*5,oy+24)],'#eddcb3',.022,alpha=.138)
 emit('</svg>')
 (OUT/(area+'.svg')).write_text('\n'.join(lines),encoding='utf8')
if __name__=='__main__':
 import sys
 keys=sys.argv[1:] or [p.stem for p in sorted((ROOT/'scenes').glob('*.json')) if p.stem!='arena' and not p.stem.startswith('fight_')]
 for key in keys:build(key)
