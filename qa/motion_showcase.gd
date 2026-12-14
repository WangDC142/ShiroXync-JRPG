extends "res://qa/snowreel.gd"
## Optional capture of individual attacks on the snow stage. These are nine
## staged, isolated starts in a disposable practice session. The AI chooses
## each move from the specified point of its cycle. All damage, effects,
## audio, motion and HUD are handled by the ordinary battle controller.
const TAKES=[
	["wolf",0,0],["jelly",0,0],["mantis",0,0],["tortoise",1,0],
	["gargoyle",0,0],["vendor",1,0],["spider",1,1],["dragon",1,2],["bear",0,2]
]
func curtain(cover,seconds):
	var panel=host.curtain
	panel.visible=true
	var count=maxi(1,roundi(seconds*rate))
	for j in count:
		var mix=smoothstep(.0,1.,float(j+1)/count)
		panel.modulate.a=mix if cover else 1.-mix
		await tick()
	panel.visible=cover
func take(b,row,index):
	var kind=row[0]
	var pack={"id":kind,"title":b.Rules.BESTIARY[kind][0],"boss":row[2]==2,"practice":true,"preempt":false,"life":1.,"power":1.,"wave":[kind]}
	b.field.encounter=pack;b.trail_pack=pack
	b.enter_battle(row[2],false,false)
	b.skip_entry()
	var fight_rules=b.battle
	var unit=fight_rules.units[4]
	unit.age=row[1]
	if unit.get("duel",false):unit.cycle=row[1]
	fight_rules._plan(unit)
	b.intro=.0;b.speed=1;b.selected_id=4
	b.stage.shake=.0;b.stage.blink=.0;b.stage.zoom=1.;b.stage.look=Vector2.ZERO
	b.stage.lead=-2;b.stage.slots.clear()
	b._process(.0)
	if index>0:await curtain(false,.167)
	await hold(.765)
	# Advance to the selected enemy's move, then let open_turn and the regular
	# foreground process run every visible frame, right through its recovery.
	fight_rules.order.erase(4)
	fight_rules.order.push_front(4);fight_rules.actor=4
	b.open_turn()
	var attack={}
	var poses={}
	for t in rate*5:
		await tick()
		if b.ev.is_empty():
			if not attack.is_empty():break
		elif b.ev.actor==4:
			attack=b.ev
			poses[b.stage.poses[4]]=true
			if b.ev.landed>=0 and not witnessed.has(kind):
				witnessed[kind]=frames
				note(kind+" · "+b.ev.name)
	check(not attack.is_empty() and attack.landed>=0 and attack.element=="侵蚀" and b.ev.is_empty(),"strike completed "+kind)
	check(poses.has(kind+"_wind") and poses.has(kind+"_alt") and poses.size()>=5,"pose sequence "+kind)
	check(b.mode=="fight" and b.battle.result=="","return to command "+kind)
	await hold(.479 if index<TAKES.size()-1 else .961)
	if index<TAKES.size()-1:await curtain(true,.135)
func run():
	Engine.max_fps=0
	host=app.get_parent();begun=Time.get_ticks_msec()
	app.load_district(3,app.START[3],2)
	app.startup=.0;app.clock=11.4;app.entrance=.0
	app.cursor=Vector2.ZERO;app.interface.show()
	app.panel_to("practice")
	# Enter the same training flow as the exploration shortcut.
	app.begin_drill()
	if not await change(true):await end_reel();return
	var b=host.encounter
	var saved=app.book.d.duplicate(true)
	for i in TAKES.size():await take(b,TAKES[i],i)
	check(witnessed.size()==TAKES.size(),"all nine specimens hit")
	check(saved==app.book.d,"independent team")
	print("SPECIMENS ",witnessed)
	b.sound.stop_all()
	await end_reel()
