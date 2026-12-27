extends Node3D
## The teeth and spokes share an axis, the journal and its retaining pin stay fixed.
var wheel=Node3D.new()
var batches={}
func piece(parent,mesh,transform,colour,metal):
	if not batches.has(parent):batches[parent]={}
	if not batches[parent].has(colour):
		var mat=ShaderMaterial.new()
		mat.shader=preload("res://特效/环境特效/mill_joinery.gdshader")
		mat.set_shader_parameter("timber",preload("res://地图/公共资源/贴图/木材/oak.png"))
		mat.set_shader_parameter("stain",Color(colour))
		mat.set_shader_parameter("brass",1. if metal else 0.)
		var batch=SurfaceTool.new()
		batch.begin(Mesh.PRIMITIVE_TRIANGLES)
		batch.set_material(mat)
		batches[parent][colour]=batch
	batches[parent][colour].append_from(mesh,0,transform)

func finish():
	# Group by material and moving part. A fixed axle cannot join a rotating rim.
	for parent in batches:
		var group=MeshInstance3D.new()
		var merged=ArrayMesh.new()
		for colour in batches[parent]:
			batches[parent][colour].commit(merged)
		group.mesh=merged
		group.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		parent.add_child(group)
	batches.clear()

func disk(parent,r,depth,z,c,metal=false):
	var shape=CylinderMesh.new()
	shape.top_radius=r
	shape.bottom_radius=r
	shape.height=depth
	shape.radial_segments=48
	piece(parent,shape,Transform3D(Basis(Vector3.RIGHT,PI*.5),Vector3(0,0,z)),c,metal)

func beam(parent,angle,r,z,dimensions,c,metal=false):
	var mesh=BoxMesh.new()
	mesh.size=dimensions
	piece(parent,mesh,Transform3D(Basis(Vector3.BACK,angle),Vector3(cos(angle)*r,sin(angle)*r,z)),c,metal)

func build():
	add_child(wheel)
	disk(wheel,1.359,.265,-.066,"794328")
	disk(wheel,1.291,.035,.08,"ce8743")
	disk(wheel,1.133,.044,.094,"e6a257",true)
	disk(wheel,1.074,.047,.1,"71432b")
	for i in 8:
		var a=TAU*i/8.
		beam(wheel,a,.706,.144,Vector3(.878,.205,.122),"d9934d")
		beam(wheel,a,.716,.21,Vector3(.837,.061,.026),"e4a557")
		beam(wheel,a,1.182,.112,Vector3(.082,.084,.05),"d69d55",true)
	for i in 32:
		var a=TAU*i/32.
		beam(wheel,a,1.401,-.015,Vector3(.211,.132,.359),"c07a3c" if i%2==0 else "b56c31")
		beam(wheel,a,1.49,-.012,Vector3(.054,.132,.358),"e8aa58")
	disk(wheel,.411,.27,.206,"975634")
	disk(wheel,.315,.082,.375,"ce964e",true)
	disk(self,.228,.759,.662,"854a29")
	disk(self,.255,.125,.797,"745540",true)
	disk(self,.239,.052,1.041,"d79a55",true)
	disk(self,.144,.063,1.055,"61331e")
	finish()


func paddles():
	add_child(wheel)
	# Two rims braced by spokes. Each transverse board dips into the race.
	for side in [-1.,1.]:
		for i in 12:
			var a=TAU*i/12.
			beam(wheel,a,1.601,side*.49,Vector3(.138,.905,.12),"ac6337")
			beam(wheel,a,1.663,side*.556,Vector3(.035,.893,.024),"d09963")
			beam(wheel,a,1.59,side*.564,Vector3(.079,.079,.038),"61524a",true)
			if i%2==0:beam(wheel,a,.85,side*.425,Vector3(1.53,.164,.11),"824223")
			if side<0.:continue
			var b=a+PI/12.
			beam(wheel,b,1.559,0.,Vector3(.521,.084,1.065),"8e4c2d")
			beam(wheel,b,1.809,0.,Vector3(.068,.093,1.115),"d3955e")
	disk(wheel,.34,1.29,.0,"985732")
	# The far journal seats in the stone bearing. Twin ferrules bind the shaft.
	disk(self,.227,1.615,1.0975,"99582a")
	disk(self,.276,.265,1.756,"524138",true)
	disk(self,.284,.038,1.649,"d3955e",true)
	disk(self,.277,.042,1.842,"ac7753",true)
	disk(self,.259,.114,.798,"715443",true)
	finish()
