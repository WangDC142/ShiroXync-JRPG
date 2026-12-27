extends Node
## Each score and its two terrain beds are explicitly owned by the current survey.
## [music, open-air bed, near-field texture, bed level, night damping, far level, near level]
const LANDSCAPE={
	"town":["mill_song","treetops","river_bank",-19.2,9.8,-34.,-17.],
	"passage":["alder","treetops","river_bank",-19.2,9.8,-34.,-13.5],
	"hollow":["alder","blue_hush","mountain",-23.,.0,-37.,-24.],
	"estuary":["blue_pennants","lake_reeds","millrace",-17.8,2.1,-26.,-16.4],
	"fen":["rushes","lake_reeds","millrace",-17.4,2.5,-29.,-16.6],
	"chimes":["letters_on_the_wind","lake_reeds","tower_wind",-18.7,3.3,-42.,-17.2],
	"lake":["glass_oars","lake_reeds","millrace",-18.7,3.3,-30.,-16.1],
	"col":["coal_line","mountain","chimneys",-18.2,1.4,-42.,-16.8],
	"mist":["the_white_pines","blue_hush","river_bank",-15.8,2.4,-38.,-18.],
	"snow":["two_bells","mountain","chimneys",-19.4,1.8,-40.,-13.3],
	"port":["high_water","monsoon","swell",-15.2,.4,-23.8,-15.3],
	"levee":["third_dyke","swell","monsoon",-15.8,1.,-32.,-18.],
	"downs":["windmill_hill","summer_rye","millrace",-16.7,3.4,-40.,-17.],
	"gold":["last_seed","summer_rye","treetops",-16.5,3.6,-36.,-25.8],
	"root":["the_lower_garden","canopy_air","river_bank",-17.6,1.6,-34.,-17.7],
	"crown":["sap_and_star","canopy_air","blue_hush",-17.,1.2,-34.,-23.]
}
var score=[]
var stroke_distance=.0
var toll=0.
signal vesper_strike
const AUDIO="res://声音/背景音乐/"
const UI_DB=preload("res://程序/系统/界面音量.gd").DB
const LEVELS={"oak_open":-4.,"oak_exit":-4.,"thousand_bells":-8.3,"snow_step":-15.,"wet_step":-15.,"oar":-13.5,"vespers":-12.6,"tick":-17.,"open":-13.,"cancel":-14.,"travel":-13.,"night":-12.,"bell":-6.,"song":-8.,"loot":-10.,"quest":-9.,"grass":-17.,"stone":-16.,"wood":-15.}
var quiet=false
var area_key=""
var time=0.
var player:AudioStreamPlayer
var ambient:AudioStreamPlayer
var water:AudioStreamPlayer
var sounds={}
var pool=[]
var cursor=0
var last_step=-5.
var steps
var night=.0
const HOUR_RATE=.71
const HOUR_ATTACK=.26
const HOUR_RELEASE=.65
const NIGHT_C=preload("res://声音/交互音效/昼夜/nightC.res")
const DAWN_B=preload("res://声音/交互音效/昼夜/songB.res")
var hour_voice:AudioStreamPlayer
var journal_voice:AudioStreamPlayer
var hour_cut=0.
var hour_from=0.
var hour_elapsed=0.
var hour_hold=0.
var dusk=false
var fade_out=1.
var river_db=-35.
var stopping=false

# Use the same 0..10 preferences as the battle mixer. Keep the previous
# exploration mix at the existing defaults (50% music, 70% effects).
const BUSES=["TravelMusic","TravelEffects","TravelAmbience"]
const LEVEL_KEYS=["music","fx","ambience"]
const DEFAULTS=[5,7,7]
var levels=DEFAULTS.duplicate()

func _setup_levels():
	var cfg=ConfigFile.new()
	if not Journey.no_disk:cfg.load("user://arena.cfg")
	for i in BUSES.size():
		var bus=AudioServer.get_bus_index(BUSES[i])
		if bus<0:
			AudioServer.add_bus()
			bus=AudioServer.bus_count-1
			AudioServer.set_bus_name(bus,BUSES[i])
			AudioServer.set_bus_send(bus,"Master")
		set_level(i,int(cfg.get_value("battle",LEVEL_KEYS[i],levels[1] if i==2 else DEFAULTS[i])))

func set_level(i,value):
	levels[i]=clampi(value,0,10)
	var bus=AudioServer.get_bus_index(BUSES[i])
	AudioServer.set_bus_mute(bus,levels[i]==0)
	AudioServer.set_bus_volume_db(bus,linear_to_db(maxf(.0001,float(levels[i])/DEFAULTS[i])))

func save_levels():
	if Journey.no_disk:return
	var cfg=ConfigFile.new()
	var err=cfg.load("user://arena.cfg")
	if err!=OK and err!=ERR_FILE_NOT_FOUND:
		push_warning("无法读取音量设置："+error_string(err))
		return
	for i in levels.size():cfg.set_value("battle",LEVEL_KEYS[i],levels[i])
	err=cfg.save("user://arena.cfg")
	if err!=OK:push_warning("无法保存音量设置："+error_string(err))

func _voice(bus="TravelEffects"):
	var v=AudioStreamPlayer.new()
	v.bus=bus
	add_child(v)
	return v

func _loop(path,bus="TravelEffects"):
	var v=_voice(bus)
	var track=load(path) as AudioStreamOggVorbis
	track.loop=true
	v.stream=track
	v.volume_db=-80.
	v.play()
	return v

func mount(area,evening,silent=false,plan={}):
	steps=preload("res://程序/世界/footsteps.gd").new(plan if plan.has("key") else {"key":area})
	_setup_levels()
	area_key=area
	quiet=silent
	dusk=evening
	night=1. if evening else 0.
	AudioServer.set_bus_mute(0,quiet)
	score=LANDSCAPE.get(area,LANDSCAPE.passage)
	player=_loop(AUDIO+score[0]+".ogg","TravelMusic")
	ambient=_loop("res://声音/环境音/"+score[1]+".ogg","TravelAmbience")
	water=_loop("res://声音/环境音/"+score[2]+".ogg","TravelAmbience")
	river_db=score[5]
	toll=8.54
	hour_voice=_voice()
	journal_voice=_voice()
	var voices=["bell","song","loot","quest","stone","wood","grass"]
	if area=="chimes":voices.append("thousand_bells")
	if area=="snow":voices.append_array(["snow_step","vespers"])
	if area in ["port","levee"]:voices.append("wet_step")
	if area=="port":voices.append("oar")
	for tag in voices:sounds[tag]=load(preload("res://程序/系统/资源路径.gd").sound(tag)+".ogg")
	var cues={"open":"confirm","cancel":"cancel","tick":"move","travel":"turn"}
	for tag in UI_DB:cues[tag]=tag
	for tag in cues:
		var wav=cues[tag]
		sounds[tag]=load(preload("res://程序/系统/资源路径.gd").sound(wav)+".wav")
	for i in 9:pool.append(_voice())
	_mix()

func _mix():
	var vol=linear_to_db(maxf(.0001,smoothstep(.0,1.1,time)*fade_out))
	player.volume_db=vol-7.6-night*2.3-hour_cut
	ambient.volume_db=vol+score[3]-night*score[4]
	water.volume_db=vol+river_db
	player.pitch_scale=1.-night*.056

func effect(tag):
	if quiet or stopping or not sounds.has(tag):return
	var v=pool[cursor]
	cursor=(cursor+1)%pool.size()
	v.stop()
	v.stream=sounds[tag]
	v.volume_db=UI_DB.get(tag,LEVELS.get(tag,-8.))
	v.pitch_scale=1.+.036*sin(time*28.91) if tag in ["wood","stone","grass","snow_step","wet_step","oar"] else 1.
	v.play()

# A new movement replaces the previous page or cover, never a menu or footstep.
func journal_effect(clip:AudioStreamWAV,offset:float=0.):
	if quiet or stopping:return
	journal_voice.stop()
	journal_voice.stream=clip
	journal_voice.play(offset)

func step(kind,p,running=false):
	if quiet or stopping or time-last_step<.115:return
	last_step=time
	var tag=steps.surface(kind,p)
	if tag=="snow_step":
		effect(tag)
		return
	steps.play(pool[cursor],tag,running)
	cursor=(cursor+1)%pool.size()

func row(delta):
	stroke_distance+=delta
	if stroke_distance>2.78:
		stroke_distance=fmod(stroke_distance,2.78)
		effect("oar")

func _bed_distance(pos):
	var x=pos.x;var z=pos.y
	match area_key:
		"town":return minf(absf(x-4.55),absf(z-13.))
		"passage":return minf(absf(x-39.),pos.distance_to(Vector2(39.,25.68))*.68)
		"hollow":return absf((pos-Vector2(62.,60.)).length()-15.)
		"chimes":return pos.distance_to(Vector2(.26,-22.84))
		"lake":return minf(pos.distance_to(Vector2(16.76,12.02)),pos.distance_to(Vector2(22.26,12.02)))
		"fen":return pos.distance_to(Vector2(-12,20))
		"estuary":return pos.distance_to(Vector2(2,-5))
		"mist":return minf(absf(x+2.37),absf(z+5.86))
		"snow":return pos.distance_to(Vector2(14.337,3.056))
		"col":return pos.distance_to(Vector2(-10.01,-4.65))
		"port":return .0 if Journey.sailing else 8.6
		"levee":return clampf((x+18.39)*.37,1.2,12.9)
		"downs":return absf(x-3.15)
		"gold":return minf(absf(x+24.),absf(x-23.))
		"root":return absf(x+2.21)
		"crown":return pos.length()*.53
	return 12.

func follow(dt,p):
	if stopping:return
	time+=dt
	night=move_toward(night,1. if dusk else 0.,dt*HOUR_RATE)
	if hour_hold>0.:
		hour_elapsed+=dt
		var depth=8. if dusk else 12.
		if hour_elapsed<hour_hold:
			hour_cut=lerpf(hour_from,depth,smoothstep(0.,HOUR_ATTACK,hour_elapsed))
		else:
			hour_cut=depth*(1.-smoothstep(0.,HOUR_RELEASE,hour_elapsed-hour_hold))
			if hour_elapsed>=hour_hold+HOUR_RELEASE:
				hour_cut=0.
				hour_hold=0.
	var pos=Vector2(p.x,p.z)
	var close=1.-smoothstep(2.1,12.7,_bed_distance(pos))
	river_db=lerpf(river_db,lerpf(score[5],score[6],close),1.-exp(-2.13*dt))
	if area_key=="snow":
		toll-=dt
		if toll<.0:
			toll+=65.38
			if pos.distance_to(Vector2(.18,-11.192))<18.83:ring_church()
	_mix()

func ring_church():
	toll=65.38
	effect("vespers")
	vesper_strike.emit()

func change_hour(evening):
	if stopping or dusk==evening:return
	dusk=evening
	# Reversing mid-transition starts at the current gain and pitch.
	hour_from=hour_cut
	hour_elapsed=0.
	hour_hold=maxf(HOUR_ATTACK,absf((1. if dusk else 0.)-night)/HOUR_RATE)
	hour_voice.stop()
	if quiet:return
	hour_voice.stream=NIGHT_C if dusk else DAWN_B
	hour_voice.volume_db=LEVELS["night" if dusk else "song"]
	hour_voice.play()

func fade(value):
	fade_out=clampf(value,.0,1.)
	_mix()

func stop_all():
	stopping=true
	for v in pool:v.stop()
	for v in [player,ambient,water,hour_voice,journal_voice]:
		if v:v.stop()

func mute(on):
	quiet=on
	if on and hour_voice:hour_voice.stop()
	if on and journal_voice:journal_voice.stop()
	AudioServer.set_bus_mute(0,quiet)

func _exit_tree():
	stop_all()
	# The combat mixer owns its own mute switch.
	AudioServer.set_bus_mute(0,false)
