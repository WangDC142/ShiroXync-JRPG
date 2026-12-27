extends SceneTree
const R=preload("res://程序/战斗/round_rules.gd")
const C=preload("res://程序/战斗/combat.gd")
const Party=preload("res://程序/战斗/roster.gd")
const Strike=preload("res://程序/战斗/strike_track.gd")
const Session=preload("res://程序/战斗/round_session.gd")
func team():
	return {0:R.command(3),1:R.command(3),2:R.command(3),3:R.command(3)}
func _initialize():call_deferred("run")
func run():
	var j=root.get_node("Journey")
	assert(j.no_disk)
	var old=ConfigFile.new()
	old.set_value("crossing","schema",1)
	old.set_value("crossing","zone","fen")
	old.set_value("progress","silver",97)
	old.set_value("progress","carried",{"温麦饼":1})
	j.default_path=OS.get_environment("TEMP")+"/windbell_qa_"+str(OS.get_process_id())+".cfg"
	assert(old.save(j.default_path)==OK)
	j.read_save()
	assert(j.silver==97 and j.area=="fen" and j.carried.has("温麦饼"))
	DirAccess.remove_absolute(j.default_path)
	var roster=Party.new()
	roster.heroes=[0,1,2,3]
	roster.foes=["dragon"]
	var b=C.new()
	b.start(2,false,roster.party(),roster.encounter())
	var base=R.opening(b.units,3,true)
	var s=base.duplicate(true)
	var d=team()
	var sim=R.new()
	s.order=[4,1,2,0,3,5]
	d[1].rush=1
	d[2].rush=1
	var inv={3:d[3],2:d[2],1:d[1],0:d[0]}
	assert(R.validate(s,d).order==[1,2,4,0,3,5])
	assert(R.validate(s,d)==R.validate(s,inv))
	var frozen=s.duplicate(true)
	for n in 8:sim.resolve(s,d,true)
	assert(s==frozen)
	d[1].index=1
	d[1].boost=3
	assert(not R.validate(s,d).errors.is_empty())
	d=team()
	d[1].after=2
	d[2].after=1
	assert(not R.validate(s,d).errors.is_empty())
	d=team()
	d[2].index=7
	d[2].bind=4
	assert(not R.validate(s,d).errors.is_empty())
	s=base.duplicate(true)
	s.units[4].shield=1
	d=team()
	d[1].index=6
	d[1].rush=2
	d[1].bind=4
	var r=sim.resolve(s,d)
	assert(r.cancelled.size()==1 and r.cancelled.has(4) and r.end_state.units[4].broken)
	assert(r.events.all(func(e):return e.get("dragon_move","")!="breath"))
	assert(R.next_round(r).units[1].bp==0)
	d=team()
	d[0].index=1
	d[1].index=6
	d[1].bind=4
	d[1].rush=2
	r=sim.resolve(s,d)
	assert(r.cancelled.size()==1 and r.end_state.units[1].bp==1)
	d=team()
	d[2].index=8
	d[2].bind=4
	d[2].spell=2
	r=sim.resolve(base,d)
	assert(r.cancelled.has(4) and r.end_state.units[4].hp<14200 and r.end_state.units[2].sp==56)
	d[2].index=7
	r=sim.resolve(base,d)
	assert(r.cancelled.has(4) and r.end_state.units[4].hp==14200)
	d[2].spell=1
	r=sim.resolve(base,d)
	assert(not r.cancelled.has(4) and r.end_state.units[2].sp==54)
	d[0].index=1
	r=sim.resolve(s,d)
	assert(r.end_state.units[2].sp==68 and r.end_state.units[2].bp==1)
	d=team()
	d[2].index=6
	r=sim.resolve(base,d)
	var moon=r.events[0]
	assert(is_equal_approx(Strike.build(moon),4.63) and moon.track[0].at==2.65 and moon.track[1].at==3.51)
	s=base.duplicate(true)
	s.units[4].hp=1
	r=sim.resolve(s,d)
	assert(r.events[0].hits.size()==1 and is_equal_approx(Strike.build(r.events[0]),4.63) and r.end_state.outcome=="win")
	d=team()
	d[2].index=4
	r=sim.resolve(base,d)
	assert(r.end_state.cast.left==15 and r.end_state.units[2].sp==53)
	var next=R.next_round(r)
	r=sim.resolve(next,d)
	assert(r.end_state.cast.is_empty() and r.end_state.units[2].sp==40)
	d=team()
	d[2].index=9
	r=sim.resolve(base,d)
	assert(r.end_state.field==2)
	d[2].index=2
	r=sim.resolve(R.next_round(r),d)
	assert(r.end_state.units[2].sp==54 and r.end_state.field==1)
	d=team()
	d[0].index=0
	r=sim.resolve(base,d,true)
	assert(r.uncertain and r.end_state.units[4].known==["手枪"])
	sim.event_limit=1
	assert(not sim.resolve(base,d).errors.is_empty())
	sim.event_limit=128
	s=base.duplicate(true)
	s.order=[3,4,2,0,1,5]
	d=team()
	d[3].index=2
	r=sim.resolve(s,d)
	assert(r.end_state.units[3].sp==72)
	s.units[2].hp=1
	s.units[3].bp=2
	d[3].index=8
	d[3].target=2
	r=sim.resolve(s,d)
	assert(r.end_state.units[2].hp==0 and r.cancelled.has(2))
	s.order=[4,3,2,0,1,5]
	d[3].index=1
	r=sim.resolve(s,d)
	assert(r.end_state.units[2].hp>0 and r.end_state.slots[2].status==3)
	s.order=[4,2,3,0,1,5]
	r=sim.resolve(s,d)
	assert(r.end_state.units[2].hp>0 and r.cancelled.has(2))
	s=base.duplicate(true)
	for a in s.units.slice(0,4):a.hp=1
	s.order=[4,2,3,0,1,5]
	r=sim.resolve(s,team())
	assert(r.end_state.outcome=="lose" and s.units[0].hp==1)
	print("RULES OK: reserve, order, break, fallback, reaction, revive, field, lunar, secrecy, rollback, old save")
	# Three-target timing compatibility with the shared choreography.
	var group=C.new()
	group.start(0,false,roster.party(),{"wave":["wolf","wolf","wolf"],"roster":[0,1,2,3]})
	group.actor=2
	group.units[2].sync=100
	var multi=group.act(4,4)
	assert(multi.hits.size()==6 and is_equal_approx(Strike.build(multi),4.63))
	s=base.duplicate(true)
	s.order=[0,1,3,2,4,5]
	d=team()
	d[0].index=7
	d[0].bind=5
	s.units[0].bp=2
	d[1].index=7
	d[1].condition=2
	d[1].target=3
	d[3].index=7
	d[3].target=1
	r=sim.resolve(s,d)
	assert(r.cancelled.has(5) and r.events.filter(func(e):return e.label.contains("警戒射击 · 触发")).size()==1)
	assert(r.log.any(func(line):return line.contains("预防护盾")))
	d[3].index=6
	d[3].target=0
	s.units[0].hp=210
	r=sim.resolve(s,d)
	assert(r.log.any(func(line):return line.contains("预置治疗 · 律")))
	d[1].index=8
	d[1].bind=4
	r=sim.resolve(s,d)
	assert(r.order.back()==4)
	print("REACTION AND THREE TARGET TIMING OK")
	for strategy in 16:
		var p=Session.new()
		p.snapshot=R.opening(b.units,3)
		for turn in 55:
			p.suggest()
			var u=p.snapshot.units
			if strategy&1 and p.draft.has(0) and u[0].sp>=10 and u[0].sp<24:p.draft[0]=R.command(2)
			if strategy&2 and p.draft.has(3) and u[3].sp<16:p.draft[3]=R.command(3)
			if strategy&4 and p.draft.has(0) and u[0].sp<10:p.draft[0]=R.command(3)
			if strategy&8 and p.draft.has(2) and u[2].sp<12:p.draft[2]=R.command(3)
			r=sim.resolve(p.snapshot,p.draft)
			assert(r.errors.is_empty())
			if r.end_state.outcome!="":
				assert(r.end_state.outcome=="win")
				print(strategy," ",turn+1," ",r.end_state.outcome," ",r.end_state.units[4].hp)
				break
			p.snapshot=R.next_round(r)
	quit()
