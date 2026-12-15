extends SceneTree
const Combat=preload("res://scripts/combat.gd")
var fails = 0
func check(condition:bool,reason:String):
	if not condition:
		printerr("FAIL: ",reason)
		fails+=1

func _initialize():
	for hard in [false,true]:
		for stage in 3:
			var c=Combat.new()
			c.start(stage,hard)
			var turns=0
			while c.result=="" and turns<250:
				var plan=c.recommend(true)
				var state_before=c.units.duplicate(true)
				var predicted=c.forecast(plan[0],plan[1],plan[2])
				check(c.units==state_before,"forecast mutated match")
				var ev=c.act(plan[0],plan[1],plan[2])
				for j in predicted:
					check(predicted[j].total==state_before[j].hp-c.units[j].hp,"prediction mismatch")
				check(not ev.is_empty(),"valid recommendation")
				if ev.is_empty():break
				for u in c.units:
					check(u.hp>=0 and u.hp<=u.max_hp and u.sp>=0 and u.sp<=u.max_sp and u.sync<=100 and u.bp>=0 and u.bp<=5,"bounds")
				if c.result=="":check(c.order[0]==c.actor and c.units[c.actor].hp>0,"queue")
				turns+=1
			print("stage=",stage," hard=",hard," ",c.result," rounds=",c.round_no," health=",c.units.map(func(u):return u.hp)," ", c.stats)
			check(c.result!="","auto hangs")
			if not hard:check(c.result=="win","standard clear")
	var a=Combat.new()
	a.start(0)
	var orig=a.units.duplicate(true)
	check(a.act(0,0,0).is_empty() and a.units==orig,"ally attack")
	check(a.act(0,4,4).is_empty() and a.units==orig,"boost cap")
	check(a.act(4,4).is_empty() and a.units==orig,"burst gating")
	a.act(1,4,0)
	check(a.units[4].enraged and a.units[4].shield==2,"feeding interrupted")
	a.act(1,4,0)
	check(a.units[4].broken and not a.units[4].enraged,"weakness cancels raid")
	var b=Combat.new()
	b.start(0)
	b.units[0].sync=100
	b.act(4,4,0)
	check(b.units[0].burst==2 and b.units[0].sync==0 and b.units[0].cover,"burst and cover")
	b.units[2].hp=0
	b.act(5,2)
	check(b.units[2].hp==162 and b.kits==1,"revive")
	var d=Combat.new()
	d.start(2,true)
	for i in 200:
		if d.result!="":break
		if d.actor>=4:d.act()
		else:d.act(3,d.actor)
	check(d.result=="lose","game over")
	var tester=RandomNumberGenerator.new()
	tester.seed=14225
	var actions=0
	var campaigns=0
	for i in 90:
		var sim=Combat.new()
		sim.start(i%3,i%2==0)
		for turn in 300:
			if sim.result!="":break
			if sim.actor>=4:
				check(not sim.act().is_empty(),"enemy action failed")
			else:
				var opts=sim.skills()
				var ix=tester.randi_range(0,opts.size()-1)
				if not opts[ix].enabled:ix=0
				var ts=sim.targets(ix)
				var bp=tester.randi_range(0,mini(3,sim.units[sim.actor].bp)) if opts[ix].boostable else 0
				var target=ts[tester.randi_range(0,ts.size()-1)]
				check(not sim.act(ix,target,bp).is_empty(),"valid randomized action")
			actions+=1
			for u in sim.units:
				check(u.hp>=0 and u.hp<=u.max_hp and u.shield>=0 and u.shield<=u.max_shield,"random bounds")
			if sim.result=="":check(sim.actor>=0 and sim.units[sim.actor].hp>0 and sim.actor==sim.order[0],"random live actor")
		check(sim.result!="","random stalled match")
		campaigns+=1
	print("RANDOMIZED  encounters=",campaigns,"  actions=",actions)
	print("REGRESSION FAILURES = ",fails)
	quit(fails)
