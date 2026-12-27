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
	if e.has("bear_move"):return preload("res://程序/战斗/white_bear.gd").timeline(e)
	if e.has("dragon_move"):return preload("res://程序/战斗/dragon.gd").timeline(e)
	if e.actor<4:return preload("res://程序/战斗/hero_motion.gd").build(e)
	var kind=e.before[e.actor].kind
	if e.has("field_move"):
		var clip=preload("res://程序/战斗/field_motion.gd").CLIPS[kind][e.field_move]
		e.duration=clip.dur.reduce(func(a,b):return a+b)*.001
		var times=clip.hit if not clip.hit.is_empty() else [e.duration*1000.-1.]
		for j in times.size():
			var at=times[j]*.001
			var hits=e.hits.filter(func(h):return h.beat==j)
			e.track.append({"idx":j,"at":at,"start":maxf(.0,at-(.22 if j==0 else .10)),"hold":.041,"hits":hits,"crack":false,"sent":false,"landed":false})
		return e.duration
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
