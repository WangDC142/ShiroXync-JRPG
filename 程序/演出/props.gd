extends Node3D
## Practical effects in stage coordinates. All lights, props and trajectories are local.
const NAMES=["stand","chalk","dust","bird","lamp","ignite","extinguish","letter","glow","quills","book","flight","chalk_mark"]
var pieces:Dictionary={}
var active:Dictionary={}
var near_light:OmniLight3D
var lightball:MeshInstance3D
var lamp_position=Vector3(-.2,1.13,-2.64)
var chalk_start=Vector3(.12,1.29,-3.35)
var chalk_end=Vector3(3.635,1.19,1.59)
var clock=0.
var lamp_strength=0.
var sockets={}
var dust:MultiMeshInstance3D
var _streaks:MultiMeshInstance3D
var _bird_wings=[]
var _template:Dictionary={}

func _mat(color:String,shine=false):
	var key=color+str(shine)
	if not _template.has(key):
		var m=StandardMaterial3D.new()
		m.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
		m.albedo_color=Color(color)
		m.cull_mode=BaseMaterial3D.CULL_DISABLED
		if shine:
			m.emission_enabled=true
			m.emission=Color(color)
			m.emission_energy_multiplier=1.4
		_template[key]=m
	return _template[key]

func _node(id:String,p:Vector3):
	var n=Node3D.new()
	n.name=id
	n.position=p
	add_child(n)
	pieces[id]=n
	n.visible=false
	return n

func _solid_finish(color:String):
	var key="solid/"+color
	if not _template.has(key):
		var m=StandardMaterial3D.new()
		m.albedo_color=Color(color)
		m.roughness=.59 if color in ["a8753b","b37636","bd8c58","c29962","e4a74a"] else .86
		m.metallic=.21 if m.roughness<.65 else .0
		m.diffuse_mode=BaseMaterial3D.DIFFUSE_TOON
		_template[key]=m
	return _template[key]

func _part(parent,geo,p:Vector3,color:String,glow=false):
	var m=MeshInstance3D.new()
	m.mesh=geo
	m.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	m.material_override=_solid_finish(color) if not glow and str(parent.name) in ["lamp","stand"] else _mat(color,glow)
	m.position=p
	parent.add_child(m)
	return m

func _stick(parent,a:Vector3,b:Vector3,r:float,c:String):
	var geo=CylinderMesh.new()
	geo.radial_segments=8
	geo.rings=0
	geo.top_radius=r
	geo.bottom_radius=r
	geo.height=a.distance_to(b)
	var n=_part(parent,geo,(a+b)*.5,c)
	n.quaternion=Quaternion(Vector3.UP,(b-a).normalized())
	return n

func _box(parent,p:Vector3,size:Vector3,c:String):
	var b=BoxMesh.new()
	b.size=size
	return _part(parent,b,p,c)

func _triangle(parent,a,b,c,color):
	var mesh=ImmediateMesh.new()
	mesh.surface_begin(Mesh.PRIMITIVE_TRIANGLES)
	for v in [a,b,c]:mesh.surface_add_vertex(v)
	mesh.surface_end()
	return _part(parent,mesh,Vector3.ZERO,color)

func _swarm(count:int,color:String,size:float,glow:bool):
	var m=MultiMeshInstance3D.new()
	var mm=MultiMesh.new()
	mm.transform_format=MultiMesh.TRANSFORM_3D
	mm.instance_count=count
	var chip=BoxMesh.new()
	chip.size=Vector3.ONE*size
	mm.mesh=chip
	m.multimesh=mm
	m.material_override=_mat(color,glow)
	m.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(m)
	return m

func setup(room,place:String,config:Dictionary):
	for key in config:
		var a=config[key]
		sockets[key]=Vector3(a[0],a[1],a[2])
	lamp_position=sockets.get("lamp",lamp_position)
	chalk_start=sockets.get("chalk_start",chalk_start)
	chalk_end=sockets.get("chalk_end",chalk_end)
	var chalk=_node("chalk",chalk_end)
	_stick(chalk,Vector3(-.092,0.,0.),Vector3(.092,0.,0.),.026,"fff5dc")
	_stick(chalk,Vector3(-.09,0.,0.),Vector3(-.048,0.,0.),.027,"dfcfae")
	var mark=_node("chalk_mark",chalk_end+Vector3(.0,-.032,.012))
	_box(mark,Vector3.ZERO,Vector3(.12,.006,.033),"fffdf3")
	var cover=_node("letter",sockets.get("letter",Vector3(3.01,1.15,1.62)))
	_box(cover,Vector3.ZERO,Vector3(.52,.021,.335),"f8e5b3")
	for dir in [-1,1]:_stick(cover,Vector3(.245*dir,.013,-.14),Vector3(.0,.013,.03),.005,"af8856")
	_stick(cover,Vector3(0,.01,.03),Vector3(0,.036,.03),.051,"b44945")
	cover.rotation.y=-.16
	_build_lamp()
	var stand=_node("stand",Vector3(lamp_position.x,0.,lamp_position.z))
	var h=lamp_position.y
	_box(stand,Vector3.UP*(h-.055),Vector3(.668,.11,.61),"865132")
	_box(stand,Vector3.UP*(h-.123),Vector3(.56,.064,.5),"442b24")
	_box(stand,Vector3.UP*(h-.081),Vector3(.67,.015,.613),"ca9650")
	for s in [-1,1]:
		for z in [-1,1]:
			_stick(stand,Vector3(.215*s,.003,.19*z),Vector3(.19*s,h-.14,.16*z),.048,"673b24")
			_stick(stand,Vector3(.215*s,.035,.19*z),Vector3(.215*s,.117,.19*z),.05,"a8753b")
	_box(stand,Vector3.UP*(h-.019),Vector3(.69,.042,.643),"a66b3d")
	for j in range(-3,4):
		_box(stand,Vector3(.083*j,h+.002,.0),Vector3(.079,.005,.623),"814628" if j%2==0 else "894e30")
	for z in [-1,1]:
		_box(stand,Vector3(.0,.24,z*.18),Vector3(.42,.046,.049),"583621")
		_box(stand,Vector3(.0,h-.142,z*.209),Vector3(.468,.059,.06),"6a3920")
	for x in [-1,1]:
		_box(stand,Vector3(x*.193,.35,.0),Vector3(.052,.043,.38),"654126")
		_box(stand,Vector3(x*.193,h-.14,.0),Vector3(.064,.067,.47),"673f1d")
		_stick(stand,Vector3(.199*x,h-.14,.238),Vector3(.199*x,h-.14,.247),.014,"d09d53")
	var patch=MeshInstance3D.new()
	patch.mesh=PlaneMesh.new()
	patch.mesh.size=Vector2(1.21,1.18)
	patch.position.y=.029
	patch.material_override=ShaderMaterial.new()
	patch.material_override.shader=preload("res://特效/环境特效/footshade.gdshader")
	patch.material_override.set_shader_parameter("density",.97)
	patch.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	stand.add_child(patch)
	_build_bird()
	dust=_swarm(38,"ffeacb",.017,false)
	dust.hide()
	_streaks=_swarm(56,"d3bfff",.026,true)
	_streaks.hide()
	var specks=_swarm(53,"f5d28d",.011,false)
	pieces["motes"]=specks
	if place=="school":
		pieces["quills"]=room.quills
		pieces["book"]=room.hall.get_node("Manuscript_3")
		room.quills.visible=false

func _build_bird():
	var bird=_node("bird",sockets.get("bird",Vector3(3.18,1.19,1.65)))
	var tail=Vector3(-.22,.15,0)
	var head=Vector3(.18,.22,0)
	_triangle(bird,tail,Vector3(.09,0,0),Vector3(.02,.12,0),"e6cb94")
	_triangle(bird,Vector3(.045,.02,0),head,Vector3(.06,.12,0),"fff2cb")
	_triangle(bird,head,Vector3(.22,.18,0),Vector3(.14,.17,0),"c09059")
	for s in [-1,1]:
		var wing=Node3D.new()
		bird.add_child(wing)
		wing.position.y=.072
		_bird_wings.append(wing)
		_triangle(wing,Vector3(-.115,0,0),Vector3(.084,0,0),Vector3(-.12,.11,.246*s),"fff1bf" if s==1 else "e7c081")
		_triangle(wing,Vector3(-.115,0,0),Vector3(-.12,.11,.246*s),Vector3(-.165,.018,.061*s),"c89e63")
	bird.rotation.y=-.45

func _build_lamp():
	var lamp=_node("lamp",lamp_position)
	for y in [.04,.105,.475,.545]:
		var r=.155 if y==.04 or y==.475 else .123
		_stick(lamp,Vector3.UP*(y-.022),Vector3.UP*(y+.022),r,"b37636" if y<.5 else "e4a74a")
	for k in 6:
		var p=Vector3(cos(k*PI/3.)*.117,0.,sin(k*PI/3.)*.117)
		_stick(lamp,p+Vector3.UP*.09,p+Vector3.UP*.48,.012,"bd8c58")
	_stick(lamp,Vector3.UP*.12,Vector3.UP*.23,.044,"503728")
	for k in 10:
		var a=PI*k/10.
		var b=PI*(k+1)/10.
		_stick(lamp,Vector3(.117*cos(a),.542+.128*sin(a),0),Vector3(.117*cos(b),.542+.128*sin(b),0),.012,"c29962")
	_stick(lamp,Vector3.UP*.025,Vector3.UP*.052,.163,"704124")
	_stick(lamp,Vector3.UP*.062,Vector3.UP*.085,.145,"d3974d")
	_stick(lamp,Vector3.UP*.451,Vector3.UP*.482,.157,"7e492a")
	_stick(lamp,Vector3.UP*.487,Vector3.UP*.511,.143,"e5ae65")
	_stick(lamp,Vector3.UP*.552,Vector3.UP*.584,.053,"845132")
	for i in 8:
		var p=Vector3(.132*cos(i*PI/4),.104,.132*sin(i*PI/4))
		_stick(lamp,p-Vector3.UP*.009,p+Vector3.UP*.01,.012,"fff1bf")
	var globe=SphereMesh.new()
	globe.radius=.092
	globe.height=.242
	globe.radial_segments=12
	lightball=_part(lamp,globe,Vector3.UP*.3,"fff4ff",true)
	near_light=OmniLight3D.new()
	near_light.position=Vector3.UP*.34
	near_light.light_color=Color("baa5ff")
	near_light.omni_range=4.12
	near_light.light_energy=0.
	lamp.add_child(near_light)
	lightball.hide()

func switch(id:String,visible_now:bool):
	if id=="glow":
		lamp_strength=1. if visible_now else .0
		active.erase("ignite")
		active.erase("extinguish")
	elif id in pieces:pieces[id].visible=visible_now

func play(id:String,span:float):
	var duration=maxf(.001,span)
	active[id]=[0.,duration]
	match id:
		"chalk":pieces.chalk.show()
		"dust":dust.show()
		"flight":pieces.bird.show()
		"ignite":
			active.erase("extinguish")
			pieces.lamp.show()
			_streaks.show()
		"extinguish":
			active.erase("ignite")
			_streaks.hide()
			active[id].append(lamp_strength)

func step(dt:float):
	clock+=dt
	for k in active.keys():
		var data=active[k]
		data[0]+=dt
		var u=clampf(data[0]/data[1],0.,1.)
		match k:
			"chalk":
				var p=clampf(u/.77,0.,1.)
				var bounce=clampf((u-.77)/.23,0.,1.)
				pieces.chalk.position=chalk_start.lerp(chalk_end,p)+Vector3.UP*(p*(1.-p)*3.2+.086*absf(sin(bounce*PI*2))*(1.-bounce))+Vector3(.116*bounce,0,.04*bounce)
				pieces.chalk.rotation=Vector3(-.4,p*6.7,TAU*p*1.9+bounce*.67)
				if u>=.77:pieces.chalk_mark.show()
			"dust":
				for i in 38:
					var a=i*2.399
					var pt=chalk_end+Vector3(cos(a)*u*.39,u*(.21+i%7*.102)-.6*u*u,sin(a)*u*.17)
					dust.multimesh.set_instance_transform(i,Transform3D(Basis().scaled(Vector3.ONE*maxf(.001,1.-u)),pt))
			"flight":
				var start=sockets.get("bird",Vector3(3.18,1.19,1.65))
				var finish=sockets.get("nest",Vector3(-.25,1.8,-3.11))
				pieces.bird.position=start.lerp(finish,smoothstep(.0,1.,u))+Vector3(.12,1.45,-.43)*sin(PI*u)
				pieces.bird.rotation.y=lerpf(-.45,3.36,smoothstep(0.,.32,u))
				for j in 2:_bird_wings[j].rotation.x=(j*2-1)*.76*sin(u*PI*15)*sin(PI*u)
			"ignite":
				lamp_strength=smoothstep(.22,.75,u)
				for i in 56:
					var a=i*2.399+clock*3.45
					var q=clampf(u*1.65-i*.011,0.,1.)
					var radius=(.12+(i%5)*.052)*sin(PI*q)
					var pt=lamp_position+Vector3(cos(a)*radius,.18+q*(.6+i%7*.124),sin(a)*radius)
					_streaks.multimesh.set_instance_transform(i,Transform3D(Basis().scaled(Vector3.ONE*maxf(.001,sin(PI*q))),pt))
			"extinguish":lamp_strength=data[2]*(1.-smoothstep(.0,1.,u))
		if u>=1.:
			active.erase(k)
			if k=="dust":dust.hide()
			if k=="ignite":_streaks.hide()
	lightball.visible=lamp_strength>.01 and pieces.lamp.visible
	lightball.scale=Vector3.ONE*maxf(.001,lamp_strength*(.98+.06*sin(clock*7.)))
	near_light.light_energy=lamp_strength*(3.5+.19*sin(clock*6.2))
	for i in 53:
		var p=Vector3(-5.9+fposmod(i*3.7+clock*.063,11.8),.48+fposmod(i*1.384+clock*.075,3.4),-3.8+fposmod(i*1.13,7.2))
		var s=.54+.48*sin(i*2.06+clock*1.65)
		pieces.motes.multimesh.set_instance_transform(i,Transform3D(Basis().scaled(Vector3.ONE*maxf(.01,s)),p))
