"""Smith hearth, local origin at the centre of the existing collision footprint."""
from build import node,box,q,line,groups,export
from math import sin,cos,pi,tau
from random import Random

def forge():
 for key in list(groups):
  if key in ('Chimney','Forge_Hood','Fire_Dogs') or key.startswith(('Fire_','Coal_','Chain_')):
   del groups[key]
 rng=Random(3107)
 node('Chimney',-4.09,0,-4.03,(3.71,1.77))
 iron='343339';rim='63554c';mortar='463832'
 def brick(x,y,z,w,h,d,c,b=.017):
  # Chamfer the exposed arrises, including the return into the throat.
  def ring(r,v):
   a=w/2-r;e=d/2-r;k=b*.86
   return [(x+i,y+v,z+j) for i,j in [(-a+k,e),(a-k,e),(a,e-k),(a,-e+k),(a-k,-e),(-a+k,-e),(-a,-e+k),(-a,e-k)]]
  rings=[ring(b,-h/2),ring(0,-h/2+b),ring(0,h/2-b),ring(b,h/2)]
  for a,f in zip(rings,rings[1:]):
   for i in range(8):
    if i==5:continue
    q(a[i-1],a[i],f[i],f[i-1],c,10)
  for a in (rings[-1],):
   for i in (1,3,5):q(a[0],a[i],a[i+1],a[i+2],c,10)
 def wall(x,y,z,w,h,d,rows,n,colors):
  box(x,y,z-.022,w-.027,h-.012,d-.012,mortar,10)
  for j in range(rows):
   cuts=[0]+[(i+.5*(j%2))*w/n for i in range(1-j%2,n)]+[w]
   for a,b in zip(cuts,cuts[1:]):
    brick(x+(a+b-w)/2,y-h/2+(j+.5)*h/rows,z,b-a-.011,h/rows-.01,d,rng.choice(colors))
 basalt=['776960','716561','877669','766b64']
 refractory=['985039','914934','aa6243','92543d','85412e']
 wall(0,.431,.045,3.63,.836,1.47,3,6,basalt)
 brick(0,.918,.083,3.707,.165,1.59,'877669',.033)
 wall(0,2.15,-.491,3.53,2.32,.235,9,7,refractory)
 for s in [-1,1]:
  wall(s*1.511,2.123,.023,.566,2.244,1.239,7,1,basalt)
  for j in range(8):
   for k in range(3):
    brick(s*1.18,1.133+j*.267,-.216+k*.305,.203,.261,.302,refractory[(j+k)%5],.012)
  for j in range(3):brick(s*1.295,1.15+.30*j,.642,.42,.297,.253,'ab8a70')
 # Radial courses return into the firebox, in front of a separate soot-darkened spandrel.
 for i in range(15):
  a=pi*i/15+.0017;b=pi*(i+1)/15-.0017
  outer=1.52 if i==7 else 1.481
  def v(r,t,z):return (r*cos(t),1.9+r*.9*sin(t),z)
  for r,R,z,Z,c in [(1.074,outer,.764,.546,('b89979' if i==7 else basalt[i%4])),(1.074,1.24,.543,-.357,refractory[i%5])]:
   q(v(r,a,z),v(R,a,z),v(R,b,z),v(r,b,z),c,10)
   for u in (r,R):q(v(u,a,z),v(u,b,z),v(u,b,Z),v(u,a,Z),c,10)
   for t in (a,b):q(v(r,t,z),v(R,t,z),v(R,t,Z),v(r,t,Z),c,10)
  q(v(1.226,a,.489),v(1.226,b,.489),(1.226*cos(b),3.32,.489),(1.226*cos(a),3.32,.489),'5f4b42',10)
 # Two stone shoulders close the springing against the hood skirt.
 for s in [-1,1]:
  box(s*1.348,2.542,.51,.271,1.299,.15,"62544d",10)
  for j in range(7):
   a=j*pi/14;b=(j+1)*pi/14
   def corner(t):return (s*1.455*cos(t),1.9+1.31*sin(t),.603)
   A=corner(a);B=corner(b)
   q(A,B,(B[0],3.256,.603),(A[0],3.256,.603),'645650',10)
 # Ember layer and irregular fractured coke. No extra light sources.
 box(0,1.025,.153,2.13,.079,1.027,'df4b13',13)
 for j in range(7):
  for i in range(14):
   x=(i-6.5)*.148+rng.uniform(-.038,.038);z=-.296+j*.156+rng.uniform(-.035,.035)
   y=1.052+.077*max(0,1-x*x*1.24)+rng.uniform(-.025,.034)
   r=rng.uniform(.073,.13);h=r*rng.uniform(.6,1.1)
   c=rng.choice(['382929','39282a','56312a','281f23','6b3222','a13514'])
   pts=[(x+r*cos(t*1.257),y+rng.uniform(-.026,.022),z+r*.92*sin(t*1.257)) for t in range(5)]
   peak=(x+.024,y+h,z-.018)
   for k in range(5):
    q(pts[k-1],pts[k],peak,peak,c,13)
    q(pts[k],pts[k-1],(x,1.012,z),(x,1.012,z),'c54218',13)
 # Cast lip, two sockets and bent front guard.
 box(0,1.032,.76,2.33,.142,.15,iron,3)
 box(0,1.108,.763,2.36,.032,.174,rim,3)
 for s in [-1,1]:
  box(s*1.005,1.135,.764,.137,.193,.177,iron,3)
  line((s*1.005,1.12,.76),(s*1.005,1.405,.76),.041,rim,3,8)
  line((s*1.005,1.387,.76),(s*.917,1.432,.697),.043,rim,3)
 for x in [-.69,-.34,0,.34,.69]:
  line((x,1.09,.777),(x,1.307,.727),.026,iron,3)
 box(0,1.275,.739,2.102,.049,.064,rim,3)
 # Wide riveted collecting skirt contracts into a lined flue.
 wall(0,5.51,-.16,1.63,2.142,1.012,6,3,basalt)
 def hood(t,s):return (s*(1.876-1.11*t),3.296+1.53*t,.893-.583*t)
 for s in [-1,1]:
  q(hood(0,s),hood(1,s),(s*.766,4.826,-.626),(s*1.876,3.296,-.626),iron,3)
  a,b=hood(0,s),hood(1,s)
  line(a,b,.048,rim,3,8)
 for j in range(3):
  a=j/3;b=(j+1)/3
  q(hood(a,-1),hood(a,1),hood(b,1),hood(b,-1),'4a4341' if j==1 else '454144',3)
  if j:line(hood(a,-1),hood(a,1),.021,'67554a',3)
 for s in [-1,1]:
  line((s*1.236,3.334,.891),(s*.527,4.81,.33),.019,'746153',3)
  for t in [.094,.39,.72,.93]:
   y=3.296+1.53*t;z=.893-.583*t;x=s*(1.876-1.11*t-.096)
   line((x,y,z-.01),(x,y+.01,z+.029),.028,'94745a',3,7)
 for y,w,z,h in [(3.264,3.85,.155,.168),(3.368,3.81,.155,.045),(4.817,1.783,-.128,.155),(4.93,1.747,-.128,.05)]:
  box(0,y,z,w,h,1.553 if y<4 else 1.087,rim if h<.1 else iron,3)
 for i in range(-6,7):
  line((i*.285,3.266,.921),(i*.285,3.266,.962),.033,'977052',3,8)
 for s in [-1,1]:
  # Alternating interlocked oval links between forged lugs.
  x=s*1.627
  for y,z in [(3.213,.898),(1.055,.838)]:
   box(x,y,z,.154,.122,.197,iron,3)
   line((x,y,z+.066),(x,y,.998),.042,rim,3)
  for j in range(15):
   y=3.143-j*.144
   def pt(k,l):
    a=k*tau/12;u=l*tau/5;dx=(.049+.015*cos(u))*cos(a);dz=.015*sin(u)
    return (x+dx if j%2==0 else x+dz,y+(.098+.015*cos(u))*sin(a),.951+(dz if j%2==0 else dx))
   for k in range(12):
    for l in range(5):q(pt(k,l),pt(k+1,l),pt(k+1,l+1),pt(k,l+1),'736455',3)
 # Three shallow, bowed flame ribbons nest between the coals.
 for j in range(3):
  node('ForgeFlame'+str(j),-4.09,0,-4.03)
  for i in range(12):
   def p(k,y):
    x=(k-6)*.174
    return x,y,-.196+.332*j+.079*cos(x*4.1+j*2.5)
   q(p(i,1.056),p(i+1,1.056),p(i+1,2.774),p(i,2.774),'ffffff',12)
if __name__=='__main__':
 forge()
 export()
