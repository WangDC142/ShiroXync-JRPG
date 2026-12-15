extends SceneTree
## Exercise all 10 damage channels, all four match sets for every infusion,
## independent phase notes, learning and migration without a graphics device.
const Rules=preload("res://scripts/combat.gd")
const Gear=preload("res://scripts/arsenal.gd")
const Records=preload("res://scripts/rpg/records.gd")
const Strike=preload("res://scripts/strike_track.gd")
var total=0
var errors=0
var names={}
var samples=0

func check(test,label):
	total+=1
	if not test:
		errors+=1
		if errors<20:printerr("ARMORY FAIL ",label)

func setup(who,page=0,learn=true,wave=["bear"]):
	var c=Rules.new()
	c.start(2,false,{},{"wave":wave,"life":1.})
	c.order.erase(who)
	c.order.push_front(who)
	c._advance()
	var a=c.units[who]
	a.bp=3;a.sync=100
	if learn:a.learned=[4,5]
	c.stance(page)
	return c

func spells():
	var covered={}
	for id in 4:
		for page in 2:
			var base=setup(id,page)
			check(base.command_indices()==[0,1,2,6,3,4,5],"learned command order")
			var list=base.skills()
			for idx in list.size():
				var m=list[idx]
				names[m.name]=true
				if m.tags.is_empty():continue
				for tag in m.tags:covered[tag]=true
				check(m.tags.size()<=2,"never three channels")
				if m.tags.size()==2:
					check(m.tags[0] in Gear.PHYSICAL and m.tags[1] in Gear.MAGIC,"weapon plus magic")
				for combo in range(1<<m.tags.size()):
					for shield in [1,3,12]:
						for amount in ([0,3] if m.boostable else [0]):
							validate_cast(id,page,idx,combo,shield,amount,m)
	check(covered.size()==10 and Gear.ELEMENTS.all(func(n):return n in covered),"each type has a real skill")
	for id in 4:
		for variant in 2:
			var c=setup(id)
			c.units[id].custom=Gear.VARIANTS[id][variant].duplicate(true)
			var move=c.skills()[1]
			names[move.name]=true
			check(move.name==Gear.VARIANTS[id][variant][0],"old lesson keeps its primary slot")
			c.stance(1)
			check(c.skills()[1].name==Gear.SECONDARY[id][1][0],"old ability cannot replace secondary")
	check(names.size()==46,"46 distinct commands "+str(names.size()))
	for i in 4:
		for s in 2:
			var moves=setup(i,s).skills()
			check(moves[0].tags[0]==[["双刀","大剑"],["手枪","机枪"],["神秘","法杖"],["闪电","匕首"]][i][s],"distinct basic "+str([i,s]))
	check(setup(1,1).skills()[4].weapon=="浮游炮","both pages keep the satellite finale")
	check(setup(2).skills()[0].weapon=="法杖" and setup(2).skills()[0].tags==["神秘"],"casting is not a staff blow")
	check(setup(3).skills()[1].weapon=="治疗无人机" and setup(3,1).skills()[4].revive,"healer keeps rescue")
	check(not setup(3,1).skills()[1].revive,"night strike cannot revive")

func validate_cast(id,page,idx,bits,shield,amount,m):
	samples+=1
	var c=setup(id,page)
	var foe=c.units[4]
	var label=m.name+str([bits,shield,amount])
	foe.weak=[]
	for n in m.tags.size():
		if bits & (1<<n):foe.weak.append(m.tags[n])
	var matched=foe.weak.size()
	# A guaranteed mystery remains, even if the current move has no match.
	for tag in Gear.ELEMENTS:
		if tag not in m.tags:
			foe.weak.append(tag)
			break
	foe.max_shield=shield;foe.shield=shield
	var snapshot=c.units.duplicate(true)
	var notes=c.notebook.duplicate(true)
	var hidden=c.forecast(idx,4,amount,true)[4]
	var exact=c.forecast(idx,4,amount)[4]
	check(c.units==snapshot and c.notebook==notes and c.history.is_empty(),label+" no forecast leaks")
	check(hidden.pending and not hidden.weak and not hidden.dual,label+" unknown preview")
	var mandatory=m.name in ["霓虹乱流","月陨天幕"]
	if not mandatory:check(hidden.shield==shield,label+" masked shield")
	var e=c.act(idx,4,amount)
	var count=m.count+(amount if idx==0 else 0)
	check(e.frames.size()==count and e.hits.size()==count,label+" beat count")
	check(exact.total==e.total and exact.shield==foe.shield,label+" preview exact")
	check(hidden.total<=e.total,label+" minimum prediction")
	var removed=maxi(matched,int(mandatory))
	var hp=foe.max_hp
	var remaining=shield
	var breaks=0
	for n in count:
		var h=e.hits[n]
		var loss=mini(remaining,removed)
		var boost=1. if idx==0 else 1.+.5*amount
		var factor=1.75 if remaining==0 else [1.,1.16,1.24][matched]
		if remaining==0 and m.name in ["山崩斩","雷云坠落"]:factor*=1.30
		hp-=roundi(m.power*boost*factor)
		check(h.stripped==loss and h.matches.size()==matched and h.dual==(matched==2),label+" correct channel intersection")
		remaining-=loss
		if loss>0 and remaining==0:breaks+=1
		check(h.shield==remaining and h.hp==hp and e.frames[n][4].hp==hp,label+" per-strike hp and shield")
		check(h.weak==(matched>0) and h.broken==(remaining==0 and loss>0),label+" single break edge")
		check(h.found.size()==((matched+int(m.name=="光谱扫描")) if n==0 else 0),label+" reveals only once")
	check(c.stats.breaks==breaks and breaks<=1 and foe.shield==remaining,label+" clamps at zero")
	if breaks:check(foe.recover_round==3 and not 4 in c.order and not 4 in c.next_order,label+" break window")
	Strike.build(e)
	check(e.track.size()==count and e.duration>e.track[-1].at,label+" complete animation clock")
	for i in count:
		check(e.track[i].start<e.track[i].at and (i==0 or e.track[i].start>e.track[i-1].at),label+" separate attacks")

func discovery():
	var b=setup(0,0,true,["wolf","wolf","bear"])
	var e=b.act(6,4)
	check(e.hits[0].found==["双刀","火焰"] and e.hits[0].stripped==2,"two clues on first contact")
	check(e.hits[1].stripped==1 and e.hits[1].broken and not e.hits[1].dead,"last shield clamps")
	check(b.units[5].known==["双刀","火焰"] and b.units[5].shield==3 and b.units[6].tried.is_empty(),"same species only")
	check(e.frames[0][5].known==["双刀","火焰"] and e.before[5].known.is_empty(),"sharing begins at impact")
	var probe_notes=b.retry_notes(e)
	check(probe_notes.is_empty(),"unlanded attack cannot teach notes")
	e.landed=0
	var written=b.retry_notes(e)
	check(written=={"wolf":["双刀","火焰"]},"retry can retain first impact")
	var rematch=Rules.new()
	rematch.start(2,false,{},{"wave":["wolf","wolf","bear"]},written)
	check(rematch.units[4].known==["双刀","火焰"] and rematch.units[5].shield==3 and rematch.units[6].known.is_empty(),"replay keeps facts only")
	rematch.notebook.wolf.append("匕首")
	check(written.wolf.size()==2 and b.notebook.wolf.size()==2,"no shared retry references")
	var rec=Records.new();rec.fresh()
	var enc={"wave":["wolf","wolf","bear"],"id":"test", "boss":false,"reward":[1,1,0],"title":"test"}
	rec.finish_fight(b,enc)
	check(rec.d.research.is_empty(),"no victory no reward")
	for n in 90:
		if not b.result.is_empty():break
		var order=b.recommend(true)
		b.act(order[0],order[1],order[2])
	check(b.result=="win","field party finishes")
	rec.finish_fight(b,enc)
	var newbook=Records.new()
	check(newbook.restore(rec.d) and newbook.d.research.wolf.has("火焰"),"saved field discoveries")
	var replay=Rules.new();replay.start(0,false,newbook.combat_config(),enc)
	check(replay.units[4].known==replay.units[5].known and "火焰" in replay.units[4].known,"remember on next encounter")
	var boss=setup(0,0,true,["dragon"])
	var d=boss.units[4]
	d.hp=roundi(d.max_hp*.69)+6
	d.shield=4
	var first=boss.act(6,4)
	check(first.hits.size()==2 and first.hits[1].broken and d.phase==2 and d.recover_round==3,"combo before transformation")
	check(d.known.is_empty() and d.tried.is_empty() and boss.notebook.dragon_1==["双刀","火焰"],"first and second forms separate")
	boss.order.erase(2);boss.order.push_front(2);boss._advance()
	boss.units[2].learned=[4,5]
	var scan=boss.act(6,4)
	check(scan.hits[0].stripped==0 and scan.hits[0].dual and d.known.has("法杖") and d.known.has("神秘"),"can probe during break")
	check(d.recover_round==3 and boss.stats.breaks==1,"probing cannot delay recovery")
	var ult=setup(1)
	ult.units[4].weak=["匕首"]
	var special=ult.act(4,4)
	check(special.hits[0].stripped==1 and not special.hits[0].weak and ult.units[4].known.is_empty(),"forced pressure creates no false weakness")
	var ai=setup(1)
	var p1=ai.recommend(true)
	ai.units[4].weak=["机枪","冰霜","闪电","大剑","法杖"]
	ai.stance(0)
	check(ai.recommend(true)==p1,"autoplay cannot see hidden tags")

func progression():
	var rec=Records.new();rec.fresh()
	var old=rec.d.duplicate(true)
	old.erase("research")
	check(rec.restore(old) and rec.d.research=={},"pre-notebook data")
	for h in 4:
		var c=setup(h,0,false)
		var a=c.units[h]
		var before=c.units.duplicate(true)
		var stats=c.stats.duplicate(true)
		check(not c.command_indices().has(6) and c.act(6,4)=={} and c.forecast(6,4,0)=={},"locked lesson inaccessible")
		check(c.stance() and a.style==1 and c.stance() and c.units==before and stats==c.stats,"free stance is reversible")
		check(not rec.learn(h,5),"level requirement")
		check(rec.learn(h,4) and rec.d.jp[h]==0 and rec.d.panel[h]==-1,"new Lv1 research")
		check(not rec.learn(h,4) and rec.d.jp[h]==0,"no second charge")
	rec.grant(0,300,15)
	for h in 4:
		check(rec.learn(h,2) and rec.learn(h,5) and rec.d.panel[h]==2,"research coexists with original choice")
		var c=Rules.new();c.start(0,false,rec.combat_config())
		check(c.units[h].learned.has(4) and c.units[h].learned.has(5),"learned pages sent")
		c.actor=h
		check(c.skills(0)[6].name==Gear.ARTS[h][0][0] and c.skills(1)[6].name==Gear.ARTS[h][1][0],"both dedicated commands")
	check(rec.valid(rec.d) and not rec.learn(9,0) and not rec.learn(0,6),"validate moves")
	for bad in [{"bogus":["闪电"]},{"wolf":["斩击"]},{"dragon_1":["火焰","火焰"]},{"bear":false}]:
		var copy=rec.d.duplicate(true);copy.research=bad
		check(not rec.valid(copy),"bad journal blocked")
	var all=[]
	for n in Rules.BESTIARY:
		var set=Rules.BESTIARY[n][4]
		check(set.size()>=3 and set.all(func(e):return e in Gear.ELEMENTS and set.count(e)==1),"species "+n)
	for set in Rules.Dragon.WEAK:
		for tag in set:
			if tag not in all:all.append(tag)
	check(all.size()==10,"dragon tests entire party arsenal")

func _initialize():
	progression()
	spells()
	discovery()
	print("ARMORY RULES skills=",names.size()," casts=",samples," checks=",total," errors=",errors)
	quit(int(errors>0))
