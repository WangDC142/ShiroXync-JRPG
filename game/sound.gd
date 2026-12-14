extends Node
## The exterior and the chapel keep the same musical pulse. Both stems are
## always rolling, even while their gain is held at zero.
var voices=[]
var loops={}
var assets={}
var running=false
var indoors=0.
var talk=0.
var hush=0.
var mute_bus=false
var gain=0.
var phase=.0
var place=1
var water_gain=.0
var rng=RandomNumberGenerator.new()
func _ready():
	rng.seed=257789
	var names=["frost","choir","wind","fire","river_bank","bell","answer","door","talk","tick","votive","page","step0","step1","step2","step3","step4","step5"]
	for key in names:
		var path="res://audio/"+key+".ogg"
		if not ResourceLoader.exists(path):continue
		var resource=load(path)
		if key in ["frost","choir","wind","fire","river_bank"]:resource.loop=true
		assets[key]=resource
	for k in 12:
		var node=AudioStreamPlayer.new()
		add_child(node);voices.append(node)
func start(r):
	if running:return
	running=true;place=r;indoors=1. if r==2 else 0.
	for key in ["frost","choir","wind","fire","river_bank"]:
		if not assets.has(key):continue
		var p=AudioStreamPlayer.new()
		p.stream=assets[key];p.volume_db=-80.;add_child(p);p.play();loops[key]=p
func mute(state):
	mute_bus=state
	if state:
		for v in voices:v.stop()
func conversation(on):talk=1. if on else 0.
func location(r):place=r
func cue(id,k=1.):
	if mute_bus or not running or not assets.has(id):return
	if id in ["answer","bell"]:hush=4.48
	var player=voices[0]
	for p in voices:
		if not p.playing:player=p;break
	player.stream=assets[id]
	player.pitch_scale=rng.randf_range(.961,1.032) if id.begins_with("step") or id=="tick" else 1.
	player.volume_db=linear_to_db(clampf(k*.79,.001,1.))
	player.play()
func step(r,s,rush,c):
	var index=(4 if s>=0 else (2 if r==2 else 0))+c%2
	cue("step"+str(index),.59 if rush else .41)
func level(id,value):
	if loops.has(id):loops[id].volume_db=linear_to_db(maxf(.0001,value*gain))
func update(dt,r,roof,hero,hearth,end):
	if not running:return
	gain=move_toward(gain,0. if mute_bus else 1.,dt*(6.2 if mute_bus else 1.04))
	indoors=move_toward(indoors,1. if r==2 else .0,dt*.673)
	phase=lerpf(phase,talk,1.-exp(-dt*4.61));hush=maxf(0.,hush-dt)
	var music=.61*(1.-phase*.239)*(1.-smoothstep(0.,2.,hush)*.53)
	level("frost",sqrt(1.-indoors)*music)
	level("choir",sqrt(indoors)*music*(1.09 if end else 1.0))
	level("wind",(.44-.425*indoors)*(.25 if roof>=0 else 1.))
	var water_target=(.116+.348*(1.-smoothstep(2.,14.16,absf(hero.x)))) if r==3 else .0
	water_gain=lerpf(water_gain,water_target,1.-exp(-dt*2.1))
	level("river_bank",water_gain)
	var near=12.
	for pos in hearth:near=minf(near,hero.distance_to(pos))
	level("fire",.55 if roof>=0 else .428*(1.-smoothstep(1.75,5.4,near)))

func suspend(on):
	for v in voices:v.stop()
	for track in loops.values():track.stream_paused=on

func stop_all():
	running=false;mute_bus=true
	for voice in voices:
		if is_instance_valid(voice):
			voice.stop();voice.stream=null
	for track in loops.values():
		if is_instance_valid(track):
			track.stop();track.stream=null
	loops.clear()
	assets.clear()
func _exit_tree():stop_all()
