extends "res://qa/winter_details.gd"
## Four in-engine camera tracks, then a live two-round F6 drill. The only
## battle inputs are the normal shortcut keys, BP and confirm. No stat edits.
var sequence=[]
var played=[]
var original={}
var first_hit=false
func track_shot(id,start,end,angle1,angle2,tilt1,tilt2,sec):
	var row=preload("res://qa/sculpture.gd").SUBJECTS[id]
	app.camera_mode=false
	shot(row[1],row[2].x,row[2].y,3,start,false)
	var aim=row[3]
	app.camera_mode=true
	app.photo_hint=.0
	var origin=app.eye_goal
	app.pan=aim-origin
	note("orbit "+row[0])
	for i in roundi(sec*rate):
		var t=i/float(roundi(sec*rate)-1)
		var ease=t*t*(3.-2.*t)
		app.zoom=lerpf(start,end,ease)
		app.yaw=lerpf(angle1,angle2,ease)
		app.bias_angle=lerpf(tilt1,tilt2,ease)
		app.fresh=true
		await tick()
	app.camera_mode=false
	app.pan=Vector3.ZERO;app.yaw=.0;app.bias_angle=.0

func choose(b):
	var c=b.battle
	var id=c.actor
	var round=c.round_no
	var page=0
	var index=6
	var bp=0
	match id:
		0:
			page=0 if round==1 else 1
			bp=2 if round==1 else 0
		1:
			page=0 if round==1 else 1
			index=1 if round==1 else 6
			bp=1 if round==1 else 0
		2:
			page=1
			index=0 if round==1 else 6
			bp=1 if round==1 else 0
		3:
			page=0 if round==1 else 1
			index=1
	await hold(.42 if played.is_empty() else .28)
	if c.units[id].style!=page:
		button(b,KEY_R)
		await hold(.395)
	var line=c.command_indices()
	var steps=line.find(index)
	for j in steps:
		button(b,KEY_DOWN)
		await hold(.096)
	for j in bp:
		button(b,KEY_E)
		await hold(.117)
	check(b.active_skill==index and b.boost==bp and c.units[id].style==page,"weapon and command")
	var move=c.skills()[index]
	await hold(.741 if played.is_empty() else .427)
	button(b,KEY_ENTER)
	if b.picking:
		await hold(.552 if played.is_empty() else .331)
		button(b,KEY_ENTER)
	if b.ev.is_empty():
		check(false,"ability not launched "+move.name)
		return false
	played.append(b.ev.name)
	note("R%d "%round+b.ev.name)
	if played.size()==1:first_hit=b.ev.hits[0].dual and b.ev.hits[0].found.size()==2
	return true

func run():
	Engine.max_fps=0
	host=app.get_parent();begun=Time.get_ticks_msec()
	app.clock=7.216;app.story=app.Night.new()
	check(app.save_file!=app.SAVE,"isolated progress")
	await track_shot(0,.465,.391,.241,-.079,.045,-.01,3.276)
	if probe:await end_reel();return
	await track_shot(1,.638,.502,-.256,.239,.117,-.024,4.339)
	await track_shot(2,.369,.337,.264,-.188,.113,.017,3.227)
	await track_shot(3,.361,.438,-.251,.231,.068,.186,4.191)
	app.zoom=.766
	app.fresh=true
	app.redraw(.0)
	app.interface.show()
	press(KEY_F6);await hold(.36)
	press(KEY_UP);await hold(.46)
	press(KEY_TAB);await hold(1.148)
	check(app.panel=="practice" and app.practice_row==8 and app.trial_arts,"trial via F6")
	original=app.book.d.duplicate(true)
	press(KEY_ENTER)
	if not await change(true):await end_reel();return
	var b=host.encounter
	check(b.in_drill() and b.battle.living(false)==[4] and b.speed==1 and b.stage.plate_name=="snowtrail" and b.stage.wild_model.visible,"1x on snowy battle stage")
	entered.append("dragon")
	var start=frames
	var prior={}
	while frames-start<rate*62:
		await tick()
		if b.mode!="fight":break
		if b._can_order():
			if b.battle.round_no>=3:break
			if not await choose(b):break
		if not b.ev.is_empty() and not is_same(prior,b.ev):
			prior=b.ev
			if prior.has("dragon_move"):note("dragon "+prior.name)
			if prior.hits.any(func(h):return h.broken):note("break")
	total_breaks=b.battle.stats.breaks
	check(first_hit and total_breaks>0,"dual hit and shield impact")
	check(app.book.d==original and played.size()==8,"eight skills, no save changes")
	check("燎原双刃" in played and "霜落断岳" in played and "弧光连射" in played and "雷光齐射" in played and "夜缝" in played and "生命回路" in played and "杖击" in played,"both loadouts")
	print("ARMORY REEL ",played)
	await hold(1.113)
	await end_reel()
