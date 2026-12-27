"""Static limestone masses. The same convex faces drive rendering and walk clearance.
Coordinates are in metres. The terrain and arch openings remain independently editable.
"""
import numpy as np
from scipy.spatial import ConvexHull
from scipy.ndimage import map_coordinates
from skimage.measure import find_contours


def build(x, z, d, pit, floor, h, out):
    rand = np.random.default_rng(3389)
    u = rand.uniform
    pieces = []
    blocked = np.zeros_like(h, dtype=bool)
    contact = np.zeros_like(h, dtype=bool)

    def at(field, px, pz):
        return float(map_coordinates(field, [[pz*4], [px*4]], order=1, mode="nearest")[0])

    def solid(points, tone):
        points = np.asarray(points)
        hull = ConvexHull(points)
        a, b, c = points[hull.simplices].transpose(1, 0, 2)
        normal = hull.equations[:, :3]
        reverse = (np.cross(b-a, c-a)*normal).sum(axis=1) > 0
        b[reverse], c[reverse] = c[reverse].copy(), b[reverse].copy()
        tris = np.stack([a, b, c], axis=1).reshape(-1, 3)
        normals = np.repeat(normal, 3, axis=0)
        shade = tone * np.clip(.76+.28*(tris[:,1]-points[:,1].min())/np.ptp(points[:,1]),.73,1.04)
        pieces.append(np.column_stack((tris, normals, shade, np.zeros_like(shade))))
        # Clip a vertical interval to every hull plane. A lintel above head height
        # casts a shadow but cannot close the corridor underneath it.
        mn, mx = points.min(axis=0), points.max(axis=0)
        box = np.s_[max(0,int(mn[2]*4)-3):int(mx[2]*4)+4,
                    max(0,int(mn[0]*4)-3):int(mx[0]*4)+4]
        if mn[1] > h[box].max()+2.10 or mx[1] < h[box].min(): return
        low, high = h[box]+.015, h[box]+1.96
        for nx, ny, nz, k in hull.equations:
            limit = -k-nx*x[box]-nz*z[box]+.32*np.hypot(nx,nz)
            if ny > .0001: high = np.minimum(high, limit/ny)
            elif ny < -.0001: low = np.maximum(low, limit/ny)
            else: high = np.where(limit < 0., -1000., high)
        blocked[box] |= low <= high
        contact[box] |= (low <= high) & (low < h[box]+.55)

    def rock(px, pz, rx, rz, bottom, top, taper=.64, lean=(0.,0.), angle=0., tone=1., n=7, bevel=.15):
        # Unequal fractures and a common slanted bedding plane give each mass a
        # distinct flat top, large side faces and a narrow chipped shoulder.
        angles = np.arange(n)*2*np.pi/n + u(-.22,.22,n) + u(0,.7)
        spread = u(.83,1.11,n)
        ax = rx*spread*np.cos(angles)
        az = rz*spread*np.sin(angles)
        dx = ax*np.cos(angle)-az*np.sin(angle)
        dz = az*np.cos(angle)+ax*np.sin(angle)
        dy = min((top-bottom)*.13,.46)
        slope = dy*(np.cos(angles+u(0,6.28))*.82 + u(-.23,.23,n))
        points = []
        for frac, size in [(0.,.90),(.23,1.),(1.-bevel,taper+.17),(1.,taper*.84)]:
            scale = size*u(.92,1.07,n)
            y = bottom + frac*(top-bottom) + slope*(.28+.72*frac)
            if frac < .98: y += u(-dy,dy,n)*.48
            points.extend(zip(px+dx*scale+lean[0]*frac, y, pz+dz*scale+lean[1]*frac))
        solid(points, tone*u(.93,1.04))

    def stack(px,pz,rx,rz,height,count,drift=(0.,0.),angle=0.,tone=1.):
        y = at(floor,px,pz)
        for i in range(count):
            t = i/count
            r = 1.-.34*t
            rock(px+drift[0]*t,pz+drift[1]*t,rx*r,rz*r,y+height*t-(.77 if not i else .28),
                 y+height*(i+1)/count,.79,(drift[0]/count,drift[1]/count),angle,tone,8,.18)

    def flutes(px,pz,height,radius,axis=0.,count=6):
        y = at(floor,px,pz)
        for i in range(count):
            t = i*2.399+axis
            dx,dz = radius*np.cos(t),radius*np.sin(t)
            off = 0 if i==0 else u(.37,.83)
            top = y+height*(1 if i==0 else u(.2,.77))
            r = radius*(.73 if i==0 else u(.26,.49))
            rock(px+dx*off,pz+dz*off,r,r*u(.76,1.28),y-.72,top,u(.29,.64),
                 (height*.08*np.cos(axis)+dx*.15,height*.06*np.sin(axis)+dz*.19),t,1.,6,u(.14,.32))

    def arch(cx,cz,half,y,rise,depth,skew):
        # A pair of inward leaning buttresses with unequal shoulders and
        # overlapping capstones. The two traversable vaults have different spans.
        for side in (-1,1):
            bx = cx+side*(half+1.03)
            bz = cz+side*skew
            rock(bx,bz,1.49,depth*1.22,y-1.2,y+rise*.83,.83,(-side*.44,.16),.12*side,.96,9)
            rock(bx+side*1.08,bz+.4,1.28,depth*.89,y-1.04,y+rise*1.18,.61,(-side*.72,-.22),.3,1.,7)
            rock(bx-.51*side,bz,1.56,depth*1.08,y+rise*.51,y+rise*1.10,.84,(-side*1.34,-.14),-.16*side,1.01,8)
            rock(bx+side*.32,bz+depth,1.,.85,y-.78,y+rise*.48,.5,(-side*.24,-.19),.2,.9,7)
            rock(cx+side*half*.56,cz+.35*skew*side,half*.74,depth*.92,y+rise*.76,y+rise*1.19,.78,(-side*.52,-.11),skew*.16,1.06,8,.24)
        rock(cx-.32,cz-.29,half*.67,depth*.94,y+rise*.93,y+rise*1.30,.75,(.35,.15),.05,1.07,8,.24)
        # A few broken limestone teeth emphasize the underside without closing it.
        for ox,frac in [(-.52,.67),(-.33,.73),(.35,.69),(.59,.56)]:
            tx = cx+ox*half
            rock(tx,cz+.25,.23,.32,y+rise*frac,y+rise*.98,1.45,(ox*.28,-.08),.3,.91,6)

    # Follow the measured beds rather than assuming one common cave level.
    arch(60.,96.6,3.32,6.3,4.75,1.32,.43)
    arch(60.18,37.9,3.65,-3.4,6.55,1.62,-.38)
    flutes(51.7,87.8,5.35,1.47,2.6)
    stack(46.4,87.1,2.07,2.84,4.1,3,(-.34,-.62),-.45)
    stack(62.,86.7,1.49,2.65,3.7,3,(.48,-.19),.33)
    flutes(56.55,102.05,2.55,1.15,3.1,4)
    flutes(63.94,102.44,3.71,1.12,.24,4)
    # A tall split spire on the western shelf is visible from below each bridge.
    flutes(27.35,54.4,9.4,1.65,2.66,8)
    flutes(56.65,54.45,6.58,1.55,-1.25,6)
    stack(97.42,61.55,1.43,2.02,4.2,3,(.26,-.52),.24)
    flutes(93.65,57.22,4.8,1.06,.73,5)
    for a,b,k,r in [(22.6,54.8,5.6,1.74),(22.1,46.3,7.6,1.44),(28.7,32.,5.1,1.34),
                    (36.1,20.86,6.25,1.64),(41.6,20.9,4.8,1.24),(13.8,76.4,4.28,1.4),
                    (19.6,39.6,8.1,1.4),(53.6,37.5,5.1,1.03),(109.3,21.7,6.2,1.56),
                    (112.,72.9,5.36,1.45),(108.1,39.55,6.9,1.36)]:
        flutes(a,b,k,r,2.55,5)
    for a,b,r,s,k,rot in [(90.4,52.4,2.47,1.81,5.55,.65),(87.1,50.2,2.2,1.65,4.8,.74),
                          (99.9,32.7,1.5,2.1,4.3,.25),(104.9,49.,2.35,3.,5.4,.31),
                          (94.,34.5,2.45,1.43,4.6,.2),(113.,80.1,2.54,1.65,5.47,-.18),
                          (83.,33.4,2.51,1.64,6.1,.75),(47.8,38.,1.63,1.43,5.6,.35)]:
        stack(a,b,r,s,k,3,(.37,-.41),rot)
    flutes(51.85,21.44,8.5,1.78,3.61,7)
    flutes(74.26,22.46,7.96,1.51,-.54,7)
    for a,b,k,r in [(49.,15.,7.2,2.04),(55.,10.,7.35,2.08),(59.4,9.4,8.58,1.97),
                   (63.15,12.3,11.1,2.07),(66.03,9.9,7.54,2.),(71.9,11.,6.78,2.14),(77.,14.,5.4,1.69)]:
        flutes(a,b,k,r,(a-63.)*.12-1.4,6)
    # Needle islands stand clear of all underpasses.
    for a,b,rx,rz,top in [(39.7,60.9,1.13,1.36,2.55),(37.9,63.3,1.51,1.58,1.51),
                          (65.2,60.8,1.16,1.32,1.2),(68.7,61.45,1.53,1.86,-.55),
                          (69.75,39.7,1.22,1.32,.15),(73.7,41.8,1.07,1.34,1.14),
                          (50.83,48.4,1.32,1.46,1.17),(54.86,48.24,1.21,1.16,-1.35),
                          (86.75,65.9,1.26,1.36,-2.81),(98.,73.,1.88,1.22,-3.6)]:
        sy=min(-20.,at(h,a,b)-2)
        rock(a,b,rx,rz,sy,top,.54,(.35,-.35),u(-1,1),.91,8,.13)
        rock(a-.51,b+.57,rx*.6,rz*.53,sy,top-1.75,.58,(-.12,-.21),.5,.93,7)
    # Break the long, smooth heightfield silhouette into ledges and buttresses.
    # Each point is offset outwards from the actual shore, including bends.
    dz,dx = np.gradient(d)
    for contour in find_contours(d, .12):
        if len(contour)<53: continue
        i=0
        while i<len(contour):
            pz,px = contour[i]/4
            i += int(u(9,20))
            nx,nz = at(dx,px,pz),at(dz,px,pz)
            length = np.hypot(nx,nz)
            if length<.09:continue
            nx,nz=nx/length,nz/length
            angle=np.arctan2(nz,nx)
            y=at(floor,px,pz)
            if at(pit,px+nx,pz+nz)<-.4:
                r=u(.58,1.18)
                rock(px+nx*r,pz+nz*r,r*1.11,u(1.16,2.62),min(-20.,y-9.),y-u(.23,2.35),.83,
                     (nx*u(-.38,.24),nz*u(-.38,.24)),angle,.9,7,.11)
            elif u()<.82:
                r=u(.89,1.83)
                bx,bz=px+nx*(r+.13),pz+nz*(r+.13)
                height=u(1.45,4.4) if nz<.6 else u(.56,1.85)
                rock(bx,bz,r*1.12,u(1.19,2.83),y-1.53,y+height,u(.51,.89),
                     (nx*.25,nz*.25),angle,.95,8)
                if u()<.65:
                    rock(px+nx*.52,pz+nz*.52,.64,u(.55,1.5),y-.41,y+height*u(.13,.47),.68,(0.,0.),angle,.96,6)
    # Layered rock shoulders at bridge roots; separate from the vault itself.
    from layout import SPANS
    for sx,sz,sy,ex,ez,ey,width,_ in SPANS:
        length=np.hypot(ex-sx,ez-sz)
        dx,dz=(ex-sx)/length,(ez-sz)/length
        for x0,z0,y0,sign in [(sx,sz,sy,1),(ex,ez,ey,-1)]:
            for k in [-1,1]:
                bx=x0+sign*dx*2.14-k*dz*(width+.31)
                bz=z0+sign*dz*2.14+k*dx*(width+.31)
                rock(bx,bz,1.36,1.18,-19.,y0-.51,.74,(sign*.22*dx,sign*.22*dz),.46,.91,8,.11)
                rock(bx,bz,1.01,.88,y0-3.95,y0-.36,.61,(sign*.27*dx,sign*.27*dz),.67,1.,7,.16)
    # The three ribs are recognisable from their underside too. The
    # fractured soffits stay above the clear, lower walking corridor.
    for sx,sz,sy,ex,ez,ey,width,rise in SPANS:
        length=np.hypot(ex-sx,ez-sz)
        dx,dz=(ex-sx)/length,(ez-sz)/length
        for side in [-1,1]:
            for t in [.18,.27,.36,.62,.73,.82]:
                f=np.clip((t-.135)/.73,0,1)
                y=sy+(ey-sy)*f*f*(3-2*f)+rise*np.sin(f*np.pi)**2
                x0=sx+(ex-sx)*t-side*dz*(width+.03)
                z0=sz+(ez-sz)*t+side*dx*(width+.03)
                bottom=y-1.28-abs(2*t-1)**2.1*5.3
                rock(x0,z0,1.09,.59,bottom-u(.15,.9),y-.66,.85,(0.,0.),np.arctan2(dz,dx),.95,7,.14)
                if u()<.58:
                    rock(x0,z0,.29,.32,bottom-u(.73,1.92),bottom+.71,1.45,(.13,.12),.24,.91,6,.28)
    # The centre island has a split rock crown on its north lip.
    flutes(58.22,53.71,4.48,.76,1.86,4)
    flutes(55.16,53.45,3.18,.65,2.,4)
    data=np.concatenate(pieces)
    data.astype('<f4').tofile(out/'limestone.f32')
    print('rock masses',len(pieces),'triangles',len(data)//3,'floor covered',round(((d<-.38)&blocked).sum()/16,1))
    return blocked,contact
