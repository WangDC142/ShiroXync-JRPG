extends Node3D
## One actor has independent position, facing, pose, and expression tracks.
## All clips share a 128 px cell and a sole at y=111. No in-place sprite warping.
const ATLAS = {
	"lesson":preload("res://演出/课堂/class.png"),
	"props":preload("res://演出/课堂/magic.png"),
	"people":preload("res://演出/课堂/cast.png"),
	"run":preload("res://演出/课堂/run.png")
}
# atlas, ordered frame indices, seconds per frame, mode, optional return pose
const CLIPS = {
	"luna":{
		"idle":["lesson",[6],.18,"loop"], "sleep":["lesson",[0],.2,"loop"],
		"wake":["lesson",[0,1,2,3,3,2,4],.082,"hold"], "sit":["lesson",[6,5,4],.118,"hold"],
		"seated":["lesson",[4],.2,"loop"], "stand":["lesson",[4,5,6],.114,"hold"],
		"glance":["lesson",[6,7,7,7,7,6],.12,"once"],"turn":["lesson",[7],.21,"hold"],
		"book":["lesson",[8,8,8,9,9],.25,"loop"],"lower":["lesson",[10],.2,"hold"],
		"raise":["lesson",[11],.24,"hold"],"nod":["lesson",[6,12,12,6],.114,"once"],
		"tilt":["lesson",[6,11,11,11,6],.16,"once"],"facepalm":["lesson",[10,13,13],.14,"hold"],
		"giggle":["lesson",[14],.14,"loop"],"hush":["lesson",[15],.22,"hold"],
		"reach":["props",[0,1],.16,"hold"],"give":["props",[2,1],.155,"hold"],
		"take":["props",[1,1,2],.15,"hold"],"letter":["props",[2],.2,"hold"],
		"read":["props",[2,3],.24,"hold"],"crouch":["props",[12,4],.14,"hold"],
		"pickup":["props",[4,5,5,4,6],.154,"hold"],"bird":["props",[6],.2,"hold"],
		"carry":["props",[7],.19,"loop"],"draw":["props",[0,8],.15,"hold"],
		"cast":["props",[8,9,10],.16,"hold"],"point":["props",[9,10],.12,"hold"],
		"look_up":["props",[11],.2,"hold"],"hop":["props",[0,12,13,13,13,14,0],.101,"once"],
		"pant":["props",[15],.19,"loop"],"run":["run",[0,1,2,3,4,5,6,7],.09,"loop"],
		"backstep":["props",[0,12,0],.14,"once"],"no":["lesson",[6,7,6,7,6],.099,"once"]
	},
	"teacher":{
		"idle":["people",[0],.2,"loop"],"hands":["people",[1],.2,"hold"],
		"chalk":["people",[2],.18,"hold"],"throw":["people",[2,3,3,3,0],.096,"once"],
		"facepalm":["people",[4],.18,"hold"],"fold":["people",[5],.19,"hold"],
		"letter":["people",[6],.2,"hold"],"give":["people",[6,6,7],.14,"hold"],
		"hand":["people",[7],.2,"hold"],"nod":["people",[0,5,5,0],.18,"once"]
	},
	"pupil":{
		"idle":["people",[8],.16,"loop"],"giggle":["people",[9],.16,"loop"],
		"wave":["people",[8,10,10,10,8],.16,"once"],"reach":["people",[11],.17,"hold"],
		"seated":["people",[12],.2,"loop"],"glance":["people",[12,13],.126,"hold"],
		"laugh":["people",[14,14,15,15,14],.15,"loop"]
	}
}
const RIGS=preload("res://演出/动作/library.gd")
static func clip_bank():
	var bank=CLIPS.duplicate()
	bank["rig"]={}
	bank["staff"]={}
	for r in RIGS.CLIPS:
		var who="staff" if r[7]=="staff" else "rig"
		bank[who][r[0]]=[r[2],range(r[3]),r[4]/1000.,r[6],"idle",r[5]]
	return bank

signal footfall
var actions={}
var is_rig=false
var facing_row="E"
var view_index=0
var portrait := Sprite3D.new()
var contact := MeshInstance3D.new()
var role := ""
var clip := ""
var age := 0.0
var phase := 0.0
var tempo := 1.0
var breathing := 1.0
var heading := 1
var path_length := 0.0
var path_time := 0.0
var origin := Vector3.ZERO
var destination := Vector3.ZERO
var mood := ""
var mood_left := 0.0
var mood_span := 0.0
var last_step := -1
var height := 1.8
var foot_offset := 0.0
var center_height := 0.0
var tint := Color.WHITE
var reached := true

func create(kind:String, x:float,z:float,facing:int,initial:String):
	role=kind
	is_rig=kind in ["rig","staff"]
	actions=clip_bank()[role] if is_rig else CLIPS[role]
	facing_row="E" if facing>0 else "W"
	position=Vector3(x,0.,z)
	heading=facing
	phase=fposmod(float(str(name).hash()%421)*.024,PI*2.)
	height={"luna":1.85,"teacher":2.04,"pupil":1.52,"rig":1.85,"staff":1.85}[kind]
	portrait.name="Sprite"
	portrait.billboard=BaseMaterial3D.BILLBOARD_ENABLED
	portrait.texture_filter=BaseMaterial3D.TEXTURE_FILTER_NEAREST
	portrait.alpha_cut=SpriteBase3D.ALPHA_CUT_DISCARD
	portrait.shaded=false
	portrait.pixel_size=height/float({"luna":96,"teacher":98,"pupil":83,"rig":80,"staff":80}[kind])
	portrait.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(portrait)
	contact.name="Contact"
	contact.mesh=PlaneMesh.new()
	contact.mesh.size=Vector2(1.03,.69)
	contact.position.y=.027
	var mat=ShaderMaterial.new()
	mat.shader=preload("res://特效/环境特效/footshade.gdshader")
	mat.set_shader_parameter("density",.75)
	contact.material_override=mat
	contact.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(contact)
	play(initial)

func face(signum:int):
	heading=signum
	if is_rig:
		orient("E" if heading>0 else "W")
	else:portrait.flip_h=heading<0

func orient(direction:String):
	facing_row=direction
	if direction.ends_with("E"):heading=1
	elif direction.ends_with("W"):heading=-1
	if is_rig and clip!="":
		var rows=actions[clip][5]
		var matching=direction
		if matching not in rows:
			var side="E" if heading>0 else "W"
			var depth="N" if direction.begins_with("N") else "S"
			matching=depth+side if (depth+side) in rows else side
			if matching not in rows:matching="S"+side
		view_index=maxi(0,rows.find(matching))
		portrait.flip_h=false
		_sample()
	else:portrait.flip_h=heading<0

func play(id:String) -> float:
	clip=id
	age=0.
	last_step=-1
	var spec=actions[clip]
	portrait.frame=0
	if is_rig:
		portrait.texture=load(spec[0])
		portrait.hframes=spec[1].size()
		portrait.vframes=spec[5].size()
		orient(facing_row)
	else:
		portrait.texture=ATLAS[spec[0]]
		portrait.hframes=8 if spec[0]=="run" else 4
		portrait.vframes=1 if spec[0]=="run" else 4
		face(heading)
	_sample()
	return spec[1].size()*float(spec[2])/maxf(tempo,.001)

func go(x:float,z:float,duration:float,action:String):
	origin=position
	destination=Vector3(x,position.y,z)
	path_time=0.
	path_length=duration
	reached=false
	if absf(x-origin.x)>.01:
		face((1 if x>origin.x else -1)*(-1 if action=="backstep" else 1))
	play(action)
	if is_rig and absf(z-origin.z)>absf(x-origin.x):
		orient("N" if z<origin.z else "S")

func advance(dt:float):
	age+=dt*tempo
	phase+=dt
	mood_left=maxf(0.,mood_left-dt)
	if not reached:
		path_time=minf(path_time+dt,path_length)
		var u=clampf(path_time/path_length,0.,1.)
		position=origin.lerp(destination,lerpf(u,smoothstep(0.,1.,u),.27))
		if path_time>=path_length-.000001:
			position=destination
			reached=true
			if clip in ["run","walk","backstep"]:play("idle")
	var spec=actions[clip]
	if spec[3]=="once" and age>=spec[2]*spec[1].size():play(spec[4] if spec.size()>4 else "idle")
	_sample()

func _sample():
	var spec=actions[clip]
	var n=floori(age/spec[2])
	var q=posmod(n,spec[1].size()) if spec[3]=="loop" else mini(n,spec[1].size()-1)
	portrait.frame=spec[1][q]+(view_index*spec[1].size() if is_rig else 0)
	if is_rig:
		if clip in ["walk","run"] and n!=last_step and n%4==1:footfall.emit()
		last_step=n
		center_height=portrait.pixel_size*47.+foot_offset
		portrait.position=Vector3.UP*center_height
		portrait.modulate=tint
		contact.visible=clip not in ["sleep_bed","nap_desk","seated"]
		return
	var frequency=2.44
	var rate=.014
	if clip in ["giggle","laugh"]:frequency=18.;rate=.025
	if clip=="pant":frequency=6.78;rate=.036
	if clip=="sleep":frequency=1.98;rate=.027
	var lift=(.5+.5*sin(phase*frequency))*rate*breathing
	if clip=="run":
		lift=.0
		if n!=last_step and n%4==1:footfall.emit()
		last_step=n
	if clip=="hop":
		var u=clampf((age-.145)/.39,.0,1.)
		lift=4.*u*(1.-u)*.39
	var seat=clip in ["sleep","wake","seated","laugh"] or (role=="pupil" and clip=="glance")
	if clip in ["sit","stand"]:seat=portrait.frame==4
	center_height=portrait.pixel_size*47.+lift+foot_offset+(.145 if seat else .0)
	portrait.position=Vector3.UP*center_height
	portrait.modulate=tint
	contact.visible=not seat
	contact.scale=Vector3.ONE*(1.-minf(.42,lift*.9))

func expression(symbol:String, duration:float):
	mood=symbol
	mood_left=duration
	mood_span=duration
