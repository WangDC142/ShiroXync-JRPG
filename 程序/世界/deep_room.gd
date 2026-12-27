extends "res://程序/世界/academy_room.gd"
const Drive=preload("res://程序/世界/mill_drive.gd")
var host=Vector2(-.44,-4.19)
var service=Vector2(-.44,-1.94)
var waterwheel
var drive
var spray
var race
var runners=[]
var flames=[]
var glow
var chandelier
var cut_materials={}
var last_center=Vector3.INF
func build_shop(id):
	room_key=id
	rear_depth=8.
	assemble(load("res://地图/风铃渡/风铃渡城镇/建模/房屋/室内/"+id+".scn"))
	optics.set_shader_parameter("focus",21.)

func install_details():
	for part in hall.get_children():
		for i in part.mesh.get_surface_count():
			var m=part.get_active_material(i)
			cut_materials[m]=true
			m.set_shader_parameter("deep_hall",true)
	if room_key=="inn":
		for x in [-4.311,-.74,2.831,6.402]:solid(x,-5.862,.396,.396)
		solid(.532,-6.113,3.14,.32)
		chandelier=hall.get_node("Chandelier")
		for i in 9:flames.append(hall.get_node("Fire_"+str(i)))
		glow=OmniLight3D.new()
		glow.position=Vector3(-5.188,1.65,-2.39)
		glow.light_color=Color("ff9a51")
		glow.omni_range=5.74
		add_child(glow)
		return
	waterwheel=Drive.new()
	add_child(waterwheel)
	waterwheel.position=Vector3(-4.45,2.12,-5.57)
	waterwheel.paddles()
	drive=Drive.new()
	add_child(drive)
	drive.position=Vector3(-4.45,2.12,-3.69)
	drive.build()
	for k in [-1,1]:runners.append(hall.get_node("Runner_"+str(k)))
	var sheet=MeshInstance3D.new()
	sheet.mesh=QuadMesh.new()
	sheet.mesh.size=Vector2(1.43,3.87)
	sheet.position=Vector3(-6.17,1.95,-4.367)
	sheet.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	spray=ShaderMaterial.new()
	spray.shader=preload("res://特效/环境特效/mill_spray.gdshader")
	sheet.material_override=spray
	add_child(sheet)
	race=ShaderMaterial.new()
	race.shader=preload("res://特效/环境特效/indoor_race.gdshader")
	for top in [false,true]:
		var water=MeshInstance3D.new()
		water.mesh=PlaneMesh.new()
		water.mesh.size=Vector2(.77,3.37) if top else Vector2(4.56,3.82)
		water.position=Vector3(-6.33,3.61,-6.05) if top else Vector3(-4.45,.424,-5.59)
		water.material_override=race
		water.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(water)

func animate_details():
	var center=hero.global_position+Vector3.UP*.91
	if center!=last_center:
		last_center=center
		for m in cut_materials:m.set_shader_parameter("inside_actor",center)
	if room_key=="inn":
		glow.light_energy=1.98+.17*sin(clock*7.23)+.138*sin(clock*14.)
		chandelier.rotation.y=.036*sin(clock*.694)
		for i in flames.size():
			flames[i].scale.y=.91+.22*sin(clock*6.7+i*3.4)+.14*sin(clock*10.3+i)
			flames[i].rotation.z=.142*sin(clock*5.1+.87*i)
	else:
		var turn=fmod(clock*.43,TAU)
		waterwheel.wheel.rotation.z=turn
		hall.get_node("Pinion").rotation.z=-2.*turn+.12
		hall.get_node("Countershaft").rotation.x=-2.*turn
		hall.get_node("Spindle_-1").rotation.y=-2.*turn
		hall.get_node("Spindle_1").rotation.y=2.*turn
		drive.wheel.rotation.z=turn
		spray.set_shader_parameter("flow",clock)
		race.set_shader_parameter("flow",clock)
		runners[0].rotation.y=-2.*turn
		runners[1].rotation.y=2.*turn

