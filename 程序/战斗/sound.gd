extends Node
const UI_DB=preload("res://程序/系统/界面音量.gd").DB
## Music crossfades independently of the location ambience. Disabling sound
## also silences clips that were already playing when mute was pressed.
var decks=[]
var ambience=[]
var pool=[]
var fx={}
var tracks={}
var airs={}
var pointer=0
var levels=[.54,.72,.72]
var current=""
var current_air=""
var silent=false
var logic_only=false
var duck=0.
var scene_voice
var scene_clips={}
var scene_key=""
var scene_speed=1
var scene_gain=.77
var note_players=[]
var note_index=0
const ARIAS=["aegis","hunt","luna","dawn"]
const LAUNCH={
	"重斩":"whirl","山崩斩":"stone","横断":"cut","燎原双刃":"whirl","霜落断岳":"thrust",
	"点射":"bullet","逐光扫射":"spray","冷凝弹幕":"screen","焰尾弹":"bullet","雷光齐射":"zap",
	"杖击":"brace","燎火环":"wave","冰棱雨":"stone","星轨叩击":"orbit","霜花杖":"wave",
	"突刺":"thrust","夜缝":"cut","闪切":"zap","光谱扫描":"scan","薄冰回刃":"whirl",
	"瞬斩":"cut","交叉刃":"thrust","掩护阵列":"brace","回风刃":"whirl","破晓三式":"cut","苍蓝守界":"thrust",
	"脉冲弹":"bullet","弧光连射":"zap","霓虹散射":"spray","磁暴连锁":"tether","穿云五连":"bullet","霓虹乱流":"zap",
	"星屑":"light","月相回旋":"orbit","雷云坠落":"cloud","坠星":"stone","银海潮汐":"wave","月陨天幕":"stone",
	"电流针":"needle","生命回路":"link","群体修复":"scan","双向接驳":"screen","返航信标":"beacon","晨星复苏":"link"
}

func prepare_dragon():
	if logic_only or scene_clips.has("entry"):return
	for key in ["entry","shift","defeat","talon","breath","prism","thunder","quake","midnight"]:
		var path="res://声音/战斗音效/wyrm_"+key
		scene_clips[key]=[load(path+".wav"),load(path+"_fast.wav")]

func _play_scene(which,speed,volume):
	if logic_only or silent or levels[1]<=.001:return
	scene_gain=volume
	scene_key=which;scene_speed=speed
	scene_voice.stream_paused=false
	scene_voice.stream=scene_clips[which][speed-1]
	scene_voice.volume_db=linear_to_db(levels[1]*scene_gain)
	scene_voice.play()
	duck=.36

func dragon(which,speed):
	prepare_dragon()
	_play_scene(which,speed,.77)

func thaw(which,speed):
	if logic_only:return
	var key="thaw_"+which.trim_prefix("bear_")
	if not scene_clips.has(key):
		var path=preload("res://程序/系统/资源路径.gd").sound(key)
		scene_clips[key]=[load(path+".wav"),load(path+"_fast.wav")]
	_play_scene(key,speed,.82)

func ultimate(who,speed):
	_play_scene(ARIAS[who],speed,[.78,.84,.81,.575][who])

func note(key,gain,pitch=1.):
	if logic_only or silent or levels[1]<=.001:return
	var voice=note_players[note_index%note_players.size()]
	note_index+=1
	voice.stream_paused=false
	voice.stream=fx[key]
	voice.volume_db=linear_to_db(maxf(.00001,gain*levels[1]*.63))
	voice.pitch_scale=pitch
	voice.play()

func release(e,b,speed):
	if e.burst and b.idx==e.track.size()-1:return
	if e.name not in LAUNCH:return
	var key=LAUNCH[e.name]
	if e.name=="交叉刃" and b.idx==1:key="cut"
	if e.name=="破晓三式":key=["thrust","whirl","cut"][b.idx]
	if e.name=="苍蓝守界" and b.idx==0:key="brace"
	var pitch=.96+.046*b.idx+.041*(speed-1)
	if e.get("sheet","")=="heavy":pitch*=.79
	elif e.get("sheet","")=="dagger":pitch*=1.264
	if e.get("affinity","")=="火焰":note("note_cloud",.51,.90+float(b.idx)*.15)
	elif e.get("affinity","")=="冰霜":note("note_light",.49,1.24-float(b.idx)*.063)
	if e.before[e.actor].burst>0:pitch-=.071
	note("note_"+key,.72 if not e.burst else .69,pitch)

func contact(e,beat):
	if e.name=="月陨天幕":
		note("note_stone",.89 if beat.idx==0 else .76,1.04 if beat.idx==0 else .71)
		if beat.idx==1:note("note_dust",.64,.81)
		duck=.40
		return
	if e.burst and beat.idx==e.track.size()-1:
		duck=.40
		return
	var sample=["steel","shell","dust","static"][e.actor]
	if e.name in ["弧光连射","磁暴连锁","霓虹乱流"]:sample="static"
	if e.name=="雷云坠落":sample="toll"
	if e.name=="破晓三式" and beat.idx==2:sample="toll"
	if e.get("sheet","")=="heavy":sample="toll" if beat.idx==e.track.size()-1 else "steel"
	if e.get("sheet","")=="staff":sample="stone"
	if e.get("sheet","")=="dagger":sample="steel"
	if e.get("affinity","")=="冰霜":note("note_dust",.55,1.26)
	if beat.idx==0 and beat.hits.any(func(h):return h.get("dual",false)):note("note_beacon",.6,1.38)
	var pitch=.975+.031*beat.idx
	note("note_"+sample,.84 if beat.idx==e.track.size()-1 else .674,pitch)

func finish_combo(time,stop):
	if scene_key=="" or not scene_voice:return
	var tail=1.-smoothstep(stop-.135,stop,time)
	if tail<=.001:cancel_scene()
	else:scene_voice.volume_db=linear_to_db(maxf(.00001,levels[1]*scene_gain*tail))

func pause_scene(pause):
	for player in note_players:
		if player.playing or player.stream_paused:player.stream_paused=pause
	if fracture_voice and (fracture_voice.playing or fracture_voice.stream_paused):fracture_voice.stream_paused=pause
	if scene_voice and scene_voice.stream:scene_voice.stream_paused=pause

func scene_rate(speed):
	if not scene_voice or scene_key=="" or speed==scene_speed:return
	if not scene_voice.playing and not scene_voice.stream_paused:return
	var position=scene_voice.get_playback_position()*scene_speed/float(speed)
	var locked=scene_voice.stream_paused
	scene_speed=speed
	scene_voice.stream=scene_clips[scene_key][speed-1]
	if position<scene_voice.stream.get_length():scene_voice.play(position)
	scene_voice.stream_paused=locked

func cancel_scene():
	for v in note_players:
		v.stop();v.stream=null;v.stream_paused=false
	if fracture_voice:
		fracture_voice.stop();fracture_voice.stream=null;fracture_voice.stream_paused=false
	scene_key=""
	if scene_voice:
		scene_voice.stop()
		scene_voice.stream=null
		scene_voice.stream_paused=false

var fracture_voice
const CREATURE_GAIN={"wolf":.664,"bear":.724,"mantis":.65,"gargoyle":.65,
	"jelly":.788,"tortoise":.626,"vendor":.657,"spider":.54,"dragon":.7,"drain":.564}
func _voice():
	var a=AudioStreamPlayer.new()
	a.volume_db=-80.
	add_child(a)
	return a
func _ready():
	logic_only=DisplayServer.get_name()=="headless"
	if logic_only:return
	for i in 2:
		decks.append({"p":_voice(),"gain":0.,"goal":0.})
		ambience.append({"p":_voice(),"gain":0.,"goal":0.})
	for i in 16:pool.append(_voice())
	fracture_voice=_voice()
	scene_voice=_voice()
	for i in 9:note_players.append(_voice())
	for key in ARIAS:
		var path="res://声音/战斗音效/aria_"+key
		scene_clips[key]=[load(path+".wav"),load(path+"_fast.wav")]
	for key in LAUNCH.values()+["steel","shell","static","dust","toll"]:
		if not fx.has("note_"+key):fx["note_"+key]=load("res://声音/战斗音效/note_"+key+".wav")
	for key in ["ui_move","ui_confirm","ui_cancel","ui_page","attack","boost","burst","cancel","confirm","defeat","guard","heal","hit","move","shatter","turn","victory"]:
		fx[key]=load(preload("res://程序/系统/资源路径.gd").sound(key)+".wav")
	for kind in CREATURE_GAIN:
		var key="foe_"+kind
		fx[key]=load(preload("res://程序/系统/资源路径.gd").sound(key)+".wav")
	for key in ["battle","boss","river_bank"]:
		var folder="环境音" if key=="river_bank" else "背景音乐"
		var m=load("res://声音/"+folder+"/"+key+".ogg")
		m.loop=true
		if key=="river_bank":airs[key]=m
		else:tracks[key]=m
func set_levels(bg,fx_level,ambient_level):
	levels=[bg,fx_level,ambient_level]
	if scene_voice:scene_voice.volume_db=linear_to_db(maxf(.00001,fx_level*scene_gain))
	_mix(0.)
	if silent or fx_level<.001:
		for p in pool:p.stop()
		if fracture_voice:fracture_voice.stop()
		cancel_scene()
func creature(kind,feeding,fast):
	var id="drain" if feeding else kind
	var clip="foe_"+id
	if logic_only or silent:return
	if not fx.has(clip) or not fx[clip]:
		play("attack",.74)
		return
	play(clip,CREATURE_GAIN[id],1.13 if fast else 1.)
func fracture():
	if silent or levels[1]<=.001 or not fracture_voice:return
	duck=.59
	fracture_voice.stream=fx.shatter
	fracture_voice.volume_db=linear_to_db(levels[1]*.91)
	fracture_voice.play()
func play(key:String,volume=1.0,pitch=1.):
	if silent or levels[1]<=.001 or not fx.has(key):return
	var p=pool[pointer%pool.size()]
	pointer+=1
	p.stream=fx[key]
	if UI_DB.has(key):p.volume_db=linear_to_db(maxf(.00001,volume*levels[1]))+UI_DB[key]
	else:p.volume_db=linear_to_db(maxf(.00001,volume*levels[1]*(.31 if key=="move" else .65)))
	p.pitch_scale=pitch
	p.play()
func _crossfade(channels,clip):
	var pick=channels[0] if channels[0].gain<channels[1].gain else channels[1]
	for c in channels:
		c.goal=0.
		if c.p.stream==clip and c.p.playing:pick=c
	if not clip:return
	pick.goal=1.
	if pick.p.stream!=clip or not pick.p.playing:
		pick.p.stop()
		pick.gain=0.
		pick.p.volume_db=-80.
		pick.p.stream=clip
		pick.p.play()
func music(key,environment=""):
	if logic_only:
		current=key
		current_air=environment
		return
	if current_air!=environment:
		current_air=environment
		_crossfade(ambience,airs.get(environment))
	if current!=key:
		current=key
		_crossfade(decks,tracks.get(key))
func _mix(dt):
	duck=maxf(0.,duck-dt)
	for group in [decks,ambience]:
		var bg=group==decks
		var level=(levels[0]*.53 if bg else levels[2]*.40) if not silent else 0.
		level*=1.-.60*smoothstep(.0,.38,duck)
		for v in group:
			if not v.p.playing:continue
			v.gain=move_toward(v.gain,v.goal,dt*(1.72 if v.goal>0 else 2.53))
			v.p.volume_db=linear_to_db(maxf(.00001,level*sqrt(v.gain)))
			if v.gain<=0 and v.goal<=0:v.p.stop()
func _process(dt):_mix(dt)
func mute():
	silent=not silent
	set_levels(levels[0],levels[1],levels[2])


func stop_all():
	cancel_scene()
	current=""
	current_air=""
	duck=0.
	if fracture_voice:fracture_voice.stop();fracture_voice.stream=null
	for c in decks+ambience:
		c.goal=0.;c.gain=0.;c.p.stop()
		c.p.stream=null
	for p in pool:
		p.stop()
		p.stream=null
func _exit_tree():
	stop_all()
