extends RefCounted
## Set construction in centimetres. Survey points describe the navigation plane,
## not texture coordinates. The environment uses local material samples only.
const Lens=preload("res://scripts/field/lens.gd")
const Atlas=preload("res://scripts/field/atlas.gd")
const WALL=preload("res://shaders/district.gdshader")
const SOLID=preload("res://shaders/module.gdshader")
const VOLUME=preload("res://shaders/volumetric.gdshader")
const FX=preload("res://shaders/set_fx.gdshader")
const BLOOM=preload("res://shaders/field_glow.gdshader")
const TILES=preload("res://art/field/materials/alloy.png")
const CM=.01
const X=Vector3.RIGHT
const Y=Vector3.UP
const Z=Vector3.BACK
const W=Color.WHITE
const STEEL=0
const PATINA=1
const WOOD=2
const BRASS=3
const STONE=4
const ROOF=5
const LINEN=6
const PAPER=7
const FAN=8
const LAMP=9
const CRT=10
const GRATE=11
const PAVER=12
const BRICK=13
const ENAMEL=14
const STRIPE=15
const COAL=Color("212938")
const INK=Color("141b27")
const IRON=Color("556072")
const EDGE=Color("a3a5a6")
const COPPER=Color("c79964")
const GOLD=Color("f4c591")
const WARM=Color("ffdf9d")
const PORCELAIN=Color("ecf1e8")
const ICE=Color("90e6e4")
const BLUE=Color("7ecbeb")
const PINK=Color("fac3c9")
const RED=Color("d68166")
const DARKWOOD=Color("563329")
const BLACK=Color("0b101a")
var atlas
var lens
var root:Node3D
var district
var bounds
const SURFACES=preload("res://art/kits/pavements.png")
const SHOP=preload("res://art/kits/shopfit.png")
const FOG=[Color("799bbe"),Color("636e9a"),Color("506884"),Color("7fa198"),Color("666e81"),Color("69699b"),Color("7b6963"),Color("7b9ec4"),Color("626d84"),Color("89696a")]
const ROAD=[0,1,6,3,4,5,6,7,2,8]
var deck=0
var wall_kind=17
var repeat_pitch=2.3
var lighting=[]
var mat_solid:ShaderMaterial
var mat_grade:ShaderMaterial
var mat_holo:ShaderMaterial
var colours={}
var rng=RandomNumberGenerator.new()
var cnt=0
var vc=PackedVector3Array()
var ns=PackedVector3Array()
var uv=PackedVector2Array()
var uv2=PackedVector2Array()
var colour=PackedColorArray()
var ids=PackedInt32Array()

func bind(data):
	atlas=data
	district=data.area
	lens=Lens.new(atlas)
	bounds=atlas.bounds
	root=Node3D.new()
	root.name=Atlas.FILES[district].capitalize().replace(" ","")+"Set"
	root.set_meta("district",district)
	rng.seed=202613073+district*197
	deck=ROAD[district]
	wall_kind=[14,17,20,17,17,14,16,15,18,18][district]
	repeat_pitch=[2.03,1.81,2.2,1.86,2.43,2.33,2.02,2.08,2.37,1.92][district]
	root.set_meta("air",FOG[district])
	mat_solid=ShaderMaterial.new()
	mat_solid.shader=SOLID
	mat_solid.set_shader_parameter("tiles",TILES)
	mat_solid.set_shader_parameter("leaves",preload("res://art/field/materials/growth.png"))
	mat_solid.set_shader_parameter("frontages",SHOP)
	mat_grade=ShaderMaterial.new()
	mat_grade.shader=WALL
	mat_grade.set_shader_parameter("paving",SURFACES)
	mat_grade.set_shader_parameter("facades",SHOP)
	for mat in [mat_solid,mat_grade]:
		mat.set_shader_parameter("district",district)
		mat.set_shader_parameter("air",FOG[district])
		mat.set_shader_parameter("warmth",[.73,.48,.57,.47,.40,.51,.82,.20,.72,.88][district])
	mat_holo=ShaderMaterial.new()
	mat_holo.shader=VOLUME
	mat_holo.render_priority=-104
func prop(key,at,scale_value=1.,yaw=0.,anim=[],cast=true):
	var mesh=load("res://art/kits/"+key+".res")
	assert(mesh,"Missing district prop "+key)
	var node=attach(mesh,mat_solid,"Kit_"+key,cast)
	node.position=at*CM
	node.rotation.y=yaw
	node.scale=scale_value if scale_value is Vector3 else Vector3.ONE*scale_value
	if not anim.is_empty():node.set_meta("action",anim)
	cnt+=int(mesh.get_meta("tris",0))
	return node
func pool(at,clr,radius=320.,intensity=1.):
	lighting.append([at*CM,clr,radius*CM,intensity])
func light_map():
	var positions=PackedVector4Array();var powers=PackedVector4Array()
	positions.resize(24);powers.resize(24)
	var n=mini(24,lighting.size())
	for j in n:
		var row=lighting[j]
		var a=row[0];var c=row[1]
		positions[j]=Vector4(a.x,a.y,a.z,1./(row[2]*row[2]))
		powers[j]=Vector4(c.r,c.g,c.b,row[3])
	for mat in [mat_grade,mat_solid]:
		mat.set_shader_parameter("light_pos",positions)
		mat.set_shader_parameter("light_color",powers)
		mat.set_shader_parameter("light_count",n)
	root.set_meta("lights",n)
func attach(model,material,label,cast=true):
	var ob=MeshInstance3D.new()
	ob.name=label
	ob.mesh=model
	ob.material_override=material
	ob.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_DOUBLE_SIDED if cast else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(ob,true);ob.owner=root
	return ob
func draw_part(label,mat=null,origin=Vector3.ZERO,anim=[],cast=true):
	if vc.is_empty():return null
	var arr=[]
	arr.resize(Mesh.ARRAY_MAX)
	for j in vc.size():vc[j]=(vc[j]-origin)*CM
	arr[Mesh.ARRAY_VERTEX]=vc;arr[Mesh.ARRAY_NORMAL]=ns
	arr[Mesh.ARRAY_TEX_UV]=uv;arr[Mesh.ARRAY_TEX_UV2]=uv2
	arr[Mesh.ARRAY_COLOR]=colour;arr[Mesh.ARRAY_INDEX]=ids
	var mesh=ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arr,[],{},0)
	var material=mat if mat!=null else mat_solid
	var ob=attach(mesh,material,label,cast and (material.shader==SOLID or material.shader==WALL))
	ob.position=origin*CM
	if not anim.is_empty():ob.set_meta("action",anim)
	cnt+=ids.size()/3
	vc=PackedVector3Array();ns=PackedVector3Array()
	uv=PackedVector2Array();uv2=PackedVector2Array()
	colour=PackedColorArray();ids=PackedInt32Array()
	return ob
func p(x,y,h=0.):
	return lens.ray(Vector2(x,y),h)
func floor_at(x,y,up=0.):
	return lens.foot(Vector2(x,y))+Y*up
func vertical(x,y,foot,h=0.):
	return p(x,y,lens.facade(y,foot,h))
func _face(a,b,c,d,tile=-1,tint=W,glow=0.,normal=Vector3.ZERO,st=Rect2(0,0,1,1)):
	var idx=vc.size()
	var n=normal if normal.length_squared()>.1 else (b-a).cross(d-a).normalized()
	if n.length_squared()<.01:n=Y
	vc.append(a);vc.append(b);vc.append(c);vc.append(d)
	uv.append(st.position);uv.append(Vector2(st.end.x,st.position.y));uv.append(st.end);uv.append(Vector2(st.position.x,st.end.y))
	for j in 4:
		ns.append(n);uv2.append(Vector2(tile,glow));colour.append(tint)
	ids.append(idx);ids.append(idx+1);ids.append(idx+2)
	ids.append(idx);ids.append(idx+2);ids.append(idx+3)
func _tri(a,b,c,tile=-1,tint=W,glow=0.,normal=Vector3.ZERO):
	var idx=vc.size()
	var n=normal if normal.length_squared()>.1 else (b-a).cross(c-a).normalized()
	if n.length_squared()<.01:n=Y
	vc.append(a);vc.append(b);vc.append(c)
	uv.append(Vector2(.5,0));uv.append(Vector2(0,1));uv.append(Vector2(1,1))
	for j in 3:
		ns.append(n);uv2.append(Vector2(tile,glow));colour.append(tint)
	ids.append(idx);ids.append(idx+1);ids.append(idx+2)
# Each polygon is surveyed in the plan; use physical material scale, independent
# of focal length or camera placement. Riser and top keep different materials.
func project(q,_legacy=Rect2(),tint=W):
	var verts=[]
	for v in q:verts.append(p(v.x,v.y,v.z))
	var normal=(verts[1]-verts[0]).cross(verts[-1]-verts[0]).normalized()
	if normal.length_squared()<.5:return
	if (absf(normal.y)>.49 and normal.y<0.) or (absf(normal.y)<=.49 and normal.z<0.):normal=-normal
	var vertical_surface=absf(normal.y)<.58
	var tile=wall_kind if vertical_surface else deck
	var idx=vc.size()
	for vertex in verts:
		var st=Vector2(vertex.x,vertex.z)*(.01/repeat_pitch)
		if vertical_surface:
			st=Vector2(vertex.x if absf(normal.z)>absf(normal.x) else vertex.z,-vertex.y)/Vector2(164.,142.)
		vc.append(vertex);uv.append(st);uv2.append(Vector2(tile,0.))
		ns.append(normal);colour.append(tint)
	for k in range(1,verts.size()-1):ids.append_array(PackedInt32Array([idx,idx+k,idx+k+1]))
func course(x0,x1,y0,y1,far_h=0.,near_h=0.,uvmap=Rect2()):
	project([Vector3(x0,y0,far_h),Vector3(x1,y0,far_h),Vector3(x1,y1,near_h),Vector3(x0,y1,near_h)],uvmap)
func ribbon(rows,uvmap=Rect2()):
	for j in range(1,rows.size()):
		var a=rows[j-1];var b=rows[j]
		project([Vector3(a[0],a[2],a[3]),Vector3(a[1],a[2],a[3]),Vector3(b[1],b[2],b[3]),Vector3(b[0],b[2],b[3])],uvmap)
func wall(x0,x1,top,base,alt=0.):
	course(x0,x1,top,base,lens.facade(top,base,alt),alt)
func mapped_front(x0,x1,y0,y1,base,alt=0.):
	course(x0,x1,y0,y1,lens.facade(y0,base,alt),lens.facade(y1,base,alt))
func patch_rect(x0,x1,back,front,height,level=0.):
	var line=lens.axis(p((x0+x1)*.5,front,level)+Y*height).y
	course(x0,x1,back,line,height+level,height+level)
	course(x0,x1,line,front,height+level,level)
func relief(poly,base,level=0.,max_h=350.):
	var pts=atlas._poly(poly)
	var indices=Geometry2D.triangulate_polygon(pts)
	var heights=[]
	for v in pts:heights.append(clampf(lens.facade(v.y,base,level),level,max_h))
	for j in range(0,indices.size(),3):
		var tri=[]
		for k in range(3):
			var ix=indices[j+k]
			tri.append(Vector3(pts[ix].x,pts[ix].y,heights[ix]))
		project(tri)
func steps(x0,x1,top,bottom,height,count,spread=0.,base=0.):
	# Each step has a horizontal tread and a separate vertical riser.
	var from=Vector2((x0+x1)*.5,top)
	var to=Vector2(from.x,bottom)
	var a=lens.ray(from,height+base)
	var b=lens.ray(to,base)
	for j in count:
		var f=float(j)/count;var g=float(j+1)/count
		var near=b.lerp(a,1.-g)
		var far=a.lerp(b,f)
		var corner=Vector3(far.x,far.y,near.z)
		var xf=lerpf(0.,spread,f);var xn=lerpf(0.,spread,g)
		var y0=lens.axis(far).y;var y1=lens.axis(corner).y;var y2=lens.axis(near).y
		ribbon([[x0-xf,x1+xf,y0,far.y],[x0-xn,x1+xn,y1,far.y],[x0-xn,x1+xn,y2,near.y]])
func box(at,size,tile=-1,tint=W,glow=0.,orientation=Basis.IDENTITY):
	var a=orientation.x*size.x*.5;var b=orientation.y*size.y*.5;var c=orientation.z*size.z*.5
	_face(at-a+b+c,at+a+b+c,at+a-b+c,at-a-b+c,tile,tint,glow,orientation.z)
	_face(at+a+b-c,at-a+b-c,at-a-b-c,at+a-b-c,tile,tint,glow,-orientation.z)
	_face(at-a+b-c,at+a+b-c,at+a+b+c,at-a+b+c,tile,tint,glow,orientation.y)
	_face(at-a-b+c,at+a-b+c,at+a-b-c,at-a-b-c,tile,tint,glow,-orientation.y)
	_face(at+a+b+c,at+a+b-c,at+a-b-c,at+a-b+c,tile,tint,glow,orientation.x)
	_face(at-a+b-c,at-a+b+c,at-a-b+c,at-a-b-c,tile,tint,glow,-orientation.x)
func beam(a,b,r,tile=-1,tint=W,glow=0.,deep=-1.):
	var v=b-a
	if v.length_squared()<.002:return
	var xx=v.normalized()
	var zz=xx.cross(Y if absf(xx.y)<.975 else Z).normalized()
	var yy=zz.cross(xx).normalized()
	box((a+b)*.5,Vector3(v.length(),r,deep if deep>0 else r),tile,tint,glow,Basis(xx,yy,zz))
func lathe(at,r0,r1,height,n=12,tile=-1,tint=W,glow=0.,squash=1.,off=0.,axis=Basis.IDENTITY):
	for j in n:
		var a=TAU*float(j)/n+off;var b=TAU*float(j+1)/n+off
		var va=axis*Vector3(cos(a),0.,sin(a)*squash)
		var vb=axis*Vector3(cos(b),0.,sin(b)*squash)
		var top=at+axis.y*height
		var v0=at+va*r0;var v1=at+vb*r0;var v2=top+vb*r1;var v3=top+va*r1
		var nrm=((va+vb).normalized()*height+axis.y*(r0-r1)).normalized()
		_face(v3,v2,v1,v0,tile,tint,glow,nrm)
		if r1>.001:_tri(top,v3,v2,tile,tint,glow,axis.y)
		if r0>.001:_tri(at,v1,v0,tile,tint,glow,-axis.y)
func hoop(at,r,thick,tint,glow=0.,n=40,squash=1.,start=0.,sweep=TAU,axis=Basis.IDENTITY):
	var prev=at+axis*Vector3(cos(start)*r,0,sin(start)*r*squash)
	for j in range(1,n+1):
		var a=start+float(j)/n*sweep
		var point=at+axis*Vector3(cos(a)*r,0,sin(a)*r*squash)
		beam(prev,point,thick,-1,tint,glow)
		prev=point
func wire(a,b,sag,r,tint=INK,n=18):
	var pre=a
	for j in range(1,n+1):
		var t=float(j)/n
		var pos=a.lerp(b,t)-Y*(4.*sag*t*(1.-t))
		beam(pre,pos,r,-1,tint)
		pre=pos
func fx(at,size,tint,alpha,mode=0,flat=false,seed=0.):
	var geometry=PlaneMesh.new() if flat else QuadMesh.new()
	geometry.size=size*CM
	var mat=ShaderMaterial.new()
	mat.shader=FX;mat.render_priority=-114 if mode==0 else -103
	mat.set_shader_parameter("tint",tint)
	mat.set_shader_parameter("strength",alpha)
	mat.set_shader_parameter("mode",mode)
	mat.set_shader_parameter("seed",seed)
	var node=attach(geometry,mat,["FootShadow","Steam","Illumination","Ripples"][mode],false)
	node.position=at*CM
	if not flat:node.rotation.x=-Lens.ANGLE
	return node
func contact(at,w,d,strength=.6):
	return fx(at+Y*.83,Vector2(w,d),Color("090f1a"),strength,0,true)
func glow(at,r,tint=WARM,strength=.27):
	var q=QuadMesh.new();q.size=Vector2.ONE*r*CM*2.
	var mat=ShaderMaterial.new()
	mat.shader=BLOOM;mat.render_priority=-102
	mat.set_shader_parameter("amount",strength)
	mat.set_shader_parameter("tint",tint)
	var ob=attach(q,mat,"Practical",false)
	ob.position=at*CM;ob.rotation.x=-Lens.ANGLE
	return ob
func stage_light():
	var key=DirectionalLight3D.new()
	key.name="DistrictKey"
	key.rotation_degrees=Vector3(-53.,-29. if district in [0,1,3,5,9] else 35.,0.)
	key.shadow_enabled=true
	key.light_energy=1.
	key.shadow_bias=.10
	key.shadow_normal_bias=.55
	key.shadow_opacity=.89
	key.directional_shadow_mode=DirectionalLight3D.SHADOW_ORTHOGONAL
	key.directional_shadow_max_distance=53.
	root.add_child(key);key.owner=root


func polygon_zone(points,alt):
	var q=atlas._poly(points)
	var tris=Geometry2D.triangulate_polygon(q)
	assert(not tris.is_empty(),"Invalid footprint")
	for i in range(0,tris.size(),3):
		var vs=[]
		for j in 3:
			var pt=q[tris[i+j]]
			var h=alt.call(pt) if alt is Callable else alt
			vs.append(Vector3(pt.x,pt.y,h))
		project(vs)
func tile_patch(x0,x1,y0,y1,fn,columns=30,rows=24):
	# Sample a height function on a regular plan grid. UVs stay fixed in world space.
	var prev=[]
	for j in range(0,rows+1):
		var band=[]
		var y=lerpf(float(y0),float(y1),float(j)/rows)
		for i in range(0,columns+1):
			var x=lerpf(float(x0),float(x1),float(i)/columns)
			var pt=Vector2(x,y)
			var h=fn.call(pt)
			band.append(Vector3(x,y,h))
			if i and j:project([prev[i-1],prev[i],band[i],band[i-1]])
		prev=band
func barrel_inlay(q,r,d,h,tile,segments=18):
	for i in segments:
		var a=PI*i/segments;var b=PI*(i+1)/segments
		var right=q+Vector3(r*cos(a),0,d*sin(a))
		var left=q+Vector3(r*cos(b),0,d*sin(b))
		_face(left+Y*h,right+Y*h,right,left,tile,W,.19,(left+right-2.*q).normalized(),Rect2(1.-(i+1.)/segments,0,1./segments,1.))
func facade_panel(q,w,h,tile,turn=0.,tilt=0.,tint=W,light=.14):
	var b=Basis(Y,turn)*Basis(X,tilt)
	var dx=b.x*w*.5;var dy=b.y*h*.5
	_face(q+dy-dx,q+dy+dx,q-dy+dx,q-dy-dx,tile,tint,light,b.z)
