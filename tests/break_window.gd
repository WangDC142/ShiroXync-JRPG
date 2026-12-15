extends SceneTree
## Acceptance tests use real act(), forecast(), _advance() and _queue().
## No animation clock or turn counter is used for the recovery condition.
const Combat=preload("res://scripts/combat.gd")
var checks=0
var failures=0
var cases=0

func check(ok,description):
	checks+=1
	if not ok:
		failures+=1
		printerr("WINDOW FAIL ",description)

func line(c,items):
	c.order=items.duplicate()
	c._advance()

func wait_slot(c):
	if c.actor>=4:return c.act()
	return c.act(3,c.actor)

func single(species,late,hard,last):
	cases+=1
	var game=Combat.new()
	game.start(0,hard,{},{"wave":[species],"life":8.})
	var u=game.units[4]
	var title=species+" late="+str(late)+" pressure="+str(hard)+" last="+str(last)
	var queue=[0,1,2,3] if not last else [1,2,3,0]
	if late:queue.push_front(4)
	else:queue.append(4)
	line(game,queue)
	while game.actor!=0:wait_slot(game)
	var at=game.round_no
	var age=u.age
	u.weak=["双刀"]
	u.shield=1
	var saved=game.units.duplicate(true)
	var planned=game.forecast(1,4,0)
	check(planned[4]["break"] and planned[4].hits==2 and planned[4].shield==0 and saved==game.units,title+" forecast")
	var e=game.act(1,4,0)
	check(e.hits[0].broken and not e.hits[1].broken and game.stats.breaks==1,title+" single break on first hit")
	check(e.hits[1].damage==roundi(68.*1.75) and e.total==planned[4].total,title+" multi-hit vulnerability")
	check(e.frames[0][4].broken and e.frames[-1][4].recover_round==at+2,title+" mid-attack snapshot")
	check(not u.enraged and not u.feeding and u.mark==-1 and u.mode=="stun",title+" cancelled intent")
	var count=0
	var hit_again=false
	while game.round_no<at+2 and count<20:
		check(game.actor<4 and 4 not in game.order and u.age==age and u.shield==0 and u.broken,title+" no action")
		check((4 in game.next_order)==(game.round_no==at+1),title+" forecast queue")
		check(game.intent_text(u).contains("第 %d 回合恢复"%(at+2)),title+" recovery tooltip")
		if game.round_no==at+1 and not hit_again and game.actor==0:
			hit_again=true
			var reply=game.act(0,4,0)
			check(reply.total==roundi(74.*1.75) and not reply.hits[0].broken,title+" vulnerability through R+1")
		else:wait_slot(game)
		count+=1
	check(game.round_no==at+2 and not u.broken and u.recover_round==0 and u.shield==u.max_shield and 4 in game.order,title+" R+2 opens fully restored")
	check(hit_again and game.stats.breaks==1 and u.age==age and u.mode!="stun",title+" no hidden turns")
	while game.actor!=4 and game.round_no==at+2:wait_slot(game)
	var reply=game.act()
	check(reply.round==at+2 and reply.actor==4 and reply.element=="侵蚀" and reply.hits.size()>0 and u.age==age+1,title+" real return attack")

func simultaneous():
	cases+=1
	var c=Combat.new()
	c.start(1,false,{},{"wave":["bear","dragon","tortoise"],"life":4.})
	line(c,[4,2,0,5,3,6,1]);c.act()
	for i in [4,5,6]:
		c.units[i].weak=["神秘"];c.units[i].shield=i-3
	var e=c.act(1,4)
	check(e.frames.size()==2 and c.stats.breaks==2 and c.order==[0,3,6,1],"AoE breaks one already moved and one pending")
	check(c.units[4].recover_round==3 and c.units[5].recover_round==3 and not c.units[6].broken and c.units[6].shield==1,"AoE independent shields")
	check(4 not in c.next_order and 5 not in c.next_order and 6 in c.next_order,"only unaffected ally acts")
	while c.round_no<2:wait_slot(c)
	while c.actor!=2 and c.round_no==2:wait_slot(c)
	var wave=c.act(0,6).frames[-1]
	check(wave[6].recover_round==4 and wave[4].recover_round==3 and wave[5].recover_round==3,"staggered breaks")
	while c.round_no<3:wait_slot(c)
	check(c.order.has(4) and c.order.has(5) and not c.order.has(6) and c.units[6].shield==0,"independent recovery at R+2")
	while c.round_no<4:wait_slot(c)
	check(c.order.has(6) and c.units[6].shield==c.units[6].max_shield,"later recovery")

func repeat_and_ko():
	cases+=1
	var c=Combat.new()
	c.start(0,false,{},{"wave":["bear"],"life":2.})
	var f=c.units[4]
	f.weak=["双刀"];f.shield=1
	for r in [1,3]:
		while c.actor!=0 or c.round_no<r:wait_slot(c)
		var e=c.act(0,4)
		check(f.recover_round==r+2 and e.hits[0].broken,"repeat exact window %d"%r)
		while c.round_no<r+2:wait_slot(c)
		check(f.shield==f.max_shield and not f.broken,"repeat refresh %d"%r)
		f.shield=1
	while c.actor!=0:wait_slot(c)
	f.hp=1
	var e=c.act(0,4)
	check(e.hits[0].broken and e.hits[0].dead and c.result=="win" and c.order.is_empty() and c.next_order.is_empty(),"death on breaking strike does not leave a turn")
	c.start(0)
	check(c.round_no==1 and c.units[4].recover_round==0 and not c.units[4].broken,"retry reset")

func forecast_at_rollover():
	cases+=1
	var c=Combat.new()
	c.start(0,false,{},{"wave":["bear"]})
	var f=c.units[4]
	f.weak=["双刀"];f.shield=2
	var combo=c.forecast(1,4,0)
	check(combo[4].shield==0 and combo[4].hits==2 and combo[4]["break"],"preview follows final impact of a combo")
	check(f.shield==2 and not f.broken and c.round_no==1,"preview does not consume the shield")
	c.act(1,4)
	while c.round_no==1 or c.order.size()>1:wait_slot(c)
	var view=c.forecast(0,4,0)
	check(f.broken and f.shield==0 and view[4].shield==0,"last R+1 preview does not show R+2 regeneration")
	var result=c.act(0,4)
	check(result.hits[0].damage==view[4].total and c.round_no==3 and f.shield==f.max_shield,"forecast damage and actual round rollover agree")

func _initialize():
	for creature in Combat.BESTIARY:
		for hard in [false,true]:
			for late in [false,true]:
				for last in [false,true]:single(creature,late,hard,last)
	simultaneous()
	forecast_at_rollover()
	repeat_and_ko()
	print("BREAK WINDOW cases=",cases," checks=",checks," errors=",failures)
	quit(int(failures>0))
