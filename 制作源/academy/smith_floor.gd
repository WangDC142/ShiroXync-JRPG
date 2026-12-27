extends SceneTree
# Run smith_floor.py before this bake, after the smith UV pass.
var st=SurfaceTool.new()
var chips=RandomNumberGenerator.new()
var rng=RandomNumberGenerator.new()
func stone_map(kind):
	var img=Image.create_from_data(896,576,false,Image.FORMAT_RGB8,FileAccess.get_file_as_bytes("res://制作源/academy/smith_"+kind+".raw"))
	img.generate_mipmaps()
	var path=preload("res://程序/系统/资源路径.gd").surface("smith_floor_"+kind+".res")
	var result=ResourceSaver.save(ImageTexture.create_from_image(img),path,ResourceSaver.FLAG_COMPRESS)
	assert(result==OK)
	return ResourceLoader.load(path,"",ResourceLoader.CACHE_MODE_REPLACE)
func vert(p:Vector2,y:float,c:Color):
	st.set_normal(Vector3.UP)
	st.set_tangent(Plane(Vector3.RIGHT,1.))
	st.set_color(c)
	st.set_uv(Vector2(.5,.5)+p*Vector2(53.3/896.,-53.3/576.))
	st.set_uv2(Vector2(10,0))
	st.add_vertex(Vector3(p.x,y,p.y))
func slab(x,z,w,h):
	var c=Color(.813,.81,.80,.92)*rng.randf_range(.887,1.103)
	var hue=chips.randf_range(-.055,.055)
	c.r+=hue
	c.b-=hue
	c.a=.93
	var ring=[]
	var middle=Vector2(x+w*.5,z+h*.5)
	for s in [Vector2(-1,-1),Vector2(1,-1),Vector2(1,1),Vector2(-1,1)]:
		var corner=middle+s*Vector2(w*.5-.009,h*.5-.009)
		var chip=rng.randf_range(.012,.062)
		var a=corner-Vector2(s.x*chip,0)
		var b=corner-Vector2(0,s.y*chip*rng.randf_range(.52,1.35))
		ring.append_array([a,b] if s.x*s.y<0 else [b,a])
	var top=[]
	for v in ring:top.append(v-(v-middle).sign()*rng.randf_range(.013,.024))
	# Keep the original joint layout and change only worn arrises.
	var side=chips.randi_range(0,3)*2+1
	var next=(side+1)%8
	var start=ring[side]
	var end=ring[next]
	var inward=(end-start).normalized().rotated(PI*.5)
	var where=chips.randf_range(.21,.78)
	var damaged=chips.randf()<.39
	var depth=chips.randf_range(.027,.063) if damaged else chips.randf_range(.002,.012)
	var spread=minf(.13,.072/start.distance_to(end))
	for t in [where+spread,where,where-spread]:
		var inset=depth if t==where else .002
		var v=start.lerp(end,t)+inward*inset
		ring.insert(side+1,v)
		top.insert(side+1,v+inward*chips.randf_range(.016,.036))
	for i in ring.size():
		var j=(i+1)%ring.size()
		vert(middle,-.0005,c);vert(top[i],-.0005,c);vert(top[j],-.0005,c)
		var dark=c*.77
		dark.a=.75
		vert(top[i],-.0005,c);vert(ring[i],-.018,dark);vert(ring[j],-.018,dark)
		vert(top[i],-.0005,c);vert(ring[j],-.018,dark);vert(top[j],-.0005,c)
func _initialize():
	var room=load("res://地图/风铃渡/风铃渡城镇/建模/房屋/室内/smith.scn").instantiate()
	var floor_node=room.get_node("Floor_Slate")
	var old=floor_node.mesh
	var mesh=ArrayMesh.new()
	var a=old.surface_get_arrays(0)
	a[Mesh.ARRAY_COLOR].fill(Color(.327,.324,.334,.89))
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,a)
	mesh.surface_set_name(0,"plain")
	mesh.surface_set_material(0,old.surface_get_material(0))
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	rng.seed=909
	chips.seed=1031
	var z=-5.004
	var count=0
	for h in [.77,.99,.83,1.04,.88,.74,1.03,.91,.84,1.07,.908]:
		var x=-7.8
		while x<7.799:
			var w=rng.randf_range(1.1,1.94) if x> -7.79 else rng.randf_range(.68,1.77)
			if 7.8-x-w<.78:w=7.8-x
			slab(x,z,w,h)
			count+=1
			x+=w
		z+=h
	st.index()
	st.commit(mesh)
	mesh.surface_set_name(1,"granite")
	var mat=old.surface_get_material(1).duplicate()
	mat.set_shader_parameter("paint",stone_map("stone"))
	mat.set_shader_parameter("relief",stone_map("relief"))
	mesh.surface_set_material(1,mat)
	floor_node.mesh=mesh
	var scene=PackedScene.new()
	assert(scene.pack(room)==OK)
	var err=ResourceSaver.save(scene,"res://地图/风铃渡/风铃渡城镇/建模/房屋/室内/smith.scn",ResourceSaver.FLAG_COMPRESS)
	print("slabs ",count," end ",z," save ",err)
	room.free();quit(err)


