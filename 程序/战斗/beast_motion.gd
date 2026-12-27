extends RefCounted
## A cel is cropped tightly. Its texel size, not the height of its rectangle,
## stays the same throughout an animation. All distances refer to the foot pivot.
const Wyrm=preload("res://程序/战斗/dragon_motion.gd")
const POSES=["","_alt","_wind","_step","_stride","_hurt"]
const TITLES=["待机","出招","蓄势","迈步","疾行","失衡"]
const HEIGHTS={"bristle":151.,"pine":169.,"ridge":284.,"maple":137.,"reed":107.,"frog":121.,"crab":142.,"vendor":257.,"jelly":152.,"spider":237.,"mantis":172.,"gargoyle":211.,"dragon":353.,"tortoise":183.,"wolf":175.,"bear":331.}
const STRIDES={"wolf":.97,"bear":1.19,"tortoise":.83}
const LOOPS=["bear","jelly","gargoyle"]
const FLOATERS=["jelly","gargoyle"]
const SHORT_TRAVEL={"jelly":74.,"vendor":83.,"dragon":91.,"tortoise":62.,"spider":80.,"bear":100.,"wolf":100.,"mantis":85.,"gargoyle":100.}
const LEAP={"wolf":67.,"mantis":30.,"gargoyle":43.,"tortoise":8.,"bear":16.,"spider":24.,"vendor":13.,"dragon":18.,"jelly":9.}
const REACH={"wolf":101.,"mantis":103.,"gargoyle":99.,"tortoise":105.,"bear":205.,"spider":157.,"vendor":144.,"dragon":180.,"jelly":68.}

static func poses_for(kind):
	return POSES+Wyrm.Flight if kind=="dragon" else POSES

static func titles_for(kind):
	return TITLES+["展翼","振翅","落地","扬爪","挥爪","受击"] if kind=="dragon" else TITLES

static func load_cels(textures,kind):
	for suffix in poses_for(kind):
		var key=kind+suffix
		textures[key]=load(preload("res://程序/系统/资源路径.gd").enemy(key))
	if kind in LOOPS:
		for j in 6:
			var key=kind+"_walk"+str(j)
			textures[key]=load(preload("res://程序/系统/资源路径.gd").enemy(key))

static func ratio(tex,kind,key):
	return float(tex[key].get_height())/tex[kind].get_height()

static func patrol(kind,time,dist,moving,alert,still):
	if alert and not moving:return kind+"_wind"
	if kind in FLOATERS:
		if still and not moving:return kind
		# The bell opens more slowly than a wingbeat. Both finish the same
		# phase when the patrol changes direction, rests or starts to chase.
		var hz=5.2 if kind=="jelly" else 8.17
		return kind+"_walk"+str(posmod(floori(time*hz),6))
	if moving:
		if STRIDES.has(kind):
			return kind+"_walk"+str(posmod(floori(dist*6./STRIDES[kind]),6))
		return kind+["_step","","_stride",""][posmod(floori(dist*5.5),4)]
	return kind

static func close_hit(e):
	if e.has("field_move"):return e.field_move in ["pounce","sweep","bump","pinch","scissor","rush","toss","fang","rend","gore"]
	if e.actor<4 or e.element!="侵蚀" or e.hits.is_empty():return false
	var original=e.before[e.actor]
	return original.mode=="direct" and original.kind not in ["jelly","vendor","spider"]

static func strike(kind,e,home,dest,slow):
	if e.has("bear_move"):return preload("res://程序/战斗/white_bear.gd").attack(e,home,dest,slow)
	if e.has("dragon_move"):return Wyrm.strike(e,home,dest,slow)
	var beat=e.track[e.strike_index]
	var t=e.time
	var lag=t-beat.at-beat.hold
	var close=close_hit(e)
	var charge=smoothstep(.0,beat.start,t)
	var start=beat.start+.005
	var contact=smoothstep(start,beat.at-.017,t)
	var back=smoothstep(.095,.452,lag)
	var going=contact*(1.-back)
	var power=charge*(1.-contact)
	var suffix=""
	if lag<.426:
		if t<beat.start-.086:suffix="_step"
		elif t<beat.at-.122:suffix="_wind"
		elif t<beat.at-.06:suffix="_stride"
		elif lag<.103:suffix="_alt"
		elif lag<.244:suffix="_stride"
		else:suffix="_step"
	# The vault guardian and the dragon hold their raised silhouette until
	# just before impact. A large paw reads more clearly with a longer hang.
	if kind in ["bear","dragon","tortoise","spider","vendor"] and t>=beat.start-.095 and t<beat.at-.055:suffix="_wind"
	# Ranged attacks need a settled emitter before the projectile leaves it.
	# A release is held while the plume, threads or sparks travel to the party.
	if not close and kind in ["jelly","spider","vendor","dragon"]:
		if t>=beat.at-.214 and lag<.167:suffix="_alt"
		elif lag>=.167 and lag<.282:suffix="_stride"
		elif lag>=.282 and lag<.418:suffix="_step"
	if kind=="bear" and lag>=.103:
		if lag<.157:suffix="_alt"
		elif lag<.308:suffix="_stride"
		elif lag<.44:suffix="_step"
	var dx=clampf(dest.x-home.x-REACH[kind],77.,1050.) if close else SHORT_TRAVEL[kind]
	var dy=clampf(dest.y-home.y,-218.,235.) if close else 0.
	var retreat=sin(back*PI)
	var flight=sin(contact*PI)
	var air=(LEAP[kind]*(flight+retreat*.62) if close else 9.*flight)
	if kind=="wolf" and close:air+=going*9.
	if kind=="gargoyle" and close:air+=32.*power-12.*going
	var offset=Vector2(dx*going-24.*power,dy*going)
	if slow:
		offset*=.135
		air*=.11
	return [kind+suffix,offset,air]
