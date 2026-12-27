extends RefCounted
## A single combatant. Every move, phase, target and interruption lives on the
## unit so forecasts, retries and animation snapshots cannot share mutable state.
const HP=14200
const ARMOR=12
const PLATES=[ARMOR,9,13]
const PIVOTS=[.69,.34]
const PHASES=["伏钟","折光","终刻"]
const WEAK=[["双刀","手枪","闪电","火焰"],["双刀","机枪","法杖","火焰","神秘"],["大剑","匕首","闪电","冰霜","神秘"]]
const CYCLE=[
	["talon","breath","prism","thunder"],
	["prism","thunder","talon","breath"],
	["quake","midnight","talon","thunder","breath","prism"]
]
# damage per impact, time of each impact, time of each launch, release end.
# Projectiles in flight can overlap, but each impact gets its own HP snapshot.
const MOVES={
	"talon":["断空双爪",[100,128],[1.13,1.89],[.52,1.44],2.87],
	"breath":["赤噪吐息",[69,84],[1.43,2.07],[.68,1.53],3.18],
	"prism":["镜翼飞刃",[98,134,103],[1.24,1.71,2.24],[.57,.97,1.45],3.16],
	"thunder":["天极雷阵",[212],[1.87],[.75],3.12],
	"quake":["逆时震",[86,104],[1.33,2.12],[.61,1.57],3.31],
	"midnight":["零时坠星",[83,92,149],[2.11,2.63,3.36],[1.06,1.83,2.32],4.69]
}
const ENTRY=4.53
const SHIFT=1.64
const DEFEAT=2.14
const CUES={"entry":ENTRY,"shift":SHIFT,"defeat":DEFEAT}
const HUES=[Color("8de4cf"),Color("adceff"),Color("ffbc81")]

static func setup(f):
	f.duel=true
	f.cycle=0
	f.speed=88
	f.second=-1
	f.severed=false

static func plan(f,team,units):
	var line=CYCLE[f.phase-1]
	f.mode=line[f.cycle%line.size()]
	f.intent=MOVES[f.mode][0]
	f.mark=-1
	f.second=-1
	f.severed=false
	if f.mode in ["talon","prism"]:
		# Claw the most vigorous party member. The refracted salvo tracks
		# the highest sync, then a second party member, then the first.
		var ordered=team.duplicate()
		ordered.sort_custom(func(x,y):
			var a=units[x].hp if f.mode=="talon" else units[x].sync
			var b=units[y].hp if f.mode=="talon" else units[y].sync
			return a>b if a!=b else x<y)
		f.mark=ordered[0]
		if f.mode=="prism" and ordered.size()>1:f.second=ordered[1]

static func heavy(mode):
	return mode in ["thunder","midnight"]

static func on_break(f,event):
	# A telegraphed finisher is genuinely cancelled, not banked for R+2.
	f.severed=heavy(f.mode)
	if f.severed:
		event.notes.append(f.intent+"被打断")
		event.interrupted=f.intent
	f.second=-1
	f.cycle+=1

static func check_phase(f,event,team,units):
	if f.hp<=0:return
	var ratio=float(f.hp)/f.max_hp
	var phase=3 if ratio<=PIVOTS[1] else (2 if ratio<=PIVOTS[0] else 1)
	if f.phase>=phase:return
	f.phase=phase
	f.cycle=0
	f.speed=87 if phase==2 else 74
	f.weak=WEAK[phase-1].duplicate()
	# Keep existing shield damage. A phase change cannot stand the dragon up.
	if not f.broken:plan(f,team,units)
	event.phase_shift=phase
	event.notes.append(PHASES[phase-1]+" · 弱点变化")

static func resolve(game,e,f):
	var mode=f.mode
	var move=MOVES[mode]
	e.dragon_move=mode
	e.name=move[0]
	e.element="侵蚀"
	var mult=f.zone_power*(1.23 if game.hard else 1.)*[1.,1.055,1.095][f.phase-1]
	var cap=f.mark
	for k in move[1].size():
		var live=game.living(true)
		if live.is_empty():break
		var victims=live
		if cap>=0:
			var target=f.second if k==1 and f.second>=0 else cap
			if target not in live:
				# No post-mortem hits or silent transfer of a marked lethal combo.
				if mode=="talon":break
				target=cap if cap in live else f.second
				if target not in live:break
			victims=[target]
		for id in victims:
			var hero=game.units[id]
			var guarded=hero.guard or game.units[0].cover
			var amount=roundi(move[1][k]*mult*hero.get("armor",1.)*(.35 if hero.guard else 1.)*(.6 if game.units[0].cover else 1.))
			game._hit(e,hero,amount,false,false,"抵御" if guarded else "")
		e.frames.append(game.units.duplicate(true))
	f.age+=1
	f.cycle+=1
	game._plan(f)

static func timeline(e):
	var row=MOVES[e.dragon_move]
	for i in e.frames.size():
		var hits=e.hits.filter(func(h):return h.beat==i)
		e.track.append({"idx":i,"at":row[2][i],"start":row[3][i],"hold":.083,"hits":hits,"crack":false,"sent":false,"landed":false})
	if e.frames.size()<row[1].size():
		# End the sound before an omitted strike would land.
		e.audio_end=minf(e.track[-1].at+.39,row[2][e.frames.size()]-.1)
		e.duration=e.track[-1].at+.86
	else:e.duration=row[4]
	return e.duration
