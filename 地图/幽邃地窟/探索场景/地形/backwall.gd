extends RefCounted
## A second, stationary ring of distant stone, visible over the playable rim.
## These pillars are confined to the exterior and never touch the walk mask.
const ROCK=preload("res://地图/幽邃地窟/探索场景/地形/horizon.gdshader")
static func make(parent,tex):
	var rng=RandomNumberGenerator.new()
	rng.seed=58771
	var obj=MultiMeshInstance3D.new()
	obj.name="DrownedBelfryWalls"
	var mesh=MultiMesh.new()
	mesh.transform_format=MultiMesh.TRANSFORM_3D
	mesh.use_custom_data=true
	var st=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rings=[]
	for k in 6:
		var row=[]
		var size=[1.14,1.02,.86,.63,.36,.016][k]
		for j in 9:
			var a=j*TAU/9.+.08*k
			var rad=size*rng.randf_range(.84,1.09)
			row.append(Vector3(cos(a)*rad,[0.,.47,.69,.83,.93,1.][k]+rng.randf_range(-.042,.038),sin(a)*rad))
		rings.append(row)
	for k in 5:
		for j in 9:
			var m=(j+1)%9
			for p in [rings[k][j],rings[k][m],rings[k+1][j],rings[k+1][j],rings[k][m],rings[k+1][m]]:st.add_vertex(p)
	st.generate_normals()
	mesh.mesh=st.commit()
	var items=[]
	for k in 3:
		for i in 108:
			var a=TAU*(i+rng.randf_range(-.37,.37))/108.
			var x=62.+(62.+k*13.+rng.randf_range(0.,5.))*sin(a)
			var z=56.+(55.+k*11.+rng.randf_range(0.,4.))*cos(a)
			# The southern side of the rim is the open camera side of the set.
			# The old full ellipse crossed the eye above both outer spurs.
			if z>10. and x>-3. and x<129.:continue
			var r=rng.randf_range(2.,6.35)
			var y=rng.randf_range(30.,63.)+3.*k
			var tilt=Basis(Vector3.FORWARD,rng.randf_range(-.16,.16))*Basis(Vector3.UP,a)
			items.append(Transform3D(tilt*Basis.from_scale(Vector3(r,y,r*.84)),Vector3(x,-19.,z)))
			if i%2==0:
				items.append(Transform3D(tilt*Basis.from_scale(Vector3(r,-rng.randf_range(12.,28.),r)),Vector3(x,40.,z)))
	# Stone needles climb through the unwalkable slots between terraces.
	for point in [[37,60,5],[37,62,7],[51,49,6],[53,49,9],[64,50,4],[68,60,3],[69,61,7],[68,65,4],[38,39,12],[41,39,8],[70,27,4],[83,54,4],[84,54,7]]:
		var r=rng.randf_range(.48,1.18)
		items.append(Transform3D(Basis.from_scale(Vector3(r,float(point[2])+18.,r)),Vector3(point[0],-18.,point[1])))
	mesh.instance_count=items.size()
	for i in items.size():
		mesh.set_instance_transform(i,items[i])
		mesh.set_instance_custom_data(i,Color(rng.randf(),0.,0.))
	obj.multimesh=mesh
	obj.layers=8
	var mat=ShaderMaterial.new()
	mat.shader=ROCK
	mat.set_shader_parameter("cliff",tex.phyllite)
	mat.set_shader_parameter("spar",tex.dripstone)
	obj.material_override=mat
	obj.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(obj)
