extends RefCounted
const Rules=preload("res://程序/战斗/round_rules.gd")
const Strike=preload("res://程序/战斗/strike_track.gd")
var app
var snapshot
var draft={}
var undo=[]
var focus=0
var phase="plan"
var preview={}
var result={}
var cursor=0
var paused=false
var wait=0.
var banner=""
var cancelled={}
var charge=0
var field=0
var original
var message=""
var previous={}
var kit_count=0
const INTRO=1.65
var announce=0.
var page="main"
var row=0
var pointer=Vector2(-100,-100)
var display_order=[]
var slot_x={}
var slot_from={}
var moving=0.

func entries():
	if page=="skills":return [11,12,14]+range(16,16+Rules.EXTRA[focus].size())+[41]
	if page=="items":return [15,41]
	if page=="exit":return [41,99]
	return [10,40,13,42,43]

func set_page(value):
	page=value
	row=0
	app.ui.reset_focus()

func update_order():
	var order=preview.get("order",snapshot.order).duplicate()
	# Partial plans include paid movement even before everyone has chosen.
	if draft.size()<snapshot.order.size()-2 and draft.has(1):
		var c=draft[1]
		var at=order.find(c.bind)
		if c.index==8 and c.bind in [4,5] and snapshot.slots[c.bind].intent.mode in ["prepare","breath"] and at>order.find(1) and at<order.size()-1 and c.rush+1<=mini(3,snapshot.units[1].bp):
			order.remove_at(at)
			order.insert(at+1,c.bind)
	if order==display_order:return
	slot_from=slot_x.duplicate()
	display_order=order
	moving=.23 if app!=null and not app.reduce_motion and not slot_x.is_empty() else 0.
	for k in order:
		if moving==0.:slot_x[k]=float(order.find(k))

func switch_to(id):
	focus=id
	set_page("main")
	if draft.has(id):
		var selected=draft[id].index
		if selected in [1,2,4] or selected>=6:page="skills"
		if selected==5:page="items"
		row=maxi(0,entries().find(10+selected))

func skip_intro():
	announce=0.
	app.intro=0.
	app.ui.reset_focus()


func start(host,practice):
	app=host
	original=app.roster
	app.roster=app.Roster.new()
	app.roster.heroes=[0,1,2,3]
	app.roster.foes=["dragon"]
	app.begin_match()
	app.stage.cinema=""
	app.sound.cancel_scene()
	snapshot=Rules.opening(app.battle.units,app.battle.kits,practice)
	reset()

func reset():
	app.ev={}
	app.battle.units=snapshot.units.duplicate(true)
	app.battle.actor=-1
	app.battle.result=""
	app.stage.cinema=""
	app.stage.zoom=1.
	app.stage.look=Vector2.ZERO
	app.stage.dark=1.
	app.stage.shake=0.
	app.stage.blink=0.
	app.sound.pause_scene(false)
	app.sound.cancel_scene()
	app.ui.reset_focus()
	draft={}
	undo=[]
	phase="plan"
	paused=false
	charge=snapshot.charge
	field=snapshot.field
	kit_count=snapshot.kits
	cancelled={}
	focus=snapshot.order.filter(func(k):return k<4)[0]
	if not snapshot.cast.is_empty():draft[2]=Rules.command(4)
	set_page("main")
	display_order=[]
	slot_x={}
	announce=.7 if app.reduce_motion else INTRO
	refresh()

func refresh():
	message=""
	preview=Rules.new().resolve(snapshot,draft,true)
	update_order()
	if not preview.errors.is_empty():message=preview.errors[0]
	else:
		var f=preview.end_state.units[4]
		message=("┄ ？条件预测" if preview.uncertain else "━ 预计")+"   巨龙 HP %d → %d    护盾 %d → %d"%[snapshot.units[4].hp,f.hp,snapshot.units[4].shield,f.shield]
		if preview.uncertain:message+="   未知弱点或阶段可能改变后续结果"

func suggest(kind=0):
	undo.append(draft.duplicate(true))
	draft={2:Rules.command(4)} if not snapshot.cast.is_empty() else {}
	for id in snapshot.order:
		if id>=4 or (id==2 and not snapshot.cast.is_empty()):continue
		var a=snapshot.units[id]
		var c=Rules.command(0)
		if kind>0:
			c.index=3
			if id==1 and kind in [1,2]:
				c.rush=2
				c.index=1 if kind==1 else 6
				c.bind=4
			elif id==2 and kind==3:
				c.index=7
				c.bind=4
			elif id==3:c.index=2
		elif id!=3 and snapshot.kits>0 and snapshot.units[3].hp==0 and not draft.values().any(func(x):return x.index==5):
			c.index=5
			c.target=3
		elif id==3:
			var team=snapshot.units.slice(0,4)
			var fallen=team.filter(func(t):return t.hp==0)
			var hurt=team.filter(func(t):return t.hp<t.max_hp*.75)
			if not fallen.is_empty() and a.sp>=34:c.index=4
			elif not fallen.is_empty() and (a.sp>=9 or snapshot.kits>0):
				c.index=1 if a.sp>=9 else 5
				c.target=fallen[0].id
			elif not hurt.is_empty() and a.sp>=16:c.index=2
			elif a.sp<16 and snapshot.kits>0 and not hurt.is_empty():
				c.index=5
				hurt.sort_custom(func(x,y):return x.hp<y.hp)
				c.target=hurt[0].id
			elif a.sp<16:c.index=3
		elif id==1 and a.sp>=26:c.index=4
		elif id==1 and a.sp>=10:c.index=1
		elif id==0 and a.sp>=24:c.index=4
		elif id==0 and a.sp>=10:c.index=2
		elif id==0 and a.sp>=9:c.index=1
		elif id==2 and a.sp>=30 and a.bp>=1:c.index=6
		elif id==2 and a.sp>=12:c.index=2
		if kind==0 and Rules.skill(a,c).boostable and c.index<3:c.boost=mini(a.bp,3)
		draft[id]=c
	refresh()

func commit():
	if phase!="plan":return
	var out=Rules.new().resolve(snapshot,draft)
	if not out.errors.is_empty():
		message=out.errors[0]
		return
	result=out
	previous=draft.duplicate(true)
	play()

func play():
	skip_intro()
	moving=0.
	phase="play"
	app.ui.reset_focus()
	cursor=0
	paused=false
	wait=0.
	charge=snapshot.charge
	field=snapshot.field
	kit_count=snapshot.kits
	cancelled={}
	app.battle.units=snapshot.units.duplicate(true)
	app.ev={}
	banner="锁定指令"

func advance(dt):
	announce=maxf(0.,announce-dt)
	if moving>0.:
		moving=maxf(0.,moving-dt)
		for k in display_order:slot_x[k]=lerpf(slot_from.get(k,float(display_order.find(k))),float(display_order.find(k)),1.-smoothstep(0.,.23,moving))
	if phase!="play" or paused:return
	if app.stage.cinema!="":
		app.stage.cinema_time+=dt*app.speed
		if app.stage.cinema_time>=app.Dragon.CUES[app.stage.cinema]:app.stage.cinema=""
		return
	if not app.ev.is_empty():
		app.ev_time+=dt*app.speed
		app.progress=clampf(app.ev_time/app.ev_span,0.,1.)
		Strike.advance(app.ev,app.ev_time,app._launch,app._impact)
		if app.ev.has("audio_end"):app.sound.finish_combo(app.ev.time,app.ev.audio_end)
		if app.ev.landed==app.ev.track.size()-1:
			cancelled=app.ev.cancelled
			charge=app.ev.charge
			kit_count=app.ev.kits
		if app.progress<1.:return
		app.battle.units=app.ev.after
		cancelled=app.ev.cancelled
		charge=app.ev.charge
		field=app.ev.field
		kit_count=app.ev.kits
		if app.ev.has("phase_shift"):
			app.stage.previous_form=app.ev.before[4].phase
			app.start_cue("shift")
		elif app.ev.after[4].hp<=0:app.start_cue("defeat")
		app.ev={}
		return
	wait-=dt*app.speed
	if wait>0.:return
	if cursor>=result.events.size():
		finish()
		return
	var e=result.events[cursor].duplicate(true)
	cursor+=1
	banner=app.battle.units[e.actor].name+"   /   "+e.label
	if e.get("simple",false):
		app.battle.units=e.after
		charge=e.charge
		field=e.field
		cancelled=e.cancelled
		wait=.79
		app.sound.play("confirm",.55)
		return
	app.ev=e
	app.ev_time=0.
	app.progress=0.
	app.cut=0.
	app.ev_span=Strike.build(e)
	if e.has("dragon_move"):app.sound.dragon(e.dragon_move,app.speed)
	else:app._cast_audio()

func finish():
	if phase!="play":return
	if result.end_state.outcome=="":
		snapshot=Rules.next_round(result)
		result={}
		reset()
		return
	phase="finished"
	app.stage.cinema=""
	app.ev={}
	app.battle.units=result.end_state.units.duplicate(true)
	app.stage.shake=0.
	app.stage.blink=0.
	app.stage.zoom=1.
	app.stage.dark=1.
	app.stage.look=Vector2.ZERO
	paused=false
	app.sound.pause_scene(false)
	app.sound.cancel_scene()
	cancelled=result.cancelled
	charge=result.end_state.charge
	field=result.end_state.field
	kit_count=result.end_state.kits
	banner={"win":"挑战成功","lose":"队伍倒下"}[result.end_state.outcome]
	app.ui.reset_focus()

func choose(n):
	app.sound.play("ui_cancel" if n in [41,70,99] else ("ui_page" if n in [0,1,2,3] else "ui_confirm"))
	if n==99:
		app.sound.pause_scene(false)
		app.roster=original
		app.planner=null
		app.stage.cinema=""
		app.show_roster()
		return
	if phase=="play":
		if n==80:
			paused=not paused
			app.sound.pause_scene(paused)
		if n==81:app.speed=3-app.speed
		if n==82:finish()
		return
	if phase=="finished":return
	if n in [0,1,2,3]:
		if n in snapshot.order:
			switch_to(n)
		return
	if n in [40,41,42,43]:
		set_page({40:"skills",41:"main",42:"items",43:"exit"}[n])
		return
	if n==78:
		app.reduce_motion=not app.reduce_motion
		return
	if n==77:
		set_page("main")
		undo.append(draft.duplicate(true))
		draft={2:Rules.command(4)} if not snapshot.cast.is_empty() else {}
		refresh()
		return
	if n==70:
		if not undo.is_empty():
			draft=undo.pop_back()
			refresh()
		return
	if n==71:
		commit()
		return
	if n in [72,73,74,75]:
		suggest(n-72)
		return
	if n==76:
		undo.append(draft.duplicate(true))
		for id in previous:
			if id in snapshot.order and (id!=2 or snapshot.cast.is_empty()):draft[id]=previous[id].duplicate(true)
		refresh()
		return
	if focus==2 and not snapshot.cast.is_empty():
		message="月陨天幕已进入释放轮，无法改招"
		return
	if n==44:n=20+(draft.get(focus,Rules.command()).rush+1)%4
	if n not in range(10,32):return
	undo.append(draft.duplicate(true))
	var c=draft.get(focus,Rules.command())
	if n>=10 and n<20:
		if n in entries():row=entries().find(n)
		c.index=n-10
		c.boost=0
		c.bind=-1
		var v=Rules.skill(snapshot.units[focus],c).variant
		for k in [4,5]:
			var mode=snapshot.slots[k].intent.mode
			if mode in {"截剑式":["talon"],"精准瞄准":["breath"],"压制射击":["prepare","breath"],"抵消":Rules.MAGIC,"压制":Rules.MAGIC}.get(v,[]):
				c.bind=k
				break
	elif n in [20,21,22,23]:
		c.rush=n-20
		c.after=-1
	elif n==24:
		var options=[-1]+snapshot.order.slice(snapshot.order.find(focus)+1)
		c.after=options[(options.find(c.after)+1)%options.size()]
		c.rush=0
	elif n==25:c.boost=(c.boost+1)%4
	elif n==26:c.target=(c.target+1)%4
	elif n==27:c.bind=5 if c.bind==4 else 4
	elif n==28:c.condition=(c.condition+1)%3
	elif n==29:c.spell=3-c.spell
	elif n==30:c.fallback=not c.fallback
	elif n==31:c.strict=not c.strict
	draft[focus]=c
	refresh()

func input(ev):
	if announce>0.:
		if (ev is InputEventMouseButton or ev is InputEventKey) and ev.pressed:skip_intro()
		return
	if ev is InputEventMouseMotion:
		pointer=ev.position
		var a=app.ui.item_at(pointer)
		app.ui.hover=str(a)
		if not a.is_empty() and a[0]=="row":row=entries().find(a[1])
		Input.set_default_cursor_shape(Input.CURSOR_ARROW if a.is_empty() else Input.CURSOR_POINTING_HAND)
	if ev is InputEventMouseButton and ev.pressed:
		pointer=ev.position
		if ev.button_index==MOUSE_BUTTON_RIGHT and phase=="plan":
			choose(41 if page!="main" else 70)
			return
		if ev.button_index!=MOUSE_BUTTON_LEFT:return
		var a=app.ui.item_at(pointer)
		if not a.is_empty() and a[0] in ["plan","row","portrait"]:
			if a[0]=="portrait" and (phase!="plan" or a[1]>=4):return
			if a[0]=="row":row=entries().find(a[1])
			choose(a[1])
	if ev is InputEventKey and ev.pressed and not ev.echo:
		if phase=="plan":
			match ev.keycode:
				KEY_UP,KEY_DOWN:
					row=posmod(row+(1 if ev.keycode==KEY_DOWN else -1),entries().size())
					app.sound.play("ui_move")
					return
				KEY_ENTER,KEY_KP_ENTER:
					choose(entries()[row])
					return
				KEY_TAB,KEY_LEFT,KEY_RIGHT:
					var ids=[0,1,2,3].filter(func(i):return i in snapshot.order)
					choose(ids[posmod(ids.find(focus)+(-1 if ev.keycode==KEY_LEFT or ev.shift_pressed else 1),ids.size())])
					return
				KEY_ESCAPE:
					choose(41 if page!="main" else 43)
					return
				KEY_BACKSPACE:choose(70)
				KEY_1,KEY_2,KEY_3,KEY_4:choose(ev.keycode-KEY_1)
				KEY_A:choose(72)
		match ev.keycode:
			KEY_ESCAPE:choose(99)
			KEY_SPACE:choose({"plan":71,"play":80,"finished":99}[phase])
			KEY_S:
				if phase=="play":choose(82)
