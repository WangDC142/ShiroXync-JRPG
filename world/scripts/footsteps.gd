extends RefCounted
## Fourth listening session. Variants share one bank unless the run was mixed separately.
const COUNTS={"stone":5,"wood":5,"grass":5,"grass_run":5,"earth":5,"leaves":7,"leaves_run":7,"water":5}
var clips={}
var previous={}
var rng=RandomNumberGenerator.new()
var roads=[]
var trees=[]
var area=""

func _init(plan):
	area=plan.key
	for route in plan.get("paths",[]):
		var pts=route[0]
		for i in range(1,pts.size()):
			var a=Vector2(pts[i-1][0],pts[i-1][1])
			var b=Vector2(pts[i][0],pts[i][1])
			if a!=b:roads.append([a,b,route[1]*route[1]])
	if area in ["town","passage"]:
		for tree in plan.get("leaf",[]):
			trees.append([Vector2(tree[0],tree[2]),pow(clampf(tree[3]*.84,.85,2.25),2)])
	for tag in COUNTS:
		clips[tag]=[]
		for i in COUNTS[tag]:
			clips[tag].append(load("res://world/audio/footsteps/%s_%d.res"%[tag,i]))

func surface(kind,p):
	if kind in ["wood","pier","sling"] or area=="crown":return "wood"
	if kind in ["stairs","arch","stone"]:return "stone"
	if kind in ["leaves","grass","water"]:return kind
	if area=="snow" and kind=="ground":return "snow_step"
	if area in ["port","levee"]:return "water"
	for segment in roads:
		if p.distance_squared_to(Geometry2D.get_closest_point_to_segment(p,segment[0],segment[1]))<=segment[2]:
			return "stone" if area in ["town","lake","chimes"] and kind!="earth" else "earth"
	for tree in trees:
		if p.distance_squared_to(tree[0])<=tree[1]:return "leaves"
	return "grass"

func play(voice,tag,running):
	if running and clips.has(tag+"_run"):tag+="_run"
	var count=clips[tag].size()
	var last=previous.get(tag,-1)
	var index=rng.randi_range(0,count-2 if last>=0 else count-1)
	if last>=0 and index>=last:index+=1
	previous[tag]=index
	voice.stop()
	voice.stream=clips[tag][index]
	voice.pitch_scale=(1.095 if running else 1.)*rng.randf_range(.978,1.022)
	voice.volume_db=linear_to_db((.88 if running else .83)*rng.randf_range(.95,1.))-7.
	voice.play()
