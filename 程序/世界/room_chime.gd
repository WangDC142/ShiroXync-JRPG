extends Node3D
## Each tube pivots from its own hanger. The longer centre tube trails the outer pair.
var tubes=[]
var sail=Node3D.new()
var age=10.
var materials={}
var enamel:StandardMaterial3D
func part(parent,shape,at,c):
	if not materials.has(c):
		var m=StandardMaterial3D.new()
		m.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
		m.albedo_color=Color(c)
		materials[c]=m
	var node=MeshInstance3D.new()
	node.mesh=shape
	node.material_override=materials[c]
	node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	node.position=at
	parent.add_child(node)
	return node

func wire(parent,x,top,bottom,r,c,z=.0):
	var shaft=CylinderMesh.new()
	shaft.radial_segments=8
	shaft.top_radius=r
	shaft.bottom_radius=r
	shaft.height=top-bottom
	part(parent,shaft,Vector3(x,(top+bottom)*.5,z),c)

func build(stage):
	# The support is fixed to the casement. The brass and the enamel catch the light separately.
	position=stage.eye+stage.ray(261.5,70.6)*25.
	rotation.x=-deg_to_rad(stage.PITCH)
	assemble()

func mount(at):
	position=at
	assemble()

func assemble():
	for i in 3:
		var n=Node3D.new()
		add_child(n)
		n.position.x=(i-1)*.162
		var h=[.488,.596,.524][i]
		wire(n,0.,.038,-.086,.012,"4b2e1a")
		wire(n,0.,-.069,-h,.048,"663514")
		wire(n,0.,-.084,-h+.025,.038,"dea246",.018)
		wire(n,-.014,-.088,-h+.049,.013,"ffec95",.053)
		tubes.append(n)
	add_child(sail)
	wire(sail,0.,-.45,-.774,.01,"6f4321")
	var star=ImmediateMesh.new()
	star.surface_begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 10:
		star.surface_set_color(Color("fff2a0"))
		star.surface_add_vertex(Vector3(0.,-.85,.135))
		for k in [i,i+1]:
			var a=TAU*k/10.
			var r=.188 if k%2==0 else .079
			star.surface_set_color(Color("ffcb53" if i%2==0 else "a85316"))
			star.surface_add_vertex(Vector3(-sin(a)*r,-.85+cos(a)*r,.071))
	star.surface_end()
	var m=StandardMaterial3D.new()
	m.vertex_color_use_as_albedo=true
	m.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	m.cull_mode=BaseMaterial3D.CULL_DISABLED
	enamel=m
	part(sail,star,Vector3.ZERO,"ffffff").material_override=m

func relight(dusk):
	var tint=Color.WHITE.lerp(Color(.68,.74,.91),dusk)
	for colour in materials:
		materials[colour].albedo_color=Color(colour)*tint
	enamel.albedo_color=Color.WHITE.lerp(Color(.91,.83,.72),dusk)

func step(dt,t):
	age+=dt
	var impulse=exp(-age*1.5)
	for i in tubes.size():
		var a=[10.8,9.68,10.2][i]
		tubes[i].rotation.z=.026*sin(t*1.69+i*.52)+impulse*.186*sin(age*a+.18*i)
	sail.rotation.z=.031*sin(t*1.72)+impulse*.27*sin(age*7.37)
	sail.rotation.y=.19*sin(t*1.4)+impulse*.44*sin(age*6.1)

