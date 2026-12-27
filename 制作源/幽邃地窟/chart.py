"""Draw a single survey for the full map and the moving minimap."""
import numpy as np
from skimage.measure import find_contours, approximate_polygon
from layout import SPANS, STAIRS

def draw_chart(root,x,z,h,mask,deck,d,pit,arena):
    scale=1008/155.
    def pt(a,b):
        return (a-63.)*scale+504,(b-58.5)*scale+331.2
    def path(field,at):
        strings=[]
        for c in find_contours(field,at):
            if len(c)<11:continue
            points=approximate_polygon(c,1.14)
            strings.append('M'+' L'.join('%.1f %.1f'%pt(xx/4,zz/4) for zz,xx in points)+' Z')
        return ' '.join(strings)
    svg=['<svg xmlns="http://www.w3.org/2000/svg" width="1512" height="994" viewBox="0 0 1008 662.4">',
         '<rect width="1008" height="663" fill="#15242d"/>']
    def shape(field,level,fill,stroke='none',width=0):
        svg.append(f'<path d="{path(field,level)}" fill="{fill}" stroke="{stroke}" stroke-width="{width}" fill-rule="evenodd" stroke-linejoin="round"/>')
    def line(a,b,col,width,dashed=False):
        dash=' stroke-dasharray="3.5 3.5"' if dashed else ''
        svg.append('<path d="M%.1f %.1f L%.1f %.1f" stroke="%s" stroke-width="%.1f" fill="none"%s/>'%(*pt(*a),*pt(*b),col,width,dash))
    for q,col in [(7.5,'#1f333c'),(5.1,'#2a4149'),(3.4,'#3a5154'),(1.72,'#485c59')]:
        shape(d,q,col,'#14282e',1.1)
    shape(pit,0,'#0c1c25','#466169',1.25)
    shape(d,.37,'#54594d','#908363',1.1)
    shape(mask.astype(float),.5,'#78938b','#decfa1',1.6)
    for y,tint in [(-4.1,'#8f9e89'),(-1.,'#acac89'),(2.5,'#c5b282'),(6.85,'#d4bb84'),(10.25,'#e0ca97'),(14.,'#efdbab')]:
        shape((mask&(h>=y)).astype(float),.5,tint)
    shape(mask.astype(float),.5,'none','#e0cc9c',1.3)
    for r in [5.94,8.25]:shape(arena,r,'none','#5d786e',1.22)
    for ax,az,bx,bz,r,n in STAIRS:
        u=np.array([ax,az]);v=np.array([bx,bz]);delta=v-u
        normal=np.array([-delta[1],delta[0]])/np.linalg.norm(delta)*r*.88
        for t in np.linspace(.1,.9,n//3+1):
            c=u+t*delta
            line(c-normal,c+normal,'#635d45',1.38)
    for cx,cz,rx,rz in [(60,96.6,3.1,1.16),(60.18,37.9,3.38,1.32)]:
        for s in [-1,1]:line((cx-rx,cz+s*rz),(cx+rx,cz+s*rz),'#544f3c',1.6,True)
    # Keep the two charts registered to the same terrain. When standing below
    # the bridges the uninterrupted ravine takes priority over the deck fill.
    base=svg.copy()
    for under in [False,True]:
        svg=base.copy()
        for ax,az,ay,bx,bz,by,r,_ in SPANS:
            u=np.array([ax,az]);v=np.array([bx,bz]);delta=v-u
            unit=delta/np.linalg.norm(delta); normal=np.array([-unit[1],unit[0]])
            if under:svg.append('<g opacity=".21">')
            line(u+.7*unit,v-.7*unit,'#253236',2*r*scale+6.2)
            line(u,v,'#f3d495',2*r*scale)
            if under:svg.append('</g>')
            for side in [-1,1]:
                off=normal*side*(r-.38)
                if under:line(u+off,v+off,'#28383a',3.9,True)
                line(u+off,v+off,'#f3d495' if under else '#8f693e',1.8,under)
            for end,sign in [(u,1),(v,-1)]:
                for i in range(2):
                    c=end+unit*sign*(.42+i*.56)
                    line(c-normal*r,c+normal*r,'#84623d',1.65)
        svg.append('</svg>')
        name='hollow_lower.svg' if under else 'hollow.svg'
        (root/'界面/地图图册'/name).write_text('\n'.join(svg),encoding='utf8')
