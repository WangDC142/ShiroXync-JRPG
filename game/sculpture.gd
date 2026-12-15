extends "res://game/timber.gd"
## Closed, faceted volumes for furniture anyone can walk around. Measurements
## are metres, and every decorative course shares vertices with its neighbour.
const PATINA=57
const HAMMERED=58
const CUT_STONE=59
const SPLIT_WOOD=60
const LAPPED=61
const BRASS=Color("b99262")
const DARK_BRASS=Color("705040")
const OLD_GOLD=Color("d7b382")
const OILED=Color("44343a")
const FLINT=Color("615764")
const NIGHT_STEEL=Color("3a3644")
const TWILIGHT=Color("52444c")
const LACQUER=Color("563c39")
const TRIM=Color("a37854")
const GLAZE=Color("75bfe2")

func radial(a):
	return Vector3(sin(a),.0,cos(a))

# A section is [altitude, radius, pigment of NEXT course, emissive fraction,
# optional material]. A return down the inside makes a genuinely open lip.
func turned(p,section,sides=10,s=1.,heading=.0,b=Basis.IDENTITY,grain=PATINA):
	for j in range(section.size()-1):
		var f=section[j];var t=section[j+1]
		var dh=t[0]-f[0];var dr=t[1]-f[1]
		if absf(dh)+absf(dr)<.0001:continue
		var glow_level=f[3] if f.size()>3 else .0
		var tile=f[4] if f.size()>4 else grain
		var pitch=TAU*maxf(f[1],t[1])*s/sides
		var step=sqrt(dh*dh+dr*dr)*s
		for i in sides:
			var a=heading+TAU*i/sides
			var u=radial(a);var v=radial(a+TAU/sides)
			var n=b*((u+v).normalized()*dh-Y*dr).normalized()
			var pa=p+b*(Y*f[0]+u*f[1])*s
			var pb=p+b*(Y*f[0]+v*f[1])*s
			var pc=p+b*(Y*t[0]+v*t[1])*s
			var pd=p+b*(Y*t[0]+u*t[1])*s
			var dye=f[2].darkened(.045 if (i+j*3)%7==0 else .0)
			if absf(f[1])<.0001:tri(pa,pc,pd,tile,dye,glow_level,n,Vector2(pitch,step))
			elif absf(t[1])<.0001:tri(pa,pb,pc,tile,dye,glow_level,n,Vector2(pitch,step))
			else:quad(pd,pc,pb,pa,tile,dye,glow_level,Vector2(pitch,step),n,Vector2(i*pitch,-t[0]*s))

func spoke_basis(v):
	var y=v.normalized()
	var x=y.cross(Z if absf(y.z)<.88 else Y).normalized()
	return Basis(x,y,x.cross(y).normalized())

func bar(a,b,r,tip,tile,col,g=.0,facets=7):
	if a.distance_squared_to(b)<.00001:return
	column(a,r,tip,a.distance_to(b),facets,tile,col,g,spoke_basis(b-a),PI/facets)

func stitch(a,b,c,w,col,tile=PATINA,light=.0,count=6,taper=.85):
	var start=a
	for i in range(1,count+1):
		var t=i/float(count)
		var tip=a.lerp(b,t).lerp(b.lerp(c,t),t)
		strut(start,tip,w*lerpf(1.,taper,t),tile,col,light)
		start=tip

func rosette(p,b,width,high,col,glow_level=.0):
	# A small bevelled diamond with four differently lit triangular facets.
	var apex=p+b.z*width*.29
	var ring_points=[p+b.y*high,p+b.x*width,p-b.y*high,p-b.x*width]
	for j in 4:
		var u=ring_points[j];var v=ring_points[(j+1)%4]
		var normal=(v-apex).cross(u-apex).normalized()
		tri(apex,u,v,-1,col.lightened(.18 if j==3 else .0).darkened(.21 if j==1 else .0),glow_level,normal)

func circlet(p,r,w,depth,col,g=.0,sides=12,heading=.0,b=Basis.IDENTITY):
	turned(p,[[.0,r,col,g],[depth,r,col.lightened(.19),g+.045],[depth,r-w,col.darkened(.28),g],[.0,r-w,col.darkened(.32),g],[.0,r]],sides,1.,heading,b)

func touch(p,w,d,strength=.7):
	var ob=ao(p,w,d,strength)
	ob.position.y=p.y+.009
	return ob
