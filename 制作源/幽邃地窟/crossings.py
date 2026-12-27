"""Mesh and clearance for the three flying ribs and eight worn stair flights."""
import numpy as np
from layout import SPANS

def build_spans(x,z,h,mask,flights,out):
    rng=np.random.default_rng(28121)
    rand=rng.uniform
    faces=[]
    deck=np.full_like(h,-900.)
    def tri(a,b,c,side,tone,kind=1.):
        n=np.cross(b-a,c-a)
        size=np.linalg.norm(n)
        if size<1.e-7:return
        n/=size
        if n.dot(side)>0:b,c=c,b
        else:n=-n
        for p in (a,b,c):faces.append((*p,*n,tone,kind))
    def quad(a,b,c,d,side,tone,kind=1.):
        tri(a,b,c,side,tone,kind)
        tri(a,c,d,side,tone,kind)
    up=np.array([0.,1.,0.])
    def frame(ax,az,bx,bz):
        origin=np.array([ax,0.,az])
        vec=np.array([bx-ax,0.,bz-az])
        length=np.linalg.norm(vec)
        f=vec/length
        s=np.cross(f,up)
        def p(a,w,y):return origin+f*a+s*w+up*y
        return p,f,s,length
    for idx,(ax,az,ay,bx,bz,by,r,rise) in enumerate(SPANS):
        p,f,s,length=frame(ax,az,bx,bz)
        def level(t):
            t=np.clip((t-.135)/.73,0,1)
            a=t*t*(3.-2.*t)
            return ay+(by-ay)*a+rise*np.sin(t*np.pi)**2+.028
        along=(x-ax)*f[0]+(z-az)*f[2]
        side=(x-ax)*s[0]+(z-az)*s[2]
        top=level(np.clip(along/length,0,1))
        lane=(along>=0)&(along<=length)&(np.abs(side)<=r)
        assert not np.any(lane&(deck>-99)), 'overlapping bridge decks'
        deck[lane]=top[lane]
        # The lips are deliberately wide. No rock is allowed inside either
        # underpass, or above the landing where it might trap a returning walker.
        same=lane&mask&(abs(top-h)<.235)
        deep=lane&mask&(top-h>3.)
        assert same.any() and deep.any(), ('missing crossing',idx)
        for t in [along,length-along]:
            bad=lane&(t<.4)&~same
            assert not bad.any(),('exposed bridge end',idx,np.c_[x[bad],z[bad],h[bad]][:8])
        print('span',idx+1,'clear area',round(lane.sum()/16,1),'m2; over ravine path',
              round(deep.sum()/16,1),'m2; gap',round((top-h)[deep].min(),2),round((top-h)[deep].max(),2))
        # Cross-sections form two uneven fractured ribs, a crown, and a vaulted
        # underside. Narrow seams run around each rib, never across the walk lane.
        rings=[]
        count=36
        for i in range(count+1):
            t=i/count
            a=length*t
            y=level(t)
            arch=abs(t*2-1)
            thickness=1.34+arch**2.1*5.18+.19*np.cos(t*13.)+rand(-.095,.095)
            ring=[]
            for sign in (-1,1):
                lip=r+.44+.37*arch**2+.21*np.sin(t*19.+sign*3.5+idx*5)+rand(-.09,.09)
                bevel=.16+rand(.02,.16)
                ring.append([p(a,sign*(r-.09),y),p(a,sign*lip,y-rand(.004,.046)),
                       p(a,sign*(lip+rand(.08,.34)),y-bevel),
                       p(a,sign*(lip+rand(-.14,.24)),y-thickness*.69),
                       p(a,sign*(lip-.25+rand(-.17,.13)),y-thickness)])
            rings.append(ring)
        for i,(a,b) in enumerate(zip(rings,rings[1:])):
            k=.969+rand(-.009,.009)
            quad(a[0][0],a[1][0],b[1][0],b[0][0],up,k)
            quad(a[0][4],a[1][4],b[1][4],b[0][4],-up,.53,0.)
            for j,sign in enumerate((-1,1)):
                for m,tone in enumerate([.98,.86,.74,.57]):
                    quad(a[j][m],a[j][m+1],b[j][m+1],b[j][m],up if m==0 else sign*s,
                         tone*rand(.93,1.04),1. if m==0 else 0.)
        # Short, chipped rim stones alternate with bare stretches. The top
        # stays open across each landing and the whole width of the walk strip.
        for sign in (-1,1):
            j=5+idx
            while j<count-5:
                run=int(rng.integers(2,6))
                b=min(j+run,count-4)
                lo,hi=length*j/count,length*b/count
                q=rand(.11,.38)
                w=r+rand(.04,.14)
                y0=level(j/count)
                y1=level(b/count)
                shoulder=[]
                for a,y in [(lo,y0),(hi,y1)]:
                    shoulder.append([p(a,sign*w,y-.16),p(a+.07,sign*(w+.13),y+q),
                        p(a,sign*(w+.48),y+q*.79),p(a,sign*(w+.55),y-.42)])
                for m,normal in enumerate([-s*sign,up,s*sign]):
                    quad(shoulder[0][m],shoulder[0][m+1],shoulder[1][m+1],shoulder[1][m],normal,.88 if m==1 else .74,0.)
                for end,normal in zip(shoulder,[-f,f]):quad(*end,normal,.7,0.)
                j=b+int(rng.integers(1,4))
        for ring,axis in [(rings[0],-f),(rings[-1],f)]:
            for j in range(4):
                quad(ring[0][j],ring[1][j],ring[1][j+1],ring[0][j+1],axis,.68,0.)
    # Narrow stair nosings vary in length and wear. The stone treads and risers
    # face opposite directions on the descending flights.
    for ax,az,ay,bx,bz,by,r,count in flights:
        if by<ay:ax,az,ay,bx,bz,by=bx,bz,by,ax,az,ay
        p,f,s,length=frame(ax,az,bx,bz)
        step=(by-ay)/count
        for i in range(count):
            lo=i*length/count;hi=(i+1)*length/count
            base=ay+i*step+.012
            y=base+step*.71
            wl=-r+rand(-.11,.15);wr=r+rand(-.15,.11)
            # Split selected slabs on a worn joint away from the middle.
            cuts=[wl,wr] if i%4==0 else [wl,r*(.28 if i%2 else -.36)+rand(-.45,.44),wr]
            for left,right in zip(cuts,cuts[1:]):
                a,b=left+.009,right-.009
                tone=rand(.96,1.035)
                end=base+step+.028
                quad(p(lo,a,y),p(lo,b,y),p(hi,b,end),p(hi,a,end),up,tone)
                quad(p(lo,a,y),p(lo,b,y),p(lo,b,base-.14),p(lo,a,base-.14),-f,.68,0.)
                for off,side in [(a,-s),(b,s)]:
                    quad(p(lo,off,y),p(hi,off,end),p(hi,off,end-.24),p(lo,off,base-.14),side,.76,0.)
    np.array(faces,dtype='<f4').tofile(out/'spans.f32')
    return deck
