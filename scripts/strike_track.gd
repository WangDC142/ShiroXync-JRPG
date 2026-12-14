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
	if e.has("dragon_move"):return preload("res://scripts/dragon.gd").timeline(e)
	var support=e.element in ["治疗","防御","破防"]
	var t=.422 if e.actor<4 else .405
	if e.actor>=4 and e.element=="侵蚀":
		var kind=e.before[e.actor].kind
		t={"wolf":.512,"tortoise":.548,"bear":.695,"gargoyle":.533,"dragon":.65,"mantis":.493}.get(kind,.477)
	if e.burst:t=.51
	if support:t=.40 if e.element=="治疗" else .29
	for k in e.frames.size():
		var hits=e.hits.filter(func(h):return h.beat==k)
		var crack=hits.any(func(h):return h.broken)
		var hold=.138 if crack else (.041 if not support else 0.)
		var span=.294 if e.actor==1 else (.345 if e.actor==2 else .325)
		if e.burst:span+=.014
		if e.track.size()>0:
			var prev=e.track[-1]
			t=prev.at+prev.hold+span
		var wind=.15 if k else (.185 if e.actor==0 else .206)
		if e.actor>=4 and not support:wind=.31 if e.before[e.actor].kind in ["bear","dragon"] else .244
		e.track.append({"idx":k,"at":t,"start":t-wind,"hold":hold,"hits":hits,"crack":crack,"sent":false,"landed":false})
	var end=t+(.594 if e.actor<4 else .543)
	if e.burst:end+=.102
	if e.track[-1].crack:end+=.25
	if e.element in ["防御","破防"]:end=.74
	if e.element=="治疗":end=1.05 if not e.burst else 1.30
	e.duration=end
	return end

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
static func move(e):
	# Local phases: draw back, thrust, contact hold, short recoil, return.
	var b=e.track[e.strike_index]
	var now=e.time
	var after=maxf(0.,now-b.at-b.hold)
	var to_hit=smoothstep(b.start,b.at-.013,now)
	var stroke=to_hit*(1.-smoothstep(.012,.168,after))
	var lift=sin(to_hit*PI)
	var end=e.track[-1]
	var release=1.-smoothstep(end.at+end.hold+.106,e.duration-.045,now)
	var enter=smoothstep(.046,e.track[0].at-.027,now)
	var wind=smoothstep(.035,b.start,now) if b.idx==0 else 1.
	var attack=now>b.at-(.052 if e.element=="斩击" else .117) and after<.107
	var stance="h"
	if attack:stance="r" if b.idx%2==1 else "a"
	elif now>.058 and release>.67:stance="w"
	if e.element=="治疗":stance="a" if now>.186 and release>.69 else "h"
	return {"stroke":stroke,"enter":enter*release,"release":release,"lift":lift,"wind":wind*release,"stance":stance,"idx":b.idx}
