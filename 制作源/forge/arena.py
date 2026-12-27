"""A view of the same river from the old practice ground. Calibrated to stage.gd."""
from crossings import *
def build():
 g=World('arena',40451);r=g.r
 g.info.update(title='回音浅滩',water=-1.18)
 g.path([[-19.,1.06],[-10.53,.412],[-4.,.14],[.97,.336],[7.52,-.22],[13.98,1.116],[19.,.786]],5.489)
 g.path([[3.076,-8.71],[2.65,-4.946],[1.63,1.641]],1.64)
 g.path([[-14.171,-12.4],[-7.818,-12.56],[6.654,-12.131],[11.75,-14.415]],1.634)
 field(g,'Circle',-25.43,-5.356,25.41,16.6,0.,'trail',False,.519,'c5c1b4',rough=.013)
 field(g,'Headland',-27.,-26.54,25.11,-10.77,.37,'trail',False,.508,'b4b9ae')
 with g.group('Water_Reach',(0.,-1.18,-7.67),role='water',folder='Water'):
  g.flat(-34.,-12.36,34.,-4.814,-1.18,'river','c5d7dc')
 wall(g,'FarShore',-23.,-10.617,25.3,-10.617,.386,-1.74,False,False,True,.61)
 wall(g,'NearShore',20.,-5.341,-22.,-5.341,.017,-1.73,False,False,True,.61)
 timber_bridge(g,-.284,6.046,-7.794,2.18,.363,.204,'FallenWalk',True)
 with g.group('Rocks_Piers',(1.,-.35,-7.81),folder='Ravine'):
  for side in [-1,1]:
   x=-1.61 if side<0 else 7.36
   g.box(x,-.552,-8.182,2.976,1.775,5.831,'schist','adae99')
   g.flat(x-1.553,-11.138,x+1.553,-5.324,.345,'moss','c3bd9a')
   for j in range(5):
    rock(g,x+(j-2)*.561,-1.178,-5.531,.771,r.uniform(.883,1.607),.775,'98a097',layers=2,moss=.67)
    shrub(g,x+(j-2)*.561,.331,-6.143,.68,'fern')
 old_arch(g,7.517,.371,-12.246,-.147,False)
 old_arch(g,-11.353,.371,-13.827,.151,True)
 cairn(g,-8.61,0.,-4.19,1.128)
 cairn(g,8.74,0.,-4.382,1.08)
 with g.group('Cliffs_Overlook',(0.,.07,-14.),folder='Ravine'):
  for i in range(37):
   x=-22.54+i*1.28
   if -6.93<x<-2.14:continue
   z=-16.72+r.uniform(-.96,1.186);h=r.uniform(3.127,7.12)
   rock(g,x,-.19,z,r.uniform(1.467,2.91),h,2.11,'8c9a96',layers=4,moss=.63)
   tree(g,x,h*.786,z,r.uniform(4.46,8.196),r.choice(['fir','fir','ginkgo','maple']),False,False,'979f9c')
  for j in range(16):
   xx=r.uniform(-6.441,-2.67)
   rock(g,xx,.23,-13.512+r.uniform(-.456,.826),r.uniform(.54,.91),r.uniform(.44,1.012),.951,'91a592',layers=2)
  for x,z,h,k in [(-8.561,-12.039,6.561,'maple'),(-12.25,-11.08,6.12,'fir'),(-1.736,-13.27,6.981,'fir'),(.122,-12.864,4.58,'fir'),(3.71,-13.774,4.651,'ginkgo'),(10.778,-12.85,5.61,'maple'),(13.46,-12.579,7.69,'fir')]:
   tree(g,x,.37,z,h,k,False,True,'bcc3b2')
 with g.group('Trees_Wings',folder='Groves',double=True):
  for s in [-1.,1.]:
   for j in range(8):
    x=s*r.uniform(11.615,16.833);z=r.uniform(-7.6,5.237)
    tree(g,x,0.,z,r.uniform(4.731,8.339),r.choice(['fir','fir','fir','maple']),False,True,'b6bba5')
   for j in range(29):
    x=s*r.uniform(10.817,15.078);z=r.uniform(-5.22,7.109)
    rock(g,x,-.214,z,r.uniform(.47,1.41),r.uniform(.67,2.08),1.62,'abb0a0',layers=2,moss=.72)
    shrub(g,x-.616*s,.197,z,r.uniform(.7,2.14),r.choice(['briar','fern','daisy']))
  for i in range(36):
   x=r.uniform(-12.69,12.591);z=r.uniform(-4.987,-4.139)
   if -1.42<x<1.14:continue
   shrub(g,x,.023,z,r.uniform(.299,1.09),r.choice(['briar','fern','daisy','lupine','fern']))
   rock(g,x,-.08,z,r.uniform(.172,.651),r.uniform(.171,.596),.46,'999d8a',layers=2)
  for i in range(44):
   x=r.uniform(-12.247,12.547);z=r.uniform(7.868,9.455)
   shrub(g,x,.0,z,r.uniform(.5,1.357),r.choice(['briar','fern','lupine','daisy']))
   if i%2==1:rock(g,x,-.071,z,r.uniform(.34,.897),r.uniform(.342,.825),.741,'959886',layers=2)
  for x in [-10.62,10.19]:
   fence(g,x,-4.876,x-.194,-1.878,.0,.81,'rope',False)
  for x,y,z,sz in [(-6.6,0.,-4.39,1.1),(7.01,.0,-4.212,.76),(8.741,0.,-3.745,1.091)]:shrub(g,x,y,z,sz,'lupine')
  for sz in [-1,1]:
   lamp(g,sz*9.794,.0,-3.944,-sz,False,False)
 with g.group('Land_RockSteps',(-4.8,.03,-15.),folder='Terrain'):
  g.box(-4.793,2.695,-17.924,5.78,5.367,5.8,'schist','939789')
  for i in range(23):
   xx=r.choice([-7.414,-2.317])+r.uniform(-.51,.51)
   rock(g,xx,.02,-14.489+r.uniform(-.724,.466),r.uniform(.654,1.066),r.uniform(3.657,6.278),.973,'9facaa',layers=3,moss=.59)
 cascade(g,'CedarFall',-4.736,.413,-14.959,4.216,5.017)
 scatter(g,'Meadow',(-15.,-4.71,16.,7.71),0.,415,True,margin=.217)
 hills(g,'DistantPines',-35.63,32.85,-23.49,1.63,21)
 g.write()
if __name__=='__main__':build()
