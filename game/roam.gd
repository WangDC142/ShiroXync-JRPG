extends "res://game/walk.gd"
## Snow-town field entry. Loads the same baked mesh, marker list and walk
## rectangles in the editor, in a QA pass and in the Windows build.
const Night=preload("res://game/night.gd")
const Sound=preload("res://game/sound.gd")
const SAVE="user://winter.cfg"
const PORCH=Vector3(.031,3.62,-6.713)
const NEW_START=[0,Vector3(6.51,.025,5.13),2]
const NAMES=["钟楼下街","雪阶广场","祈光大教堂","雾松林道"]
const HOUSES=[["安妮的面包房","白杉旅店"],["守灯人的小屋"],[],[]]
const MENU=["继续探索","地图","队伍","技能","装备","背包","行程","设置","失响站台","退出游戏"]
const SETTINGS=["领队","景深","飘雪","声音","指引","全屏","操作","返回"]
var setting_row=0
var chart_action=-1
var chart_targets=[]
var chart_row=0
var map_highlight=false
var story=Night.new()
var menu_item=0
var cached_zoom=1.
var panel_age=.0
var muted=false
var cursor=Vector2.ZERO
var toast_item=""
var toast=""
var toast_time=.0
var reading=.0
var sparkle=.0
var objective_hint=0.
var screenshot_flash=.0
var gallery=false
var ui_mode=false
var last_save=.0
var manual_time=.0
var entrance=0.
var focus_event=""
var photo_hint=.0
var fade_state=0
var key_down={}
var mouse_drag=false
var save_file=SAVE
var pending_save=false
var hide_prompt=.0
var saved_at=Vector3.ZERO
var gamepad_index=-1
var preview_candle
var preview_bell
var pending_overview=false
var flame_echo=.0
var closing=false
var allow_backup=false

func read_progress(path,legacy="",standard=SAVE):
	var initial=NEW_START.duplicate()
	var cfg=ConfigFile.new()
	allow_backup=false
	var found=false
	for source in preload("res://game/legacy.gd").paths(path,standard,legacy):
		if not FileAccess.file_exists(source):continue
		cfg=ConfigFile.new()
		if cfg.load(source)!=OK or cfg.get_value("game","format",0)!=1:continue
		var winter=cfg.get_value("game","night",null)
		if not story.valid(winter):continue
		if cfg.has_section_key("trail","party") and not book.valid(cfg.get_value("trail","party")):continue
		found=true;allow_backup=source==path
		if source==path+".bak":notify("从备份恢复进度",3.2)
		break
	if not found:return initial
	var r=cfg.get_value("game","room",1)
	var p=cfg.get_value("game","position",START[1])
	var d=cfg.get_value("game","face",3)
	if r is int and r>=0 and r<NAMES.size() and p is Vector3 and p.is_finite() and d is int and d>=0 and d<4:
		initial=[r,p,d]
	var leader=cfg.get_value("game","leader",0)
	lead=posmod(leader,4) if leader is int else 0
	story.restore(cfg.get_value("game","night",[]))
	if cfg.has_section_key("trail","party"):book.restore(cfg.get_value("trail","party"))
	guide_mode=1 if cfg.get_value("trail","tracking",0)==1 else 0
	var options_saved=cfg.get_value("trail","combat",{})
	if options_saved is Dictionary:
		if options_saved.get("speed",1)==2:fight_info.speed=2
		fight_info.slow=options_saved.get("slow",false)==true
		fight_info.idle=options_saved.get("idle",false)==true
		var vol=options_saved.get("levels",[])
		if vol is Array and vol.size()==2 and vol[0] is int and vol[1] is int:
			fight_info.levels=[clampi(vol[0],0,10),clampi(vol[1],0,10)]
	var scale_value=cfg.get_value("view","zoom",1.)
	var depth=cfg.get_value("view","depth",1.)
	zoom=clampf(scale_value,.675,1.32) if scale_value is float and is_finite(scale_value) else 1.
	lens_scale=clampf(depth,.0,1.42) if depth is float and is_finite(depth) else 1.
	snow=bool(cfg.get_value("view","snow",true))
	muted=bool(cfg.get_value("view","mute",false))
	guided=bool(cfg.get_value("view","compass",true))
	startup=1.88
	return initial

func save_progress():
	if not is_node_ready() or not scene:return
	if proof and save_file==SAVE:return
	if proof and "--trailqa" not in OS.get_cmdline_user_args() and "--walktest" not in OS.get_cmdline_user_args() and "--verify" not in OS.get_cmdline_user_args():return
	var cfg=ConfigFile.new()
	cfg.set_value("trail","party",book.d)
	cfg.set_value("trail","tracking",guide_mode)
	cfg.set_value("trail","combat",fight_info)
	cfg.set_value("game","format",1);cfg.set_value("game","position",hero)
	cfg.set_value("game","room",room);cfg.set_value("game","face",direction)
	cfg.set_value("game","leader",lead);cfg.set_value("game","night",story.snapshot())
	cfg.set_value("view","zoom",zoom if not camera_mode else cached_zoom)
	cfg.set_value("view","depth",lens_scale);cfg.set_value("view","snow",snow)
	cfg.set_value("view","mute",muted);cfg.set_value("view","compass",guided)
	var dest=ProjectSettings.globalize_path(save_file)
	if cfg.save(save_file+".next")!=OK:
		notify("没有写入存档，请检查文件夹权限。");return
	if allow_backup and FileAccess.file_exists(save_file):
		DirAccess.copy_absolute(dest,dest+".bak")
	if DirAccess.rename_absolute(dest+".next",dest)!=OK:
		notify("未能替换存档，原进度已保留。");return
	allow_backup=true;last_save=.0;saved_at=hero;pending_save=false

func capture_marker():
	var target=objective_id()
	marker_row=prompt_by_id(target)
	if target=="sentinel":
		var m=find_beast(target)
		if m:marker_row=[target,m.unit.pos,m.pack.title,"beast",1.05]
var marker_row=[]

func notify(line,duration=2.44,item=""):
	toast_item=item;toast=line;toast_time=duration
func zone_title():
	if roof>=0:return HOUSES[room][roof]
	return NAMES[room]


func open_panel(key):
	chase_id="";halt();panel=key;menu_item=0;panel_age=.0;interface.reset_focus();ambient.cue("page")
func close_panel():
	panel="";interface.reset_focus();ambient.cue("tick",.66);hide_prompt=.12
	if pending_save:save_progress()

func begin_passage(id):
	if fade_state!=0:return
	chase_id="";halt();jump_id=id;fade_state=1;fade=.0;grace=1.
	ambient.cue("door" if id in ["outside","enter_church"] else "page",.877)


## Live patrols use the field's exact height and clearance queries.
## Only overlap between the leader and a live patrol starts an encounter.
const Records=preload("res://scripts/rpg/records.gd")
const Rules=preload("res://scripts/combat.gd")
const BeastMotion=preload("res://scripts/beast_motion.gd")
var trail_cels={}
const PATROLS=[
	["pine_wolf","雪径追迹",["wolf","jelly"],.674,.74,[83,43,1],1.15,.821,[[-15.94,9.244],[-11.537,8.633],[-13.651,7.593]]],
	["tree_wisp","碎光游群",["jelly","jelly","jelly"],.894,.814,[88,43,1],1.096,.689,[[-15.647,-8.851],[-18.742,-9.314],[-16.926,-10.009]]],
	["stave","旧桥守卫",["tortoise","jelly"],.817,.862,[102,53,1],1.31,.763,[[10.49,8.846],[13.67,8.485],[14.739,6.823],[12.336,7.129]]],
	["icepack","冻原狼群",["wolf","wolf"],.793,.884,[111,59,2],1.194,.955,[[17.286,13.347],[20.912,12.254],[18.399,12.963]]],
	["watch","断翼守望者",["gargoyle","mantis"],.835,.856,[115,58,2],1.413,.746,[[9.347,-9.387],[11.723,-10.937],[13.469,-9.277],[11.746,-8.561]]],
	["sentinel","极昼守库熊",["bear","jelly"],.692,.891,[280,137,3],2.051,.493,[[16.732,-14.069],[15.769,-14.598],[17.617,-14.773]]]
]
const BOUNTY={"cache_w":["kit",2,59],"cache_e":["r2",1,80],"cache_ridge":["c2",1,68],"cache_summit":["r6",1,132]}
var book=Records.new()
var roamers=[]
var roam_locked=false
var in_fight=false
var active_pack={}
# Optional sparring never mutates a patrol. The keys index live encounters
# and reuse their exact composition, health, power and enemy turn logic.
const RIME_ROSTER=["pine_wolf","tree_wisp","stave","icepack","watch","sentinel","vendor","spider","dragon"]
var practice_row=0
var trial_arts=false
var practice_tex={}
func select_drill(delta):
	practice_row=posmod(practice_row+delta,RIME_ROSTER.size())
	ambient.cue("tick",.77)
func drill_info(ordinal):
	var key=RIME_ROSTER[ordinal]
	for data in PATROLS:
		if key==data[0]:return {"id":key,"title":data[1],"wave":data[2].duplicate(),"life":data[3],"power":data[4],"boss":key=="sentinel","practice":true,"preempt":false}
	var index=["vendor","spider","dragon"].find(key)
	return {"id":key,"title":Rules.BESTIARY[key][0],"wave":Rules.WAVES[index].duplicate(),"life":1.,"power":1.,"boss":index==2,"practice":true,"preempt":false}
func drill_tex(id):
	if not practice_tex.has(id):practice_tex[id]=load("res://art/enemy/"+id+".png")
	return practice_tex[id]
func begin_drill():
	if panel!="practice" or in_fight or not get_parent().has_method("contact") or get_parent().changing:return
	active_pack=drill_info(practice_row)
	active_pack.trial_arts=trial_arts
	close_panel()
	in_fight=true
	key_down.clear();halt();chase_id=""
	get_parent().contact(active_pack)

var chase_id=""
var chase_clock=0.
var encounter_safe=0.
var fight_info={"speed":1,"levels":[5,7],"slow":false,"idle":false}
var seen_storm=false
var map_route=0
var map_pick=0
var map_panels=[]
var guide_mode=0
var camp_action=0
var ledger_view=0
var ledger_member=0
var ledger_row=0
var ledger_scroll=0
var ledger_hint=""
var ledger_time=.0
var ledger_origin=""
var signal_nodes=[]
var treasure_nodes=[]
var show_seal=false
var last_loot={}
var goals_seen=false
func open_ledger(view):
	ledger_origin=panel
	open_panel("ledger")
	ledger_view=view;ledger_member=lead;ledger_row=lead if view==0 else 0;ledger_scroll=0;ledger_hint="";ledger_time=.0
func _init():
	book.fresh()
	book.d.diary.clear()
func load_district(which,where,face=3):
	roamers.clear();signal_nodes.clear();treasure_nodes.clear()
	chase_id="";chase_clock=.0
	super(which,where,face)
	encounter_safe=1.759
	if room!=3:return
	for ob in environment.get_children():
		if ob.has_meta("signal"):signal_nodes.append(ob)
		if ob.has_meta("cache"):treasure_nodes.append(ob)
	for row in PATROLS:
		spawn_patrol(row)
	refresh_wilds()
	redraw(.0)

func spawn_patrol(data):
	var id=data[0]
	var species=data[2][0]
	if not trail_cels.has(species):BeastMotion.load_cels(trail_cels,species)
	var img=trail_cels[species]
	var card=make_card(true)
	card.id="beast_"+id;card.h=data[6];card.name=Rules.BESTIARY[species][0]
	card.base_h=card.h;card.key=species
	card.mat.set_shader_parameter("art",img)
	card.mat.set_shader_parameter("guest",true)
	card.mat.set_shader_parameter("hostile",true)
	card.quad.size=Vector2(card.h*img.get_width()/img.get_height(),card.h)
	var width=card.quad.size.x
	card.shadow.mesh.size=Vector2(width*.863,.32+card.h*.223)
	var route=[]
	for mark in data[8]:route.append(at_xy(Vector2(mark[0],mark[1])))
	card.pos=route[0]
	var pack={"id":id,"title":data[1],"wave":data[2].duplicate(),"life":data[3],"power":data[4],"reward":data[5].duplicate(),"boss":id=="sentinel","preempt":false}
	var j=roamers.size()
	var m={"id":id,"kind":species,"unit":card,"route":route,"index":1,"dist":.0,"wait":.619+.277*j,"spotted":0.,"lock":.0,"alert":false,"home":route[0],"returning":false,"alive":true,"walk_speed":data[7],"reach":1.14 if pack.boss else clampf(.399+width*.19,.679,.856),"pack":pack,"phase":j*1.735,"direction":-1.}
	roamers.append(m)
	patrol_pose(m,.0,false)

func patrol_pose(m,dt,moving_now):
	var card=m.unit
	var phase=m.phase+clock*1.63
	var hover=m.kind in ["jelly","gargoyle"]
	var freeze=fight_info.get("idle",false) or fight_info.get("slow",false)
	var step=m.dist*TAU/BeastMotion.STRIDES.get(m.kind,.97)
	var pose=BeastMotion.patrol(m.kind,clock+m.phase,m.dist,moving_now,m.alert,freeze)
	if pose!=card.key:
		card.key=pose
		var cel=trail_cels[pose]
		card.h=card.base_h*BeastMotion.ratio(trail_cels,m.kind,pose)
		card.quad.size=Vector2(card.h*cel.get_width()/cel.get_height(),card.h)
		card.mat.set_shader_parameter("art",cel)
	card.rise=(.179+(.0 if freeze else .068*sin(phase))+(card.base_h-card.h)*.57) if hover else (.021*absf(sin(step)) if moving_now else .0)
	if m.kind=="jelly":card.rise+=.129
	card.rise=roundf(card.rise*80.)/80.
	card.mat.set_shader_parameter("mirror",m.direction<.0)
	card.mat.set_shader_parameter("danger",clampf(m.spotted*1.3,.0,1.))
	card.shadow.material_override.set_shader_parameter("fade",.55 if hover else .91)

func refresh_wilds():
	for n in signal_nodes:n.visible=book.has(n.get_meta("signal"))
	for n in treasure_nodes:n.visible=book.has(n.get_meta("cache"))==n.get_meta("looted",false)
	for m in roamers:
		m.alive=m.id not in book.d.patrol and m.id not in book.d.defeated
		m.unit.disabled=not m.alive
		m.unit.node.visible=m.alive;m.unit.shadow.visible=m.alive
	update_near()

func eligible(row):
	if row[3]=="cache" and book.has(row[0]):return false
	return super(row)

func is_available(m):return m.alive and not roam_locked and not in_fight
func beast_under_mouse(pos):
	var best=null;var nearest=INF
	for m in roamers:
		if not is_available(m):continue
		var c=m.unit
		var base=screen(c.pos+lens_up*c.rise)
		var top=screen(c.pos+lens_up*(c.rise+c.h))
		var w=absf(top.y-base.y)*c.quad.size.x/c.h
		var middle=top.lerp(base,.53)
		var d=((pos-middle)/Vector2(maxf(25.,w*.49),maxf(31.,(base.y-top.y)*.558))).length()
		if d<1. and d<nearest:nearest=d;best=m
	return best
func find_beast(id):
	for m in roamers:
		if m.id==id:return m
	return null
func approach(m,dash=true):
	if not m or not is_available(m):return false
	chase_clock=.0
	var reached=go_to(m.unit.pos,"",dash)
	if reached or builders.has(room) or m.unit.pos.distance_to(hero)<m.reach+.21:
		chase_id=m.id
		return true
	return false
func tick_patrols(dt,manual):
	if room!=3 or in_fight or roam_locked:return
	encounter_safe=maxf(.0,encounter_safe-dt)
	if manual.length_squared()>.001:chase_id=""
	if chase_id!="":
		chase_clock+=dt
		var m=find_beast(chase_id)
		if not m or not is_available(m):chase_id=""
		elif chase_clock>.564 and not builders.has(room):
			var now_dash=auto_dash
			chase_clock=.0
			if route_end==Vector3.INF or m.unit.pos.distance_to(route_end)>.49:
				if not approach(m,now_dash):chase_id=""
	for m in roamers:
		if not m.alive:continue
		var u=m.unit;var delta=flat(hero)-flat(u.pos)
		var distance=delta.length()
		var valid_level=absf(hero.y-u.pos.y)<.571
		var boss=m.pack.boss
		var notice=3.631 if boss else (2.543 if m.kind!="tortoise" else 2.312)
		var bound=(4.864 if boss else 4.126)
		var zone=flat(hero).distance_to(flat(m.home))<bound
		var active=encounter_safe<=.0 and grace<=.0 and valid_level and zone
		if m.alert and (not active or distance>notice+1.59):
			m.alert=false;m.spotted=.0;m.returning=true;m.lock=.729
		m.lock=maxf(.0,m.lock-dt)
		if active and not m.alert and m.lock<=.0 and distance<notice and nav.straight(u.pos,hero):
			m.alert=true;m.spotted=.0;m.wait=.0
			if ambient:ambient.cue("tick",.61)
		if m.alert:m.spotted=minf(1.9,m.spotted+dt)
		var step=Vector2.ZERO
		if m.alert:
			if m.spotted>.468:step=delta.limit_length(dt*(1.9 if boss else (1.564 if m.kind=="tortoise" else 2.166)))
		elif m.wait>.0:m.wait-=dt
		else:
			var dest=m.home if m.returning else m.route[m.index]
			var off=flat(dest)-flat(u.pos)
			if off.length()<.071:
				if m.returning:m.index=1;m.returning=false
				else:m.index=posmod(m.index+1,m.route.size())
				m.wait=.641+.481*absf(sin(clock+m.phase))
			else:step=off.limit_length(dt*(1.886 if m.returning else m.walk_speed))
		if step.length_squared()>.0000001:
			var aim_at=flat(u.pos)+step
			if nav.can_step(u.pos,aim_at,.129):
				u.pos=at_xy(aim_at)
				m.dist+=step.length()
				if absf(step.x)>.0003:m.direction=signf(step.x)
			elif not m.alert:
				if m.returning:
					m.returning=false;m.index=posmod(m.index+1,m.route.size())
				else:m.index=posmod(m.index+1,m.route.size())
				m.wait=.368
		patrol_pose(m,dt,step!=Vector2.ZERO)
		if encounter_safe<=.0 and grace<=.0 and valid_level and hero.distance_to(u.pos)<=m.reach and nav.straight(hero,u.pos):
			start_contact(m,not m.alert or m.spotted<.442)
			return

func start_contact(m,advantage=false):
	if in_fight or not is_available(m) or not get_parent().has_method("contact"):return
	if get_parent().changing:return
	active_pack=m.pack.duplicate(true)
	active_pack.preempt=advantage
	in_fight=true
	key_down.clear();halt();chase_id=""
	save_progress()
	get_parent().contact(active_pack)

func settle_trail(fight):
	var pack=active_pack
	if pack.is_empty() or pack.get("practice",false) or pack.get("paid",false) or fight.result!="win":return
	active_pack.paid=true
	book.finish_fight(fight,pack)
	last_loot=book.last_loot.duplicate(true)
	refresh_wilds();capture_marker();save_progress()

func return_to_field(outcome):
	var practice=active_pack.get("practice",false)
	in_fight=false
	active_pack.clear()
	key_down.clear();halt();chase_id=""
	if practice:
		encounter_safe=3.47;grace=1.433
		redraw(.0)
		if outcome=="drills":call("panel_to","practice")
		else:notify("演练结束  ·  队伍与物资已保留",1.99)
		return
	reset_party()
	if outcome in ["flee","camp"]:
		load_district(3,OPENINGS.camp[1],0)
		notify("已撤回营地  ·  战前物资保留" if outcome=="flee" else "营地",2.7)
	if outcome=="learn":open_ledger(1)
	elif outcome=="victory":
		if "sentinel" in book.d.defeated and not book.has("summit"):objective_hint=3.2
	for m in roamers:
		m.alert=false;m.spotted=.0
	encounter_safe=3.47;grace=1.433
	refresh_wilds()
	redraw(.0);save_progress()

func both_lit():return book.has("relay_e") and book.has("relay_w")
func signal_count():return int(book.has("relay_w"))+int(book.has("relay_e"))
func objective_id():
	if room!=3:
		if guide_mode==1 and not story.returned:return story.beacon(room)
		if book.has("summit"):return story.beacon(room)
		return ["to_trail","to_lane","outside"][room]
	if book.has("summit"):return "from_trail"
	if guide_mode==1 and not story.returned:return "from_trail"
	if not book.has("relay_w") and (book.has("relay_e") or hero.x<=.0):return "relay_w"
	if not book.has("relay_e"):return "relay_e"
	if not book.has("relay_w"):return "relay_w"
	if "sentinel" not in book.d.defeated:return "sentinel"
	return "summit"

func objective_text():
	if (guide_mode==1 or book.has("summit")) and not story.returned:
		return "从西口返回钟楼下街" if room==3 else story.reminder()
	if book.has("summit"):return "北境中继已上线"
	if room!=3:
		return ["从下街东口前往雾松林道","下雪阶去钟楼下街","离开大教堂，沿雪阶下山"][room]
	if not both_lit():return "接通两岸的信号铃   "+str(signal_count())+" / 2"
	if "sentinel" not in book.d.defeated:return "前往北坡，击败极昼守库熊"
	return "登上北坡，重启中继塔"
func tracked_title():
	if (guide_mode==1 or book.has("summit")) and not story.returned:return "报平安的钟声"
	return "雪线上的回音"

func trail_use(row):
	var id=row[0]
	var title=row[2]
	var body=""
	var extra=""
	match row[3]:
		"camp":
			camp_action=0;open_panel("camp");return true
		"cache":
			if book.has(id):return true
			var gift=BOUNTY[id]
			book.mark(id);book.add(gift[0],gift[1]);book.d.credits+=gift[2]
			notify(Records.ITEMS[gift[0]][0]+" ×"+str(gift[1])+"     +"+str(gift[2])+" 信用点",3.19,gift[0])
			sparkle=1.49;ambient.cue("votive",.86)
			refresh_wilds();save_progress();return true
		"relay":
			title="北境中继塔" if id=="summit" else ("西岸铃" if id=="relay_w" else "东岸铃")
			if book.has(id):body="灯下的雪粒轻轻震动，像有人正隔着一座山哼歌。"
			elif id!="summit":
				book.mark(id);guide_mode=0;book.grant(42,20,1)
				body="清脆的一声。冰封的线路里，传来了钟楼下街的脚步声。"
				if both_lit():extra="两端的指针一起转向了北坡。"+("塔下还有一只守库熊。" if "sentinel" not in book.d.defeated else "去塔下把回路接起来。")
				else:extra="风里漏了一拍。河对岸的信号铃还没有回音。"
				sparkle=2.48;pending_overview=true;ambient.cue("bell",.847)
			elif not both_lit():body="两盏指示灯只亮了 "+str(signal_count())+" 盏。先去西岸高地和东岸雪径，把旧铃逐一接通。"
			elif "sentinel" not in book.d.defeated:body="守库终端还在拦截信号。先去北坡解除守库熊的警戒。"
			else:
				book.mark("summit");book.grant(218,114,3,{"r7":1});sparkle=4.6;celebration=1.;flame_echo=9.3
				ambient.cue("answer");pending_overview=true
				title="雪线上的回音"
				body="雪幕里，失联了许多年的灯一盏盏亮起来。接入器只吐出半句录音。"
				extra="「……路已经通了。汤还热着，回来吃饭。」\n获得「第八声铃」与 218 信用点，全员 JP +3。"
			refresh_wilds();capture_marker()
		"record":
			if id=="logbook":
				title="值班簿 · 冬至"
				body="「西岸高地、东岸旧轨，各一只信号铃。接通两岸，北坡的塔才能认出回家的路。」"
				extra="「如果守库熊又在雪里兜圈子，先断开它的警戒回路。它听不见我们说话了。」"
			else:
				title="北坡"
				body="风把松枝压弯了。从两棵树之间，能看见教堂的长窗，还有下街一粒跳动的炉火。"
		"talk":
			if id!="quarter":return false
			if not book.has("quarter"):
				book.mark("quarter");book.add("kit")
				title="巡林商贩"
				body="东边的桥能过。银鬃狼在雪里巡路，别碰到它就行。拿个急救包，算我请的。"
				extra="灯下那两枚铃铛，你们要是还能把它们叫醒，就上北坡看看。以前那里能听到雪钟镇的声音。"
				open_shop_after=true
			else:open_ledger(4);return true
		_:return false
	focus_event=id;page=0;reading=.0
	dialog=[[title,body]]
	if extra!="":dialog.append([title,extra])
	ambient.conversation(true)
	if row[3]!="relay":ambient.cue("talk",.87)
	save_progress()
	return true

var open_shop_after=false
func confirm_camp():
	match camp_action:
		0:
			book.rest()
			for j in roamers.size():
				var m=roamers[j]
				m.unit.pos=m.home;m.alert=false;m.spotted=.0;m.returning=false
				m.index=1;m.wait=.619+.277*j;m.lock=.0;m.dist=.0;m.direction=-1.
				patrol_pose(m,.0,false)
			refresh_wilds()
			encounter_safe=3.3
			close_panel();ambient.cue("answer",.762);save_progress()
			notify("全队已恢复  ·  林道巡游兽已返回",3.159)
		1:
			close_panel();begin_passage("east")
		2:close_panel()
