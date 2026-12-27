"""Translate seven assembly manifests into editable Godot PackedScenes.
Furniture is non-structural. Swap a kit by replacing its instance in the street scene.
"""
import json,math,random
from pathlib import Path
from math import sin,cos,pi
import numpy as np
from scipy.ndimage import distance_transform_edt as edt
src=Path(__file__).resolve().parent
T=src.parents[1]/'地图/风铃渡/双溪镇'
BASE='res://地图/风铃渡/双溪镇/'
cache=src/'中间数据'
plan=json.loads((cache/'layout.json').read_text('utf8'))
def fmt(v):return ', '.join(f'{a:.6g}' for a in v)
def vec(v):return 'Vector3('+fmt(v)+')'
def tr(pos,ang=0,scale=1):
    c,s=cos(ang)*scale,sin(ang)*scale
    return 'Transform3D('+fmt([c,0,s,0,scale,0,-s,0,c]+list(pos))+')'
class Scene:
    def __init__(self):self.ext={};self.nodes=[];self.sub=[]
    def file(self,p,kind='PackedScene'):
        p=p if p.startswith('res://') else BASE+p
        if p not in self.ext:self.ext[p]=(str(len(self.ext)+1),kind)
        return 'ExtResource("'+self.ext[p][0]+'")'
    def node(self,name,parent='.',kind='Node3D',model='',settings=''):
        p='' if not parent else ' parent="'+parent+'"'
        attrs=p+' instance='+self.file(model) if model else ' type="'+kind+'"'+p
        self.nodes.append('[node name="'+name+'"'+attrs+']\n'+settings)
    def save(self,name):
        ext=[f'[ext_resource type="{t}" path="{p}" id="{i}"]' for p,(i,t) in self.ext.items()]
        (T/name).write_text('\n\n'.join(['[gd_scene format=3]','\n'.join(ext)]+self.sub+self.nodes)+'\n','utf8')
houses={}
for path in sorted((T/'房屋').glob('*/装配清单.json')):
    d=path.parent;meta=json.loads(path.read_text('utf8'))
    number=int(d.name[:2]);houses[number]=[d.name,meta]
    sc=Scene()
    script='script = '+sc.file('clock.gd','Script') if number==8 else ''
    sc.node(meta['id'],'',settings=script)
    for name,tag in [('外壳','Outer'),('内壳','Inner')]:
        sc.node(tag,model=(d/(name+'.glb')).relative_to(T).as_posix())
    sc.node('Accessories')
    for p in meta['parts']:
        file=(d/p['file']).resolve().relative_to(T).as_posix()
        more='transform = '+tr(p['position'],p['rotationY'])+'\nmetadata/kit = "'+p['type']+'"\nmetadata/storey = '+str(p['floor'])
        sc.node(p['id'],'Accessories',model=file,settings=more)
    sc.save('房屋/'+d.name+'/装配.tscn')
# All footprints include a 28 cm walking allowance at runtime.
sizes={'书柜':(1.89,.49),'药架':(1.89,.49),'铃架':(1.89,.49),'书桌':(1.64,.8),'餐桌':(1.45,1.95),'织机':(1.68,1.1),'客床':(1.3,2.06),'石窑':(1.92,1.32),'接待柜':(2.27,.83),'调药台':(1.94,.83),'面包案':(2.03,.8),'铁砧':(.92,.81),'花槽':(1.38,.38),'长椅':(2,.55),'行李箱':(1.46,.81),'酒桶':(1.11,1.09),'河灯':(.35,.35),'条篷果摊':(3.07,1.28),'四铃泉':(3.27,3.27),'渡船':(0,0)}
titles=['魔法学舍','观星师寓所','琥珀旅店','林间小屋','露娜家','麦香面包房','裁缝铺','船匠之家','双溪钟楼','四铃泉','白芷药庭','旧桥书局','陶匠小屋','守桥人家','湖岸食堂','渡口寄存处']
kits={
1:[('书柜',-6.72,-3.97),('书柜',-4.69,-3.97),('书柜',-1.43,-3.97),('书柜',1.43,-3.97),('书桌',-6.89,2.9,90),('长椅',-2.42,2.64,90),('长椅',2.42,2.64,-90),('铃架',7.58,-2.8,-90)],
2:[('书桌',-1.36,-1.9),('书柜',-1.99,.19,90),('铃架',-.46,-2.48)],
3:[('接待柜',1.05,-1.48),('铃架',1,-3.38),('书柜',3.29,-3.38),('餐桌',-1.2,-2.29)],
4:[('客床',-1.17,-1.37),('书桌',.93,-1.95),('行李箱',-1.26,1.42)],
5:[('书柜',-1.32,-2.46),('餐桌',-.98,-.48),('花槽',-1.15,2.27)],
6:[('石窑',-3.69,-1.5),('面包案',-1.32,-1.37),('面包案',2.01,-.29),('酒桶',3.93,-1.48),('行李箱',-3.73,1.15),('书柜',1.88,-1.91)],
7:[('织机',-1.08,-1.32),('书桌',.89,-1.99),('行李箱',-1.22,1.24)],
8:[('铁砧',1.71,-1.18),('书桌',3.61,-1.63,90),('行李箱',2.99,4.35),('酒桶',1.72,3.47),('书柜',.36,-2.54)],
9:[('铃架',-1.71,-2.47),('书桌',1.79,-2.06),('长椅',-2.46,.29,90)],
11:[('药架',-3.6,-2.84),('药架',-1.52,-2.84),('调药台',2.12,-1.79),('花槽',4.53,-1.27,90),('书桌',3.19,2.13),('药架',4.61,4.23,-90),('花槽',2.5,5.14)],
12:[('书柜',-.98,-3.38),('书柜',1.08,-3.38),('书柜',3.14,-3.38),('接待柜',1.21,-1.29),('书桌',-1.07,-1.71)],
13:[('石窑',-1,-1.44),('调药台',1.44,-.84,90),('酒桶',-1.19,1.26)],
14:[('书柜',-1.39,-2.48),('书桌',-1.88,-.73,90),('行李箱',-1.34,1.52)],
15:[('餐桌',-3.48,-.33),('餐桌',-1.63,-.33),('餐桌',3.47,.08),('接待柜',1.23,-1.42),('酒桶',4.11,-1.68)],
16:[('行李箱',-1.13,-1.58),('酒桶',1.08,-1.66),('书桌',-.82,.32),('行李箱',-1.15,1.66)]}
upstairs={1:[('客床',1.45,1.29),('书桌',-1.56,.92,90)],2:[('客床',.13,-2.16),('客床',2.08,-2.16),('客床',4.02,-2.16),('书桌',3.56,2.55),('书柜',-3.13,3.39)],3:[('客床',1.96,-1.45),('书柜',3.97,-1.16,-90),('书桌',4,2.55,-90)]}
# Small shop pennants. Each pictogram is independent of the building shell.
motifs=[
'M32 14L37 29L53 34L37 39L32 55L27 39L11 34L27 29Z',
'M41 14A21 21 0 1 0 52 48A19 19 0 0 1 41 14Z',
'M13 48V22M51 48V32H14M14 43H51M18 28H28',
'M32 14L17 34H24L12 48H52L40 34H47ZM32 48V56',
'M15 36L32 19L49 36M21 32V51H43V32M29 51V41H35V51',
'M12 44Q11 21 32 21T52 44L48 47H16ZM22 24L26 32M33 22L37 30',
'M15 19H49L43 26V44L49 50H15L21 44V26ZM21 30L43 38M21 39L43 31',
'M14 35Q32 41 50 35L43 47H21ZM30 17V34M35 18L46 30H35Z',
'M32 53V29M32 37Q9 35 15 21Q30 22 32 37M32 43Q52 42 51 29Q38 28 32 43',
'M14 44L19 37Q17 17 32 17T45 37L50 44ZM27 49Q32 57 37 49M32 12V17',
'M27 15H37V27L49 46Q49 51 44 51H20Q15 51 15 46L27 27ZM23 36H41',
'M32 26Q22 19 12 22V48Q23 44 32 51Q41 44 52 48V22Q41 19 32 26V51',
'M24 17H40L37 25Q51 34 42 49H22Q13 34 27 25ZM20 35H44',
'M32 14L48 21V32Q48 45 32 53Q16 45 16 32V21ZM23 30L30 37L41 25',
'M14 31H50Q50 48 32 48T14 31ZM26 51H38M24 24L27 16M35 24L38 16',
'M14 24L32 15L50 24V45L32 54L14 45ZM14 24L32 33L50 24M32 33V54M23 20L41 29']
svg=['<svg xmlns="http://www.w3.org/2000/svg" width="1024" height="96" viewBox="0 0 1024 96">']
for k,d in enumerate(motifs):
    svg.append(f'<g transform="translate({k*64},0)"><path fill="#554f47" d="M1 2h62v6H1z"/><path fill="{["#516c70","#6e7476","#786651","#606b61"][k%4]}" d="M5 7H59V90L32 75L5 90Z"/><path fill="none" stroke="#dfc78d" stroke-width="2" d="M9 10H55V83L32 70L9 83Z"/><path transform="translate(0,5)" d="{d}" stroke="#fff9e5" fill="none" stroke-width="3.5" stroke-linejoin="round" stroke-linecap="round"/><path d="M28 65L32 61L36 65L32 69Z" fill="#dfc78d"/></g>')
(T/'材质/商号.svg').write_text(''.join(svg)+'</svg>','utf8')
sc=Scene();sc.node('Houses','')
all_block=[]
def model(sc,parent,kind,pos,ang=0,scale=1,extra=''):
    sc.node(kind+'_'+str(len(sc.nodes)),parent,model='小品/'+kind+'.glb',settings='transform = '+tr(pos,ang,scale)+extra)
for lot in plan['lots']:
    i=int(lot['id'][1:]) # Keep original house and pennant numbers on both banks.
    kind=lot['building'];name,meta=houses[kind]
    where=lot['id'];x,y,z=lot['anchor']
    sc.node(where,settings='position = '+vec((x,y+.26,z))+'\nmetadata/title = "'+titles[i-1]+'"')
    sc.node('House',where,model='房屋/'+name+'/装配.tscn',settings=('scale = '+vec([lot['scale']]*3)) if 'scale' in lot else '')
    for level,items in enumerate([kits[i],upstairs.get(kind,[])]):
        parent=where+'/Room'+str(level);sc.node('Room'+str(level),where)
        for item in items:
            obj,X,Z=item[:3];a=math.radians(item[3] if len(item)>3 else 0);w,d=sizes[obj]
            if a:w,d=d,w
            model(sc,parent,obj,(X,3.74*level,Z),a,extra='\nmetadata/footprint = Vector2('+fmt([w,d])+')')
    sc.node('Front',where)
    if kind==8:continue  # Carved clock and gilded vanes take the place of a shop sign.
    wins=[p for p in meta['parts'] if p['type']=='Window' and p['floor']==0 and p['rotationY']==0]
    for win in wins:
        X,Y,Z=win['position']
        if kind in [3,7,6] or (len(wins)>1 and (X<0 or i==6)) or (i in [4,7,9,10,13]):
            model(sc,where+'/Front','花槽',(X,Y-.365,Z+.27),0,.94)
    # Sign fastened to the façade, outside the full door swing. The academy has its own stone seal.
    sign={1:(2.206,3.21),2:(.08,4.13),3:(.174,1.96),4:(2.03,2.947),5:(-1.142,2.62),6:(.40,1.31),7:(2.45,4.68)}[kind]
    sc.node('Emblem',where+'/Front','Sprite3D',settings=f'position = {vec((sign[0],2.23 if kind!=2 else 2.32,sign[1]+.18))}\ntexture = {sc.file("材质/商号.svg","Texture2D")}\nhframes = 16\nframe = {i-1}\npixel_size = 0.0102\nalpha_cut = 1\nshaded = true\ndouble_sided = true\ntexture_filter = 2')
sc.save('街区/街坊.tscn')
# Town dressing. Names are the import paths of small reusable Blender models.
street=Scene();street.node('Street','')
street.node('Furnishings')
placed=[]
def place(kind,x,z,y=3,angle=0,scale=1):
    w,d=sizes[kind];a=math.radians(angle);c,s=abs(cos(a)),abs(sin(a))
    span=[(w*c+d*s)*scale,(w*s+d*c)*scale]
    model(street,'Furnishings',kind,(x,y+.012,z),a,scale,'\nmetadata/footprint = Vector2('+fmt(span)+')')
    placed.append((x,z,*span))
plaza=plan['plaza']
fx,fy,fz=plaza['center']
place(plaza['name'],fx,fz,fy,0,plaza['scale'])
street.nodes[-1]+='\nmetadata/landmark = true'
model(street,'Furnishings','泉池环石',(fx,fy+.012,fz),extra='\nmetadata/footprint = Vector2(0, 0)')
for x,z,y,a in [(-38.1,-16.97,4.5,0),(-31.6,-16.9,4.5,0),(-37.95,27.51,1.5,0),(38.26,13.49,3,-11),(24.03,24.55,3,14)]:
    place('条篷果摊',x,z,y,a,.92)
for x,z,y,a in [(3.86,7.54,3,-90),(2.61,17.96,3,0),(-4.98,-7.5,3,90),(-28.46,-11.48,4.5,0),(-37.69,-9.94,4.5,0),(23.02,-20.27,5,0),(33.08,-20.27,5,0),(-34.4,31.35,1.5,180),(-35.71,3.1,3,80),(20.12,6,3,90),(24.16,-5.51,3,0),(43.1,24.7,3,0),(-45.86,22.,3,0)]:
    place('长椅',x,z,y,a)
for q in [(-15.7,7,.5,0),(-35.72,39.1,1.5,-3),(-29,38.5,1.5,0),(-39.96,29.51,1.5,-18),(-30.38,12.13,3,0),(21.02,14,3,0),(32.4,24.89,3,0),(-44.7,8.21,3,0),(5.55,12.8,3,6)]:
    if q[0]!=-15.7:place('行李箱',*q)
for q in [(-27.64,39.51,1.5,0),(-28.75,31.52,1.5,0),(-37.62,29.31,1.5,0),(-28.8,11.97,3,0),(22.41,13.91,3,0),(-39.58,-17.01,4.5,5),(40.39,14.11,3,0),(5.36,14.09,3,11),(-5.45,11.8,3,0)]:place('酒桶',*q)
for q in [(-35.99,41.74,0,7),(-28.45,41.87,0,-5),(-12.29,16.7,0,82),(9.69,4.81,0,-82),(3.25,25.03,0,13)]:place('渡船',*q)
for link in plan['links']:
    if link['kind']!='bridge':continue
    a,y,z=link['start'];b=link['end'][0]
    for X in [a-.68,b+.68]:
        for sg in [-1,1]:
            place('河灯',X,z+sg*(link['width']*.5+.41))
# These lamps stand on dry ground at the edge of the island.
for x,z,y in [(-6.52,7.29,3),(-6.52,12.71,3),(-18.3,6.75,3),(-18.3,13.3,3),(-36.94,-5.75,3),(-31.12,-5.75,3),(24,-18.76,5),(32,-18.76,5),(24.17,-13.36,3),(31.82,-13.36,3),(-35.6,22.41,3),(-28.51,22.41,3),(-34.31,32.18,1.5),(-29.61,32.18,1.5),(-41.12,8.84,3),(-37.02,5.86,3),(-24.07,11.95,3),(-23.88,-9.12,3),(-40.63,-14.02,4.5),(-28.14,-18.9,4.5),(20.5,-2.6,3),(32.53,4.56,3),(41.53,15.3,3),(31.37,24.69,3),(43.23,21.01,3),(-3.6,17.1,3),(4.66,5.5,3),(4.07,-10.8,3)]:place('河灯',x,z,y)
street.save('街区/街具.tscn')
# Real 2.5D cards. Their anchors are chosen from the prepared map, away from doors and steps.
rng=random.Random(169)
H=np.fromfile(cache/'高度.raw','<f4').reshape(1024,1024)
maps=np.fromfile(cache/'街区.raw',np.uint8).reshape(2048,2048,4)
walk=np.fromfile(cache/'walk.bin','<i2').reshape(2,881,1121)[0]*.01
leaves=[];trees=[]
def plant(k,x,z,h,y=None):
    if y is None:y=H[round(z*4)+512,round(x*4)+512]
    leaves.append([k,round(x,3),round(float(y),3),round(z,3),round(h,3),rng.random()<.5])
def near_prop(x,z,r):
    return any(abs(x-X)<w/2+r and abs(z-Z)<d/2+r for X,Z,w,d in placed)
def near_wall(x,z,r):
    for l in plan['lots']:
        X,_,Z=l['anchor']
        for a,b,c,d in l['slabs']:
            if X+a-r<x<X+c+r and Z+b-r<z<Z+d+r+.96:return True
    return False
for j in range(3600):
    x=rng.uniform(-49,49);z=rng.uniform(-37,32)
    h=walk[round(z*10)+440,round(x*10)+560]
    if h<2.8 or abs((h-.03)*2-round((h-.03)*2))>.005:continue
    row=round(z*16)+1024;col=round(x*16)+1024
    if maps[row,col,0]>0 or maps[row,col,2]<205:continue
    if j<1700 and len(trees)<69:
        if near_prop(x,z,1.2) or near_wall(x,z,2.25) or any(math.hypot(x-a,z-b)<4.54 for a,b in trees):continue
        if maps[row-14:row+15,col-14:col+15,0].max()>0:continue
        if -19<x<-12 and 0<z<21:continue
        trees.append((x,z))
        plant(rng.choice(['maple','ginkgo','ginkgo','fir']),x,z,rng.uniform(4.1,6.7))
        for _ in range(4):
            plant(rng.choice(['fern','daisy','briar']),x+rng.uniform(-1,1),z+rng.uniform(-.61,.56),rng.uniform(.34,.76))
    elif j>1700 and not near_prop(x,z,.39) and not near_wall(x,z,.6):
        plant(rng.choice(['fern','daisy','lupine','briar','copse']),x,z,rng.uniform(.41,1.11))
# Backlit groves are confined to the slopes, the lake horizon stays open.
for sg in [-1,1]:
    for n in range(66):
        x=sg*rng.uniform(7.6,64);z=rng.uniform(-55,-38)
        plant(rng.choice(['fir','fir','bentpine','maple']),x,z,rng.uniform(4.2,9),max(-.92,H[round(z*4)+512,round(x*4)+512]-.29))
    for n in range(52):
        x=sg*rng.uniform(51.2,62);z=rng.uniform(-36,30)
        if abs(z-(-7 if sg>0 else 0))>3.67:plant(rng.choice(['fir','bentpine','maple']),x,z,rng.uniform(4.2,8.4))
for a,b in [(-39,34),(-25,34.12),(-19,32.76),(28,31.84),(39.03,32.39),(42.23,33.3),(5,23.7),(-4,23.4),(-8.41,15),(8.61,-14),(16,5.34),(-13.24,18.6)]:
    for j in range(5):
        x=a+rng.uniform(-1.23,1.23);z=b+rng.uniform(-.39,.44)
        if H[round(z*4)+512,round(x*4)+512]<0:plant('reedbed',x,z,rng.uniform(.72,1.31),-.06)
# Keep the original town's authored vegetation stable when placement tests change.
# Use the procedural layout above for new valleys without a frozen set of anchors.
marks=src/'植被定位.json'
if marks.exists():
    leaves=json.loads(marks.read_text('utf8'))
    def replant(r):
        k,x,y,z,h,flip=r
        if abs(x)<7.6 and -21.5<z<12.:
            if near_wall(x,z,.5) or near_prop(x,z,.42):return None
            if maps[round(z*16)+1024,round(x*16)+1024,0]>16:return None
            y=round(float(H[round(z*4)+512,round(x*4)+512]),3)
        return [k,x,y,z,h,flip]
    leaves=[v for r in leaves if (v:=replant(r)) is not None]
# Compact data-only .tres is inspector-editable and requires no export filters.
(T/'街区/植被.tres').write_text('[gd_resource type="Resource" format=3]\n\n[resource]\nmetadata/cards = '+json.dumps(leaves,ensure_ascii=False)+'\n','utf8')
print('House assemblies',len(houses),'lots',len(plan['lots']),'props',len(placed),'trees',len(trees),'cards',len(leaves))