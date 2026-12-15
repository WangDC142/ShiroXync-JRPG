extends Node
## Event controller for map traversal, inventories, contacts and field conversations.
const Atlas=preload("res://scripts/field/atlas.gd")
const Scene=preload("res://scripts/field/scenery.gd")
const Records=preload("res://scripts/rpg/records.gd")
const Cases=preload("res://scripts/rpg/cases.gd")
const TABS=["squad","study","gear","bag","journal","map","system"]
const LABELS=["队伍","技能","装备","背包","任务","地图","系统"]
const SHORTCUTS=["C","K","U","I","J","M","Esc"]
const SYSTEM=["返回探索","保存到手动存档","读取手动存档","系统设置","探索说明","返回标题","重新开始"]
const WALK=146.
const RUN=241.
const TALENTS=["回声勘察","超频疾行","静止星域","应急护理"]
const TALENT_HINTS=["探测最近的补给箱，标出步行路线","疾行 5 秒，接触巡逻怪取得先机","暂停巡逻 6 秒，碰到敌人仍会开战","全员恢复 30% 体力和 12 SP，战胜后充能"]
var ice_left=0.
var dash_left=0.
var scan_left=0.
var scan_id=""
var scan_points=PackedVector2Array()
var foot_distance=0.
var foot_count=0
var skill_pulse=0.
var skill_color=0
var map_rect=Rect2()
var map_scale=1.
var waypoint=Vector2.ZERO
var mark_path=PackedVector2Array()
var marker_set=false
var app
var atlas=Atlas.new()
var scene=Scene.new()
var book=Records.new()
var cases=Cases.new()
var has_save=false
var manual={}
var panel=""
var page_from=""
var row=0
var hero=0
var merchant=""
var selling=false
var lines=[]
var line_index=0
var line_time=0.
var talk_after=""
var prompt={}
var walk_dir=Vector2.ZERO
var formation=[]
var trail=[]
var trail_length=0.
var move_total=0.
var target_path=PackedVector2Array()
var want=""
var next_marker=""
var nearest=""
var grace=0.
var encounter={}
var spawn_time=0.
var open_time=0.
var autosave=0.
var last_save=0.
var in_motion=false
var busy=0.
var reveal=0.
var held=false
var hotspot=""
var zone_time=0.
var pre_battle={}
var prev_step=-1
var nav_tip=false
var route_points=PackedVector2Array()
var route_clock=0.
var joy_cursor=Vector2.ZERO
var sell_backup=-1
var simulated=Vector2.ZERO
var test_control=false
var test_run=false
var tip=""
var tip_left=0.
var combat_transition=0.
var seen_sign=false

func bind_encounter(director,shared_record,pack):
	# The snowtrail provides its own world. Keep the lens settings available
	# for photo mode without loading a second camera or the city sprite bank.
	app=director
	scene.battle_only=true;add_child(scene)
	book=shared_record
	encounter=pack.duplicate(true)
	test_control=app.test or app.reel_mode

func bind(director):
	app=director
	add_child(scene)
	book.fresh()
	cases.bind(self,book)
	test_control=app.test or app.reel_mode
func load_progress(cfg):
	var raw=cfg.get_value("journey","autosave",{})
	if book.restore(raw):
		has_save=true
		cases.update_flags()
	var checkpoint=cfg.get_value("journey","manual",{})
	if book.valid(checkpoint):manual=checkpoint.duplicate(true)
func store_progress(cfg):
	if has_save:
		cfg.set_value("journey","autosave",book.d)
		if not manual.is_empty():cfg.set_value("journey","manual",manual)
func _save():
	if not has_save:return
	book.d.rev+=1
	autosave=0.
	last_save=1.36
	app.save()
func start(reset=false):
	var new_entry=reset or not has_save
	if new_entry:book.fresh()
	has_save=true
	hero=book.d.leader
	app.realtime=true
	app.field_battle=false
	app.drill=false
	app.auto_play=false
	app.ev={}
	app.preview_units=[]
	app.hard=false
	app.page("field")
	cases.update_flags()
	travel(book.d.area,book.d.pos,false)
	if new_entry:
		tip="移动到沙盘前，按 F 与雷欧交谈。也可以直接点击他。"
		tip_left=12.
		_save()
func leave(save_it=true):
	if save_it:_save()
	panel=""
	clear_path()
	scene.hide_field()
	app.stage.show()
	app.stage.cam.make_current()
	app.realtime=false
	app.field_battle=false
func travel(which,pos,record=true):
	var d=book.d
	encounter={}
	pre_battle={}
	ice_left=0.;dash_left=0.;scan_left=0.;scan_id="";scan_points.clear()
	skill_pulse=0.;foot_distance=0.;combat_transition=0.
	marker_set=false;mark_path.clear()
	d.area=which
	atlas.setup(which)
	if not atlas.walkable(pos):
		pos=pos.clamp(Vector2.ZERO,atlas.bounds)
		pos=Vector2(atlas.nearest(pos))*Atlas.GRID
		if not atlas.walkable(pos):pos=Atlas.HOMES[which]
	d.pos=pos
	if record:d.face=2 if pos.x<600 else (1 if pos.x>1080 else 3)
	if not which in d.visited:
		d.visited.append(which)
		book.note("区域开放　"+Atlas.NAMES[which]+"　·　可从地图转乘")
	panel="";page_from="";merchant="";want="";nearest="";hotspot=""
	target_path.clear()
	route_points.clear()
	route_clock=0.
	seen_sign=false
	zone_time=0.
	grace=1.4
	busy=.19
	spawn_time=2.8
	tip_left=0.
	walk_dir=Vector2.ZERO
	simulated=Vector2.ZERO
	in_motion=false
	_reset_follow()
	app.stage.hide()
	scene.show_field()
	scene.populate(atlas,app.stage)
	scene.update_scene(0.,self)
	app.ui.reset_focus()
	app.intro=.32
	play_district(which)
	if record:
		app.sound.play("turn",.54)
		_save()
	_update_near()
func music_key(index):
	return ["base","night","rail","canal","rail","well","rail","well","rail","supper"][index]
func play_district(index):
	app.sound.music(music_key(index),["","rain_city","wind_low","river_bank","rain_city","wind_low","wind_low","wind_low","wind_low","rain_city"][index])
func _reset_follow():
	var d=book.d
	formation.clear();trail.clear();move_total=0.;trail_length=0.
	for i in 4:
		var id=posmod(i+d.leader,4)
		formation.append({"hero":id,"pos":d.pos,"dir":d.face,"walk":false,"dist":0.,"side":0.,"running":false,"stride":0.,"plant":-1})
	var dirs=[Vector2(-1.,.21),Vector2(.96,.26),Vector2(-.9,-.29),Vector2(.96,-.27),Vector2(0,.7),Vector2(0,-.77)]
	if d.pos.x<356:dirs.reverse()
	var best=PackedVector2Array()
	var spacing=Atlas.SCALE[d.area]*.64
	for vec in dirs:
		var pts=PackedVector2Array([d.pos])
		for j in range(1,47):
			var v=d.pos+vec.normalized()*spacing*.0714*j
			if not atlas.walkable(v):break
			pts.append(v)
		if pts.size()>best.size():best=pts
		if best.size()>=44:break
	for j in best.size():
		trail.append([best[j],-j*spacing*.0714])
	for i in range(1,4):
		var v=best[mini(best.size()-1,i*14)]
		if absf(v.x-d.pos.x)<absf(v.y-d.pos.y)*.65:
			var dx=Atlas.SCALE[d.area]*[0.,-.43,.32,-.41][i]
			if atlas.walkable(v+Vector2(dx,0.)):formation[i].side=dx;v.x+=dx
		formation[i].pos=v
func _face(delta,old):
	if delta.length_squared()<.01:return old
	if absf(delta.x)>.88*absf(delta.y):return 1 if delta.x<0 else 2
	return 3 if delta.y<0 else 0
# Advance by distance travelled, so turns, slopes and analogue input don't slide the feet.
# One complete cycle plants each foot once. Followers keep their own phase.
func _gait(u,step,rushing,index):
	var prev=u.running
	u.running=u.walk and rushing
	if not u.walk:
		u.plant=-1
		return
	if prev!=u.running or u.plant<0:
		u.stride=[0.,.32,.71,.16][index] if u.running else 0.
		u.plant=floori(u.stride*2.)
	var size=Atlas.SCALE[atlas.area]
	var stride=size*((1.69 if dash_left>0. else 1.48) if u.running else 1.008)
	u.stride+=step/stride
	var foot=floori(u.stride*2.)
	if foot!=u.plant:
		if index==0:
			foot_count+=1
			app.sound.play("foot"+str(foot_count%2),.42 if u.running else .26)
		if u.running and (index==0 or index==2):
			scene.footprint(u.pos,u.dir,foot%2,index)
	u.plant=foot
func _trail(previous,dt,rushing=false):
	var d=book.d
	var dist=d.pos.distance_to(previous)
	if dist>.002:
		move_total+=dist
		d.face=_face(d.pos-previous,d.face)
		if trail.is_empty() or d.pos.distance_to(trail[0][0])>=2.35:trail.push_front([d.pos,move_total])
		while trail.size()>2 and move_total-trail[-2][1]>Atlas.SCALE[d.area]*3.2:trail.pop_back()
	in_motion=dist>.003
	var leader=formation[0]
	leader.pos=d.pos;leader.dir=d.face;leader.walk=in_motion;leader.dist=move_total
	_gait(leader,dist,rushing,0)
	var gap=Atlas.SCALE[d.area]*.62
	for i in range(1,4):
		var q=formation[i]
		var at=move_total-gap*i
		var pt=trail[-1][0]
		var slope=0.
		var ahead=trail[0][0]
		for j in range(1,trail.size()):
			var newer=trail[j-1];var older=trail[j]
			if at>=older[1]:
				pt=older[0].lerp(newer[0],clampf((at-older[1])/maxf(.01,newer[1]-older[1]),0.,1.))
				ahead=trail[maxi(0,j-7)][0]
				var behind=trail[mini(trail.size()-1,j+7)][0]
				slope=absf((ahead-behind).normalized().y)
				break
		# Keep space for faces on north/south walks. Taper at narrow stairs.
		var offset=Atlas.SCALE[d.area]*[0.,-.47,.35,-.43][i]*smoothstep(.55,.94,slope)
		q.side=lerpf(q.side,offset,1.-exp(-dt*11.))
		var lateral=Vector2(q.side,0.)
		for n in 5:
			if atlas.walkable(pt+lateral) and atlas.walkable(pt+lateral*.5):break
			lateral*=.56
		if atlas.walkable(pt+lateral):pt+=lateral
		var v=pt-q.pos
		q.walk=in_motion and v.length()>.095
		if q.walk:q.dir=_face(ahead-pt+Vector2(q.side,0.) if slope>.82 else v,q.dir)
		q.dist+=v.length()
		q.pos=pt
		_gait(q,minf(v.length(),dist*1.34),rushing,i)
func change_leader(i):
	book.d.leader=posmod(i,4)
	hero=book.d.leader
	for j in 4:formation[j].hero=posmod(hero+j,4)
	app.sound.play("turn",.5)
	app.say(app.battle.NAMES[hero]+" 正在领队　·　R "+TALENTS[hero])
	_save()
func enemy_visible(o):
	if o.id in book.d.defeated or o.id in book.d.patrol:return false
	if o.id=="wyrm" and book.d.step<9:return false
	if o.id=="custodian" and not (book.has("spool_l") and book.has("spool_r")):return false
	return true
func object_visible(o):
	if o.id=="vault" and book.d.step<11:return false
	if o.id=="ticket" and book.d.tasks[1]!=1:return false
	if o.id=="tag" and book.has("chip"):return false
	return true
func clear_path():
	target_path.clear()
	want=""
	held=false
func _closeness(p,other):
	return ((p-other)*Vector2(1.,1.16)).length()
func _interact_range(o):
	return clampf(Atlas.SCALE[atlas.area]*.98,58.,85.)+(12. if o.role=="exit" else 0.)
func _update_near():
	var dist=INF
	nearest=""
	for o in atlas.objects:
		if not object_visible(o):continue
		var delta=_closeness(book.d.pos,o.pos)
		if delta<_interact_range(o) and delta<dist:
			nearest=o.id
			dist=delta
	next_marker=cases.local_goal()
func _commuters(dt):
	for o in atlas.objects:
		if not Atlas.COMMUTES.has(o.id):continue
		var route=Atlas.COMMUTES[o.id]
		o.pause=maxf(0.,o.pause-dt)
		o.driving=panel=="" and o.pause<=.001 and _closeness(book.d.pos,o.pos)>84. and want!=o.id
		if not o.driving:continue
		var ahead=o.pos+Vector2(o.direction*route[2]*dt,0.)
		if ahead.x<route[0] or ahead.x>route[1] or not atlas.walkable(ahead):
			o.pause=1.16
			o.direction*=-1
			o.driving=false
			continue
		o.distance+=ahead.distance_to(o.pos)
		o.pos=ahead
func _update_patrols(dt):
	if not encounter.is_empty():return
	for o in atlas.mobs:
		if not enemy_visible(o):continue
		var home=o.start+o.motion*sin(zone_time*.85+o.phase)
		if not atlas.walkable(home):home=o.start
		var dist=_closeness(o.pos,book.d.pos)
		var paused=ice_left>0. and not o.boss
		if paused:home=o.pos
		var chase=not paused and not o.boss and dist<108. and grace<=0. and o.pos.distance_to(o.start)<119.
		if chase:
			o.warn+=dt
			if o.warn>.38:home=book.d.pos
		else:o.warn=0.
		var q=o.pos.move_toward(home,dt*(65. if chase else 46.))
		if atlas.walkable(q):o.pos=q
		# This is the sole entry point for an encounter. A route, proximity,
		# elapsed time or number of footsteps can never open a battle.
		var touching=_closeness(o.pos,book.d.pos)<=o.radius
		if touching and grace<=0.:
			_contact(o)
			return
func _contact(m):
	if not encounter.is_empty() or app.mode!="field" or panel!="" or not enemy_visible(m):return
	if _closeness(m.pos,book.d.pos)>m.radius+.01:return
	clear_path()
	encounter=m.duplicate(true)
	encounter.preempt=not m.boss and ((m.warn<.59 and in_motion) or dash_left>0.)
	dash_left=0.;ice_left=0.;scan_left=0.;scan_id="";scan_points.clear()
	pre_battle=book.d.duplicate(true)
	if not book.has("intro_"+m.id):
		var event_lines=cases.encounter_intro(m.id)
		if not event_lines.is_empty():
			book.mark("intro_"+m.id)
			talk("第七小队",event_lines,"battle")
			return
	_transition()
func _transition():
	panel="contact"
	combat_transition=.48
	app.sound.play("cast",.66)
	app.ui.reset_focus()
func enter_current(retrying=false):
	if encounter.is_empty():return
	panel=""
	scene.hide_field()
	app.stage.show();app.stage.cam.make_current()
	app.field_battle=true
	app.enter_battle(encounter.stage,false,false,retrying)
func settle_win():
	if encounter.is_empty():return
	var old_lv=book.d.lv
	book.finish_fight(app.battle,encounter)
	if book.d.lv>old_lv:app.sound.play("rank",.45)
	cases.update_flags()
	if encounter.id in ["mimic","lens","wyrm"]:app.cleared=maxi(app.cleared,app.stage_id+1)
	_save()
func after_battle(retreat=false,menu_after=false):
	var id=encounter.get("id","")
	app.ev={};app.auto_play=false;app.field_battle=false
	encounter={};pre_battle={}
	app.page("field")
	app.stage.hide()
	scene.show_field()
	var area=book.d.area
	# No consumables, duplicate rewards or casualties can leak out of a retry.
	if retreat:
		travel(area,Atlas.HOMES[area],false)
		grace=2.6
		app.say("已退回区域入口，保留战前物资和状态。")
	else:
		scene.settle=true
		scene.update_scene(0.,self)
		play_district(area)
		grace=1.75
		busy=.18
		route_clock=0.
		_update_near()
		if menu_after:open_panel("study")
		elif id=="custodian":talk("绘茉",["听到了吗？它把收到的那一声铃又放了一遍。",["悠","走，上台阶。看看它在替谁保管这段声音。"]])
		elif id=="wyrm":talk("绘茉",["接通了！他在问，自己有没有坐过站。",["律","告诉他，还有七站。我们一起带他回家。"],["任务更新","返回治安局，向雷欧科长复命。按 M 打开地图，选择第七治安局即可转乘。"]])
		elif id=="mimic":talk("律",["进食的管线停了。绘茉，跟我去右边车门看看。"])
		elif id=="lens":talk("绘茉",["镜头不再追着我们了。沿右边的折返坡道上去，那里有一台中继器。"])
	_save()
func set_path(p,id=""):
	if panel!="":return false
	if not id.is_empty() and atlas.next_id.has(id):
		var o=atlas.next_id[id]
		if o.role!="foe" and _closeness(book.d.pos,o.pos)<_interact_range(o):
			interact(id)
			return true
	clear_path()
	target_path=atlas.path_between(book.d.pos,p,true)
	want=id
	if target_path.is_empty():
		if not id.is_empty() and atlas.next_id.has(id) and atlas.next_id[id].role!="foe" and _closeness(book.d.pos,p)<_interact_range(atlas.next_id[id]):interact(id);return true
		want=""
		return false
	return true
func _read_direction():
	if test_control:return simulated
	var dir=Vector2(int(Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT))-int(Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT)),int(Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN))-int(Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP)))
	if dir.length_squared()<.01 and not Input.get_connected_joypads().is_empty():
		var id=Input.get_connected_joypads()[0]
		dir=Vector2(Input.get_joy_axis(id,JOY_AXIS_LEFT_X),Input.get_joy_axis(id,JOY_AXIS_LEFT_Y))
		if dir.length()<.19:dir=Vector2.ZERO
		if Input.is_joy_button_pressed(id,JOY_BUTTON_DPAD_LEFT):dir.x=-1
		if Input.is_joy_button_pressed(id,JOY_BUTTON_DPAD_RIGHT):dir.x=1
		if Input.is_joy_button_pressed(id,JOY_BUTTON_DPAD_UP):dir.y=-1
		if Input.is_joy_button_pressed(id,JOY_BUTTON_DPAD_DOWN):dir.y=1
	return dir.limit_length()
func _step_move(delta):
	var p=book.d.pos
	var pieces=maxi(1,ceili(delta.length()/3.))
	var v=delta/pieces
	for s in pieces:
		var q=p+v
		if atlas.walkable(q):p=q
		elif atlas.walkable(p+Vector2(v.x,0.)) and absf(v.x)>.0001:p.x+=v.x
		elif atlas.walkable(p+Vector2(0.,v.y)):p.y+=v.y
	book.d.pos=p
func _move(dt):
	var d=book.d
	var dir=_read_direction()
	var fast=test_run if test_control else Input.is_key_pressed(KEY_SHIFT)
	if not test_control and not fast:
		for device in Input.get_connected_joypads():
			if Input.is_joy_button_pressed(device,JOY_BUTTON_X):
				fast=true
				break
	var speed=(RUN*1.38 if dash_left>0. else (RUN if fast else WALK))*clampf(Atlas.SCALE[d.area]/70.,.87,1.1)
	var old=d.pos
	if dir.length_squared()>.01:
		clear_path()
		_step_move(dir*speed*dt*Vector2(1.,.82))
	elif not target_path.is_empty():
		var distance=dt*speed
		var guard=0
		while distance>.001 and not target_path.is_empty() and guard<24:
			guard+=1
			var delta=target_path[0]-d.pos
			var amt=minf(distance,delta.length())
			var pre=d.pos
			_step_move(delta.limit_length(amt))
			distance-=amt
			if d.pos.distance_to(target_path[0])<.025:target_path.remove_at(0)
			elif d.pos.distance_to(pre)<.0001:
				clear_path()
				break
	_trail(old,dt,fast or dash_left>0.)
	var heading=(d.pos-old).normalized() if in_motion else Vector2.ZERO
	walk_dir=walk_dir.lerp(heading,1.-exp(-dt*10.))
	if walk_dir.length_squared()<.0001:walk_dir=Vector2.ZERO
	if in_motion:
		var length=d.pos.distance_to(old)
		d.stepcount+=roundi(length)
		autosave+=dt
		if autosave>=7.:_save()
	_update_near()
	_update_patrols(dt)
	if panel!="" or not encounter.is_empty():return
	if want!="" and atlas.next_id.has(want):
		var o=atlas.next_id[want]
		if o.role=="foe":
			if target_path.is_empty() and enemy_visible(o) and grace<=0.:
				target_path=atlas.path_between(d.pos,o.pos,true)
		elif _closeness(d.pos,o.pos)<=_interact_range(o)*.69 or target_path.is_empty():
			if _closeness(d.pos,o.pos)<=_interact_range(o):interact(o.id)
			else:clear_path()
func tick(dt):
	if app.mode!="field":return
	if app.overlay!="":return
	zone_time+=dt
	open_time+=dt
	last_save=maxf(0.,last_save-dt)
	tip_left=maxf(0.,tip_left-dt)
	busy=maxf(0.,busy-dt)
	spawn_time=maxf(0.,spawn_time-dt)
	book.d.minutes+=dt/60.
	if panel=="contact":
		combat_transition-=dt
		if combat_transition<=0.:enter_current();return
	elif panel=="talk":line_time+=dt
	elif panel=="":
		for i in 3:book.d.field_cd[i]=maxf(0.,book.d.field_cd[i]-dt)
		ice_left=maxf(0.,ice_left-dt);dash_left=maxf(0.,dash_left-dt)
		scan_left=maxf(0.,scan_left-dt);skill_pulse=maxf(0.,skill_pulse-dt)
		if scan_left<=0. or scan_id in book.d.cases:scan_id="";scan_left=0.;scan_points.clear()
		grace=maxf(0.,grace-dt)
		_commuters(dt)
		if busy<=0.:_move(dt)
		if marker_set and _closeness(waypoint,book.d.pos)<24.:
			clear_marker();app.say("已到达标记位置");app.sound.play("turn",.50)
		if nav_tip or scan_left>0. or marker_set:
			route_clock-=dt
			if route_clock<=0.:
				route_clock=.34
				route_points.clear()
				if nav_tip and next_marker!="" and atlas.next_id.has(next_marker):route_points=atlas.path_between(book.d.pos,atlas.next_id[next_marker].pos)
				if scan_left>0. and atlas.next_id.has(scan_id):scan_points=atlas.path_between(book.d.pos,atlas.next_id[scan_id].pos)
				if marker_set:mark_path=atlas.path_between(book.d.pos,waypoint)
	if panel!="" or busy>0.:
		for u in formation:u.walk=false;u.running=false;u.plant=-1
	if app.mode=="field":scene.update_scene(dt,self)
func talent_ready():
	var i=book.d.leader
	return book.d.first_aid if i==3 else book.d.field_cd[i]<=.01
func activate_talent():
	if panel!="" or app.mode!="field" or not encounter.is_empty():return
	var d=book.d
	var i=d.leader
	if not talent_ready():
		app.say("战胜故障兽或休整后可再次护理。" if i==3 else "还需 %d 秒"%ceili(d.field_cd[i]))
		app.sound.play("cancel",.44)
		return
	tip_left=0.
	match i:
		0:
			var best=INF
			scan_id=""
			for o in atlas.objects:
				if o.role!="chest" or d.cases.has(o.id):continue
				var p=atlas.path_between(d.pos,o.pos)
				var distance=p.size()
				if distance<best:scan_id=o.id;scan_points=p;best=distance
			if scan_id.is_empty():app.say("本区补给已全部回收。");app.sound.play("move");return
			scan_left=14.;d.field_cd[0]=8.;route_clock=0.
			app.say("发现 "+atlas.next_id[scan_id].label+"　·　蓝色路线将持续 14 秒")
			app.sound.play("find",.72)
		1:
			dash_left=5.;d.field_cd[1]=11.
			app.say("超频疾行　·　5 秒内接触巡逻怪可抢占先机")
			app.sound.play("boost",.55)
		2:
			var present=false
			for m in atlas.mobs:
				if not m.boss and enemy_visible(m):present=true;break
			if not present:app.say("附近没有巡逻的故障兽。");return
			ice_left=6.;d.field_cd[2]=18.
			app.say("静止星域　·　巡逻暂停 6 秒，仍需绕开敌人")
			app.sound.play("cast",.68)
		3:
			var helped=false
			for j in 4:
				var stats=book.stats(j)
				if d.hp[j]<stats.hp or d.sp[j]<stats.sp:helped=true
				d.hp[j]=mini(stats.hp,d.hp[j]+roundi(stats.hp*.3))
				d.sp[j]=mini(stats.sp,d.sp[j]+12)
			if not helped:app.say("全员状态已满，保留护理次数。");return
			d.first_aid=false
			app.say("应急护理　·　全员恢复 30% 体力与 12 SP")
			app.sound.play("heal",.8)
	skill_pulse=.86;skill_color=i
	_save()
func interact(id=""):
	if panel!="" or not encounter.is_empty():return
	if id=="":id=nearest
	if id=="" or not atlas.next_id.has(id):app.say("走近带标记的人或物体，再按 F 调查。");return
	var e=atlas.next_id[id]
	if e.role=="foe":return
	if not object_visible(e) or _closeness(book.d.pos,e.pos)>_interact_range(e)+.2:return
	clear_path()
	tip_left=0.
	book.d.face=_face(e.pos-book.d.pos,book.d.face)
	formation[0].dir=book.d.face
	for u in formation:u.walk=false;u.running=false;u.plant=-1
	walk_dir=Vector2.ZERO
	app.sound.play("confirm",.45)
	cases.investigate(e)
	cases.update_flags()
	_update_near()
	_save()
func talk(name,content,after=""):
	clear_path()
	panel="talk";line_index=0;line_time=0.;talk_after=after;lines=[]
	for line in content:
		if line is Array:lines.append(line)
		else:lines.append([name,line])
	for u in formation:u.walk=false;u.running=false;u.plant=-1
	app.ui.reset_focus()
func advance(skip=false):
	if panel!="talk":return
	if not skip and line_time*40.<lines[line_index][1].length():line_time=99.;return
	if not skip and line_index+1<lines.size():
		line_index+=1;line_time=0.
		app.sound.play("move",.6)
		return
	var after=talk_after
	talk_after=""
	panel=""
	app.ui.reset_focus()
	_update_near()
	if after.begins_with("shop:"):shop(after.get_slice(":",1))
	elif after=="battle":_transition()
	elif after=="ending":
		_save()
		scene.hide_field();app.stage.show();app.stage.cam.make_current();app.stage.set_room(-1)
		app.page("ending");app.sound.music("base")
	else:
		busy=.1
		_save()


func ask(title,body,op,yes="确认",no="取消"):
	prompt={"title":title,"body":body,"op":op,"yes":yes,"no":no,"back":panel,"row":row}
	panel="ask";row=0
	app.ui.reset_focus()
func answer(ok):
	var op=prompt.op
	panel=prompt.back
	row=prompt.row
	app.ui.reset_focus()
	if not ok:
		if op=="quest:2":shop("tech")
		app.sound.play("cancel",.7)
		return
	app.sound.play("confirm")
	if op.begins_with("quest:"):
		cases.begin(op.get_slice(":",1).to_int())
	elif op.begins_with("warp:"):
		var dest=op.get_slice(":",1).to_int()
		if dest in book.d.visited:travel(dest,Atlas.HOMES[dest])
	elif op.begins_with("sell:"):
		var item=op.get_slice(":",1)
		var sold=book.trade(merchant,item,true)
		app.say(book.last_message if sold else "出售失败")
	elif op=="supper":
		if book.has("well_fed"):app.say("套餐效果仍在，下一场野外胜利后可再用餐。");return
		var price=book.dinner_price()
		if book.d.credits<price:app.say("信用点不足。治安局的医务室可以免费休整。");return
		book.d.credits-=price
		book.recover()
		book.mark("well_fed")
		book.note("四碗夜班面　全队恢复，下次野外战斗初始同步 +15。")
		app.sound.play("heal")
		talk("阿满",["四碗面，葱放旁边。赶时间也得坐下吃，别让我在监控里看见你们边走边喝汤。",["夜班套餐","全队 HP 与 SP 已恢复。下一场野外战斗初始同步 +15，巡逻怪的位置不变。"]])
	elif op=="rest":
		book.rest();travel(book.d.area,book.d.pos,false)
		app.sound.play("heal")
		app.say("全队已恢复　·　巡逻中的故障兽已刷新")
	elif op=="help":
		if book.count("kit")<1:app.say("需要一个急救包。");return
		book.add("kit",-1);book.mark("helped")
		var gift=book.grant(85,42,1,{"soda":2})
		talk("绘茉",["脉搏回来了。救援站的人会来接她。",["获得回报",gift]])
	elif op=="load" and not manual.is_empty():
		book.restore(manual)
		start()
		app.say("已读取手动存档")
	elif op=="reset":start(true)
	elif op=="quit_world":app.title();return
	_update_near();_save()
func open_panel(kind,index=-1):
	if panel in ["contact","talk","ask"] and kind!="":return
	clear_path()
	if kind=="help":page_from=panel
	panel=kind
	row=0
	open_time=0.
	walk_dir=Vector2.ZERO
	for u in formation:u.walk=false;u.running=false;u.plant=-1
	app.ui.reset_focus()
	app.sound.play("confirm",.55)
	if kind=="journal":row=book.d.tracked+1
	if kind=="map":row=book.d.area
	if kind=="squad":row=hero
	if kind=="":busy=.1
	if index>=0:row=index
	_clamp_row()
func shop(id):
	merchant=id
	selling=false
	open_panel("shop")
func list_data():
	match panel:
		"gear":return ["@0","@1","@2"]+book.bag_list(true)
		"shop":return book.bag_list() if selling else book.shop_items(merchant)
		"bag":return book.bag_list()
		"system":return SYSTEM
		"map":return Atlas.NAMES
		"journal":return ["main"]+Cases.SIDE+["diary"]
		"squad":return [0,1,2,3]
		"study":return range(Records.LESSONS[hero].size())
		"ask":return [0,1]
	return []
func _clamp_row():row=clampi(row,0,maxi(0,list_data().size()-1))
func move_row(dir):
	var count=list_data().size()
	if count<=0:return
	row=posmod(row+dir,count)
	if panel=="squad":hero=row
	app.sound.play("move")
func side(dir):
	if panel in ["study","gear","bag"]:
		hero=posmod(hero+dir,4)
		app.sound.play("move")
	elif panel=="shop":
		selling=not selling;row=0;app.sound.play("move")
	else:move_row(dir)
func tab(dir):
	if panel in TABS:open_panel(TABS[posmod(TABS.find(panel)+dir,TABS.size())])
	elif panel=="":open_panel("squad")
	else:side(dir)
func cancel():
	if panel=="ask":answer(false)
	elif panel=="talk":advance(true)
	elif panel=="contact":return
	elif panel=="":open_panel("system")
	elif panel=="help":
		if page_from=="system":open_panel("system",4)
		else:open_panel("")
	else:open_panel("");app.sound.play("cancel",.6)
func notify(text,ok=true):
	app.say(text)
	app.sound.play("confirm" if ok else "cancel",.68)
	if ok:_save()
func confirm():
	var list=list_data()
	_clamp_row()
	match panel:
		"":interact()
		"talk":advance()
		"ask":answer(row==0)
		"help":cancel()
		"squad":change_leader(row);open_panel("")
		"study":
			var ok=book.learn(hero,row)
			if ok:app.sound.play("chime",.74)
			notify(book.last_message,ok)
		"gear":
			var it=list[row]
			if str(it).begins_with("@") and book.d.equipment[hero][row]=="":notify("这一栏没有装备。",false);return
			var ok=book.equip(hero,"",row) if row<3 else book.equip(hero,it)
			notify(book.last_message if ok else "无法装配。",ok)
		"bag":
			if list.is_empty():notify("背包为空。",false);return
			var it=list[row]
			var typ=Records.ITEMS[it][1]
			if typ==4:notify("可在商铺切换至出售页。",false);return
			var ok=book.consume(it) if typ==0 else book.equip(hero,it)
			notify(book.last_message,ok)
		"shop":
			if list.is_empty():notify("背包为空。",false);return
			var it=list[row]
			if selling and Records.ITEMS[it][1] in [1,2,3]:
				ask("出售装备","出售「"+Records.ITEMS[it][0]+"」可获得 "+str(book.price(it,true))+" 信用点。","sell:"+it,"出售","保留");return
			var ok=book.trade(merchant,it,selling)
			if ok:app.sound.play("open",.62)
			notify(book.last_message,ok)
		"journal":
			if row==Cases.SIDE.size()+1:return
			if row>0 and cases.done(row-1):notify("这份委托已经完成。",false);return
			book.d.tracked=row-1
			clear_marker()
			scan_left=0.;scan_id=""
			_update_near()
			nav_tip=true;route_clock=0.
			open_panel("")
			notify("已切换引导　·　G 显示或隐藏路线")
		"map":
			if row==book.d.area:open_panel("");return
			if row not in book.d.visited:notify("先步行抵达这里，即可开通转乘。",false);return
			ask("快速转乘","前往"+Atlas.NAMES[row]+"？转乘不会恢复体力或刷新敌人。","warp:"+str(row),"出发","取消")
		"system":
			match row:
				0:open_panel("")
				1:
					manual=book.d.duplicate(true)
					notify("已保存手动存档　·　"+Atlas.NAMES[book.d.area])
				2:
					if manual.is_empty():notify("尚未建立手动存档。",false)
					else:ask("读取手动存档","读取 %s  Lv.%d 的手动存档？这会替换当前自动存档。"%[Atlas.NAMES[manual.area],manual.lv],"load","读取","取消")
				3:app.push_overlay("settings")
				4:open_panel("help")
				5:ask("返回标题","当前探索进度会自动保存。","quit_world","返回标题","继续探索")
				6:ask("重新开始","开启新的行动将覆盖当前自动存档。手动存档仍会保留。","reset","重新开始","取消");row=1
	_clamp_row()
func ui_action(op,n,pressed):
	if not pressed:
		if op=="f_row" and panel in ["journal","map","system","squad"] and n!=row:
			row=n
			if panel=="squad":hero=n
			app.sound.play("move",.52)
		return
	match op:
		"f_menu":open_panel(TABS[n])
		"f_row":
			row=n
			if panel not in ["shop","gear","bag","study"]:confirm()
			else:app.sound.play("move",.6)
		"f_pick":row=n
		"f_leader":hero=n;row=n;change_leader(n)
		"f_hero":hero=n;app.sound.play("move")
		"f_page":side(n)
		"f_trade":selling=n==1;row=0;app.sound.play("move")
		"f_close":cancel()
		"f_accept":confirm()
		"f_answer":answer(n==0)
		"f_skip":advance(true)
		"f_nav":toggle_route()
		"f_interact":interact()
		"f_hot":
			if n<atlas.objects.size():
				var o=atlas.objects[n]
				set_path(o.pos,o.id)
			else:
				var m=atlas.mobs[n-atlas.objects.size()]
				set_path(m.pos,m.id)
		"f_talent":activate_talent()
		"f_help":open_panel("help")
		"f_zoom":zoom(n)
func clear_marker():
	marker_set=false;mark_path.clear();route_clock=0.
func drop_marker(canvas):
	if panel!="map" or row!=book.d.area or not map_rect.has_point(canvas):return
	var target=(canvas-map_rect.position)/map_scale
	var nearest_pt=Vector2(atlas.nearest(target))*atlas.GRID
	if nearest_pt.distance_to(target)>75. or not atlas.walkable(nearest_pt):
		app.say("选一处可以步行抵达的地点。")
		return
	if marker_set and waypoint.distance_to(nearest_pt)<58.:
		clear_marker();app.say("已取消地图标记");app.sound.play("cancel",.54);return
	waypoint=nearest_pt
	mark_path=atlas.path_between(book.d.pos,waypoint)
	marker_set=true;route_clock=0.
	scan_left=0.;scan_id=""
	app.say("已标记位置　·　返回探索后沿紫色路线前进")
	app.sound.play("chime",.56)
func toggle_route():
	if marker_set:
		clear_marker();app.say("已取消地图标记");return
	nav_tip=not nav_tip;route_clock=0.
	app.say("路线已显示，绕开红色敌人可以避战。" if nav_tip else "已隐藏路线")
func zoom(dir):
	scene.zoom_factor=clampf(scene.zoom_factor+dir*.08,.76,1.27)
func handle(event):
	if app.overlay!="":return false
	if panel=="contact":return true
	if event is InputEventMouseMotion:
		var a=app.ui.item_at(event.position)
		var key=str(a)
		if app.last_hover!=key:
			app.last_hover=key;app.ui.hover=key
			Input.set_default_cursor_shape(Input.CURSOR_POINTING_HAND if not a.is_empty() else Input.CURSOR_ARROW)
			if not a.is_empty():ui_action(a[0],a[1],false)
		return true
	if event is InputEventMouseButton and event.pressed:
		var b=event.button_index
		if b==MOUSE_BUTTON_RIGHT:cancel()
		elif b==MOUSE_BUTTON_LEFT:
			var a=app.ui.item_at(event.position)
			if not a.is_empty():
				if a[0]=="f_map_point":drop_marker(event.position)
				else:ui_action(a[0],a[1],true)
			elif panel=="talk":advance()
			elif panel=="":set_path(scene.point(event.position))
		elif b in [MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN]:
			var dir=1 if b==MOUSE_BUTTON_WHEEL_DOWN else -1
			if panel=="":zoom(dir)
			elif panel not in ["talk","ask"]:move_row(dir)
		return true
	if event is InputEventJoypadButton and event.pressed:
		match event.button_index:
			JOY_BUTTON_A:confirm()
			JOY_BUTTON_B:cancel()
			JOY_BUTTON_DPAD_UP:move_row(-1)
			JOY_BUTTON_DPAD_DOWN:move_row(1)
			JOY_BUTTON_DPAD_LEFT:side(-1)
			JOY_BUTTON_DPAD_RIGHT:side(1)
			JOY_BUTTON_LEFT_SHOULDER:tab(-1)
			JOY_BUTTON_RIGHT_SHOULDER:tab(1)
			JOY_BUTTON_START:cancel()
			JOY_BUTTON_BACK:open_panel("map")
			JOY_BUTTON_RIGHT_STICK:activate_talent()
			JOY_BUTTON_LEFT_STICK:
				if panel=="":change_leader(book.d.leader+1)
			JOY_BUTTON_Y:
				if panel=="":open_panel("squad")
				elif panel=="talk":advance(true)
		return true
	if not event is InputEventKey or not event.pressed:return true
	var k=event.keycode
	if k==KEY_F11 or (k==KEY_ENTER and event.alt_pressed):return false
	if event.echo and k not in [KEY_UP,KEY_DOWN,KEY_W,KEY_S]:return true
	if k in [KEY_ESCAPE,KEY_X,KEY_BACKSPACE]:cancel();return true
	if k in [KEY_F,KEY_ENTER,KEY_SPACE,KEY_Z,KEY_KP_ENTER] or (panel=="" and k==KEY_E):
		confirm();return true
	if panel=="talk":
		if k==KEY_TAB:advance(true)
		if k in [KEY_A,KEY_LEFT] and line_index>0:line_index-=1;line_time=99.
		return true
	if panel=="ask":
		if k in [KEY_A,KEY_D,KEY_LEFT,KEY_RIGHT,KEY_W,KEY_S,KEY_UP,KEY_DOWN]:move_row(1)
		return true
	if panel=="journal" and k==KEY_G:confirm();return true
	if k==KEY_TAB:tab(-1 if event.shift_pressed else 1);return true
	if k==KEY_V:app.sound.mute();app.muted=app.sound.silent;app.say("已静音" if app.muted else "声音已恢复");return true
	if k==KEY_F5:manual=book.d.duplicate(true);notify("已保存手动存档");return true
	if k==KEY_F9:
		if manual.is_empty():notify("尚未建立手动存档。",false)
		else:ask("读取手动存档","读取上次手动保存的进度？当前自动存档将被替换。","load","读取","取消")
		return true
	if k==KEY_F1 or k==KEY_H:
		if panel=="help":cancel()
		else:open_panel("help")
		return true
	var hotkeys=[KEY_C,KEY_K,KEY_U,KEY_I,KEY_J,KEY_M,KEY_P]
	if k in hotkeys:
		var kind=TABS[hotkeys.find(k)]
		if panel==kind:open_panel("")
		else:open_panel(kind)
		return true
	if panel=="":
		if k==KEY_G:toggle_route()
		elif k==KEY_R:activate_talent()
		elif k==KEY_Q:change_leader(book.d.leader+1)
		elif k in [KEY_1,KEY_2,KEY_3,KEY_4]:change_leader(k-KEY_1)
		elif k in [KEY_MINUS,KEY_KP_SUBTRACT]:zoom(1)
		elif k in [KEY_EQUAL,KEY_KP_ADD]:zoom(-1)
	else:
		if k in [KEY_W,KEY_UP]:move_row(-1)
		if k in [KEY_S,KEY_DOWN]:move_row(1)
		if k in [KEY_A,KEY_LEFT]:side(-1)
		if k in [KEY_D,KEY_RIGHT]:side(1)
		if k==KEY_Q:tab(-1)
		if k==KEY_E:tab(1)
		if k in [KEY_1,KEY_2,KEY_3,KEY_4] and panel in ["study","gear","bag","squad"]:
			hero=k-KEY_1
			if panel=="squad":row=hero
	return true
