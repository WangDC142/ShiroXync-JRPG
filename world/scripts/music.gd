extends Node
## Each score and its two terrain beds are explicitly owned by the current survey.
## [music, open-air bed, near-field texture, bed level, night damping, far level, near level]
const LANDSCAPE={
	"town":["mill_song","treetops","river_bank",-19.2,9.8,-34.,-17.],
	"passage":["alder","treetops","river_bank",-19.2,9.8,-34.,-13.5],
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
const AUDIO="res://world/audio/"
const LEVELS={"thousand_bells":-8.3,"snow_step":-15.,"wet_step":-15.,"oar":-13.5,"vespers":-12.6,"tick":-17.,"open":-13.,"cancel":-14.,"travel":-13.,"night":-12.,"bell":-6.,"song":-8.,"loot":-10.,"quest":-9.,"grass":-17.,"stone":-16.,"wood":-15.}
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
var night=.0
var dusk=false
var fade_out=1.
var river_db=-35.
var stopping=false

func _voice():
	var v=AudioStreamPlayer.new()
	add_child(v)
	return v

func _loop(path):
	var v=_voice()
	var track=load(path) as AudioStreamOggVorbis
	track.loop=true
	v.stream=track
	v.volume_db=-80.
	v.play()
	return v

func mount(area,evening,silent=false):
	area_key=area
	quiet=silent
	dusk=evening
	night=1. if evening else 0.
	AudioServer.set_bus_mute(0,quiet)
	score=LANDSCAPE.get(area,LANDSCAPE.passage)
	player=_loop(AUDIO+score[0]+".ogg")
	ambient=_loop(AUDIO+score[1]+".ogg")
	water=_loop(("res://audio/" if score[2]=="river_bank" else AUDIO)+score[2]+".ogg")
	river_db=score[5]
	toll=8.54
	var voices=["bell","song","night","loot","quest","stone","wood","grass"]
	if area=="chimes":voices.append("thousand_bells")
	if area=="snow":voices.append_array(["snow_step","vespers"])
	if area in ["port","levee"]:voices.append("wet_step")
	if area=="port":voices.append("oar")
	for tag in voices:sounds[tag]=load(AUDIO+tag+".ogg")
	var cues={"open":"confirm","cancel":"cancel","tick":"move","travel":"turn"}
	for tag in cues:
		var wav=cues[tag]
		sounds[tag]=load("res://audio/"+wav+".wav")
	for i in 9:pool.append(_voice())
	_mix()

func _mix():
	var vol=linear_to_db(maxf(.0001,smoothstep(.0,1.1,time)*fade_out))
	player.volume_db=vol-7.6-night*2.3
	ambient.volume_db=vol+score[3]-night*score[4]
	water.volume_db=vol+river_db
	player.pitch_scale=1.-night*.056

func effect(tag):
	if quiet or stopping or not sounds.has(tag):return
	var v=pool[cursor]
	cursor=(cursor+1)%pool.size()
	v.stop()
	v.stream=sounds[tag]
	v.volume_db=LEVELS.get(tag,-8.)
	v.pitch_scale=1.+.036*sin(time*28.91) if tag in ["wood","stone","grass","snow_step","wet_step","oar"] else 1.
	v.play()

func step(kind,_p):
	if time-last_step<.115:return
	last_step=time
	if kind in ["wood","pier","sling"] or area_key=="crown":effect("wood")
	elif area_key in ["port","levee"]:effect("wet_step")
	elif area_key=="snow" and kind=="ground":effect("snow_step")
	elif area_key in ["lake","chimes"]:effect("stone")
	elif area_key=="town" or kind in ["stairs","arch"]:effect("stone")
	else:effect("grass")

func row(delta):
	stroke_distance+=delta
	if stroke_distance>2.78:
		stroke_distance=fmod(stroke_distance,2.78)
		effect("oar")

func _bed_distance(pos):
	var x=pos.x;var z=pos.y
	match area_key:
		"town":return minf(absf(x-4.55),absf(z-13.))
		"passage":return minf(absf(x-1.03),pos.distance_to(Vector2(1.1,-10.26))*.68)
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
	night=move_toward(night,1. if dusk else 0.,dt*.71)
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
	dusk=evening
	effect("night" if evening else "song")

func fade(value):
	fade_out=clampf(value,.0,1.)
	_mix()

func stop_all():
	stopping=true
	for v in pool:v.stop()
	for v in [player,ambient,water]:
		if v:v.stop()

func mute(on):
	quiet=on
	AudioServer.set_bus_mute(0,quiet)

func _exit_tree():
	stop_all()
	# The combat mixer owns its own mute switch.
	AudioServer.set_bus_mute(0,false)
