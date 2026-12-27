"""Small bronze cups and a harp-led 6/8 variation on the lake theme, no stock audio."""
from province_score import *
from score import bronze
def cup(key,d,detune=0.):
 t=time(d);f=hz(key)*2**(detune/1200.);v=0.
 for ratio,amp,decay in [(1.,.72,1.12),(1.0024,.34,.89),(2.55,.176,.59),(4.163,.088,.28),(6.156,.023,.19)]:
  if ratio*f<13100:v+=amp*sine(t*f*ratio)*env(t,.0024,decay,.147)
 return v
def sweep():
 for echo in [True,False]:
  song=np.zeros((round((10.2 if echo else 24.)*R),2),'f')
  if echo:put(song,bronze(hz(62),time(6.2)),.006,.34,0.,False)
  for i,at in enumerate([.202,.59,1.06,1.73,2.48,3.87,5.19] if echo else [.036,3.71,8.69,9.5,15.31,19.45]):
   k=[69,74,76,81,83,78,74][i]
   for j in range(8 if echo else 3):
    p=rng.uniform(-.86,.86)
    dt=.046*j+rng.uniform(.0,.131)
    note=k+rng.choice([0,0,7,12,12])
    put(song,cup(note,3.84,rng.uniform(-8.,8.)),at+dt,(.103 if echo else .063)*(.82**j),p,not echo)
  write(room(song,not echo),'thousand_bells' if echo else 'tower_wind',.674 if echo else .437)
def main():
 BOOK['chimes']=('letters_on_the_wind',62,'ion',6,.297,'1645314526154261',
  '''5- 3 2 1- | 3- 5- 6- | 8- 6 5 3- | 2---.3 |
  5- 8- 7 5 | 6-- 3- 2 | 1- 2 3 5- | 2---.. |
  6- 8 9 8- | 6- 5- 3- | 2- 3 5 6- | 5---.5 |
  4- 6 5 3- | 2- 3- 6- | 5- 3 2 1- | 1---..''')
 arrange('chimes')
 sweep()
if __name__=='__main__':main()
