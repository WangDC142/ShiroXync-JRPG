extends "res://qa/trailqa.gd"
## Run a stock encounter via the actual drill screen. All actors use their
## normal initiative, moves and shield values. No battle state is injected.
var b
var a
var victim
var melee_hits=0
var returning=false
var seen=false
var turns=[0,0,0,0,0]
var other_turns=0
func tick(n=1):
	for _i in n:b._process(1./60.)
func lineup():
	var e=b.ev
	if e.is_empty():return b.ui.visible_order(a.units,a.order,a.round_no,a.next_order)
	return b.ui.visible_order(e.shown,e.was_order,e.round,e.was_next)
func has_slot(l):
	for x in l:
		if x[0]==4:return true
	return false
func trace_round(r):
	print("ROUND ",r," armour ",victim.shield," state ",a.intent_text(victim)," order ",a.order," upcoming ",a.next_order," shown ",lineup())
func observe(key):
	b.choose_skill(0)
	tick(23)
	check(b.picking and b.selected_id==4,"preview target on "+key)
	trace_round(a.round_no)
	await capture(key)
	b.cancel()
func run():
	app.startup=.0;app.entrance=.0;app.interface.show()
	check(app.save_file!=app.SAVE and app.proof,"test slot isolated")
	var progress=app.book.d.duplicate(true)
	app.act_key(KEY_F6);frames(20)
	check(app.panel=="practice","open real drill")
	app.ui_command("practice",app.RIME_ROSTER.find("vendor"))
	if not await settled(true):finish();return
	b=host.encounter;a=b.battle;victim=a.units[4]
	check(b.in_drill() and victim.kind=="vendor" and victim.shield==4 and a.round_no==1,"unmodified vendor encounter")
	tick(54)
	var rounds={}
	for step in 46:
		if a.result!="" or returning:break
		if not b.ev.is_empty():check(false,"previous action resolved");break
		if a.actor>=4:
			var next=a.actor
			var r=a.round_no
			if next==4:turns[r]+=1
			else:other_turns+=1
			for f in 60:
				tick()
				if not b.ev.is_empty():break
			check(not b.ev.is_empty() and b.ev.actor==next,"real AI acts "+str(next)+" in round "+str(r))
			if next==4:
				check(r==3 and b.ev.before[4].shield==4 and b.ev.element=="侵蚀","first enemy action after break")
				check(b.ev.name!="失衡" and b.ev.name!="起身","no hidden recovery action")
				returning=true
				tick(24)
				await capture("return")
		else:
			if a.round_no==1 and a.actor in [0,1]:
				var who=a.actor
				check(a.skills()[1].element==("斩击" if who==0 else "电弧"),"stock skill "+str(who))
				b.choose_skill(1);tick(24)
				if who==1:
					check(victim.shield==2 and has_slot(lineup()),"enemy has a turn until impact")
					await capture("before")
				b.confirm()
			else:
				if not rounds.has(a.round_no):
					rounds[a.round_no]=1
					var r=a.round_no
					tick(27)
					if r<=2:
						check(victim.broken and victim.shield==0 and victim.age==0 and 4 not in a.order,"suppressed for all of "+str(r))
						check((4 in a.next_order)==(r==2) and a.intent_text(victim).contains("第 3 回合恢复"),"correct preview "+str(r))
					elif r==3:
						check(not victim.broken and victim.shield==4 and 4 in a.order and victim.age==0,"shield restored at round start")
					await observe("round"+str(r))
				b.choose_skill(3)
			if b.ev.is_empty():check(false,"command accepted");break
		var event=b.ev
		var prior=event.shown[4].broken
		var n=0
		while not b.ev.is_empty() and n<360:
			tick();n+=1
			if event.actor==1 and event.round==1 and not b.ev.is_empty():
				if event.shown[4].broken and not prior:
					check(not has_slot(lineup()) and event.landed==1,"second lightning hit cancels current and next order immediately")
					check(event.shown[4].hp>0,"surviving target")
					prior=true
				elif not prior and not has_slot(lineup()):check(false,"prematurely hid enemy turn")
				if prior and not seen and event.time-event.break_time>.084:
					seen=true
					await capture("crack")
		if event.actor==1 and event.round==1:
			melee_hits=event.track.size()
			check(melee_hits==3 and event.hits[1].broken and event.hits[2].damage>event.hits[1].damage,"hit two breaks, hit three exploits armour")
		check(n<360,"playback completed "+event.name)
	check(seen and returning and rounds.size()==3 and turns==[0,0,0,1,0],"rounds 1 + 2 skipped, exactly one turn on 3")
	check(other_turns>=4,"other monsters continue normally")
	check(a.stats.breaks==1 and victim.age==1,"single break, no phantom advance")
	check(progress==app.book.d,"drill does not modify the campaign")
	finish()
