extends RefCounted
## The occupant of the quarry is a single patient. Its visible life bar belongs
## to the ice and the core. No phase replaces its turn slot, notebook or shield.
const ID="prologue_bear"
const HP=12100
const SPEED=93
const HOME=Vector2(376.,563.)
const CUTS=[.72,.33]
const PHASES=["引开","覆冰","解救"]
const NAMES=["受侵蚀的白熊","覆冰的白熊","侵蚀核心"]
const CUES={"bear_enter":3.68,"bear_grass":1.77,"bear_ice":1.91,"bear_core":2.36,"bear_free":5.92}
const ROUTES=[["rush","sweep","rush"],["draw","crush","rush","sweep"],["resist","splinter","rush","sweep"]]
# caption, damage per beat, impacts, releases, recovery end
const MOVES={
	"rush":["踏霜扑击",[161],[1.04],[.56],1.80],
	"sweep":["碎冰横扫",[99],[1.32],[.68],2.06],
	"draw":["汲取炉火",[0],[1.24],[.33],1.89],
	"crush":["雪崩重压",[84,126],[1.24,1.98],[.65,1.59],2.88],
	"resist":["挣脱束缚",[0],[.94],[.36],1.69],
	"splinter":["冰棘反噬",[111],[1.19],[.42],1.98]
}

static func setup(f,game):
	f.quarry=true
	f.cycle=0
	f.speed=SPEED
	f.hp=roundi(HP*f.max_hp/7800.)
	f.max_hp=f.hp
	f.name=NAMES[0]
	f.charge_at=-1
	f.last_break=0
	f.shows_grass=false
	f.stopped=false
	f.freed=false
	# A well-equipped party keeps its advantage. Only the optional challenge
	# modifier changes the shield count, as it does for other encounters.
	f.max_shield=8+2*int(game.hard)
	f.shield=f.max_shield

static func plan(f,team,units):
	var seq=ROUTES[f.phase-1]
	f.mode=seq[f.cycle%seq.size()]
	f.intent=MOVES[f.mode][0]
	f.stopped=false
	f.mark=-1
	if f.mode=="rush":
		# Aim for the liveliest member, never a wounded patient at random.
		for i in team:
			if f.mark<0 or units[i].hp>units[f.mark].hp:f.mark=i

static func on_break(f,e):
	if not f.shows_grass:
		f.shows_grass=true
		e.first_thaw=true
	f.last_break=e.round
	f.stopped=f.mode in ["draw","crush"]
	if f.stopped:
		e.interrupted="汲取炉火" if f.mode=="draw" else f.intent
		f.charge_at=-1
		# Either half of the two-turn draw/crush pair can be interrupted.
		# On recovery the bear resumes *after* that pair.
		f.cycle+=2 if f.mode=="draw" else 1
	else:f.cycle+=1

static func after_command(game,f,e):
	var ratio=float(f.hp)/f.max_hp
	var phase=3 if ratio<=CUTS[1] else (2 if ratio<=CUTS[0] else 1)
	if phase>f.phase:
		f.phase=phase
		f.name=NAMES[phase-1]
		f.cycle=0
		f.charge_at=-1
		# Recovery is still tied to the original break round. Cancel the old
		# telegraph without queueing an unannounced slam on the new phase.
		if not f.broken and f.hp>0:plan(f,game.living(true),game.units)
		e.quarry_shift=phase
		e.notes.append("冰甲正从肩头蔓延" if phase==2 else "白熊在抵抗，瞄准核心")
	if f.hp<=0:
		f.freed=true
		e.rescue=true
		e.notes.append("侵蚀已解除")
		for h in e.hits:
			if h.id==4 and h.dead:
				h.dead=false
				h.rescued=true

static func resolve(game,e,f):
	var move=f.mode
	# Initiative changes and a very slow party must still leave one command
	# between a warning and its consequence. No free hits across a rollover.
	if move=="crush" and (f.charge_at<0 or game.stats.actions<=f.charge_at):
		move="draw"
		f.cycle-=1
	var data=MOVES[move]
	e.bear_move=move
	e.name=data[0]
	e.element="侵蚀"
	if move=="draw":
		f.charge_at=game.stats.actions
		e.notes.append("下次行动重击全队，破盾可打断")
	elif move=="resist":e.notes.append("白熊压住了自己的爪子")
	else:
		var mult=f.zone_power*(1.23 if game.hard else 1.)
		if move=="crush":f.charge_at=-1
		for k in data[1].size():
			var targets=game.living(true)
			if targets.is_empty():break
			if move=="rush" and f.mark in targets:targets=[f.mark]
			for i in targets:
				var a=game.units[i]
				var reduction=(.35 if a.guard else 1.)*(.60 if game.units[0].cover else 1.)
				var power=roundi(data[1][k]*mult*reduction*a.get("armor",1.))
				game._hit(e,a,power,false,false,"抵御" if reduction<1. else "")
			e.frames.append(game.units.duplicate(true))
	f.cycle+=1
	f.age+=1
	game._plan(f)

static func timeline(e):
	var row=MOVES[e.bear_move]
	for i in e.frames.size():
		var grouped=e.hits.filter(func(h):return h.beat==i)
		e.track.append({"idx":i,"at":row[2][i],"start":row[3][i],"hold":.071,"hits":grouped,"crack":false,"sent":false,"landed":false})
	e.duration=row[4] if e.frames.size()==row[1].size() else e.track[-1].at+.76
	return e.duration

static func attack(e,home,dest,slow):
	var t=e.time
	var beat=e.track[e.strike_index]
	var lag=t-beat.at
	var key=e.bear_move
	var wind=smoothstep(0.,beat.start,t)
	var drop=smoothstep(beat.start,beat.at,t)
	var back=smoothstep(.14,.67,lag)
	var push=drop*(1.-back)
	var pull=wind*(1.-drop)
	var pose="_step"
	var offset=Vector2.ZERO
	var air=.0
	if key=="draw":
		pose="_wind" if t>.26 and lag<.23 else "_step"
		offset.x=-13.*sin(PI*t/e.duration)
	elif key=="resist":
		pose="_stride" if t>.22 and lag<.36 else "_step"
		offset.x=-23.*sin(PI*t/e.duration)
	elif key=="rush":
		var reach=clampf(dest.x-home.x-228.,66.,931.)
		offset=Vector2(reach*push-28.*pull,clampf(dest.y-home.y,-150.,166.)*push)
		air=55.*sin(PI*drop)+19.*sin(PI*back)
		if t<.27:pose="_step"
		elif lag<-.22:pose="_wind"
		elif lag<-.046:pose="_stride"
		elif lag<.204:pose="_alt"
		elif lag<.55:pose="_stride"
		else:pose="_step"
	else:
		var arm=(t>.22 and lag<-.07)
		pose="_wind" if arm else ("_alt" if lag>=-.07 and lag<.22 else "_step")
		var travel=131. if key=="sweep" else (59. if key=="crush" else 27.)
		offset=Vector2(push*travel-15.*pull,0.)
		air=(.0 if key=="splinter" else 14.)*sin(drop*PI)
		# The second blow pivots from the first plant, so there is no jump
		# back to the origin when the second release marker is crossed.
		if key=="crush" and beat.idx==1:
			offset.x=lerpf(40.,98.,drop)*(1.-back)
			air=23.*sin(PI*drop)
	if t>e.duration-.16:pose=""
	if slow:offset*=.16;air*=.14
	return ["bear"+pose,offset,air]
