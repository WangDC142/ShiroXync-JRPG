extends "res://game/parish.gd"
## All scenery is built in world units, with local pixel swatches. The outdoor
## terrain, landmarks and arena share this kit, including the animated water.
const STREAM=preload("res://shader/watercourse.gdshader")
const LARCH=Color("7d706f")
const NEEDLE=Color("254355")
const JADE=Color("82e5ec")
const ANTLER=Color("8f928d")
const RIBBON=Color("d15144")
const BRICK=Color("8394a9")
const HEIGHT=2.316
const CRAG=4.417
const CURRENT=-2.172
const TAINT=Color("5c7391")
const SAND=Color("bf936b")
const PATH=40
const GRANITE=41

func trail_path(waypoints,width=2.8,tone=WHITE):
	# A hand traced spline with world-locked stones. The unprinted fringe
	# blends into the deep snow, independent of the direction of the path.
	var ribbon=[]
	for index in range(waypoints.size()-1):
		var start=waypoints[index];var end=waypoints[index+1]
		var a=waypoints[maxi(index-1,0)];var b=waypoints[mini(index+2,waypoints.size()-1)]
		var steps=maxi(2,roundi(start.distance_to(end)/.68))
		for j in steps:ribbon.append(start.cubic_interpolate(end,a,b,float(j)/steps))
	ribbon.append(waypoints[-1])
	if room==3:
		var paths=root.get_meta("tracks",[])
		paths.append([PackedVector3Array(ribbon),width]);root.set_meta("tracks",paths)
	var previous_a;var previous_b
	for i in ribbon.size():
		var p=ribbon[i]+Y*.019
		var axis=(ribbon[mini(i+1,ribbon.size()-1)]-ribbon[maxi(0,i-1)]).normalized()
		var side=axis.cross(Y).normalized()
		var w=width*(.49+.047*sin(i*1.253)+.021*cos(i*.66))
		var left=p-side*w;var right=p+side*w
		if i>0:quad(previous_a,previous_b,right,left,PATH,tone,.0,Vector2.ONE,Y)
		previous_a=left;previous_b=right
		for k in 2:
			var q=p+side*(w*(.68+rng.randf()*.69)*(-1 if k==0 else 1))+axis*rng.randf_range(-.25,.25)
			var sz=rng.randf_range(.037,.14)
			var c=Color("8493a1").lerp(Color("bcc6cd"),rng.randf())
			if i%3!=k:box(q,Vector3(sz*1.3,sz*.31,sz*.87),-1,c,.0,Basis(Y,rng.randf_range(.0,PI)))
			else:dust(q,.224,4)

func track(row,y=.0,width=2.85,offset=.0):
	var p=[]
	for a in row:p.append(Vector3(a[0],y+offset,a[1]))
	trail_path(p,width)

func crag(p,rx,rz,h,shade=WHITE,n=8):
	# Dressed faceted basalt under a broken cap of snow, irregular in plan and
	# elevation. The upper profile is narrower than the foot of the outcrop.
	var lo=[];var hi=[];var rim=[];var waist=[]
	var phase=rng.randf()*.641
	for j in n:
		var u=TAU*float(j)/n+phase
		var v=Vector3(signf(cos(u))*pow(absf(cos(u)),.718)*rx,.0,signf(sin(u))*pow(absf(sin(u)),.718)*rz)
		var a=p+v*rng.randf_range(.83,1.081)
		var b=p+v*rng.randf_range(.709,.946)+Y*h*rng.randf_range(.75,1.036)
		var shoulder=.73+.13*sin(phase+j*4.35)
		var foot=a-Y*.141
		var hinge=foot.lerp(b,.41+.12*cos(phase+j*2.21))
		hinge+=v*(.077+.093*sin(phase+j*2.651))
		var taper=(b-p)*Vector3(1.,.0,1.)
		b-=taper*(1.-shoulder)*clampf(1.32-h*.175,.26,1.)
		b.y+=minf(h,2.7)*.092*sin(j*1.3+phase)
		lo.append(foot);waist.append(hinge);hi.append(b);rim.append(b+Y*minf(.151,h*.226)+v*.046)
	var top=p+Y*(h*1.062+.061)
	for j in n:
		var k=(j+1)%n
		var norm=(hi[k]-hi[j]).cross(hi[j]-lo[j]).normalized()
		if norm.dot(lo[j]-p)<.0:norm=-norm
		var bevel=(hi[k]-hi[j]).cross(hi[j]-waist[j]).normalized()
		if bevel.dot(norm)<.0:bevel=-bevel
		quad(hi[j],hi[k],waist[k],waist[j],GRANITE,shade,.0,Vector2.ONE,bevel)
		quad(waist[j],waist[k],lo[k],lo[j],GRANITE,shade.darkened(.126),.0,Vector2.ONE,norm)
		quad(rim[j],rim[k],hi[k]-Y*.04,hi[j]-Y*.04,3,MILK,.0,Vector2(.37,.2),norm)
		tri(top,rim[j],rim[k],3,Color("cbd9e4"),.0,Y,Vector2(.4,.4))
		if n>=8 and h>1.56 and j%3==0:
			var q=hi[j].lerp(hi[k],.611)
			icicle(q+norm*.048,.51+rng.randf()*.678)

	# The rigid rock supplies the volume. Smaller projections run around it
	# and conceal the regular polygon seam where it meets the powder.
	if h>.34 and h<1.63 and p.y>-.55 and rx>.39:
		var choose=posmod(roundi(p.x*6.81+p.z*5.34),7)
		var at=p+Vector3((choose%2-.5)*rx*.64,.012,rz*.697)
		if choose in [0,1,4,5]:
			winter_detail(at,3,rx*1.57,minf(rx*1.33,h*.93+.201),choose==1,.19*sin(p.x),Color("b2c2cf"),.165)
		else:
			winter_detail(at,4,rx*1.37,rx*.89,choose%2==1,.21*cos(p.z),Color("b8c2ca"),.14)
		ao(p,rx*2.94,rz*2.749,.521)

func icicle(tip,length=.73):
	var r=minf(.113,length*.105)*rng.randf_range(.71,1.139)
	var b=tip-Y*length
	var dir=Vector3(rng.randf_range(-.04,.04),0.,rng.randf_range(-.04,.04))
	for k in 5:
		var u=Vector3(cos(k*TAU/5),.0,sin(k*TAU/5))
		var v=Vector3(cos((k+1)*TAU/5),.0,sin((k+1)*TAU/5))
		tri(b+dir,tip+u*r,tip+v*r,42,Color("d3e9ff") if k%2==0 else ICE,.132,(u+v).normalized())

func pine_group(p,scale=1.,slant=1.):
	var count=3 if scale>1. else 2
	for j in count:
		var off=Vector3((j-1)*1.29*slant,0.,-.618*(j%2))*scale
		var root_at=p+off
		var h=[3.82,5.666,3.106][j]*scale
		fir(root_at,h,rng.randi_range(0,3),.098+.108*(j%2))
		drift(root_at,.723*scale,.617*scale,.472*scale)
		if j==0:berry(root_at+X*.51*scale+Z*.22,.64*scale)
		if j==1:crag(root_at-X*.55*scale+Z*.18,.522*scale,.356*scale,.46*scale)

func bare(p,h=3.7,snowcap=true):
	# Keep the original random stream for the neighbouring terrain. The new
	# trunk, flared roots and frost-covered crown share an authored footprint.
	for i in 24:rng.randf()
	var kind=posmod(roundi(p.x*11.+p.z*4.+h*7.),3)
	if room==3:
		if absf(p.x-11.291)<.2:kind=1
		elif absf(p.x-18.337)<.2:kind=0
		elif absf(p.x+7.071)<.2:kind=2
		elif p.z< -13.:kind=0
	var flip=p.x<.0
	var width=[1.04,.798,1.016][kind]*h
	var center=p-X*(.224 if kind==2 else (.043 if kind==0 else .0))*width*(-1. if flip else 1.)
	var bark=Color("8e8581") if kind==1 else Color("564541")
	var yaw=.124*sin(p.z*1.22+p.x)
	var root_at=p+Z*.037
	if kind!=1:
		column(root_at,h*.059,h*.034,h*.31,7,7,bark)
		for j in 6:
			var v=Vector3(cos(j*TAU/6.),0.,sin(j*TAU/6.))
			strut(root_at+Y*h*.116,root_at+v*h*.145+Y*.023,h*.037,7,bark)
	winter_detail(center+Z*.06-Y*.044,kind,width,h,flip,yaw,Color("c1ccdc") if snowcap else Color("99999b"),.052)
	winter_detail(p+X*.34+Z*.19-Y*.021,4,.359*h,.207*h,not flip,-yaw,Color("a9acbb"))
	ao(p,h*.51,h*.274,.738)

func berry(p,s=1.,blue=false):
	var wood=Color("71545b")
	for j in range(6):
		var a=float(j)*TAU/6.
		var d=Vector3(cos(a),0.,sin(a))
		var q=p+(d*rng.randf_range(.14,.333)+Y*rng.randf_range(.26,.542))*s
		var mid=p.lerp(q,.61)+Y*.024
		strut(p,mid,.03*s,-1,wood)
		strut(mid,q,.017*s,-1,wood)
		for u in range(3):
			var c=q+(d*(.019*u)+X*(u-1)*.038+Y*(u%2)*.035)*s
			box(c,Vector3(.05,.054,.046)*s,-1,JADE if blue else Color("e16a55"),.84 if blue else .337)
		box(q+Y*.065*s,Vector3(.109,.027,.058)*s,3)
		var other=d.rotated(Y,1.418)
		strut(mid-Y*.058*s,q+other*.139*s-Y*.116*s,.046*s,-1,NEEDLE,.0,.059*s)
	if blue:glow(p+Y*.32*s,s*.87,JADE,.218)

func sedge(p,s=1.,dark=false):
	for j in range(7):
		var a=TAU*j/7.+rng.randf()*.21
		var v=Vector3(cos(a),0.,sin(a))
		var root_at=p+v*rng.randf_range(.013,.07)*s
		var tip=root_at+(Y*rng.randf_range(.094,.293)+v*rng.randf_range(.057,.163))*s
		var c=Color("485a65").lerp(Color("99abb2"),rng.randf())
		if dark:c=c.darkened(.34)
		tri(tip,root_at-X*.022*s,root_at+X*.023*s,-1,c,.04,Vector3(.0,.67,.742))
		if j%3==0:box(tip,Vector3(.061,.026,.053)*s,3)

func drift_line(a,b,h=1.,count=12):
	for j in count:
		var q=a.lerp(b,(j+rng.randf()*.78)/count)
		var s=h*rng.randf_range(.52,1.16)
		drift(q,.99*s,1.016*s,s*rng.randf_range(.247,.63))
		if j%3==0:berry(q+Vector3(.36,.0,.36)*s,s*.76)
		elif j%3==1:crag(q+X*.469*s,.46*s,.57*s,.563*s)
		for k in 2:sedge(q+Vector3(rng.randf()*.467,.0,rng.randf()*.57),s*1.2)

func wild_edge(a,b,amount,h=3.9,shading=.24):
	for j in amount:
		var q=a.lerp(b,(j+rng.randf_range(.0,.73))/amount)+Vector3(rng.randf_range(-.42,.42),0.,rng.randf_range(-.438,.438))
		var size=rng.randf_range(.71,1.29)
		fir(q,h*size,rng.randi_range(0,3),clampf(shading+rng.randf_range(-.087,.138),.0,.66))
		if j%3!=1:crag(q+Z*.343,.94*size,.788*size,.87*size)
		else:drift(q,.87,.78,.579)
		if j%4==0:bare(q+X*.676+Z*.393,h*.778)

func log_stack(p,s=1.):
	for j in 2:
		var pos=p+Vector3((j-.5)*.757,.0,j*.124)*s
		fixture(pos,P.LOGS,1.096*s,.903*s,.114*s,Basis(Y,(.5-j)*.227),Color("c7c1bf"),.065,.072*s,.278*s,false)
	ao(p,2.63*s,1.365*s,.76)
	if p.x>0.:
		winter_detail(p+Z*.383*s-X*.123,5,2.16*s,1.051*s,true,.022,Color("cfd3ce"))
	else:
		winter_detail(p+Z*.471*s-X*.601,4,1.023*s,.653*s,false,.011,Color("c2cfcc"))

func woven_rope(a,b,sag=.38,width=.04,kind=-1,colour=WOOD_DARK,lights_on=false):
	var n=maxi(5,roundi(a.distance_to(b)*2.66))
	var prev=a
	for i in range(1,n+1):
		var f=float(i)/n
		var tip=a.lerp(b,f)-Y*sag*4.*f*(1.-f)
		strut(prev,tip,width,kind,colour)
		if lights_on and i%3==1:
			var light=tip-Y*.118
			strut(tip,light,.018,-1,IRON)
			# Old festoon sockets and a warm core, with a cold rim above.
			fixture(light-Y*.064,P.LAMP,.121,.216,0.,Basis.IDENTITY,WHITE,.127)
			glow(light+Z*.026,.51,WARM,.401)
		prev=tip

func guiding_light(q,height=1.78,s=.86,hot=true,light=true,hang=0):
	var tone=Color("ffbb70") if hot else Color("89d9f3")
	var h=(height+.171)*s
	var w=clampf(height*.44+.175,.933,1.33)*s
	var mirror=q.x>3. if hang==0 else hang<0
	var dir=-1. if mirror else 1.
	# The post is at 32% and the lantern at 81% in the carved panel.
	var foot=q+X*w*.173*dir
	fixture(foot-Y*.027,P.POST,w,h,.095*s,Basis.IDENTITY,Color("e2dee0"),.1 if hot else -.16,.043*s,.034*s,mirror)
	var lamp=q+Vector3(w*.479*dir,h*.661,.127*s)
	glow(lamp,1.51*s,tone,.281)
	glow(lamp,.67*s,tone,.476)
	if light:practical(lamp,tone,3.67*s,1.721)
	ao(q,.974,.654,.734)
	drift(q-X*.156,.33,.339,.166)
func waymark(p,right=1):
	fingerpost(p,right,true,0 if p.x< -16. else 2)
	var offset=Vector3(-.311*right,.011,.037)
	winter_detail(p+offset,4,.581,.446,p.x>.0,.143,Color("d1cdce"))

const IVORY_LOCAL=Color("ffe6af")


func river_plane(q,w,d,falls=false,reach=5.6,tone=.0):
	var node=MeshInstance3D.new()
	var geo=QuadMesh.new() if falls else PlaneMesh.new()
	geo.size=Vector2(w,d)
	node.mesh=geo
	node.position=q
	node.material_override=ShaderMaterial.new()
	var m=node.material_override
	m.shader=STREAM
	m.set_shader_parameter("cascade",falls)
	m.set_shader_parameter("channel",reach)
	m.set_shader_parameter("level",tone)
	m.set_shader_parameter("origin",q.x)
	node.name="Waterfall" if falls else "Meltwater"
	node.set_meta("current",true)
	node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(node,true);node.owner=root
	return node

func waterfall(q,w,h):
	# Rock ledges and columns of moving meltwater break up the rectangular
	# waterfall. The lower lip is lost in the spray at the foot.
	var lip=q+Y*h
	crag(q-Z*1.823,w*.778,1.597,h*.993,Color("94a7be"),11)
	river_plane(q+Y*(h*.486)-Z*.273,w*.989,h*1.039,true,.0,-.11)
	for i in 11:
		var a=q+X*(i-5)*w*.089+Z*rng.randf_range(-.17,.06)
		var high=h*rng.randf_range(.857,1.008)
		var width=w*rng.randf_range(.077,.169)
		var ob=river_plane(a+Y*(high*.469),width,high*1.079,true,0.,rng.randf_range(-.181,.152))
		ob.rotation.x=rng.randf_range(-.067,-.019)
		ob.rotation.z=rng.randf_range(-.014,.012)
		var b=a+Y*high
		if i%4==0:crag(b-Y*.446-Z*.418,.574,.774,.46,Color("b6c9d9"))
		for j in rng.randi_range(2,4):
			icicle(b+Vector3(rng.randf_range(-.248,.248),.0,.186),rng.randf_range(.231,1.926))
		if i%2==0:
			mist(a+Y*.331+Z*.781,2.96,1.372,.307)
			glow(a+Y*.411+Z*.332,1.356,ICE,.053)
		for j in 4:
			var btm=a+Vector3(rng.randf_range(-.349,.349),rng.randf_range(.041,.174),rng.randf_range(.0,.981))
			box(btm,Vector3(rng.randf_range(.171,.653),.033,rng.randf_range(.09,.316)),42,Color("e7f3ff"),.391)
	for side in [-1,1]:
		for j in 4:
			var p=q+X*side*(w*.527+j*.226)+Z*(.64*j-.34)
			crag(p,1.29,1.069,h*(1.041-.121*j),Color("9cabc2"))
			if j<=2:fir(p+Y*h*(.93-.11*j),4.61+.674*j,j%4,.282)
	# Split the stream around two outcrops. Shorter, forward falls begin at
	# the rock lips. This also hides the straight lower edge of the back flow.
	var saved=rng.state
	for row in [[-.446,.641,.183,.98],[.396,.396,.247,1.22],[.168,.312,.118,.92],[-.226,.226,.162,1.17],[.321,.129,.176,1.368],[-.393,.11,.104,1.162]]:
		var pos=q+Vector3(row[0]*w,-.258,row[3]*.593)
		var r=w*row[2]
		var top=h*row[1]+.273
		crag(pos,r,row[3],top,Color("91a4bd"),9)
		var rim=pos+Vector3(.076,top*.887,row[3]*.788)
		for side in [-1,1]:
			var ledge=rim+X*side*r*.42-Y*rng.randf_range(.094,.558)
			crag(ledge-Y*.498,.561,.29,.556,Color("96a9c4"),7)
			for j in 3:icicle(ledge+Vector3(-.289+j*.21,.054,.153),.16+rng.randf()*.533)
		if row[1]>.19:
			var down=top*.715
			var tongue=rim+Vector3(-signf(row[0])*.526*r,-down*.52,.23)
			var fall=river_plane(tongue,r*.651,down,true,.0,-.121)
			fall.rotation.x=-.092
			mist(tongue+Y*down*.43,1.687,.747,.208)
			mist(tongue-Y*down*.49+Z*.421,2.123,1.13,.267)
	for j in range(7):
		var a=q+Vector3(-2.86+j*.91,-.179,1.341+sin(1.61*j)*.55)
		crag(a,.42+.219*sin(j+1.),.602,.35+.261*absf(cos(j*4.12)),Color("9bb1c0"),6)
	rng.state=saved
	mist(lip+Y*.17,7.86,2.853,.244)
	mist(q+Y*.698+Z*1.34,w*1.292,2.037,.356)
	flush("Falls")

func shelf_ice(q,w,d,thick=.25):
	var verts=[]
	for j in 8:
		var a=j*TAU/8.
		var v=Vector3(cos(a)*w,0.,sin(a)*d)
		verts.append(q+v*rng.randf_range(.813,1.12)+Y*rng.randf_range(.0,.035))
	for j in 8:
		var a=verts[j];var b=verts[(j+1)%8]
		wall(a,b,thick,42,Color("b2dcf2"),1.)
		tri(q+Y*.023,a,b,3,Color("cbe1ef"),.0,Y,Vector2(w*.5,d*.5))
		if j%2==1:strut(a-Y*.019,b-Y*.013,.034,-1,Color("c2e6f9"),.35)
		if j%3==1:icicle(a-Y*.03,thick*rng.randf_range(.43,.974))

# Lashings cast their own silhouette. Both sides of the bridge are tied
# to these posts, including the loops below the deck at the water's edge.
func bollard(q,direction,side):
	var bark=Color("967569")
	var hemp=Color("d5ac78")
	var dark=Color("4f3934")
	var bend=Basis(Z,-direction*.024)
	var base=q-Y*1.133
	var top=base+bend.y*3.17
	column(base,.176,.137,3.17,9,62,bark,.021,bend)
	var saved=rng.state
	drift(top-Y*.024,.203,.181,.103)
	rng.state=saved
	for h in [.071,.767,1.669]:
		var origin=base+bend.y*(1.133+h)
		var r=.186-h*.016
		column(origin-Y*.031,r+.009,r+.007,.165,9,-1,dark)
		for i in 3:
			var tilt=Basis(Z,.08*sin(i*1.91+side)+direction*.031)
			column(origin+Y*(i*.043-.016),r+.017,r+.019,.034,9,63,hemp if i!=1 else Color("be8d6b"),.05,tilt)
		var knot=origin+Z*(r+.006)+Y*.048
		strut(knot-Vector3(.072,.09,0.),knot+Vector3(.062,.1,0.),.043,63,Color("ae805e"),.05)
		strut(knot+Vector3(-.066,.073,.01),knot+Vector3(.058,-.082,.01),.049,63,hemp,.03)
		if h>1.:
			var end=knot+Vector3(direction*.037,-.258,.031)
			strut(knot+X*.061*direction,end,.027,63,hemp)
			strut(end,end-X*.051*direction-Y*.071,.031,63,hemp)
			strut(end,end+X*.019*direction-Y*.082,.024,63,hemp)
	strut(q+Y*1.36,q+X*direction*1.18-Y*.151,.116,62,Color("80635d"))
	for i in 4:
		var start=q+X*(.089*direction+.058*sin(3.1*i))+Z*(.132-.009*i)+Y*(1.91-i*.031)
		strut(start,start-Y*(.064+.107*absf(sin(i+.1))),.029,3,MILK)
func hanging_bridge(z,y,half=6.15,depth=2.61):
	var down=.668
	var n=36
	var w=half*2./n
	var prev
	for j in range(n+1):
		var t=float(j)/n
		var p=Vector3(lerpf(-half,half,t),y-down*4.*t*(1.-t),z)
		if j>0:
			var mid=(prev+p)*.5
			var b=Basis(Z,atan2(p.y-prev.y,w))
			var wood_tone=Color("b7a191").lerp(Color("f4dfc5"),.43+.41*sin(j*1.935))
			box(mid-Y*.063,Vector3(w-.013,.146,depth+rng.randf_range(-.019,.097)),7,wood_tone,.042,b,.78)
			for side in [-1,1]:
				var edge=Z*side
				var a=prev+edge*depth*.446
				var c=p+edge*depth*.446
				if j%7!=0:
					var lip=mid+edge*(depth*.5-rng.randf_range(.073,.187))+Y*.037
					var cover=rng.randf_range(.156,.433)
					var weight=.667+.41*sin(j*.751+2.41*side)+.07*cos(j*4.42)
					# Short windblown tongues leave the edge of each plank in
					# view. Recess the outer fringe where last night's ice broke.
					for k in 5:
						var t0=(k-2)*.2
						var a0=cover*weight*(.813+.28*cos(k*1.908+j*4.123))
						if a0<.083:continue
						var depth0=maxf(.053,a0)
						var high=(.034+.029*weight)*(.779+.22*sin(j*1.09+k*2.18))
						var crust=lip+b.x*t0*w+edge*(.068-.29*depth0+.04*sin(k+side+j*3.))-.014*Y
						box(crust,Vector3(w*.204,high,depth0),3,MILK,.0,b,.96)
					if j%3==1:
						var saved=rng.state
						drift(lip+edge*.028-Y*.017,.262,.143,.087,Color("c4d7e4"))
						rng.state=saved
				strut(a-Y*.142,c-Y*.142,.113,62,WOOD_DARK)
				var sag0=.062*float((j-1)%3!=0)
				var sag1=.062*float(j%3!=0)
				var upper0=a+Y*(.785-sag0*.313)
				var upper1=c+Y*(.785-sag1*.313)
				strut(upper0,upper1,.068,63,Color("c3aa8b"))
				strut(a+Y*(.337-sag0),c+Y*(.337-sag1),.044,63,Color("937666"))
				if sin(j*.94+side*1.71)>.07:
					var onset=upper0.lerp(upper1,.064+.154*absf(sin(j*11.2)))
					strut(onset+Y*.036,upper1+Y*.036,.026,3,MILK,.063,.046)
				var tpin=mid+edge*(depth*.367)+Y*.023
				box(tpin,Vector3(.041,.032,.052),-1,IRON)
				if j%3==0 or j==1:
					var splay=X*.036*sin(j*1.348+side)
					strut(c-Y*.126,c+Y*.869+splay,.087,62,Color("9c7c6b"))
					for h in [.318,.771]:
						var v=c+Y*h+splay*h
						box(v,Vector3(.119,.131,.126),-1,Color("55453e"))
						for k in [-1,1]:
							box(v+Y*k*.032,Vector3(.126,.041,.135),63,Color("cda179"),.054,Basis(Z,k*.117))
						strut(v+Vector3(-.051,-.064,.069),v+Vector3(.045,.066,.067),.037,63,Color("d8be97"))
					box(c+Y*.877+splay,Vector3(.117,.045,.12),3,MILK)
				if j%3==1 and side==1:icicle(a+edge*.144-Y*.086,rng.randf_range(.241,.687))
			ground.append([Rect2(prev.x-.004,z-depth*.391,w+.008,depth*.782),prev.y+.023,p.y+.023,true])
		prev=p
	for x in [-half,half]:
		for side in [-1,1]:
			var q=Vector3(x,y,z+side*depth*.469)
			bollard(q,signf(x),side)
			if side<0:guiding_light(q+X*signf(x)*.618,2.617,1.,false,true,signf(x))
	woven_rope(Vector3(-half,y+1.747,z-depth*.474),Vector3(half,y+1.747,z-depth*.474),1.063,.038,63,Color("7d675c"),true)
	flush("SuspensionWalk")

func stone_bridge(z,y,half=6.08,depth=3.38):
	var surface=Vector3(.0,y,z)
	box(surface-Y*.269,Vector3(half*2.,.539,depth),0,Color("afbccc"),.0,Basis.IDENTITY,1.36)
	floor_tile(-half,half,z-depth*.5,z+depth*.5,y+.004,2,Color("d2dae3"),1.52)
	walk(-half-.068,half+.068,z-depth*.405,z+depth*.405,y+.026)
	var rise=1.382
	for side in [-1,1]:
		var front_z=z+side*depth*.5
		for u in [-1,1]:
			var p=Vector3(u*(half-.262),y,front_z)
			column(p-Y*4.379,.524,.431,4.404,8,0)
			column(p,.342,.295,.638,8,0,Color("e1d9d1"))
			column(p+Y*.619,.39,.396,.116,8,1)
			column(p+Y*.74,.388,.34,.087,8,3)
			torchiere(p+Y*.829,.613,true)
		for i in range(24):
			var t=i/24.;var t1=(i+1)/24.
			var a=Vector3(lerpf(-half,half,t),y,front_z)
			var b=Vector3(lerpf(-half,half,t1),y,front_z)
			var h=(1.-sin(PI*t))*rise+.661
			var k=(1.-sin(PI*t1))*rise+.661
			var arch_a=a-Y*h;var arch_b=b-Y*k
			quad(a-Y*.398,b-Y*.398,arch_b,arch_a,0,Color("929cb2"),.0,Vector2(.416,.638),Z*side)
			strut(arch_a,arch_b.lerp(arch_a,.024),.247,1,Color("c7cbd9"),.0,.268)
			if side>0:quad(arch_a,arch_b,arch_b-Z*depth,arch_a-Z*depth,1,Color("7788a2"),.0,Vector2(.4,1.19),-Y)
			if i%3==1:icicle(arch_a+Z*side*.113-Y*.072,rng.randf_range(.241,.939))
			var middle=(a+b)*.5
			box(middle+Y*.124,Vector3(.496,.281,.273),0,BRICK)
			box(middle+Y*.278,Vector3(.497,.065,.296),3)
			if i%4==1:
				var saved=rng.state
				drift(middle+Y*.291,.361,.168,.092,Color("bbc8d6"))
				rng.state=saved
		# Low cast-iron tracery leaves the arch and river in view. A keystone
		# ties the two halves where the crest of the lower arch meets the road.
		var ledge=Vector3(0.,y+.261,front_z)
		fence(ledge-X*(half-.549),ledge+X*(half-.549),.458)
		if side>0:
			fixture(Vector3(0.,y-.934,front_z+.119),P.RELAY,.658,.769,.087,Basis.IDENTITY,Color("9bacc7"),.081,.023,.0,false,Rect2i(16,68,25,23))
		for j in 7:dust(Vector3(rng.randf_range(-5.49,5.41),y+.012,front_z-side*.271),.51,11)
	flush("IcewaterViaduct")

# The spokes, rims and mill buckets all share the beams' local wood swatch.
# Each curved course is a closed annulus built from sawn, mitred segments.
# The end grain and the inside of both rims remain visible on an oblique view.
func _felloe(radius,width,depth,z0,segments,tile,tint,seam=.0,start=.0):
	var half=depth*.5
	var step=TAU/segments
	for j in segments:
		var a=start+j*step+seam*.5
		var b=start+(j+1)*step-seam*.5
		var outer=radius+width*.5;var inner=radius-width*.5
		var v=Vector3(cos(a),sin(a),.0);var w=Vector3(cos(b),sin(b),.0)
		var normal=(v+w).normalized()
		var back=Z*(z0-half);var face=Z*(z0+half)
		var grain=Vector2(radius*(b-a),width)/1.04
		var phase=Vector2(j*.491,.173*(j%5))
		var col=tint.darkened(.034*(j%3)) if tile==WOOD else tint
		quad(face+v*outer,face+w*outer,face+w*inner,face+v*inner,tile,col,.0,grain,Z,phase)
		quad(back+w*outer,back+v*outer,back+v*inner,back+w*inner,tile,col,.0,grain,-Z,phase)
		var edge=Vector2(grain.x,depth/1.04)
		quad(face+w*outer,face+v*outer,back+v*outer,back+w*outer,tile,col,.0,edge,normal,phase)
		quad(face+v*inner,face+w*inner,back+w*inner,back+v*inner,tile,col.darkened(.19),.0,edge,-normal,phase)
		if seam>.0:
			quad(face+v*inner,face+v*outer,back+v*outer,back+v*inner,tile,col.darkened(.33),.0,Vector2(width,depth),v.cross(Z))
			quad(face+w*outer,face+w*inner,back+w*inner,back+w*outer,tile,col.darkened(.33),.0,Vector2(width,depth),Z.cross(w))

func millwheel(q,r=2.111):
	flush("MillSupport")
	var oak=Color("d1ced0")
	var old=Color("969aa6")
	var steel=Color("445263")
	var edge=Color("778499")
	var axis=Basis(X,PI*.5)
	# Two hollow timber rims and two rings of mortised spokes.
	for side in [-1.,1.]:
		var z=side*.293
		var tone=oak if side>0. else old
		_felloe(r*.848,.238,.164,z,32,WOOD,tone,.0028)
		_felloe(r*.854,.054,.028,z+side*.092,32,-1,steel)
		_felloe(r*.786,.035,.126,z,32,WOOD,old)
		for j in 8:
			var b=Basis(Z,TAU*j/8.)
			var p=Z*z+b.x*r*.473
			box(p,Vector3(r*.757,.159,.124),WOOD,tone,.0,b,1.04)
			# Fitted shoulders and iron shoes at the mortises.
			box(p+b.x*r*.257,Vector3(.276,.214,.143),WOOD,tone,.0,b,1.04)
			box(p+b.x*r*.283,Vector3(.057,.223,.151),-1,steel,.0,b)
			var plate=Z*(z+side*.108)+b.x*r*.842
			box(plate,Vector3(.213,.134,.031),-1,steel,.0,b)
			for d in [-1.,1.]:
				var pin=plate+b.x*.064*d+Z*.019*side
				box(pin,Vector3(.036,.036,.027),-1,edge,.0,b)
	# Broad sloping paddle boards span the gap. The slots expose the windows
	# and running water. Nothing painted on the wheel turns into a dark halo.
	for j in 16:
		var b=Basis(Z,TAU*j/16.+PI/16.)
		var plane=b*Basis(Z,-.153)
		var at=b.x*r*.879
		box(at,Vector3(.485,.092,.804),WOOD,oak,.0,plane,1.04)
		box(at+plane.x*.225,Vector3(.049,.119,.854),WOOD,Color("c1c1c9"),.0,plane,1.04)
		box(at-plane.x*.195+plane.y*.128,Vector3(.072,.216,.591),WOOD,old,.0,plane,.96)
		for s in [-1.,1.]:
			box(at+plane.x*.114+Z*.376*s,Vector3(.189,.101,.038),-1,steel,.0,plane)
	column(-Z*1.134,.172,.172,1.952,12,WOOD,oak,.0,axis)
	column(-Z*.438,.411,.411,.876,12,WOOD,oak,.0,axis)
	for s in [-1.,1.]:
		_felloe(.365,.084,.066,s*.432,16,-1,steel)
	_felloe(.237,.105,.086,.467,12,WOOD,oak)
	_felloe(.166,.069,.239,.607,12,-1,steel)
	column(Z*.691,.133,.108,.073,8,-1,edge,.0,axis)
	column(Z*.762,.064,.064,.023,8,-1,IRON,.0,axis)
	var wheel=flush("TurningWheel")
	wheel.position=q
	wheel.set_meta("wheel",true)
	# Only the bearing frame catches snow. It stays fixed to the stone sill.
	for k in [-1,1]:
		var foot=q+Vector3(1.039*k,-r*1.155,.732)
		strut(q+Vector3(.084*k,-.126,.627),foot,.161,WOOD,old)
		box(foot,Vector3(.462,.831,.521),0)
		box(foot+Y*.429,Vector3(.512,.071,.543),SNOW,Color("c1ccd8"))
	box(q+Vector3(.0,-.202,.633),Vector3(.891,.135,.214),WOOD,oak)
	for s in [-1.,1.]:
		box(q+Vector3(.333*s,-.203,.633),Vector3(.063,.148,.229),-1,steel)
		box(q+Vector3(.334*s,-.119,.638),Vector3(.212,.029,.224),SNOW,Color("adbdd2"))
	mist(q-Y*(r-.11)+Z*.274,4.15,2.56,.562)
