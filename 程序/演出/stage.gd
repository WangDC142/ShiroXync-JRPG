extends Node3D
## Dedicated viewport, private actors and room instances. No writes to the player's map.
const Actor=preload("res://程序/演出/player.gd")
const Props=preload("res://程序/演出/props.gd")
const Academy=preload("res://程序/世界/academy_room.gd")
const House=preload("res://程序/世界/luna_house.gd")
const SOUNDS={
	"chalk":[preload("res://演出/音效/chalk.wav"),-4.],
	"paper":[preload("res://演出/音效/paper.wav"),-6.],
	"stool":[preload("res://演出/音效/stool.wav"),-6.5],
	"flick":[preload("res://演出/音效/flick.wav"),-7.],
	"spark":[preload("res://演出/音效/spark.wav"),-5.],
	"ember":[preload("res://演出/音效/ember.wav"),-3.],
	"bell":[preload("res://声音/交互音效/bell.ogg"),-10.],
	"step":[preload("res://声音/脚步声/wood_1.res"),-10.],
	"step2":[preload("res://声音/脚步声/wood_3.res"),-10.],
	"brush":[preload("res://声音/交互音效/quest.ogg"),-13.]
}
var actors:Dictionary={}
var room
var lens:Camera3D
var props
var sun:DirectionalLight3D
var clock:=0.
var _shot=[0.,1.5,0.,17.,23.,0.]
var _tracks:Dictionary={}
var _tremor=0.
var _tremor_max=0.
var _tremor_power=0.
var shade=0.
var gain=1.
var key_light=1.
var roll_time=0.
var roll_left=0.
var roll
var audio=[]
var cursor=0
var foot_index=0
var set_name=""
var muted=false
var runner
var is_paused=false
var _cue_log:Array=[]

func setup(data:Dictionary,track):
	runner=track
	set_name=data.set
	if set_name=="school":
		room=Academy.new()
		add_child(room)
		room.furnish()
		room.hall.get_node("Lantern_Reader").visible=false
		room.quills.relight(.0)
	else:
		room=House.new()
		add_child(room)
		room.build_floor(set_name=="loft")
	lens=room.lens
	lens.cull_mask=1
	lens.near=.032
	lens.far=79.
	lens.fov=29.
	lens.current=true
	lens.environment.background_color=Color("211c28")
	lens.environment.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	lens.environment.ambient_light_color=Color("f1e0c5")
	lens.environment.ambient_light_energy=.42
	sun=DirectionalLight3D.new()
	add_child(sun)
	sun.rotation_degrees=Vector3(-49,-34,0)
	sun.light_color=Color("fff0d8")
	sun.light_energy=1.12
	var rim=OmniLight3D.new()
	rim.position=Vector3(2.52,3.85,-2.64)
	rim.omni_range=6.5
	rim.light_energy=1.4
	rim.light_color=Color("ffd39b")
	add_child(rim)
	for who in data.cast:
		var actor=Actor.new()
		actor.name=who
		add_child(actor)
		var row=data.cast[who]
		actor.create(row[0],row[1],row[2],row[3],row[4])
		actor.footfall.connect(_step_sound)
		actors[who]=actor
	room.hero=actors.values()[0]
	props=Props.new()
	add_child(props)
	props.setup(room,set_name,data.get("sockets",{}))
	for i in 8:
		var v=AudioStreamPlayer.new()
		v.bus="TravelEffects"
		add_child(v)
		audio.append(v)
	for id in data.get("props",[]):props.switch(id,true)
	for name_id in data.get("hide",[]):
		var node=room.hall.get_node_or_null(NodePath(name_id))
		if node:node.hide()
	_position_camera()
	if runner:
		runner.command.connect(issue)
		runner.advanced.connect(step)

func _step_sound():
	foot_index=1-foot_index
	sound("step" if foot_index==0 else "step2")

func sound(key):
	if muted or is_paused or not SOUNDS.has(key):return
	var v=audio[cursor]
	cursor=(cursor+1)%audio.size()
	v.stop()
	v.stream=SOUNDS[key][0]
	v.volume_db=SOUNDS[key][1]
	v.pitch_scale=1.
	v.play()

func pause_audio(yes:bool):
	is_paused=yes
	for v in audio:
		if v.playing or v.stream_paused:v.stream_paused=yes

func quiet():
	for v in audio:
		v.stream_paused=false
		v.stop()
		v.stream=null

func issue(c:Array):
	var op=c[0]
	if Journey.allow_qa:_cue_log.append(c)
	match op:
		"pose":
			runner.timed("pose:"+c[1],actors[c[1]].play(c[2]))
		"at":
			var a=actors[c[1]]
			a.reached=true
			a.position=Vector3(c[2],0,c[3])
			runner.timed("move:"+c[1],0.)
		"move":
			actors[c[1]].go(c[2],c[3],c[4],c[5])
			runner.timed("move:"+c[1],c[4])
			runner.timed("pose:"+c[1],c[4])
		"orient":actors[c[1]].orient(c[2])
		"face":
			var actor=actors[c[1]]
			var heading=c[2]
			if heading is String:heading=1 if actors[heading].position.x>=actor.position.x else -1
			actor.face(int(heading))
		"show":actors[c[1]].visible=c[2]
		"emotion":actors[c[1]].expression(c[2],c[3])
		"breathe":actors[c[1]].breathing=c[2]
		"speed":actors[c[1]].tempo=c[2]
		"shot":_tween("camera",_shot.duplicate(),c[1].duplicate(),c[2])
		"focus":
			var actor=actors[c[1]]
			_tween("camera",_shot.duplicate(),[actor.position.x,c[3],actor.position.z,c[2],_shot[4],_shot[5]],c[4])
		"shake":
			_tremor=c[2];_tremor_max=maxf(.001,c[2]);_tremor_power=c[1]
		"light":_tween("key_light",key_light,c[1],c[2])
		"volume":_tween("gain",gain,c[1],c[2])
		"fade":_tween("shade",shade,c[1],c[2])
		"effect":
			props.play(c[1],c[2]);runner.timed("effect:"+c[1],c[2])
		"prop":props.switch(c[1],c[2])
		"sfx":sound(c[1])
		"history":
			if not roll:
				var plane=CanvasLayer.new()
				plane.layer=6
				add_child(plane)
				roll=load("res://演出/序章/历史画卷.tscn").instantiate()
				plane.add_child(roll)
				roll.playing=false
				roll.set_process(false)
				roll.set_process_unhandled_key_input(false)
			roll_time=c[1]
			roll_left=c[2]
			roll.seek(roll_time)
			roll.visible=roll_left>0.
			runner.timed("history",roll_left)

func _tween(key,from,to,secs):
	_tracks[key]=[from,to,0.,secs]
	if runner:runner.timed(key,secs)
	_animate(0.)
	if key=="camera":_position_camera()

func _animate(dt):
	for key in _tracks.keys():
		var row=_tracks[key]
		row[2]+=dt
		var u=1. if row[3]<=.00001 else smoothstep(.0,1.,row[2]/row[3])
		if key=="camera":
			for i in 6:_shot[i]=lerpf(row[0][i],row[1][i],u)
		else:set(key,lerpf(row[0],row[1],u))
		if row[2]>=row[3]:_tracks.erase(key)

func _position_camera():
	var target=Vector3(_shot[0],_shot[1],_shot[2])
	var pitch=deg_to_rad(_shot[4])
	var yaw=deg_to_rad(_shot[5])
	var axis=Vector3(sin(yaw)*cos(pitch),sin(pitch),cos(yaw)*cos(pitch))
	var shake=Vector3(sin(98.*clock),cos(133.*clock)*.65,0)*_tremor_power*pow(_tremor/maxf(_tremor_max,.001),2)
	lens.look_at_from_position(target+axis*_shot[3]+shake,target+shake)
	for actor in actors.values():
		# Keep the feet projected on the floor. Give billboards just enough
		# depth for knees to clear a stool without changing their screen size.
		var point=actor.global_position+lens.global_basis.y*actor.center_height
		var depth=(lens.global_position-point).dot(lens.global_basis.z)
		var factor=1.-minf(.24,.69/maxf(.01,depth))
		actor.portrait.global_position=lens.global_position.lerp(point,factor)
		actor.portrait.scale=Vector3.ONE*factor

func step(dt:float):
	clock+=dt
	_tremor=maxf(0.,_tremor-dt)
	_animate(dt)
	if roll:
		roll_time+=dt
		roll_left=maxf(0.,roll_left-dt)
		roll.visible=roll_left>.0001
		if roll.visible:roll.seek(roll_time)
	room.clock=clock
	if set_name=="school":
		room.quills.write(clock)
		room.leaf.position.y=2.31+.098*sin(clock*1.92)
		room.leaf.rotation.y=.46*sin(clock*1.36)
		room.rings.rotation.y=.36*sin(clock*.49)
		for m in room.school_materials:m.set_shader_parameter("traveller",Vector2(0,-3.))
	else:room.animate_details()
	props.step(dt)
	sun.light_energy=1.16*key_light
	for a in actors.values():
		a.tint=Color(1.,.983,.957).lerp(Color(.66,.66,.84),clampf((1.-key_light)*.77,0.,1.))
		a.advance(dt)
	_position_camera()

func point_at(world_point:Vector3):
	return lens.unproject_position(world_point)
