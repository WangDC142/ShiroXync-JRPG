extends CanvasLayer
## The street keeps its travel camera. The cutaway has independent depth so even
## a tree between the door and the eye cannot cross the playable floor.
# Academy plaster spans 10.54 x 5.01. The extra reading space goes behind
# the rear wall only, leaving the street, steps and front corners untouched.
const SCHOOL_DEPTH=5.01*1.15
const SCHOOL_FINISH=preload("res://特效/环境特效/school_interior.gdshader")
var school=false
var tread=.193
var viewport=SubViewport.new()
var room_image=TextureRect.new()
var shade=ColorRect.new()
var sun
var street_pose
var street_zoom
var shell
var front
var anchor
var steps=MeshInstance3D.new()
var foreground
var original=[]
var faded=[]
var approach
var inn_front
var last_clearance=-1.
var last_facade=-1.
var facade_materials=[]
var facade_original=[]

func mount(app,door,house):
	layer=8
	shell=house
	front=door.pivot
	school=get_parent().selected=="school"
	if school:tread=.19
	anchor=front.get_parent().to_global(Vector3(0.,tread,2.505 if school else 2.25))
	keep_steps()
	for i in shell.mesh.get_surface_count():
		facade_original.append(shell.get_surface_override_material(i))
		var finish=shell.get_active_material(i).duplicate()
		facade_materials.append(finish)
		shell.set_surface_override_material(i,finish)
	approach=app.player.global_position
	if not school:
		foreground=app.scenery.get_node("Houses/Houses_AmberInn")
		inn_front=get_parent().doors.inn.pivot
		for i in foreground.mesh.get_surface_count():
			original.append(foreground.get_surface_override_material(i))
			var copy=foreground.get_active_material(i).duplicate()
			foreground.set_surface_override_material(i,copy)
			faded.append(copy)
	street_pose=app.cam.global_transform
	street_zoom=app.weather.magnification
	shade.material=ShaderMaterial.new()
	shade.material.shader=preload("res://特效/交互特效/doorway.gdshader")
	shade.mouse_filter=Control.MOUSE_FILTER_IGNORE
	add_child(shade)
	new_floor(app)

# The baked facade includes both stone steps. Keep their original triangles,
# UVs and finish, selecting in doorway coordinates for turned cottages.
func keep_steps():
	var mesh=shell.mesh
	var local=front.global_transform.affine_inverse()*shell.global_transform
	var bounds=AABB(Vector3(-1.41,-.065,-.36),Vector3(2.82,.30,1.18))
	steps.mesh=ArrayMesh.new()
	for i in mesh.get_surface_count():
		var mat=mesh.surface_get_material(i)
		if mat.resource_path.get_file().get_basename() not in ["step","wall"] and mat.resource_name not in ["step","wall"]:continue
		var arrays=mesh.surface_get_arrays(i)
		var vertices=arrays[Mesh.ARRAY_VERTEX]
		var indices=arrays[Mesh.ARRAY_INDEX]
		var kept=PackedInt32Array()
		for k in range(0,indices.size() if indices!=null else vertices.size(),3):
			var a=k if indices==null else indices[k]
			var b=k+1 if indices==null else indices[k+1]
			var c=k+2 if indices==null else indices[k+2]
			if bounds.has_point(local*vertices[a]) and bounds.has_point(local*vertices[b]) and bounds.has_point(local*vertices[c]):
				kept.append(a)
				kept.append(b)
				kept.append(c)
		if kept.is_empty():continue
		arrays[Mesh.ARRAY_INDEX]=kept
		steps.mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
		steps.mesh.surface_set_material(steps.mesh.get_surface_count()-1,mat)
	steps.visible=false
	shell.get_parent().add_child(steps)
	steps.global_transform=shell.global_transform

func new_floor(app):
	viewport.own_world_3d=true
	viewport.transparent_bg=true
	viewport.render_target_update_mode=SubViewport.UPDATE_ALWAYS
	viewport.size=Vector2i(app.get_viewport().get_visible_rect().size)
	add_child(viewport)
	sun=app.weather.sun.duplicate()
	viewport.add_child(sun)
	room_image.texture=viewport.get_texture()
	room_image.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	room_image.mouse_filter=Control.MOUSE_FILTER_IGNORE
	add_child(room_image)

# The old gable posts are baked into Rear_Wall. Shorten only this instance,
# keeping its UVs, vertex colours and per-surface room materials intact.
func level_top(part,height):
	var flat=ArrayMesh.new()
	var finishes=[]
	for i in part.mesh.get_surface_count():
		var arrays=part.mesh.surface_get_arrays(i)
		var points=arrays[Mesh.ARRAY_VERTEX]
		for k in points.size():
			var p=points[k]+part.position
			p.y=minf(p.y,height)
			p.z=clampf(p.z,-5.10,5.10)
			points[k]=p-part.position
		arrays[Mesh.ARRAY_VERTEX]=points
		flat.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
		flat.surface_set_material(i,part.mesh.surface_get_material(i))
		finishes.append(part.get_active_material(i))
	part.mesh=flat
	for i in finishes.size():part.set_surface_override_material(i,finishes[i])

func fit_collision(room):
	# BODY is in kit units. Allow the unscaled traveller a street-sized radius.
	for block in room.blocks:
		block[2]+=.12 if school else .43
		block[3]+=.19 if school else .32

func show_facade(amount):
	if last_facade==amount:return
	last_facade=amount
	for mat in facade_materials:mat.set_shader_parameter("bakery_clearance",amount)
	shell.visible=amount<1.
	front.visible=amount<.5
	steps.visible=not shell.visible

func prepare(room):
	if not school:room.optics.set_shader_parameter("bakery_cutaway",true)
	# The baked plaster measures 5.72 x 4.50, above a 19.3 cm doorstep.
	# Keep movement and save coordinates in the kit's original units.
	var fit=Vector3(5.72/15.62,(3.705-.193)/5.63,4.50/10.20)
	var offset=Vector3.UP*tread
	if school:
		fit=Vector3(10.54/15.704,(3.86-tread)/5.63,SCHOOL_DEPTH/10.20)
		offset.z=(5.01-SCHOOL_DEPTH)*.5
		var rose=room.hall.get_node("Rose_Window")
		rose.position.y=4.30
		rose.scale=Vector3(.75,.77,1.)
		for side in ["L","R"]:room.hall.get_node("Corner_Vine_"+side).position.y-=.09
	room.lens.top_level=true
	room.global_transform=front.get_parent().global_transform*Transform3D(Basis.from_scale(fit),offset)
	if school:
		room.optics.set_shader_parameter("room_origin",room.global_position)
		room.optics.set_shader_parameter("room_inverse",room.global_basis.inverse())
	for node in room.get_children():
		if node is OmniLight3D:node.omni_range*=.66 if school else .51
		elif node.get_script()==preload("res://程序/世界/walker.gd"):
			# Preserve the actual street sprite width, height and sole alignment.
			node.basis=room.global_basis.inverse()
	for part in room.hall.get_children():
		if part.name in ["Entry_Apron","Rear_Gable"] or part.name.begins_with("Ceiling_Return_") or part.name.begins_with("Truss_") or part.name.begins_with("Roof_"):
			part.layers=16
		elif part.name in ["Rear_Wall","Chimney","SideWall_-1","SideWall_1"] or part.name.begins_with("Lantern_") or (school and part.name.begins_with("Pennant_")):
			level_top(part,5.63)
		for i in part.mesh.get_surface_count():
			var mat=part.get_active_material(i)
			mat.set_shader_parameter("academy_origin",room.global_position)
			mat.set_shader_parameter("room_inverse" if school and mat.shader==SCHOOL_FINISH else "bakery_local",room.global_basis.inverse())

func cross_sill(app,room,progress,dt):
	var town=get_parent()
	var entering=town.phase=="arrive"
	var outer=approach if entering else front.to_global(Vector3(0.,tread,.46))
	var u=smoothstep(.0,.51,progress)
	var before=app.player.global_position
	var seam=anchor+Vector3.UP*.016
	app.player.global_position=outer.lerp(seam,u)
	var direction=Vector2.UP if entering else Vector2.DOWN
	app.player.pose(direction,before.distance_to(app.player.global_position),dt)
	var inside=room.to_global(town.floorplan.location(town.local_foot))
	before=room.hero.global_position
	room.hero.global_position=seam.lerp(inside,smoothstep(.51,.97,progress))
	room.hero.pose(direction,before.distance_to(room.hero.global_position),dt)

func compose(app,room,progress,dt):
	var size=app.get_viewport().get_visible_rect().size
	viewport.size=Vector2i(size)
	shade.size=size
	room_image.size=size
	sun.light_color=app.weather.sun.light_color
	sun.light_energy=app.weather.sun.light_energy
	# Both cameras share the same world pose. The travel shaders apply optical
	# magnification in the vertex stage, so fold it into the room's FOV.
	var angle=deg_to_rad(app.walk_pitch())
	var basis=front.global_basis*Basis(Vector3.RIGHT,-angle)
	var center=shell.global_position+Vector3.UP*1.68
	if school:center=room.global_position+Vector3.UP*1.48
	var reach=(20.7 if school else 16.25)*maxf(1.,(16./9.)/size.aspect())
	var eye=Transform3D(basis,center+basis.z*reach)
	app.cam.global_transform=street_pose.interpolate_with(eye,progress)
	var zoom=1.+(app.zoom-1.)*.36
	app.weather.set_magnification(lerpf(street_zoom,app.CAMERA_MAX/zoom,progress))
	var focus=app.cam.position.distance_to(center)
	var clearance=smoothstep(.0,.42,progress)
	if foreground and clearance!=last_clearance:
		last_clearance=clearance
		for mat in faded:mat.set_shader_parameter("bakery_clearance",clearance)
		inn_front.visible=clearance<.5
		foreground.visible=clearance<1.
	if get_parent().phase in ["arrive","leaving"]:cross_sill(app,room,progress,dt)
	app.weather.step(dt,app.player.global_position+Vector3.UP*.835,focus)
	if clearance>=1.:app.weather.lens.set_shader_parameter("lane_depth",-1.)
	if not is_equal_approx(room.twilight,app.weather.night):room.relight(app.weather.night)
	room.lens.global_transform=app.cam.global_transform
	room.lens.fov=rad_to_deg(2.*atan(tan(deg_to_rad(app.cam.fov)*.5)/app.weather.magnification))
	room.optics.set_shader_parameter("focus",focus)
	var reveal=smoothstep(.425,.60,progress)
	room_image.modulate=Color(1.09,1.035,.975,reveal).lerp(Color(1.38,1.24,1.09,reveal),app.weather.night)
	shade.material.set_shader_parameter("amount",smoothstep(0.,.83,progress))
	show_facade(smoothstep(.45,.61,progress))
	app.player.visible=progress<.51

func restore():
	visible=false
	shell.visible=true
	front.visible=true
	if foreground:
		foreground.visible=true
		inn_front.visible=true
	for i in facade_original.size():shell.set_surface_override_material(i,facade_original[i])
	for i in original.size():foreground.set_surface_override_material(i,original[i])
	steps.queue_free()
	queue_free()
