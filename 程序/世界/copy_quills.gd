extends Node3D
## Twin nibs trace the two open pages. Each model pivots at its writing point.
var pens=[]
var rests=[]
var tones={}
func line_part(parent,a,b,r1,r2,color):
	var mesh=CylinderMesh.new()
	mesh.radial_segments=7
	mesh.height=a.distance_to(b)
	mesh.top_radius=r2
	mesh.bottom_radius=r1
	var node=MeshInstance3D.new()
	node.mesh=mesh
	node.position=(a+b)*.5
	node.quaternion=Quaternion(Vector3.UP,(b-a).normalized())
	var mat=StandardMaterial3D.new()
	mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color=Color(color)
	tones[mat]=mat.albedo_color
	node.material_override=mat
	node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(node)
	return node

func metal_nib(parent):
	# Each tine meets the local origin. The folded shoulders enter the ferrule.
	var m=ImmediateMesh.new()
	var mat=StandardMaterial3D.new()
	mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.cull_mode=BaseMaterial3D.CULL_DISABLED
	mat.vertex_color_use_as_albedo=true
	tones[mat]=Color.WHITE
	m.surface_begin(Mesh.PRIMITIVE_TRIANGLES,mat)
	# Height, half-width, ridge depth, slit half-width.
	var sections=[
		Vector4.ZERO,Vector4(.011,.0038,.003,.00055),
		Vector4(.037,.014,.009,.00085),Vector4(.046,.019,.011,.0039),
		Vector4(.051,.021,.012,.0044),Vector4(.056,.022,.013,.0007),
		Vector4(.064,.021,.014,0.),Vector4(.084,.016,.016,0.)]
	for side in [-1.,1.]:
		var last=[]
		for section in sections:
			var h=section.x
			var w=side*section.y
			var ridge=section.z
			var row=[Vector3(0,h,ridge*.89),Vector3(side*section.w,h,ridge),
				Vector3(w*.62,h,ridge*.71),Vector3(w,h,-ridge*.08),Vector3(w*.79,h,-ridge*.49)]
			if not last.is_empty():
				var shades=["37271e","ba813b","e0b76b","76502f"] if side<0 else ["37271e","e1b966","a46a32","634123"]
				for j in 4:
					for v in [last[j],row[j],row[j+1],last[j],row[j+1],last[j+1]]:
						var c=Color(shades[j]).darkened(.48*(1.-smoothstep(.003,.023,v.y)))
						m.surface_set_color(c)
						m.surface_add_vertex(v)
			last=row
	# A rolled socket in the same mesh, with a narrow turned lip at the shoulder.
	var profile=[Vector2(.078,.023),Vector2(.083,.024),Vector2(.089,.022),Vector2(.186,.017),Vector2(.192,.012)]
	for k in 10:
		var a=TAU*k/10.
		var b=TAU*(k+1)/10.
		var l=Vector3(cos(a),0.,sin(a))
		var r=Vector3(cos(b),0.,sin(b))
		for j in 4:
			var lo=profile[j]
			var hi=profile[j+1]
			var shade=Color("bc8346").lerp(Color("efd099"),.81*pow(maxf(0.,sin(a+.44)),8.))
			shade=shade.darkened(.35*maxf(0.,cos(a)))
			if j==0:shade=shade.darkened(.27)
			if j==1:shade=shade.lightened(.24)
			for v in [l*lo.y+Vector3.UP*lo.x,r*lo.y+Vector3.UP*lo.x,r*hi.y+Vector3.UP*hi.x,
					l*lo.y+Vector3.UP*lo.x,r*hi.y+Vector3.UP*hi.x,l*hi.y+Vector3.UP*hi.x]:
				m.surface_set_color(shade)
				m.surface_add_vertex(v)
	m.surface_end()
	var nib=MeshInstance3D.new()
	nib.mesh=m
	nib.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(nib)

func plume(n,side):
	var m=ImmediateMesh.new()
	var mat=StandardMaterial3D.new()
	mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.cull_mode=BaseMaterial3D.CULL_DISABLED
	mat.vertex_color_use_as_albedo=true
	tones[mat]=Color.WHITE
	m.surface_begin(Mesh.PRIMITIVE_TRIANGLES,mat)
	for s in [-1.,1.]:
		for k in 11:
			var a=k/11.
			var b=(k+1)/11.
			var notch=.49 if k==3 or k==7 else 1.
			var foot=Vector3(.109*a*a,.193+a*.444,0.)
			var tip=Vector3(.109*b*b,.193+b*.444,0.)
			var l=foot+Vector3(s*.094*pow(sin(PI*a),.68),.082*sin(PI*a),-.019)
			var r=tip+Vector3(s*.094*pow(maxf(0.,sin(PI*b)),.68)*notch,.082*sin(PI*b),-.019)
			for v in [foot,l,r,foot,r,tip]:
				var c=Color("f2d697" if s<0 else "b58d5b") if side==0 else Color("8ed8e9" if s<0 else "407fa1")
				m.surface_set_color(c.lightened(a*.26) if v==foot or v==tip else c.darkened(.09*(k%2)))
				m.surface_add_vertex(v)
	m.surface_end()
	var vane=MeshInstance3D.new()
	vane.mesh=m
	vane.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	n.add_child(vane)

func build():
	for i in 2:
		var pivot=Node3D.new()
		add_child(pivot)
		var p=Vector3(-.268+.536*i,0.,0.)
		pivot.position=p
		pivot.rotation.x=-.31
		pens.append(pivot)
		rests.append(p)
		metal_nib(pivot)
		line_part(pivot,Vector3(0,.18,0),Vector3(.028,.43,.008),.012,.008,"efdaab" if i==0 else "b3e5ed")
		line_part(pivot,Vector3(.028,.43,.008),Vector3(.109,.637,0),.008,.002,"efdaab" if i==0 else "b3e5ed")
		plume(pivot,i)
	write(0.)

func relight(dusk):
	var tint=Color.WHITE.lerp(Color(.619,.628,.682),dusk)
	for material in tones:material.albedo_color=tones[material]*tint

func write(t):
	var beat=fposmod(t,3.8)
	var advance=clampf(beat/3.19,0.,1.)
	var reset=smoothstep(3.2,3.8,beat)
	var hop=sin(PI*reset)
	for i in 2:
		var d=t*18.+i*.44
		var p=rests[i]+Vector3((advance-reset-.5)*.31+.012*sin(d),0.,0.)
		# The nib travels only across the three central spans of school_volume.
		var u=absf(p.x)/(.47*1.101)
		var h=lerpf(.133,.125,(u-.19)/.25)
		if u>.44:h=lerpf(.125,.107,(u-.44)/.28)
		if u>.72:h=lerpf(.107,.092,(u-.72)/.28)
		# Track the centre of the inlaid stroke, including its slight slope.
		p.z=.069+.665*(.074+.009*(u-.19))
		p.y=h+hop*.117
		pens[i].position=p
		pens[i].rotation.z=-.28+.095*sin(d*.52)+hop*.18


