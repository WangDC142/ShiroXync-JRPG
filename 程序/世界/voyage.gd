extends Node3D
## A new overworld independent of any previous exploration prototype.
const Helm=preload("res://程序/世界/helmsman.gd")
var pilot
var town
var town_palette
const Terrain=preload("res://程序/世界/footpaths.gd")
const Lighting=preload("res://程序/世界/valley_light.gd")
const Walker=preload("res://程序/世界/walker.gd")
const Dialog=preload("res://程序/世界/voices.gd")
const Interface=preload("res://程序/世界/travel_ui.gd")
const Music=preload("res://程序/世界/music.gd")
const MENU=["继续旅行","区域地图","自由对战","设置","保存进度","返回标题","退出游戏"]
const OPTIONS=["水面倒影","景深","声音设置","切换全屏","行走镜头俯角","快捷传送","返回"]
const AUDIO_OPTIONS=["声音总开关","音乐音量","音效音量","环境音量","返回"]
const CAMERA_MIN=.77
const CAMERA_MAX=1.29
var plan={}
var terrain
var weather
var scenery
var cam:Camera3D
var player
var actors={}
var hud
var music
var points=[]
var near={}
var state="walk"
var selection=0
var dialogue={}
var page=0
var letters=0.
var clock=0.
var fade=1.
var transitioning=false
var notice=""
var notice_t=0.
var location_t=0.
var tips=0.
var choice_mode=false
var zoom=1.
var optical_zoom=1.
var camera_distance=.0
var photo_offset=Vector2.ZERO
var photo_yaw=0.
var photo_height=0.
var photo_instructions=0.
var progress_time=.0
var fullmap_from_menu=false
var aim=Vector3.ZERO
var look=Vector2.ZERO
var velocity=Vector2.ZERO
var pad=false
var ready_to_walk=false
var arena_wait=false
var input_lock=.0
var story_t=.0
var focus_event=""
var photo_hidden=false
var _returning=false
var _save_delay=0.
var _frozen=false
var pitch_drag=false
var _views=[]
var lake_wide=false
var lake_blend=.0
var lake_hint=.0
var _change_pending=""
var _walk_time=0.
var _bell_count=0
var _held=0.
var _confirm=0.
var show_marker=true
var tutorial=false
var choice_follow=0.
var map_stage=""
var desk
var theatre
const AtlasDesk=preload("res://程序/世界/atlas_desk.gd")

func _ready():
	get_tree().auto_accept_quit=false
	Journey.main_active=true
	Input.set_default_cursor_shape(Input.CURSOR_ARROW)
	plan=Journey.surveys[Journey.area]
	_views=plan.get("outlooks",[]).duplicate()
	if plan.has("vista"):_views.append(plan.vista+[float(plan.get("vista_zoom",.156)),3.7,14.25])
	Journey.discoveries[Journey.area]=true
	scenery=load(preload("res://程序/系统/资源路径.gd").scene(Journey.area)+".tscn").instantiate()
	add_child(scenery)
	match Journey.area:
		"snow":terrain=scenery
		"passage":terrain=preload("res://地图/望雁古道/探索场景/古道/road.gd").new(plan)
		"hollow":terrain=preload("res://地图/幽邃地窟/探索场景/地形/stone_floor.gd").new(plan,scenery.land)
		_:terrain=Terrain.new(plan)
	if Journey.area in ["lake","chimes"]:
		var north=Journey.area=="chimes"
		var adjacent=load(preload("res://程序/系统/资源路径.gd").scene("lake" if north else "chimes")+".tscn").instantiate()
		adjacent.name="AcrossTheSaddle"
		adjacent.position=Vector3(-22.,0.,-56.8)*(-1. if north else 1.)
		for group in adjacent.get_children():
			if group.name in ["Horizon","Treasures"]:
				group.free()
				continue
			for mesh in group.get_children():
				if mesh.name in ["Water_MirrorBasin","Skerries","Sheltered_Lilies"] or mesh.get_meta("action","") in ["sail","gulls"]:mesh.free()
		add_child(adjacent)
	cam=Camera3D.new()
	cam.name="TravelCamera"
	cam.fov=rad_to_deg(2.*atan(tan(deg_to_rad(14.))*CAMERA_MAX))
	cam.near=.105;cam.far=369. if Journey.area in ["lake","chimes"] else 129.
	zoom=Journey.arrival_zoom
	Journey.arrival_zoom=1.
	cam.current=true
	add_child(cam)
	weather=Lighting.new()
	weather.name="ValleyLight"
	add_child(weather)
	weather.install(scenery,cam,plan,Journey.dusk,false,Journey.lite)
	if Journey.area=="passage":
		weather.river=scenery.water_surface
	weather.set_quality(Journey.lite)
	weather.focus_ratio=Journey.lens
	for id in Journey.opened:weather.open_chest(id)
	_populate()
	player=Walker.new()
	player.build("player","luna","露娜",1.755,Journey.facing)
	add_child(player)
	if Journey.area=="port":pilot=Helm.new(self)
	elif Journey.area=="passage":pilot=preload("res://地图/望雁古道/探索场景/古道/ferry.gd").new(self)
	else:Journey.sailing=false
	if not Journey.sailing:
		Journey.foot=terrain.closest_safe(Journey.foot)
		if Journey.area=="passage":Journey.passage_y=terrain.sample(Journey.foot)
		player.position=terrain.location(Journey.foot)
	player.pose(Vector2.ZERO,0.,0.)
	aim=player.position
	_camera(.0,true)
	if Journey.area not in ["lake","chimes"]:weather.step(.0,player.position,cam.global_position.distance_to(player.position+Vector3.UP*.83))
	var canvas=CanvasLayer.new()
	canvas.layer=14
	add_child(canvas)
	desk=AtlasDesk.new(self)
	hud=preload("res://程序/世界/town_journal.gd").new() if Journey.area=="town" else Interface.new()
	hud.app=self
	canvas.add_child(hud)
	music=Music.new()
	add_child(music)
	music.mount(Journey.area,Journey.dusk,Journey.quiet,plan)
	if Journey.area=="snow":music.vesper_strike.connect(_toll_cathedral)
	if Journey.area=="town":
		town=preload("res://程序/世界/town_life.gd").new()
		add_child(town)
		town.setup(self)
		Journey.foot=terrain.closest_safe(Journey.foot)
		player.position=terrain.location(Journey.foot)
	near=_nearest()
	tutorial=Journey.fresh
	tips=9.3 if tutorial else .0
	location_t=5.3 if Journey.new_visit else 2.8
	Journey.new_visit=false;Journey.fresh=false
	if not Journey.notice.is_empty():toast(Journey.notice,4.5);Journey.notice=""
	if Journey.no_disk:fade=0.
	ready_to_walk=true

func _populate():
	for row in plan.npcs:
		var a=Walker.new()
		a.position=terrain.location(Vector2(row[2],row[3]))
		add_child(a)
		a.build(row[0],row[1],row[6],row[5],1 if row[7]=="left" else 0)
		actors[row[0]]=a
		terrain.persons.append(a)
		points.append({"id":row[0],"kind":"npc","p":a.position,"h":row[5],"radius":1.88,"actor":a})
	for e in plan.get("foes",[]):
		if Journey.beaten.has(e[0]):continue
		var a=Walker.new()
		a.position=Vector3(e[2],e[3]+.028,e[4])
		add_child(a)
		a.build(e[0],e[1],Dialog.ENEMY.get(e[0],Dialog.name_of(e[0])),e[5],1,true)
		actors[e[0]]=a
		terrain.persons.append(a)
		points.append({"id":e[0],"kind":"foe","p":a.position,"h":e[5],"radius":2.58 if e[0]=="bear" else 2.27,"actor":a,"wave":e[6]})
	for e in plan.events:
		var radius={"chest":1.753,"exit":2.13,"inn":1.99,"well":2.22,"shrine":2.094,"bell":1.74}.get(e[1],1.652)
		var h={"inn":1.86,"post":1.65,"bell":2.25,"shrine":1.85,"chest":.81,"exit":1.61}.get(e[1],1.17)
		points.append({"id":e[0],"kind":e[1],"p":Vector3(e[2],e[3],e[4]),"h":h,"radius":radius})

func _nearest():
	if Journey.area=="snow":
		var choice=scenery.prompt()
		if not choice.is_empty() or scenery.nav.inside>=0:return choice
	if Journey.sailing and pilot:return pilot.nearest(Journey.foot)
	# Offer the cave route at the visible approach as well as the actual portal.
	if Journey.area=="passage" and player.position.y<1. and Journey.foot.distance_to(Vector2(62.4,33.))<1.65:
		var entrance=by_id("passage_to_hollow").duplicate()
		entrance.p=Vector3(62.4,.55,32.4)
		return entrance
	var best={}
	var score=100.
	var who=Dialog.goal_id()
	for item in points:
		if item.has("actor"):item.p=item.actor.position
		var y_diff=absf(item.p.y-player.position.y)
		if y_diff>.886:continue
		var d=Vector2(item.p.x,item.p.z).distance_to(Journey.foot)
		var edged=item.id==near.get("id","")
		if d>item.radius+(.105 if edged else .0):continue
		var value=d+.26*y_diff
		if item.id==who:value-=.455
		if item.kind=="door" and d<.92:value-=.49
		if item.kind=="quay":value-=.254
		if item.kind=="npc":value-=.16
		elif item.kind=="foe":value-=.42
		if Journey.opened.has(item.id):value+=.51
		if edged:value-=.098
		if value<score:best=item;score=value
	return best

func by_id(id):
	for item in points:
		if item.id==id:return item
	return {}

func toast(s,time=2.66):
	notice=s;notice_t=time

func _show_text(title,text,opts=[],after=""):
	dialogue={"title":title,"lines":[text],"options":opts,"after":after}
	page=0;letters=.0;selection=0;choice_mode=false;state="talk";input_lock=.09

func speak(id):
	if Journey.area=="snow" and scenery.use(id,self):return
	if town and town.handle(id):return
	if pilot and pilot.berths.has(id):pilot.use(id);return
	if Journey.SPOILS.has(id):
		if not Journey.opened.has(id):
			if id=="bearcache" and not Journey.beaten.has("bear"):
				_show_text("旧木箱","一只巨大的熊掌按在箱盖上。先看看白熊怎么了。")
				return
			var got=Journey.collect(id)
			weather.open_chest(id,false)
			toast(got,3.49)
			music.effect("loot")
			input_lock=.32
		else:toast("箱子已经空了。",1.51)
		return
	focus_event=id
	dialogue=Dialog.lines(id)
	page=0;letters=.0;selection=0;choice_mode=false
	state="talk";velocity=Vector2.ZERO
	tips=0.;location_t=0.;notice_t=0.
	input_lock=.1
	music.effect("ui_confirm")
	if actors.has(id):
		Journey.known[id]=true
		var d=actors[id].position-player.position
		player.face=(1 if d.x<0. else 2) if absf(d.x)>absf(d.z) else (3 if d.z<0. else 0)
		player.pose(Vector2.ZERO,0.,0.)

func line():
	return str(dialogue.lines[page]) if not dialogue.is_empty() else ""

func advance():
	if state!="talk" or input_lock>.0:return
	if letters<line().length():
		letters=line().length()
		choice_mode=page==dialogue.lines.size()-1 and not dialogue.options.is_empty()
		return
	if page+1<dialogue.lines.size():
		page+=1;letters=.0;choice_mode=false;input_lock=.096
		music.effect("ui_page")
		return
	var op=dialogue.options[selection][1] if choice_mode else dialogue.after
	_action(op)

func _end_talk():
	state="walk";choice_mode=false;focus_event="";dialogue={};velocity=Vector2.ZERO
	input_lock=.126;selection=0
	Journey.save_now()

func open_theatre(id=""):
	if theatre or state!="walk" or transitioning or _returning or not ready_to_walk:return false
	theatre=load("res://程序/演出/director.gd").new()
	add_child(theatre)
	theatre.mount(self,id)
	return theatre!=null

func _action(op):
	if op is String and op.begins_with("stage_"):
		_end_talk()
		open_theatre(op.trim_prefix("stage_"))
		return
	music.effect("ui_cancel" if op=="close" else "ui_confirm")
	if town and town.payment(op):return
	match op:
		"accept":
			Journey.story=1
			_end_talk()
			toast("接下委托    ·    第三声钟",3.43)
			music.effect("quest")
		"retrieve":
			Journey.story=3;Journey.carried["归雁铃"]=true
			if weather.small_bell:weather.small_bell.visible=false
			Journey.save_now()
			music.effect("bell")
			_show_text("归雁铃","铃腹刻着一对飞雁。钟楼前的老人一定在等着这声回响。",[["沿原路返回镇口","home"],["再看看古道","close"]])
			toast("获得    ·    归雁铃")
		"finish":
			_end_talk()
			state="ending";story_t=0.;_bell_count=0
			Journey.story=4;Journey.carried.erase("归雁铃");Journey.carried["归雁铜章"]=true
			weather.toll_age=.0
			Journey.silver+=120
			Journey.save_now()
			music.effect("bell")
		"peal":
			weather.toll_age=0.
			music.effect("thousand_bells")
			_end_talk()
		"ring":
			if Journey.area=="snow":music.ring_church()
			else:
				weather.toll_age=.0
				music.effect("bell")
			_end_talk()
		"ticket":
			Journey.known["ticket"]=true;Journey.carried["船夫的渡票"]=true
			Journey.silver+=32
			_end_talk();toast("船夫的渡票    ·    银币  +32")
		"hint":_show_text("巡路人","从我身边的镇门往东走，见到两盏矮石灯就上木阶。吊桥那边有座挂着铃绳的石门。")
		"buy":
			if Journey.herbs>=3:_show_text(dialogue.title,"三只药囊都装满了。");return
			if Journey.silver<24:_show_text(dialogue.title,"还差 "+str(24-Journey.silver)+" 枚银币。沿途的宝箱里或许还有些零钱。");return
			if Journey.herbs<3:
				Journey.silver-=24;Journey.herbs+=1
			_end_talk();music.effect("loot");toast("已装备药囊    ·    野外急救包  +"+str(Journey.herbs))
		"rest":
			if Journey.silver<12:_show_text(dialogue.title,"住店需要 12 枚银币。等你需要歇脚时再来。");return
			Journey.silver-=12;Journey.rested=true;_end_talk()
			toggle_time(false);toast("休息充足    ·    下一场野外战斗同步值  +15")
		"practice":_transition("practice")
		"home","travel":_transition("area")
		"restart":
			_transition("restart")
		"title":
			_end_talk()
			state="title";selection=0
		"quit":_leave_game()
		_:
			if str(op).begins_with("route_"):_transition(op)
			elif str(op).begins_with("fight_"):_transition(str(op).trim_prefix("fight_"))
			else:_end_talk()

func toggle_time(with_text=true):
	Journey.dusk=not Journey.dusk
	weather.night_goal=1. if Journey.dusk else 0.
	music.change_hour(Journey.dusk)
	Journey.save_now()
	if with_text:toast("夜幕降临" if Journey.dusk else "晨光初照",1.85)

func _transition(action, cue=""):
	if transitioning:return
	transitioning=true
	_change_pending=action
	velocity=Vector2.ZERO
	state="depart"
	# 对话和菜单已经播放确认声，自动过界才使用场景转场声。
	if cue!="":music.effect(cue)
	Journey.facing=player.face
	Journey.save_now()

func _switch_scene():
	if _returning:return
	_returning=true
	var next=_change_pending
	if Journey.area=="snow" or next in ["route_snow","warp_snow"]:Journey.arrival_zoom=zoom
	if next in ["route_lake","route_chimes","warp_lake","warp_chimes","route_hollow","warp_hollow"] or (Journey.area=="hollow" and next in ["route_passage","warp_passage"]):
		Journey.arrival_zoom=zoom
	music.stop_all()
	if next=="warp_"+Journey.VISIT_ID:
		Journey.arrival_zoom=zoom
		Journey.main_active=false
		get_tree().call_deferred("change_scene_to_file",Journey.VISIT_SCENE)
		return
	if str(next).begins_with("warp_"):
		Journey.change_area(str(next).trim_prefix("warp_"),true)
		get_tree().call_deferred("reload_current_scene")
	elif str(next).begins_with("route_"):
		var to=str(next).trim_prefix("route_")
		if not Journey.change_area(to):
			_returning=false;transitioning=false;_resume();toast("路标已损坏，暂时无法通行。");return
		get_tree().call_deferred("reload_current_scene")
	elif next=="area" or next=="restart":
		if next=="restart":Journey.restart()
		else:Journey.change_area("passage" if Journey.area=="town" else "town")
		get_tree().call_deferred("reload_current_scene")
	elif next=="practice":Journey.call_deferred("begin_encounter","practice",[])
	else:
		var e=by_id(next)
		if e.is_empty():
			_returning=false;transitioning=false;state="walk";return
		Journey.call_deferred("begin_encounter",next,e.wave)

func _toll_cathedral():
	if Journey.area=="snow":scenery.nav.ring()
	weather.toll_age=.0

func _leave_game():
	if _returning:return
	_returning=true
	if theatre:theatre.leave()
	ready_to_walk=false
	Journey.facing=player.face
	Journey.save_now()
	music.stop_all()
	# Allow playing Vorbis streams to leave the mixer before shutdown.
	await get_tree().create_timer(.16,true,false,true).timeout
	get_tree().quit()

func _notification(what):
	if what==NOTIFICATION_WM_CLOSE_REQUEST and is_node_ready() and ready_to_walk:_leave_game()
	if what==NOTIFICATION_APPLICATION_FOCUS_OUT and ready_to_walk and not Journey.no_disk:
		if theatre:theatre.pause_play()
		velocity=Vector2.ZERO
		Journey.save_now()

func walk_pitch():
	return lerpf(float(plan.get("min_pitch",12.)),float(plan.camera[1]),Journey.pitch_step/20.)

const WALK_TARGET=Vector3(.489,1.116,-.741)

func camera_axis(angle,yaw):
	return Vector3(sin(yaw)*cos(angle),sin(angle),cos(yaw)*cos(angle))

func _camera(dt,instant=false):
	var distance:float=plan.camera[0]
	var angle=deg_to_rad(plan.camera[1]+photo_height if state in ["photo","ending"] else walk_pitch())
	var yaw=deg_to_rad(plan.camera[2]+photo_yaw)
	var destination=player.position
	destination.y=(-1.009 if Journey.area=="passage" else .421) if Journey.sailing else terrain.sample(Journey.foot)+.024
	# Taller landmarks open up the frame gradually as the traveller crosses their forecourt.
	if state!="photo" and not Journey.sailing and not plan.get("fixed_framing",false):
		var peak=0.
		var expand=0.
		for v in _views:
			var local_p=Journey.foot-Vector2(v[0],v[1])
			var show=(1.-smoothstep(v[5],v[6],absf(local_p.x)))*(1.-smoothstep(float(v[2])*.44,float(v[2]),absf(local_p.y)))
			peak=maxf(peak,float(v[3])*show)
			expand=maxf(expand,float(v[4])*show)
		if Journey.area=="chimes":
			var vista=(1.-smoothstep(4.6,16.,absf(Journey.foot.x-.26)))*smoothstep(-22.,-16.4,Journey.foot.y)*(1.-smoothstep(-6.,5.33,Journey.foot.y))
			peak+=10.72*vista
			distance=lerpf(distance,maxf(distance,69.2),vista)
		destination.y+=peak
		distance*=1.+expand
	var focus_center=player.position+Vector3.UP*.835
	var look_point=Vector3(0.,0.,0.)
	if state=="talk" and not near.is_empty() and not plan.get("fixed_framing",false):
		look_point=(near.p-destination)*.265
		distance*=.939
	if state=="ending":
		destination=player.position.lerp(Vector3(-3.71,5.73,-10.482),smoothstep(.0,1.91,story_t)*(1.-smoothstep(4.32,5.9,story_t)))
		distance*=1.+.19*sin(PI*clampf(story_t/6.,0.,1.))
	var wanted=Vector2(velocity.x*.124,velocity.y*.122) if state=="walk" else Vector2.ZERO
	look=look.lerp(wanted,1.-exp(-dt*3.58))
	destination+=WALK_TARGET+Vector3(look.x+photo_offset.x,0.,look.y+photo_offset.y)+look_point
	if instant:aim=destination
	else:
		aim.x=lerpf(aim.x,destination.x,1.-exp(-dt*9.6))
		aim.y=lerpf(aim.y,destination.y,1.-exp(-dt*5.94))
		aim.z=lerpf(aim.z,destination.z,1.-exp(-dt*9.4))
	camera_distance=distance if instant else lerpf(camera_distance,distance,1.-exp(-dt*8.99))
	var target=aim
	var reach=camera_distance
	var panorama=smoothstep(.0,1.,lake_blend)
	if panorama>0.:
		var size=get_viewport().get_visible_rect().size
		var ratio=size.x/maxf(size.y,1.)
		var northern=Journey.area=="chimes"
		target=aim.lerp(Vector3(.0,11.4,-5.) if northern else Vector3(-11.,8.,-25.),panorama)
		reach=lerpf(camera_distance,(121. if northern else 153.)*maxf(1.,1.74/ratio),panorama)
		angle=lerpf(angle,deg_to_rad(20. if northern else 18.7),panorama)
		yaw=lerpf(yaw,deg_to_rad(-4. if northern else -18.),panorama)
	# Zoom the projection, keeping the eye, fog reference and shadow ranges fixed.
	optical_zoom=zoom if instant else lerpf(optical_zoom,zoom,1.-exp(-dt*8.99))
	if Journey.area in ["passage","hollow","snow"]:
		cam.fov=rad_to_deg(2.*atan(tan(deg_to_rad(14.))*optical_zoom))
		weather.set_magnification(1.)
	else:weather.set_magnification(CAMERA_MAX/lerpf(optical_zoom,1.,panorama))
	var dir=camera_axis(angle,yaw)
	var ideal=target+dir*reach
	cam.look_at_from_position(ideal,target,Vector3.UP)
	if Journey.area in ["lake","chimes"]:
		# Only the distant rim follows the camera. Gulls share Horizon but fly in world space.
		var bank=scenery.get_node("Horizon/Four_Seasons_Rim")
		bank.rotation.y=yaw
		bank.position.x=target.x
	var center=player.position+Vector3.UP*.835
	var at=aim if state in ["photo","ending"] else focus_center
	weather.step(dt,center,cam.position.distance_to(at.lerp(target,panorama)))
	if Journey.area=="snow":scenery.follow(dt,weather)
	if Journey.area in ["passage","hollow"]:scenery.follow(center,cam,weather,cam.position.distance_to(at))
	if Journey.area in ["lake","chimes"]:
		weather.lens.set_shader_parameter("focus_strength",weather.focus_ratio*(.83 if weather.reduced else 1.)*lerpf(1.,.19,maxf(panorama,smoothstep(39.,69.,reach) if Journey.area=="chimes" else 0.)))
		if panorama>.15:weather.lens.set_shader_parameter("lane_depth",-1.)

func _keys():
	var v=Vector2.ZERO
	if Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP):v.y-=1.
	if Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN):v.y+=1.
	if Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT):v.x-=1.
	if Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT):v.x+=1.
	if not Input.get_connected_joypads().is_empty():
		var stick=Vector2(Input.get_joy_axis(0,JOY_AXIS_LEFT_X),Input.get_joy_axis(0,JOY_AXIS_LEFT_Y))
		if stick.length()>.19:v+=stick.normalized()*minf(1.,(stick.length()-.19)/.69)
		v.x+=float(Input.is_joy_button_pressed(0,JOY_BUTTON_DPAD_RIGHT))-float(Input.is_joy_button_pressed(0,JOY_BUTTON_DPAD_LEFT))
		v.y+=float(Input.is_joy_button_pressed(0,JOY_BUTTON_DPAD_DOWN))-float(Input.is_joy_button_pressed(0,JOY_BUTTON_DPAD_UP))
	return v.limit_length(1.)

func move_actor(axis:Vector2,running:bool,dt:float):
	if Journey.sailing and pilot:
		pilot.step(axis,running,dt)
		return
	if axis.length_squared()>.01:
		lake_wide=false
	var speed=6.145 if running else 3.669
	var d=axis
	var move=Vector2(d.x,d.y*1.136).limit_length(1.)
	velocity=velocity.move_toward(move*speed,(37.7 if d.length()>.05 else 46.)*dt)
	var old=Journey.foot
	var straight=axis.length_squared()>.01 and (axis.x==0. or axis.y==0.)
	var assist=straight and velocity.dot(axis)>0. and is_zero_approx(velocity.cross(axis))
	var position2=scenery.travel(velocity*dt,dt) if Journey.area=="snow" else terrain.walk(old,velocity*dt,assist)
	Journey.foot=position2
	var dis=position2.distance_to(old)
	var foot=terrain.location(position2)
	player.position=foot
	# Frames 1 and 3 are contacts. Match the audition cadence without changing world speed.
	var phase_before=player.walk_time
	player.pose(velocity.normalized(),dis,dt,running)
	Journey.facing=player.face
	if dis>0. and floori((player.walk_time+1.000001)*.5)>floori((phase_before+1.000001)*.5):
		music.step(terrain.last_kind,position2,running)
	if dis>.001:
		_save_delay=.0
		_walk_time+=dt
		if _walk_time>9.5:_walk_time=.0;Journey.save_now()
	elif _save_delay<1.124:
		_save_delay+=dt
		if _save_delay>=1.124:Journey.save_now()
	near=_nearest()
	if Journey.area=="town" and position2.x>=23.047 and absf(position2.y-3.867)<1.805:_transition("area","travel")
	elif Journey.area=="passage" and axis.x<-.18 and position2.x<=3.6 and absf(position2.y-39.614)<2.1:_transition("area","travel")

	else:
		for gate in plan.get("transits",{}).values():
			if gate.manual:continue
			var delta_p=position2-Vector2(gate.at[0],gate.at[2])
			var direction={"N":Vector2.UP,"S":Vector2.DOWN,"W":Vector2.LEFT,"E":Vector2.RIGHT}[gate.axis]
			if axis.dot(direction)<.18 or absf(foot.y-gate.at[1])>.6:continue
			if absf(delta_p.cross(direction))<=gate.width*.5 and delta_p.dot(direction)>=-.015 and delta_p.dot(direction)<1.01:
				_transition("route_"+gate.to,"travel")
				break

func _process(delta):
	if not ready_to_walk or _returning:return
	if theatre:
		theatre.tick(delta)
		return
	var dt=minf(delta,.068)
	clock+=dt
	if Journey.area in ["lake","chimes"]:
		lake_hint=maxf(.0,lake_hint-dt)
		if state!="walk":
			lake_wide=false
		var speed=1.24 if lake_wide else (1.68 if velocity.length()>.1 or state!="walk" else .62)
		lake_blend=move_toward(lake_blend,1. if lake_wide else 0.,dt*speed)
	if pilot:pilot.rock_at_berth()
	if transitioning:
		fade=minf(1.,fade+dt*3.396)
		music.fade(1.-fade)
		if fade>=.999:_switch_scene()
		hud.queue_redraw()
		return
	if town and state=="door":
		town.animate(dt)
		hud.queue_redraw()
		return
	if fade>0.:fade=maxf(0.,fade-dt*2.14)
	input_lock=maxf(0.,input_lock-dt)
	location_t=maxf(.0,location_t-dt)
	notice_t=maxf(.0,notice_t-dt)
	tips=maxf(.0,tips-dt)
	photo_instructions=maxf(.0,photo_instructions-dt)
	if state not in ["pause","map","bag","title","settings","audio","warp"]:Journey.seconds+=dt
	if state=="bag":hud.book.finish_close(self)
	if state=="map" and desk.mode==2:desk.pan_keys(_keys(),dt)
	if town:
		if town.interior:
			town.step(dt)
			music.follow(dt,player.position)
			hud.queue_redraw()
			return
		town.outside_step(dt)
	if state=="walk":
		var fast=Input.is_key_pressed(KEY_SHIFT) or Input.is_joy_button_pressed(0,JOY_BUTTON_X)
		move_actor(_keys() if fade<.69 else Vector2.ZERO,fast,dt)
	elif state=="talk":
		letters=minf(float(line().length()),letters+dt*38.)
		if letters>=line().length():choice_mode=not dialogue.options.is_empty() and page==dialogue.lines.size()-1
	elif state=="photo":
		if not _frozen:
			photo_offset=photo_offset+_keys()*(5.2*dt)
			photo_offset=photo_offset.clamp(Vector2(-7.,-6.6),Vector2(7.,6.6))
			photo_yaw=clampf(photo_yaw+dt*21.*(float(Input.is_key_pressed(KEY_E))-float(Input.is_key_pressed(KEY_Q))),-19.,19.)
	elif state=="ending":
		story_t+=dt
		if story_t>1.62 and _bell_count==0:music.effect("bell");_bell_count=1;weather.toll_age=.0
		if story_t>3.32 and _bell_count==1:music.effect("song");_bell_count=2;weather.toll_age=.0
		if story_t>6.8:_finish_event()
	if state!="photo" or not _frozen:
		for id in actors:
			var a=actors[id]
			var origin=a.position
			a.civil(dt,player.position,near.get("id","")==id,state=="talk" and focus_event==id)
			if a.position.x!=origin.x and not a.monster:
				var p=Vector2(a.position.x,a.position.z)
				var surface=terrain.sample(p)
				if terrain.free_at(p,surface,false) and absf(surface-origin.y)<.26:
					a.position=terrain.location(p)
				else:a.position=origin
		_camera(dt)
	music.follow(dt,player.position)
	hud.queue_redraw()

func _finish_event():
	_end_talk()
	_show_text("守钟人","听见了吗？第三声从山那头回来了。拿着这枚铜章。今后过渡，你就是自己人。")
	toast("委托完成    ·    归雁铜章    ·    银币  +120",4.8)

func toggle_fullscreen():
	var full=DisplayServer.window_get_mode() in [DisplayServer.WINDOW_MODE_FULLSCREEN,DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN]
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED if full else DisplayServer.WINDOW_MODE_FULLSCREEN)

func is_slider(i):
	return (state=="settings" and i==4) or (state=="audio" and i in [1,2,3])

func adjust(option,signum=1):
	if state=="audio":
		if option==0:
			Journey.quiet=not Journey.quiet
			music.mute(Journey.quiet)
			Journey.save_now()
			music.effect("ui_move")
		elif option in [1,2,3]:
			var channel=option-1
			music.set_level(channel,music.levels[channel]+signum)
			music.save_levels()
			if channel==1:music.effect("ui_move")
		elif option==4:_back()
		return
	match option:
		0:
			Journey.lite=not Journey.lite
			weather.set_quality(Journey.lite)
		1:
			var choices=[0.,.64,1.,1.22]
			var idx=choices.find(Journey.lens)
			Journey.lens=choices[posmod(idx+signum,choices.size())]
			weather.focus_ratio=Journey.lens
		2:
			state="audio";selection=1
		3:toggle_fullscreen()
		4:Journey.pitch_step=clampi(Journey.pitch_step+signum,0,20)
		5:
			state="warp";selection=Journey.WARP_STOPS.find(Journey.area)
		6:_back();return
	Journey.save_now()
	music.effect("ui_confirm" if option in [2,5] else "ui_move")

func press_menu(i):
	if state=="bag":
		hud.book.choose(self,i)
		return
	if state=="title":
		music.effect("ui_confirm")
		match i:
			0:_resume()
			1:_show_text("重新启程","从风铃渡重新开始，当前旅程的进度将被替换。",[["返回标题","title"],["重新开始","restart"]])
			2:_show_text("结束旅程","保存本次旅程并退出游戏？",[["保存并退出","quit"],["返回标题","title"]])
		return
	if state=="map":
		if desk.use(i):return
		if i in [10,11]:
			map_stage=hud.MAPKEY[posmod(hud.MAPKEY.find(map_stage)+(1 if i==11 else -1),hud.MAPKEY.size())]
			music.effect("ui_page")
		elif i==12:_back()
		return
	if state=="warp":
		if i==Journey.WARP_STOPS.size():_back();return
		if i>=0 and i<Journey.WARP_STOPS.size():_transition("warp_"+Journey.WARP_STOPS[i],"ui_confirm")
		return
	if state=="audio":
		if is_slider(i):
			music.set_level(i-1,music.DEFAULTS[i-1])
			music.save_levels()
			music.effect("ui_move")
		else:adjust(i)
		return
	if state=="settings":
		if i==4:
			Journey.pitch_step=20
			Journey.save_now();music.effect("ui_move")
		else:adjust(i)
		return
	if state=="talk" and choice_mode:
		selection=i
		advance()
		return
	if state!="pause":return
	if i!=1:music.effect("ui_confirm")
	match i:
		0:_resume()
		1:open_map(true)
		2:
			if town and town.interior:
				_resume()
				toast("请先回到街上再演练。")
			else:_transition("practice")
		3:state="settings";selection=0
		4:
			var ok=Journey.save_now()
			_resume()
			toast("旅程已保存" if ok else "无法写入存档，请检查磁盘空间。")
		5:
			if Journey.save_now():
				state="title";selection=0
			else:
				_resume();toast("无法写入存档，请检查磁盘空间。")
		6:
			_show_text("结束旅程","保存本次旅程并退出游戏？",[["保存并退出","quit"],["继续旅行","close"]])

func open_map(from_pause=false,mode=0):
	fullmap_from_menu=from_pause
	map_stage=Journey.area
	desk.open(mode)
	state="map";velocity=Vector2.ZERO
	music.effect("ui_confirm")

func _resume():
	state="walk";selection=0;input_lock=.105
	location_t=0.;tips=.0;_frozen=false
	velocity=Vector2.ZERO
	photo_offset=Vector2.ZERO;photo_yaw=0.;photo_height=0.
	photo_hidden=false

func _back():
	if state in ["pause","warp","audio","settings"]:music.effect("ui_cancel")
	match state:
		"walk":state="pause";selection=0;velocity=Vector2.ZERO;music.effect("ui_confirm")
		"talk":_end_talk();music.effect("ui_cancel")
		"pause":_resume()
		"map":
			if desk.back():return
			music.effect("ui_cancel")
			if fullmap_from_menu:state="pause";selection=1
			else:_resume()
		"bag":hud.book.close(self)
		"title":_resume()
		"warp":state="settings";selection=5
		"audio":state="settings";selection=2
		"settings":state="pause";selection=3
		"photo":
			if not plan.get("fixed_framing",false):zoom=1.
			_resume()
		"ending":
			if story_t>3.6:_finish_event()

func _step_menu(d):
	var count=0
	if state=="talk" and choice_mode:count=dialogue.options.size()
	elif state=="pause":count=MENU.size()
	elif state=="title":count=hud.book.title_items.size()
	elif state=="settings":count=OPTIONS.size()
	elif state=="audio":count=AUDIO_OPTIONS.size()
	elif state=="warp":count=Journey.WARP_STOPS.size()+1
	if count>0:
		selection=posmod(selection+d,count)
		music.effect("ui_move")

func _snap_photo():
	if arena_wait:return
	arena_wait=true
	var old=photo_hidden
	photo_hidden=true;hud.queue_redraw()
	await RenderingServer.frame_post_draw
	if not is_inside_tree():return
	var img=get_viewport().get_texture().get_image()
	var folder=ProjectSettings.globalize_path("user://captures")
	if Journey.no_disk and OS.get_environment("OUT_DIR")!="":folder=OS.get_environment("OUT_DIR").path_join("photos")
	DirAccess.make_dir_recursive_absolute(folder)
	var filename=Journey.NAMES[Journey.area]+"_"+Time.get_datetime_string_from_system().replace(":","-")+"_"+str(Time.get_ticks_msec()%10000)+".png"
	var code=img.save_png(folder.path_join(filename))
	photo_hidden=old
	arena_wait=false
	toast("已保存画面    ·    "+filename if code==OK else "保存画面失败",3.09)

var drag_option=4
func _slider_at(x):
	var fraction=clampf((x-344.)/172.,0.,1.)
	if drag_option==4:
		Journey.pitch_step=roundi(fraction*20.)
	else:
		var value=roundi(fraction*10.)
		if value!=music.levels[drag_option-1]:
			music.set_level(drag_option-1,value)
			if drag_option==2:music.effect("ui_move")

func _input(event):
	if theatre:
		theatre.handle(event)
		get_viewport().set_input_as_handled()
		return
	if state=="door":return
	if not ready_to_walk or transitioning or _returning or not is_instance_valid(hud):return
	if state=="bag" and hud.book.closing():return
	var code=-1
	if pitch_drag:
		if not is_slider(drag_option) or (event is InputEventMouseButton and not event.pressed and event.button_index==MOUSE_BUTTON_LEFT):
			pitch_drag=false
			if drag_option==4:Journey.save_now()
			else:music.save_levels()
		elif event is InputEventMouseMotion:
			_slider_at(event.position.x)
			return
	if state=="map" and desk.pointer(event):return
	if event is InputEventMouseMotion:
		var hit=hud.hit(event.position)
		if hit>=0 and state not in ["map","bag"]:selection=hit
		return
	if event is InputEventMouseButton and event.pressed:
		pad=false
		match event.button_index:
			MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN:
				var d=-1 if event.button_index==MOUSE_BUTTON_WHEEL_UP else 1
				if state in ["walk","photo"]:zoom=clampf(zoom+d*.052,CAMERA_MIN,CAMERA_MAX)
				elif is_slider(hud.hit(event.position)):
					selection=hud.hit(event.position)
					adjust(selection,-d)
				elif state=="map":press_menu(11 if d>0 else 10)
				elif state=="bag":hud.book.wheel(self,d)
				else:_step_menu(d)
				return
			MOUSE_BUTTON_RIGHT:code=KEY_ESCAPE
			MOUSE_BUTTON_LEFT:
				var hit=hud.hit(event.position)
				if is_slider(hit) and event.position.x>=310.:
					selection=hit
					if event.position.y>=hud.setting_row(hit).get_center().y+9.:
						drag_option=hit
						pitch_drag=true;_slider_at(event.position.x)
					elif event.position.x<382.:adjust(hit,-1)
					elif event.position.x>478.:adjust(hit,1)
					else:press_menu(hit)
					return
				if hit>=0:press_menu(hit);return
				if state=="talk" and choice_mode:return
				if state=="walk" and not (town and town.interior) and hud.radar_rect.has_point(event.position):open_map();return
				if state in ["walk","talk","ending","window"]:code=KEY_E
				elif state=="map":code=KEY_ESCAPE
	elif event is InputEventKey and event.pressed and (not event.echo or (is_slider(selection) and event.keycode in [KEY_LEFT,KEY_RIGHT,KEY_A,KEY_D])):
		code=event.keycode
		pad=false
		if event.alt_pressed and event.keycode==KEY_ENTER:toggle_fullscreen();return
	elif event is InputEventJoypadButton and event.pressed:
		pad=true
		code={JOY_BUTTON_A:KEY_E,JOY_BUTTON_B:KEY_ESCAPE,JOY_BUTTON_Y:KEY_T,JOY_BUTTON_START:KEY_ESCAPE,JOY_BUTTON_BACK:KEY_M,JOY_BUTTON_LEFT_STICK:KEY_TAB,JOY_BUTTON_DPAD_UP:KEY_UP,JOY_BUTTON_DPAD_DOWN:KEY_DOWN,JOY_BUTTON_DPAD_LEFT:KEY_LEFT,JOY_BUTTON_DPAD_RIGHT:KEY_RIGHT,JOY_BUTTON_LEFT_SHOULDER:KEY_Q,JOY_BUTTON_RIGHT_SHOULDER:KEY_R}.get(event.button_index,-1)
	if event is InputEventJoypadButton and event.pressed and event.button_index==JOY_BUTTON_RIGHT_STICK and Journey.area in ["lake","chimes"]:code=KEY_V
	if code<0:return
	if state=="window" and code in [KEY_ESCAPE,KEY_E,KEY_ENTER,KEY_SPACE,KEY_X,KEY_Z]:
		if input_lock<=0.:town.close_view();music.effect("ui_cancel")
		return
	if code in [KEY_F6,KEY_F7,KEY_F8] and town_palette and state in ["walk","photo"] and not town.interior:
		if code==KEY_F6:
			if not town_palette.clean_road:
				toast("按 F7 开启石板路去斑后可调节采样",1.5)
				return
			town_palette.stable_paving=not town_palette.stable_paving
			town_palette.apply_road()
			toast("石板路 · 稳定采样" if town_palette.stable_paving else "石板路 · 原采样",1.5)
		elif code==KEY_F7:
			town_palette.clean_road=not town_palette.clean_road
			town_palette.apply_road()
			toast("石板路 · 轻度去斑" if town_palette.clean_road else "石板路 · 未处理",1.5)
		else:
			town_palette.set_enabled(not town_palette.enabled)
			toast("风铃渡 · 32 色" if town_palette.enabled else "风铃渡 · 原色",1.5)
		return
	if code==KEY_F11:toggle_fullscreen();return
	if code==KEY_F10:_snap_photo();return
	if code==KEY_F9 and state=="walk":open_theatre();get_viewport().set_input_as_handled();return
	if Journey.area in ["lake","chimes"] and state=="walk":
		if code==KEY_V:
			lake_wide=not lake_wide
			lake_hint=2.85 if lake_wide else 0.
			return
		if lake_wide and code in [KEY_ESCAPE,KEY_E,KEY_ENTER,KEY_SPACE,KEY_X]:
			lake_wide=false
			if code!=KEY_E and code!=KEY_ENTER:return
	if code in [KEY_ESCAPE,KEY_X,KEY_BACKSPACE]:
		_back();return
	if input_lock>0.:return
	var ok=code in [KEY_E,KEY_ENTER,KEY_KP_ENTER,KEY_SPACE,KEY_Z]
	match state:
		"walk":
			if ok:
				if town and town.interior:town.use_in()
				elif not near.is_empty():speak(near.id)
				else:
					tips=3.08
					if town:hud.help_requested=true
			elif code==KEY_M:open_map()
			elif code==KEY_TAB:hud.book.open(self)
			elif code==KEY_G:open_map(false,1)
			elif code==KEY_I:hud.book.open(self,2)
			elif code==KEY_T:toggle_time()
			elif town and town.interior and code in [KEY_B,KEY_F2,KEY_F1,KEY_H]:toast("靠近右侧楼梯下楼，再从一楼出门。" if town.upstairs else "从房间下方正中的门口走回街上。")
			elif code==KEY_B:_transition("practice","ui_confirm")
			elif code==KEY_F2:
				state="photo";photo_instructions=5.8;photo_hidden=false;notice_t=0.;velocity=Vector2.ZERO
			elif code in [KEY_F1,KEY_H]:
				if town:
					hud.help_requested=not hud.help_requested
					tips=7.7 if hud.help_requested else .0
				else:tips=7.7 if tips<=.0 else .0
			elif code==KEY_F5:toast("旅程已保存" if Journey.save_now() else "保存失败")
			elif code==KEY_C:show_marker=not show_marker
			elif code==KEY_0:zoom=1.
		"talk":
			if ok:advance()
			elif code in [KEY_DOWN,KEY_S,KEY_D,KEY_RIGHT]:_step_menu(1)
			elif code in [KEY_UP,KEY_W,KEY_A,KEY_LEFT]:_step_menu(-1)
		"warp":
			if ok:press_menu(selection)
			elif code in [KEY_LEFT,KEY_RIGHT,KEY_A,KEY_D]:
				var rows=ceili(Journey.WARP_STOPS.size()*.5)
				selection=mini(selection+rows,Journey.WARP_STOPS.size()-1) if selection<rows else (selection-rows if selection<Journey.WARP_STOPS.size() else 0)
				music.effect("ui_move")
			elif code in [KEY_DOWN,KEY_S]:_step_menu(1)
			elif code in [KEY_UP,KEY_W]:_step_menu(-1)
		"pause","settings","audio","title":
			if ok:press_menu(selection)
			elif code in [KEY_DOWN,KEY_S]:_step_menu(1)
			elif code in [KEY_UP,KEY_W]:_step_menu(-1)
			elif (is_slider(selection) or (state=="settings" and selection in [0,1,3]) or (state=="audio" and selection==0)) and code in [KEY_LEFT,KEY_A,KEY_RIGHT,KEY_D]:adjust(selection,1 if code in [KEY_RIGHT,KEY_D] else -1)
		"map":
			if desk.key(code,ok):return
			if code in [KEY_TAB,KEY_M] or ok:_back()
			elif code in [KEY_LEFT,KEY_RIGHT,KEY_A,KEY_D,KEY_Q,KEY_R]:press_menu(10 if code in [KEY_LEFT,KEY_A,KEY_Q] else 11)
		"bag":hud.book.key(self,code)
		"photo":
			if code==KEY_F2:_back()
			elif code==KEY_H:photo_hidden=not photo_hidden;photo_instructions=9.
			elif code==KEY_R or code==KEY_0:zoom=1.;photo_offset=Vector2.ZERO;photo_yaw=.0;photo_height=.0
			elif code==KEY_SPACE or code==KEY_ENTER:_snap_photo()
			elif code in [KEY_PAGEUP,KEY_PAGEDOWN]:photo_height=clampf(photo_height+(1.8 if code==KEY_PAGEUP else -1.8),-5.,12.)
		"ending":
			if ok and story_t>3.6:_finish_event()
