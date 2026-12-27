extends SceneTree
# Standalone smith UV pass. Run after baking smith.scn. Vertices, indices and materials stay intact.
const WOOD=["Anvil_Stump","Repair_Hammer","Tool_Rail","Water_Tub","Right_Display","Rear_Sideboard","Service_Counter","Cash_Box","Toolbench","Repair_Tools","Armory","Crest"]
func _initialize():
	var room=load("res://地图/风铃渡/风铃渡城镇/建模/房屋/室内/smith.scn").instantiate()
	var changed=0
	for part in room.get_children():
		var key=str(part.name)
		if key=="Floor_Slate" and part.mesh.surface_get_material(1).get_shader_parameter("paint").get_width()==896:continue # smith_floor.gd owns the full-floor atlas
		if key not in WOOD and key not in ["Floor_Slate","Rear_Wall","SideWall_1","SideWall_-1","Rear_Gable","Chimney"]:continue
		var src=part.mesh
		var mesh=ArrayMesh.new()
		for i in src.get_surface_count():
			var mat=src.surface_get_name(i)
			var a=src.surface_get_arrays(i)
			var verts=a[Mesh.ARRAY_VERTEX]
			var normals=a[Mesh.ARRAY_NORMAL]
			var tangent=a[Mesh.ARRAY_TANGENT]
			var uv=a[Mesh.ARRAY_TEX_UV]
			var kinds=a[Mesh.ARRAY_TEX_UV2]
			for k in verts.size():
				var f=roundi(kinds[k].x)
				var n=normals[k].normalized()
				var axis=Vector3.RIGHT
				var repeat_m=2.15
				var offset=Vector2(.217,.33)
				if key in WOOD:
					if f not in [10,12,13] or (f==13 and key!="Anvil_Stump"):continue
					if f==12:axis=Vector3.UP
					if key in ["Water_Tub","Anvil_Stump"] and f==10:axis=Vector3.UP
					if key=="Tool_Rail":axis=Vector3.UP if f==12 else Vector3.BACK
					if key=="Repair_Hammer":axis=Vector3(-.191,1.,-.098).normalized() if f==10 else Vector3(.99,0,.142).normalized()
				elif key=="Rear_Gable" and mat=="lime":
					repeat_m=2.6
				elif mat=="granite":
					repeat_m=168./53.3 if key=="Floor_Slate" else 168./75.5
				else:continue
				if absf(n.dot(axis))>.95:axis=Vector3.BACK if absf(n.z)<.95 else Vector3.UP
				var v=n.cross(axis).normalized()
				var u=v.cross(n)
				uv[k]=Vector2(verts[k].dot(u),verts[k].dot(v))/repeat_m+offset
				tangent[4*k]=u.x
				tangent[4*k+1]=u.y
				tangent[4*k+2]=u.z
				tangent[4*k+3]=1.
				changed+=1
			a[Mesh.ARRAY_TANGENT]=tangent
			a[Mesh.ARRAY_TEX_UV]=uv
			mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,a)
			mesh.surface_set_name(i,mat)
			mesh.surface_set_material(i,src.surface_get_material(i))
		part.mesh=mesh
	var scene=PackedScene.new()
	assert(scene.pack(room)==OK)
	var err=ResourceSaver.save(scene,"res://地图/风铃渡/风铃渡城镇/建模/房屋/室内/smith.scn",ResourceSaver.FLAG_COMPRESS)
	print("Smith UV vertices ",changed," modules ",room.get_child_count()," save ",err)
	room.free();quit(err)

