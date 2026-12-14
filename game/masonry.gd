extends RefCounted
## Frostbell. World units are metres. Geometry, stairs and walk surfaces are
## constructed from the same dimensions. UVs describe local swatch repetitions.
const Carving=preload("res://game/carving.gd")
const Parts=preload("res://game/fixture_parts.gd")
const P=Parts.Part
var carver=Carving.new()
const STAGE=preload("res://shader/snowstone.gdshader")
const VEIL=preload("res://shader/veil.gdshader")
const X=Vector3.RIGHT
const Y=Vector3.UP
const Z=Vector3.BACK
const SNOW=3
const ROAD=2
const SLATE=0
const CHURCH=1
const WOOD=7
const WARM=Color("ffd692")
const LIT=Color("fff5d4")
const BLUE=Color("89c7ff")
const MILK=Color("cbdfed")
const BLACK=Color("0e1623")
const IRON=Color("253344")
const WOOD_DARK=Color("71564b")
const GOLD=Color("d29e65")
const BONE=Color("efd4a3")
const WHITE=Color.WHITE
const BRONZE=Color("a17544")
const MARBLE=Color("a4968d")
const NAVY=Color("14234a")
const ROCK=Color("647695")
const FILES=["lane","hill","nave","snowtrail","frost_ring"]
const TITLES=["钟楼下街","雪阶广场","祈光大教堂","雾松林道","溪谷交锋"]
const SIGN=["LOWER WARD","PILGRIM STEPS","CATHEDRAL OF DAWN","WHISPERING PINES","ICEWATER HOLLOW"]
var root:Node3D
var room:int
var mat:ShaderMaterial
var rng=RandomNumberGenerator.new()
var points=PackedVector3Array()
var normals=PackedVector3Array()
var uv=PackedVector2Array()
var uv2=PackedVector2Array()
var colours=PackedColorArray()
var ids=PackedInt32Array()
var lights=[]
var ground=[]
var blocks=[]
var npcs=[]
var interactive=[]
var sections=[]
var flames=[]
var patches=[]
var triangles=0
var pcs=0
func init_world(index:int):
	room=index
	root=Node3D.new()
	root.name=FILES[index].capitalize()
	rng.seed=68904293+index*91
	mat=ShaderMaterial.new();mat.shader=STAGE
	mat.set_shader_parameter("joinery",Carving.ATLAS)
	mat.set_shader_parameter("village",preload("res://art/snow_palette.png"))
	mat.set_shader_parameter("sanctuary",preload("res://art/chapel_palette.png"))
	mat.set_shader_parameter("pines",preload("res://art/fir.png"))
	mat.set_shader_parameter("details",preload("res://art/offerings.png"))
	mat.set_shader_parameter("winter_brush",preload("res://art/verge.png"))
	mat.set_shader_parameter("stores",preload("res://art/outfitter.png"))
	mat.set_shader_parameter("interior",index==2)
func finish():
	flush("Masonry")
	var ps=PackedVector4Array();var cs=PackedVector4Array()
	ps.resize(40);cs.resize(40)
	for j in mini(lights.size(),40):
		var i=lights[j];var p=i[0];var c=i[1];var reach=i[2]
		ps[j]=Vector4(p.x,p.y,p.z,1./(reach*reach))
		cs[j]=Vector4(c.r,c.g,c.b,i[3])
	mat.set_shader_parameter("pos_lut",ps)
	mat.set_shader_parameter("rgb_lut",cs)
	mat.set_shader_parameter("count",mini(40,lights.size()))
	var sun=DirectionalLight3D.new()
	sun.name="HighLantern" if room==2 else "WinterMoon"
	sun.rotation_degrees=Vector3(-48.,-32.,0.)
	sun.shadow_enabled=true
	sun.shadow_bias=.062
	sun.shadow_normal_bias=.43
	sun.directional_shadow_mode=DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS
	sun.directional_shadow_split_1=.61
	sun.directional_shadow_blend_splits=true
	sun.directional_shadow_max_distance=51.
	sun.shadow_opacity=.83 if room!=2 else .62
	root.add_child(sun);sun.owner=root
	root.set_meta("room",room);root.set_meta("ground",ground);root.set_meta("walls",blocks)
	root.set_meta("npcs",npcs);root.set_meta("prompts",interactive);root.set_meta("shelters",sections)
	root.set_meta("flames",flames);root.set_meta("triangles",triangles);root.set_meta("snowpatches",patches)
	root.set_meta("lights",lights.size())
	return root
func flush(label:String,layer=-1,cast=true):
	if points.is_empty():return null
	var v=[];v.resize(Mesh.ARRAY_MAX)
	v[Mesh.ARRAY_VERTEX]=points;v[Mesh.ARRAY_NORMAL]=normals
	v[Mesh.ARRAY_TEX_UV]=uv;v[Mesh.ARRAY_TEX_UV2]=uv2;v[Mesh.ARRAY_COLOR]=colours
	v[Mesh.ARRAY_INDEX]=ids
	var mesh=ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,v,[],{},0)
	var node=MeshInstance3D.new()
	node.mesh=mesh;node.material_override=mat;node.name=label+str(pcs);pcs+=1
	if not cast:node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	if layer>=0:node.set_meta("lift_roof",layer)
	root.add_child(node);node.owner=root
	triangles+=ids.size()/3
	points=PackedVector3Array();normals=PackedVector3Array()
	uv=PackedVector2Array();uv2=PackedVector2Array();colours=PackedColorArray()
	ids=PackedInt32Array()
	return node
func quad(a,b,c,d,k=-1,tint=WHITE,light=0.,repeat=Vector2.ONE,face_normal=Vector3.ZERO,phase=Vector2.ZERO):
	var j=points.size()
	var n=face_normal if face_normal.length_squared()>.02 else (d-a).cross(b-a).normalized()
	if n.length_squared()<.05:return
	points.append(a);points.append(b);points.append(c);points.append(d)
	for t in 4:normals.append(n);colours.append(tint);uv2.append(Vector2(k,light))
	uv.append(phase);uv.append(phase+Vector2(repeat.x,0.));uv.append(phase+repeat);uv.append(phase+Vector2(0.,repeat.y))
	ids.append_array(PackedInt32Array([j,j+1,j+2,j,j+2,j+3]))
func tri(a,b,c,k=-1,tint=WHITE,g=0.,n=Z,r=Vector2.ONE):
	var j=points.size()
	for pt in [a,b,c]:points.append(pt);normals.append(n);colours.append(tint);uv2.append(Vector2(k,g))
	uv.append(Vector2(r.x*.5,0));uv.append(Vector2(0,r.y));uv.append(r)
	ids.append_array(PackedInt32Array([j,j+1,j+2]))
func box(q,sz,k=-1,c=WHITE,g=0.,basis=Basis.IDENTITY,pitch=0.):
	if pitch<=.0 and k in [0,1,7,20,21,22] and minf(sz.x,minf(sz.y,sz.z))<.24:
		pitch=1.04 if k in [7,22] else 1.31
	var a=basis.x*sz.x*.5;var b=basis.y*sz.y*.5;var d=basis.z*sz.z*.5
	var xy=Vector2(sz.x,sz.y)/pitch if pitch>.0 else Vector2.ONE
	var xz=Vector2(sz.x,sz.z)/pitch if pitch>.0 else Vector2.ONE
	var zy=Vector2(sz.z,sz.y)/pitch if pitch>.0 else Vector2.ONE
	quad(q-a+b+d,q+a+b+d,q+a-b+d,q-a-b+d,k,c,g,xy,basis.z)
	quad(q+a+b-d,q-a+b-d,q-a-b-d,q+a-b-d,k,c,g,xy,-basis.z)
	quad(q-a+b-d,q+a+b-d,q+a+b+d,q-a+b+d,k,c,g,xz,basis.y)
	quad(q-a-b+d,q+a-b+d,q+a-b-d,q-a-b-d,k,c,g,xz,-basis.y)
	quad(q+a+b+d,q+a+b-d,q+a-b-d,q+a-b+d,k,c,g,zy,basis.x)
	quad(q-a+b-d,q-a+b+d,q-a-b+d,q-a-b-d,k,c,g,zy,-basis.x)
func strut(a,b,w,k=-1,c=WHITE,g=0.,d=0.):
	if a.distance_squared_to(b)<.000005:return
	var v=(b-a).normalized()
	var n=v.cross(Y if absf(v.y)<.997 else Z).normalized()
	var up=n.cross(v).normalized()
	box((a+b)*.5,Vector3(a.distance_to(b),w,d if d>0. else w),k,c,g,Basis(v,up,n))
func column(at,r,r2,h,n=8,k=-1,c=WHITE,g=0.,b=Basis.IDENTITY,turn=.3927):
	for i in n:
		var a=turn+float(i)/n*TAU;var z=turn+float(i+1)/n*TAU
		var va=b*Vector3(cos(a),0,sin(a));var vb=b*Vector3(cos(z),0,sin(z))
		var end=at+b.y*h
		var outside=((va+vb).normalized()*h+b.y*(r-r2)).normalized()
		var physical=k in [0,1,3,7,17,18,20,21,22,27]
		var pitch=1.14 if k in [7,21,22,27] else 1.61
		var count=maxf(1.,roundf(TAU*(r+r2)*.5/pitch))
		var tile=Vector2(count/n,h/pitch) if physical else Vector2.ONE
		var offset=Vector2(tile.x*i,at.y/pitch) if physical else Vector2.ZERO
		quad(end+va*r2,end+vb*r2,at+vb*r,at+va*r,k,c,g,tile,outside,offset)
		if r2>.001:_cap(end,va*r2,vb*r2,k,c,g,b,1.,pitch if physical else .0)
		if r>.001:_cap(at,vb*r,va*r,k,c,g,b,-1.,pitch if physical else .0)
func _cap(q,left,right,k,c,g,b,side,pitch):
	if pitch<=.0:
		tri(q,q+left,q+right,k,c,g,b.y*side)
		return
	# World-sized UVs across the entire cap avoid the spokes and radial
	# stripes produced by squeezing one tile into every tiny triangle.
	var base=points.size()
	for delta in [Vector3.ZERO,left,right]:
		points.append(q+delta);normals.append(b.y*side)
		uv.append(Vector2(delta.dot(b.x),delta.dot(b.z))/pitch+Vector2(.423,.61))
		uv2.append(Vector2(k,g));colours.append(c)
	ids.append_array(PackedInt32Array([base,base+1,base+2]))
func ring(q,r,w,c,depth=.08,t=0.,sweep=TAU,n=18,aspect=1.,g=.0):
	var last=q+Vector3(cos(t)*r,sin(t)*r*aspect,0)
	for j in range(1,n+1):
		var a=float(j)/n*sweep+t
		var p=q+Vector3(cos(a)*r,sin(a)*r*aspect,0.)
		strut(last,p,w,-1,c,g,depth)
		last=p
func front(q,w,h,k,c=WHITE,g=0.,basis=Basis.IDENTITY,tiles=Vector2.ONE):
	var a=basis.x*w*.5;var b=basis.y*h*.5
	quad(q-a+b,q+a+b,q+a-b,q-a-b,k,c,g,tiles,basis.z)
# Curved, upright clusters dressing the solid tree, boulder or storefront.
# A profile across the width lets camera turns reveal a side and a foot.
# UV seams share edges. Neighbouring cells never bleed into the silhouette.
const EDGES=[
	Vector4(.006,.061,.971,.965),Vector4(.055,.012,.928,.978),Vector4(.006,.052,.973,.977),
	Vector4(.011,.127,.966,.865),Vector4(.018,.115,.958,.871),Vector4(.006,.179,.991,.834),
	Vector4(.013,.064,.952,.931),Vector4(.011,.049,.975,.927),Vector4(.036,.035,.973,.927),
	Vector4(.011,.271,.981,.726),Vector4(.023,.115,.962,.864),Vector4(.012,.051,.985,.936)]
func winter_detail(q,kind,w,h,mirror=false,yaw=.0,tint=WHITE,bend=.125):
	var b=Basis(Y,yaw)
	var region=EDGES[kind]
	var tint_light=.071 if kind<6 else .133
	var lean=.174 if kind<3 else (.14 if kind!=9 else .03)
	var pieces=4
	for j in pieces:
		var t0=j/float(pieces);var t1=(j+1.)/pieces
		var root0=q+b.x*(t0-.5)*w+b.z*sin(t0*PI)*w*bend
		var root1=q+b.x*(t1-.5)*w+b.z*sin(t1*PI)*w*bend
		var up=(Y-b.z*lean)*h
		var x0=lerpf(region.x,region.z,1.-t0 if mirror else t0)
		var x1=lerpf(region.x,region.z,1.-t1 if mirror else t1)
		var n=(b.z+Y*.346+b.x*(t0+t1-1.)*bend*3.).normalized()
		quad(root0+up,root1+up,root1,root0,43+kind,tint,tint_light,Vector2(x1-x0,region.w-region.y),n,Vector2(x0,region.y))

func fixture(q,id,w,h,depth=.06,b=Basis.IDENTITY,c=WHITE,g=.09,bow=.0,lean=.0,flip=false,clip=Rect2i()):
	carver.add(self,q,id,w,h,depth,b,c,g,bow,lean,flip,clip)
func floor_tile(x0,x1,z0,z1,h,k=2,c=WHITE,pitch=2.,offset=Vector2.ZERO):
	var a=Vector3(x0,h,z0);var b=Vector3(x1,h,z0)
	var d=Vector3(x0,h,z1);var e=Vector3(x1,h,z1)
	quad(a,b,e,d,k,c,0.,Vector2(x1-x0,z1-z0)/pitch,Y,Vector2(x0,z0)/pitch+offset)
func wall(a,b,h,k=0,c=WHITE,pitch=1.46):
	var v=(b-a).normalized()
	var n=v.cross(Y)
	quad(a,b,b-Y*h,a-Y*h,k,c,0.,Vector2(a.distance_to(b)/pitch,h/pitch),n)
func practical(q,c,reach,strength):
	lights.append([q,c,reach,strength])
func effect(q,sz,c,strength,kind=0,angle=0.):
	var ob=MeshInstance3D.new()
	var geometry=PlaneMesh.new() if kind in [0,4] else QuadMesh.new()
	geometry.size=sz
	var m=ShaderMaterial.new()
	m.shader=VEIL;m.render_priority=[-91,-78,-81,-85,-90,-78,-86,-83,-92,-76][kind]
	m.set_shader_parameter("ink",c);m.set_shader_parameter("level",strength)
	m.set_shader_parameter("type_id",kind);m.set_shader_parameter("phase",q.x*4.78+q.z*1.17)
	ob.mesh=geometry;ob.material_override=m
	ob.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	ob.position=q;ob.rotation.y=angle
	ob.name=["Contact","Flame","Lamplight","GroundHaze","Pool","ColdFire","WindowRay","Ember","ValleyLights","Cinders"][kind]+str(pcs);pcs+=1
	root.add_child(ob);ob.owner=root
	return ob
func glow(q,r,c=WARM,power=.35):
	return effect(q,Vector2.ONE*r*2.,c,power,2)
func ao(q,w,d,power=.65):
	return effect(q+Y*.017,Vector2(w,d),Color("0b1122") if room!=2 else Color("130b0d"),power,0)
func mist(q,w,h,s=.28):
	return effect(q,Vector2(w,h),Color("b1cbee"),minf(s*1.19,.76),3)
func light_patch(q,w,d,c,level=.23):
	return effect(q+Y*.014,Vector2(w,d),c,level,4)
func walk(x0,x1,z0,z1,h,low=null):
	ground.append([Rect2(x0,z0,x1-x0,z1-z0),float(h),float(h if low==null else low)])
func block(x0,x1,z0,z1):
	blocks.append(Rect2(x0,z0,x1-x0,z1-z0))
func barrier(q,w,d):
	block(q.x-w*.5,q.x+w*.5,q.z-d*.5,q.z+d*.5)
func person(id,q,sprite,title,h=1.07,flip=false,action=true):
	npcs.append([id,q,sprite,title,h,flip])
	if action:prompt(id,q,title,"talk",1.28)
func prompt(id,q,title,kind="inspect",dist=1.45):
	interactive.append([id,q,title,kind,dist])
func ornament(q,w,h,id,flip=false,tint=WHITE):
	var x=X*w*.5*(-1. if flip else 1.)
	var up=Vector3(0.,.968,-.251)*h
	quad(q-x+up,q+x+up,q+x,q-x,36+id,tint,.15,Vector2.ONE,Vector3(.0,.389,.922))
func paving(x0,x1,z0,z1,h,mat_id=2,pitch=1.54):
	floor_tile(x0,x1,z0,z1,h+.003,mat_id,WHITE,pitch)
func terrace(x0,x1,z0,z1,h,drop=3.,k=2,pitch=1.45,trim=true):
	paving(x0,x1,z0,z1,h,k,pitch)
	var a=Vector3(x0,h,z0);var b=Vector3(x1,h,z0);var c=Vector3(x1,h,z1);var d=Vector3(x0,h,z1)
	for edge in [[d,c],[c,b],[b,a],[a,d]]:
		wall(edge[0],edge[1],drop,0,WHITE,1.35)
		if trim:
			strut(edge[0]-Y*.107,edge[1]-Y*.107,.18,0,MILK,0.,.13)
			strut(edge[0]-Y*.019,edge[1]-Y*.019,.065,SNOW,WHITE,0.,.155)
func snow_wall(a,b,drop=3.,balustrade=true):
	wall(a,b,drop,0,MILK,1.31)
	strut(a-Y*.117,b-Y*.117,.19,1,WHITE,.0,.15)
	strut(a-Y*.042,b-Y*.042,.09,SNOW,WHITE,.0,.22)
	if balustrade:fence(a,b)
func kerb(a,b,width=.15,height=.07,k=0,step=.28):
	var count=maxi(1,roundi(a.distance_to(b)/step))
	for i in count:
		var x=a.lerp(b,float(i)/count)
		var y=a.lerp(b,float(i+1)/count)
		var c=Color("aabfd4").lerp(Color("b4c6d1"),rng.randf())
		strut(x,y.lerp(x,.052),height,0,c.lerp(ROCK,.19),.0,width)
func stairs(x0,x1,back,fore,top,bottom,n=11,border=.18,kind=0,hand=false,usable=true):
	var riser=(top-bottom)/n
	var width=x1-x0
	for j in n:
		var y=lerpf(top,bottom,float(j)/n)
		var z=lerpf(back,fore,float(j)/n)
		var zn=lerpf(back,fore,float(j+1)/n)
		var a=Vector3(x0,y,z);var b=Vector3(x1,y,z)
		var c=Vector3(x1,y,zn);var d=Vector3(x0,y,zn)
		var pattern=1 if kind==0 else 17
		quad(a,b,c,d,pattern,MILK if kind==0 else WHITE,0.,Vector2(width/1.53,absf(zn-z)/1.53),Y,Vector2(0,float(j)*.24))
		quad(d,c,c-Y*riser,d-Y*riser,kind,WHITE,0.,Vector2(width/1.27,.21),Z,Vector2(.17*j,.25))
		if kind==0:
			strut(d+Y*.002,c+Y*.002,.033,-1,Color("849abd"),.05,.048)
			for k in range(3):
				var q=d.lerp(c,rng.randf_range(.09,.91))
				var w=rng.randf_range(.09,.33)
				box(q+Y*.013-Z*.055,Vector3(w,.029,.114),SNOW,MILK)
		elif kind==17:strut(d,c,.026,-1,BONE,.14,.056)
		for x in [x0,x1]:
			var a0=Vector3(x,y,z);var b0=Vector3(x,y,zn)
			wall(a0,b0,y-bottom+.013,kind,WHITE,1.)
	for side in [0,1]:
		if border<=.001:break
		var x=x0 if side==0 else x1
		var a=Vector3(x,top,back)
		var b=Vector3(x,bottom,fore)
		strut(a+Y*.04,b+Y*.04,border*1.04,-1,ROCK,0.,border*1.13)
		strut(a+Y*border*.66,b+Y*border*.66,.082,SNOW if kind==0 else 17,WHITE,0.,border*1.16)
		if hand:
			for q in [a,b]:
				box(q+Y*.405,Vector3(.26,.81,.26),kind)
				box(q+Y*.81,Vector3(.32,.098,.32),SNOW if kind==0 else 17)
			strut(a+Y*.67,b+Y*.67,.093,-1,IRON if kind==0 else BRONZE)
			strut(a+Y*.716,b+Y*.716,.042,-1,MILK if kind==0 else GOLD)
	if usable:walk(x0+.111,x1-.111,back-.044,fore+.044,top,bottom)
func fence(a,b,h=.87,winter=true):
	# A railing bay is split at the masonry pier. Adjacent bays share a cap,
	# but the scrolls, snow crust and visible surfaces span the true slope.
	var run=b-a
	var length=run.length()
	if length<.04:return
	if run.x<0.:
		var swap=a;a=b;b=swap;run=-run
	var side=run.normalized()
	var face=side.cross(Y).normalized()
	var orient=Basis(side,Y,face)
	var count=maxi(1,roundi(length/(h*2.09)))
	var bay=length/count
	var pier=minf(h*.304,bay*.315)
	var span=h*1.131
	var dye=Color("dadfe9") if winter else Color("f3c48e")
	for j in count+1:
		var q=a.lerp(b,j/float(count))
		if winter:
			var alt=posmod(j+roundi(a.x*3.+a.z),2)
			var pic=Rect2i(0 if alt==0 else 71,0,12,42)
			fixture(q-Y*.024,P.FENCE,pier,span,.16,orient,dye,.085,.023,.0,false,pic)
		else:
			fixture(q-Y*.024,P.PILASTER,pier*.754,span,.135,orient,dye,.119,.021)
		if j==count:break
		var middle=a.lerp(b,(j+.5)/count)-Y*.026
		var seed=posmod(j+roundi(a.z*.7),2)
		var gate=Rect2i(12,0,59,42) if winter else Rect2i(12,0,59,35)
		var width=bay-pier+.031
		fixture(middle,P.FENCE,width,span*(1. if winter else .937),.047,orient,dye,.052,.0,.0,seed==1,gate)
		var sill=.026 if winter else .084
		strut(q+Y*sill,q+side*bay+Y*sill,.088,1 if winter else 22,Color("abb5c6") if winter else Color("ceaa8f"),.0,.126)
