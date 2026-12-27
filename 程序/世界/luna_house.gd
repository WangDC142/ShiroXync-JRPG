extends "res://程序/世界/academy_room.gd"
var chime
var glow
var flames=[]
var finishes={}
var last_center=Vector3.INF
var last_tick=0.

func build_floor(upper):
	room_key="loft" if upper else "home"
	room_w=7.1
	rear_depth=7.
	assemble(load("res://地图/风铃渡/风铃渡城镇/建模/房屋/室内/"+room_key+".scn"))
	optics.set_shader_parameter("focus",20.45)

func install_details():
	for part in hall.get_children():
		for i in part.mesh.get_surface_count():
			var m=part.get_active_material(i)
			finishes[m]=true
			m.set_shader_parameter("deep_hall",true)
			m.set_shader_parameter("luna_parlour",room_key=="home")
	if room_key=="loft":
		var landing=OmniLight3D.new()
		landing.position=Vector3(5.25,.78,-4.43)
		landing.light_color=Color("ffbb72")
		landing.light_energy=1.42
		landing.omni_range=3.19
		add_child(landing)
		return
	chime=preload("res://程序/世界/room_chime.gd").new()
	hall.get_node("Bell_Hook").add_child(chime)
	chime.mount(Vector3(0.,-.538,.198))
	chime.scale=Vector3.ONE*1.37
	for i in 9:flames.append(hall.get_node("Fire_"+str(i)))
	glow=OmniLight3D.new()
	glow.position=Vector3(-4.649,1.64,-4.148)
	glow.light_color=Color("ffac61")
	glow.omni_range=5.57
	add_child(glow)

func relight(value):
	twilight=value
	if chime:chime.relight(value)

func animate_details():
	var center=hero.global_position+Vector3.UP*.91
	if center!=last_center:
		last_center=center
		for m in finishes:m.set_shader_parameter("inside_actor",center)
	if not chime:return
	chime.step(clock-last_tick,clock)
	last_tick=clock
	glow.light_energy=1.97+.17*sin(clock*7.2)+.116*sin(clock*13.88)
	for i in flames.size():
		flames[i].scale.y=.834+.184*sin(clock*6.488+i*3.7)+.14*sin(clock*10.68+i)
		flames[i].rotation.z=.15*sin(clock*5.1+.82*i)

