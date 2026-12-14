extends SceneTree
## Exercises the formation, decisions, forecast and per-beat clock without
## loading any presentation, touching a save file or awarding items.
const Combat=preload("res://scripts/combat.gd")
const Atlas=preload("res://scripts/field/atlas.gd")
const Dragon=preload("res://scripts/dragon.gd")
const Track=preload("res://scripts/strike_track.gd")
const Motion=preload("res://scripts/dragon_motion.gd")
var checks=0
var failures=0
var sent=[]
var landed=[]

func check(ok,what):
	checks+=1
	if not ok:
		failures+=1
		printerr("DRAGON FAIL ",what)

func arrange(c,q):
	c.order=q.duplicate()
	c._advance()

func launch(beat):
	sent.append(beat.idx)

func impact(beat):
	landed.append(beat.idx)

func start(hard=false):
	var c=Combat.new()
	c.start(2,hard)
	var d=c.units[4]
	check(c.living(false)==[4] and d.duel and d.phase==1 and d.mode=="talon","solo opener")
	check(d.shield==12+2*int(hard) and d.max_shield==d.shield,"initial guard")
	check(c.order.size()==5 and c.next_order.size()==5,"no hidden enemies in initiative")
	return c

func step_clock(e,dt):
	sent.clear();landed.clear()
	var t=.0
	var length=Track.build(e)
	var row=Dragon.MOVES[e.dragon_move]
	var base=e.before.map(func(u):return u.hp)
	var tags=e.dragon_move+" "+str(dt)
	check(length>1. and e.frames.size()==e.track.size(),"duration and snapshots "+tags)
	var expected=-1
	while t<length+dt:
		Track.advance(e,t,launch,impact)
		Track.advance(e,t,launch,impact)
		while expected+1<e.track.size() and e.track[expected+1].at<=t:
			expected+=1
			for hit in e.track[expected].hits:base[hit.id]-=hit.damage
		check(e.landed==expected and e.shown.map(func(u):return u.hp)==base,"HP only on impact "+tags)
		var pose=Motion.strike(e,Motion.HOME,Vector2(1190.,510.),false)
		check(pose[0]!="dragon_hurt" and pose[1].is_finite() and is_finite(pose[2]),"upright strike "+tags)
		t+=dt
	Track.advance(e,length+.5,launch,impact)
	check(landed==range(e.track.size()) and sent==landed,"unique markers "+tags)
	check(e.landed+1==e.frames.size() and e.shown==e.frames[-1],"end snapshot "+tags)
	for j in e.track.size():
		var beat=e.track[j]
		check(beat.at==row[2][j] and beat.start==row[3][j] and beat.start<beat.at,"clock plan "+tags)
		for hit in beat.hits:
			check(e.frames[j][hit.id].hp==hit.hp and hit.beat==j,"per-target snapshots "+tags)

func verify_moves():
	for key in Dragon.MOVES:
		var c=start()
		var u=c.units[4]
		u.phase=3
		u.cycle=Dragon.CYCLE[2].find(key)
		for a in c.units.slice(0,4):a.max_hp=1500;a.hp=1500
		c.units[0].hp=1550
		c.units[1].sync=100;c.units[2].sync=94
		c._plan(u)
		arrange(c,[4,0,1,2,3])
		var e=c.act()
		var data=Dragon.MOVES[key]
		check(e.name==data[0] and e.dragon_move==key and e.frames.size()==data[1].size(),"complete "+key)
		check(u.age==1 and e.before[4].age==0 and u.mode!=key,"advance pattern "+key)
		var victims=e.hits.map(func(h):return h.id)
		if key=="talon":check(victims==[0,0],"two claws on the same target")
		elif key=="prism":check(victims==[1,2,1],"alternating sync targets")
		else:check(victims.size()==4*e.frames.size(),"party hits "+key)
		for dt in [1./60.,2./30.,.158,1.237]:step_clock(e,dt)
	for t in 272:
		check(Motion.arrival(t/60.,false)[0]!="dragon_hurt","no break during entrance")

func recover(c,round_broken,age,phase):
	var u=c.units[4]
	var steps=0
	while c.round_no<round_broken+2 and steps<16:
		check(u.broken and u.recover_round==round_broken+2 and u.age==age and u.shield==0,"uninterrupted break window")
		check(c.actor<4 and 4 not in c.order,"stays out of queue")
		check((4 in c.next_order)==(c.round_no==round_broken+1),"correct next round preview")
		c.act(3,c.actor);steps+=1
	check(c.round_no==round_broken+2 and u.recover_round==0 and not u.broken,"only recovers on R+2")
	check(u.shield==[12,9,10][phase-1]+2*int(c.hard) and u.shield==u.max_shield and u.age==age,"phase-specific refill")
	for j in 5:
		if c.actor==4:break
		c.act(3,c.actor)
	check(c.round_no==round_broken+2 and c.actor==4,"returns to initiative")
	return c.act()

func transitions():
	for hard in [false,true]:
		for index in 2:
			for crack in [false,true]:
				var c=start(hard)
				var d=c.units[4]
				d.phase=index+1;d.weak=Dragon.WEAK[index].duplicate()
				d.hp=roundi(d.max_hp*Dragon.PIVOTS[index])+17
				d.shield=1 if crack else 7
				c._plan(d)
				arrange(c,[1,4,0,2,3])
				var snapshot=c.units.duplicate(true)
				var p=c.forecast(0,4,1)
				check(c.units==snapshot and c.stats.breaks==0 and c.order==[1,4,0,2,3],"forecast is isolated")
				var e=c.act(0,4,1)
				check(p[4].total==e.total and p[4].shield==d.shield and p[4]["break"]==crack,"forecast includes both hits")
				check(e.phase_shift==index+2 and d.phase==index+2 and d.weak==Dragon.WEAK[index+1],"changes phase and weakness")
				check(d.shield==(0 if crack else 5) and d.broken==crack,"no guard reset during shift")
				if crack:
					check(e.hits[0].broken and not e.hits[1].broken and e.frames[0][4].broken and e.frames[1][4].broken,"one break, continuous collapse")
					var reply=recover(c,1,0,index+2)
					check(reply.dragon_move==Dragon.CYCLE[index+1][0],"new phase after recovery")
				else:check(c.actor==4 and d.mode==Dragon.CYCLE[index+1][0],"new phase before pending action")
		# Break first, then cross both thresholds while the same window is open.
		var c=start(hard)
		var d=c.units[4]
		d.shield=1
		arrange(c,[0,1,2,3,4])
		c.act(0,4)
		for n in 2:
			d.hp=roundi(d.max_hp*Dragon.PIVOTS[n])+10
			var e=c.act(0,4)
			check(e.phase_shift==2+n and d.broken and d.recover_round==3 and d.shield==0,"later threshold cannot lift or extend break")
		check(recover(c,1,0,3).dragon_move=="quake","phase 3 after chained thresholds")

func interrupt():
	for key in ["thunder","midnight"]:
		var c=start()
		var d=c.units[4]
		d.phase=3;d.hp=4117;d.weak=Dragon.WEAK[2].duplicate()
		d.cycle=Dragon.CYCLE[2].find(key);d.shield=2
		c._plan(d)
		arrange(c,[0,4,1,2,3])
		check(d.mode==key and Dragon.heavy(d.mode),"visible telegraph "+key)
		var p=c.forecast(1,4,0)
		check(p[4]["break"] and not d.severed and d.mode==key,"no preview cancellation")
		var e=c.act(1,4)
		check(e.interrupted==Dragon.MOVES[key][0] and d.severed and d.mode=="stun","interrupt "+key)
		check(c.history[0].contains("打断"+e.interrupted),"battle log names the cancelled attack")
		var reply=recover(c,1,0,3)
		check(reply.dragon_move!=key and not d.severed and reply.round==3,"cancelled move not deferred "+key)
		check(reply.dragon_move==("talon" if key=="midnight" else "breath"),"correct next move "+key)

func early_finish():
	var c=start()
	var d=c.units[4]
	arrange(c,[4,1,0,2,3])
	c.units[d.mark].hp=1
	var e=c.act()
	check(e.hits.size()==1 and e.hits[0].dead and c.stats.downs==1,"no second hit or retarget on lethal claw")
	step_clock(e,.079)
	check(e.audio_end<Dragon.MOVES.talon[2][1] and e.duration<Dragon.MOVES.talon[4],"silent unused hit")
	c=start();d=c.units[4]
	d.cycle=1;c._plan(d)
	for i in 4:c.units[i].hp=1
	arrange(c,[4,1,2,3,0])
	e=c.act()
	check(c.result=="lose" and e.frames.size()==1 and e.hits.size()==4,"party KO ends breath")
	step_clock(e,.035)
	for broken in [false,true]:
		c=start();d=c.units[4];d.hp=13
		if broken:d.shield=1
		arrange(c,[0,4,1,2,3])
		e=c.act(1,4)
		check(c.result=="win" and e.frames.size()==1 and e.hits[0].broken==broken and not e.has("phase_shift"),"lethal hit and collapse state")
		check(c.order.is_empty() and c.next_order.is_empty() and c.actor==-1,"clear terminal queue")

func mitigation():
	for guard in [false,true]:
		for cover in [false,true]:
			var c=start()
			var d=c.units[4]
			d.cycle=3;c._plan(d)
			c.units[0].cover=cover;c.units[2].guard=guard
			arrange(c,[4,0,1,2,3])
			var e=c.act()
			var loss=roundi(212.*(.35 if guard else 1.)*(.6 if cover else 1.))
			check(e.hits[2].damage==loss and e.hits[2].text==("抵御" if guard or cover else ""),"thunder mitigation")

func policy(c):
	var a=c.units[c.actor]
	var d=c.units[4]
	var skills=c.skills()
	var plan=c.recommend()
	if a.id==0 and d.mode in ["thunder","midnight"] and 4 in c.order:
		if skills[4].enabled:return [4,4,0]
		if skills[2].enabled:return [2,0,0]
	if a.id==3 and skills[4].enabled:
		var loss=0
		for i in 4:loss+=c.units[i].max_hp-c.units[i].hp
		if loss>=330 or c.living(true).size()<4:return [4,3,0]
	if plan[0] in [4,5] or a.id==3 and plan[0] in [1,2]:return plan
	if not d.broken and a.bp>0 and d.shield>1 and skills[0].element in d.weak:
		if a.bp>=2 or (a.id!=0 and (a.id!=1 or "电弧" not in d.weak)):return [0,4,mini(3,a.bp)]
	return plan

func full_duel(hard):
	var c=start(hard)
	var secs=Dragon.ENTRY+Dragon.DEFEAT
	var turns=0
	var seen={}
	var portraits={}
	var cancelled=0
	var shifts=0
	for step in 140:
		if c.result!="":break
		var cmd=[0,-1,0]
		if c.actor<4:
			cmd=policy(c) if hard else c.recommend()
			turns+=1
			secs+=1.45
		else:secs+=.32
		var e=c.act(cmd[0],cmd[1],cmd[2])
		if e.is_empty():check(false,"invalid real command");return
		if e.has("interrupted"):cancelled+=1
		if e.has("phase_shift"):shifts+=1;secs+=Dragon.SHIFT
		if e.has("dragon_move"):seen[e.dragon_move]=true
		secs+=Track.build(e)
		if e.burst:
			secs+=.744 if portraits.has(e.actor) else 1.12
			portraits[e.actor]=true
	check(c.result=="win" and shifts==2 and c.stats.breaks>=2,"winnable three-phase match")
	if hard:check(cancelled>0 and c.stats.downs==0,"pressure rewards manual interrupt tactics")
	else:check(seen.size()==6 and secs>=160. and secs<=200.,"standard pace and coverage")
	print("DUEL BALANCE pressure=",hard," rounds=",c.round_no," orders=",turns," seconds@1.45=",snappedf(secs,.01)," downs=",c.stats.downs," interrupts=",cancelled," phases=",shifts+1," distinct=",seen.size())

func _initialize():
	check(Combat.WAVES[2]==["dragon"] and Atlas.PACKS[5][0][3]==["dragon"],"drill and story use the solo encounter")
	for i in 2:
		var c=Combat.new();c.start(i)
		check(c.living(false).size()==3 and not c.units[4].has("duel") and c.units[4].feeding,"other drills keep encounters")
	verify_moves()
	transitions()
	interrupt()
	early_finish()
	mitigation()
	full_duel(false)
	full_duel(true)
	print("DRAGON RULES checks=",checks," errors=",failures)
	quit(int(failures>0))
