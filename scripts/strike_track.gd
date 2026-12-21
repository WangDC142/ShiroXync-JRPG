extends RefCounted
## One authoritative clock for stage poses, sounds, HP, shield, FX and labels.
## Times are seconds of action time, excluding the burst portrait.
static func build(e):
	e.track=[]
	e.shown=e.before
	e.time=0.
	e.landed=-1
	e.launches=0
	e.break_count=0
	e.break_sounds=0
	e.damage_done=0
	e.last_hit={}
	e.break_time=-9.
	e.strike_index=0
	if e.has("bear_move"):return preload("res://scripts/white_bear.gd").timeline(e)
	if e.has("dragon_move"):return preload("res://scripts/dragon.gd").timeline(e)
	if e.actor<4:return preload("res://scripts/hero_motion.gd").build(e)
	var kind=e.before[e.actor].kind
	var t={"wolf":.512,"tortoise":.548,"bear":.695,"gargoyle":.533,"dragon":.65,"mantis":.493}.get(kind,.477)
	var wind=.31 if kind in ["bear","dragon"] else .244
	e.track.append({"idx":0,"at":t,"start":t-wind,"hold":.041,"hits":e.hits,"crack":false,"sent":false,"landed":false})
	e.duration=t+.543
	return e.duration

static func advance(e,time,launch,impact):
	# Sweep all crossed markers. A long frame or speed change cannot skip a hit,
	# and a second call on the same frame cannot retrigger a break.
	e.time=maxf(0.,time)
	for b in e.track:
		if time>=b.start and not b.sent:
			b.sent=true
			e.strike_index=b.idx
			e.launches+=1
			launch.call(b)
		if time>=b.at and not b.landed:
			b.landed=true
			e.landed=b.idx
			e.shown=e.frames[b.idx]
			for h in b.hits:
				e.last_hit[h.id]=[b.at,h]
				if h.id>=4 and h.damage>0:e.damage_done+=h.damage
				if h.broken:e.break_count+=1
			if b.crack:
				e.break_time=b.at
				e.break_sounds+=1
			impact.call(b)
