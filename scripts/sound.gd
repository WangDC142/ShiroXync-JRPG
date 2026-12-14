extends Node
## Music crossfades independently of the location ambience. Disabling sound
## also silences clips that were already playing when mute was pressed.
var decks=[]
var ambience=[]
var pool=[]
var fx={}
var tracks={}
var airs={}
var pointer=0
var levels=[.54,.72]
var current=""
var current_air=""
var silent=false
var logic_only=false
var duck=0.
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
	for key in ["move","confirm","cancel","boost","attack","hit","guard","break","shatter","strike0","strike1","swing0","swing1","cast","heal","burst","victory","defeat","foot0","foot1","find","chime","turn","rank","open"]:
		fx[key]=load("res://audio/"+key+".wav")
	for kind in CREATURE_GAIN:
		var key="foe_"+kind
		fx[key]=load("res://audio/"+key+".wav")
	for key in ["base","battle","boss","night","rail","canal","well","supper","rain_city","wind_low","river_bank"]:
		var m=load("res://audio/"+key+".ogg")
		m.loop=true
		if key in ["rain_city","wind_low","river_bank"]:airs[key]=m
		else:tracks[key]=m
func set_levels(bg,fx_level):
	levels=[bg,fx_level]
	_mix(0.)
	if silent or fx_level<.001:
		for p in pool:p.stop()
		if fracture_voice:fracture_voice.stop()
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
	p.volume_db=linear_to_db(maxf(.00001,volume*levels[1]*(.31 if key=="move" else .65)))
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
		var level=(levels[0]*.53 if bg else levels[1]*.40) if not silent else 0.
		level*=1.-.60*smoothstep(.0,.38,duck)
		for v in group:
			if not v.p.playing:continue
			v.gain=move_toward(v.gain,v.goal,dt*(1.72 if v.goal>0 else 2.53))
			v.p.volume_db=linear_to_db(maxf(.00001,level*sqrt(v.gain)))
			if v.gain<=0 and v.goal<=0:v.p.stop()
func _process(dt):_mix(dt)
func mute():
	silent=not silent
	set_levels(levels[0],levels[1])


func stop_all():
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
