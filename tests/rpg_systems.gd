extends SceneTree
## Reproducible loadouts, effects, items, serialization and all overworld encounters.
const Record=preload("res://scripts/rpg/records.gd")
const Rules=preload("res://scripts/combat.gd")
const Atlas=preload("res://scripts/field/atlas.gd")
var checks=0
var failed=0
func verify(value,label):
	checks+=1
	if not value:
		failed+=1
		printerr("FAILED: ",label)
func challenge(row,book,auto=true):
	var enc={"id":row[0],"title":row[1],"stage":row[2],"wave":row[3],"life":row[4],"power":row[5],"boss":row[10],"reward":[row[11],row[12],row[13]]}
	var b=Rules.new()
	b.start(row[2],false,book.combat_config(),enc)
	verify(b.living(false).size()==row[3].size(),"correct active enemy count")
	var turns=0
	while b.result=="" and turns<300:
		var plan=b.recommend(true)
		var before=b.units.duplicate(true)
		var preview=b.forecast(plan[0],plan[1],plan[2])
		verify(b.units==before,"preview isolated")
		var action=b.act(plan[0],plan[1],plan[2])
		if action.is_empty():
			verify(false,"unusable AI action")
			break
		for id in preview:verify(before[id].hp-b.units[id].hp==preview[id].total,"actual skill damage matched")
		turns+=1
	if b.result=="win":book.finish_fight(b,enc)
	print("PATROL ",row[0],"  ",b.result," rounds ",b.round_no," actions ",turns," team ",book.d.hp)
	return b.result
func _initialize():
	var rec=Record.new()
	rec.fresh()
	verify(rec.valid(rec.d),"fresh record")
	for stat in ["credits","tasks","hp","equipment","field_cd","jp"]:
		var damaged=rec.d.duplicate(true)
		damaged[stat]="unreadable"
		verify(not rec.valid(damaged),"reject bad "+stat)
	rec.grant(15000,99999,75)
	verify(rec.d.lv==Record.MAX_LEVEL and rec.d.xp==0,"level cap")
	var learned=0
	for k in 4:
		for j in Record.LESSONS[k].size():
			var active=rec.d.panel[k]
			var ticket=rec.d.jp[k]
			verify(rec.learn(k,j),"learn "+str([k,j]))
			verify(ticket-rec.d.jp[k]==Record.LESSONS[k][j][2],"individual JP cost")
			learned+=1
			if j>=4:
				var after=rec.d.jp[k]
				verify(rec.d.panel[k]==active and not rec.learn(k,j) and rec.d.jp[k]==after,"research shares no slot or repeat cost")
				var c=Rules.new()
				c.start(0,false,rec.combat_config())
				c.actor=k
				var slot=c.skills(j-4)
				verify(slot.size()==7 and slot[6].name==Record.LESSONS[k][j][0],"technique reaches the correct page")
			elif j%2==0:
				verify(rec.d.panel[k]==j and rec.stats(k).move[0]==Record.LESSONS[k][j][0],"lesson equipped")
				verify(rec.learn(k,j) and rec.d.panel[k]==-1,"restore original move")
				var left=rec.d.jp[k]
				verify(rec.learn(k,j) and rec.d.jp[k]==left,"reseat at no cost")
			else:verify(not rec.learn(k,j),"passive cannot stack")
	verify(rec.stats(0).bp==1 and rec.stats(0).sync==9 and rec.stats(1).sync==9 and rec.stats(2).sync==26,"shared perk + personal sync")
	verify(rec.stats(1).bp==1 and rec.stats(2).regen==5 and rec.stats(3).regen==4,"perks persist")
	var n=0
	for id in Record.ITEMS:
		var row=Record.ITEMS[id]
		if row[1] not in [1,2,3]:continue
		n+=1
		for i in 4:
			var before=rec.stats(i)
			rec.add(id)
			var intact=rec.d.duplicate(true)
			var preview=rec.equipment_delta(i,id)
			verify(preview==row[4] and intact==rec.d,"equipment preview has no side effects "+id)
			verify(rec.equip(i,id),"equip "+id)
			var next=rec.stats(i)
			for key in row[4]:
				verify(next[key]-before[key]==row[4][key],"effect "+id+key)
				verify(rec.equipment_delta(i,"",row[1]-1)[key]==-row[4][key],"remove preview "+id+key)
			var c=Rules.new()
			c.start(1,false,rec.combat_config())
			var u=c.units[i]
			verify(u.max_hp==next.hp and u.max_sp==next.sp and u.speed==next.spd and is_equal_approx(u.factor,1.+next.pow*.01),"loadout in battle "+id)
			verify(rec.equip(i,"",row[1]-1) and rec.stats(i)==before,"remove "+id)
	print("EQUIPMENT ",n," distinct gear items x 4")
	for i in 4:
		for j in [0,2]:
			rec.d.panel[i]=j
			var c=Rules.new()
			c.start(0,false,rec.combat_config()) # The vendor has no mystery weakness and two allies.
			c.actor=i
			c.order.erase(i);c.order.push_front(i)
			if i==3:c.units[0].hp=0;c.units[0].sp=0;c.units[2].hp=0
			var attack=c.skills()[1]
			var target=0 if i==3 else 4
			var estimate=c.forecast(1,target,0)
			var e=c.act(1,target,0)
			verify(e.name==Record.ABILITIES[i][j/2][0],"selected active cast")
			verify(estimate.size()==(4 if attack.scope=="allies" else (3 if attack.scope=="enemies" else 1)),"correct target count")
			if i==3:
				verify(c.units[0].hp>0,"revive")
				if j==0:verify(c.units[0].sp==12 and c.units[2].hp==0,"single rescue and SP")
				else:verify(c.units[2].hp>0,"group rescue")
			if i==2 and j==2:verify(c.units[4].shield==c.units[4].max_shield-1,"first untyped shield break")
			print("SKILL ",i," ",e.name," hits=",e.hits.size())
	rec.recover()
	for id in ["kit","soda","gel","meal"]:
		rec.add(id,3)
		var n1=rec.count(id)
		verify(not rec.consume(id) and rec.count(id)==n1,"do not waste "+id)
		rec.d.hp[0]=1;rec.d.sp[1]=1
		verify(rec.consume(id) and rec.count(id)==n1-1,"consume "+id)
		rec.recover()
	for shop in Record.SHOPS:
		rec.d.step=11
		for id in rec.shop_items(shop):
			var money=rec.d.credits
			var qty=rec.count(id)
			verify(rec.trade(shop,id) and rec.d.credits==money-rec.price(id) and rec.count(id)==qty+1,"buy "+shop+" "+id)
			verify(rec.trade(shop,id,true) and rec.count(id)==qty and rec.d.credits==money-rec.price(id)+rec.price(id,true),"sell "+id)
	rec.mark("discount")
	verify(rec.price("c2")==234 and not rec.trade("noodle","a1"),"discount and shop inventory")
	var restored=Record.new()
	verify(restored.restore(rec.d) and restored.d==rec.d,"state roundtrip")
	rec.d.credits+=1
	verify(rec.d.credits!=restored.d.credits,"record deep copy")
	var earlier=rec.d.duplicate(true)
	earlier.tasks.resize(5)
	verify(restored.restore(earlier) and restored.d.tasks.size()==6 and restored.d.tasks[5]==0,"five-task records upgrade on load")
	var total=0
	for area in Atlas.PACKS.size():
		for row in Atlas.PACKS[area]:
			var stats=Record.new()
			stats.fresh()
			stats.d.lv=maxi(1,Atlas.RECOMMEND[area])
			stats.recover()
			if area>=3:stats.add("c1");stats.equip(0,"c1")
			verify(challenge(row,stats)=="win","recommended level clear "+row[0])
			verify(stats.d.seen.size()>=1 and stats.d.kills==1,"settled "+row[0])
			verify(row[0] in (stats.d.defeated if row[10] else stats.d.patrol),"record encounter "+row[0])
			stats.rest()
			verify(stats.d.patrol.is_empty() and ((row[0] in stats.d.defeated)==bool(row[10])),"only patrol respawns")
			total+=1
	print("RPG SYSTEMS  maps=",Atlas.NAMES.size()," packs=",total," lessons=",learned,"  audits=",checks," failures=",failed)
	quit(int(failed>0))
