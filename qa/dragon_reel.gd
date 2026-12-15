extends "res://qa/winter_details.gd"
## Uncut 1x capture. Every choice is entered through the same keyboard and
## preview path as manual play. No edits to HP, party, speed or initiative.
var actions=0
var bursts={}
var seen_moves={}
var shifts=0

func choose(b):
	var a=b.battle
	var original_page=a.units[a.actor].style
	var plan=a.recommend(true)
	var desired_page=a.units[a.actor].style
	a.stance(original_page)
	var skill=plan[0]
	var who=plan[1]
	var points=plan[2]
	var first_turn=actions==0
	var single=a.skills(desired_page)[skill].scope in ["enemy","ally"]
	var start=frames
	var span=1.286+float((actions*7)%6)*.045+(.11 if skill==4 else .0)
	if first_turn:span+=.827
	if a.units[4].mode in ["midnight","thunder"] and not a.units[4].broken:span+=.162
	await hold(.294+(.536 if first_turn else .0))
	if desired_page!=original_page:
		button(b,KEY_R)
		await hold(.174)
	var line=a.command_indices()
	var delta=posmod(line.find(skill)-line.find(b.active_skill),line.size())
	for j in mini(delta,line.size()-delta):
		button(b,KEY_DOWN if delta<=line.size()-delta else KEY_UP)
		await hold(.128)
	for j in points:
		button(b,KEY_E)
		await hold(.146)
	check(b.active_skill==skill and b.boost==points and a.units[a.actor].style==desired_page,"menu choice")
	if single:
		await hold(.209)
		button(b,KEY_ENTER)
		check(b.picking,"target preview")
		for j in 4:
			if b.selected_id==who:break
			button(b,KEY_RIGHT);await hold(.127)
		check(b.selected_id==who,"target")
	await hold(maxf(.421,span-(frames-start)/float(rate)))
	button(b,KEY_ENTER)
	if b.ev.is_empty():
		check(false,"executed choice")
		return false
	if not b.ev.burst:note("skill "+b.ev.name)
	if b.ev.burst:
		bursts[b.ev.actor]=true
		note("burst "+b.ev.name)
	if b.ev.hits.any(func(h):return h.broken):note("break R"+str(b.ev.round))
	actions+=1
	return true

func run():
	Engine.max_fps=0
	host=app.get_parent();begun=Time.get_ticks_msec()
	app.clock=7.21;app.story=app.Night.new()
	check(app.save_file!=app.SAVE,"isolated progress")
	shot(3,-4.197,-9.237,2,.726,false)
	app.entrance=.52
	await hold(.37)
	await move_for(.878,Vector2.RIGHT)
	await look(4.031,.199,.061,.795)
	await hold(.483)
	if probe:await end_reel();return
	app.interface.show()
	press(KEY_F6);await hold(.521)
	press(KEY_UP);await hold(1.061)
	check(app.panel=="practice" and app.drill_info(app.practice_row).wave==["dragon"],"solo drill")
	press(KEY_ENTER)
	if not await change(true):await end_reel();return
	var b=host.encounter
	var a=b.battle
	check(b.in_drill() and a.living(false)==[4] and b.speed==1 and not b.auto_play,"fresh standard party at 1x")
	var start=frames
	entered.append("dragon")
	var cue=""
	var previous={}
	check(b.stage.plate_name=="snowtrail" and b.stage.wild_model!=null,"snowtrail stage only")
	note("arrival")
	while frames-start<rate*240 and b.mode=="fight":
		await tick()
		if b.stage.cinema!=cue:
			cue=b.stage.cinema
			if cue=="shift":
				shifts+=1
				note("phase "+str(a.units[4].phase))
			elif cue=="defeat":note("dissolve")
		if not b.ev.is_empty() and not is_same(previous,b.ev):
			previous=b.ev
			if previous.has("dragon_move"):
				seen_moves[previous.dragon_move]=true
				note("attack "+previous.name)
		if b._can_order() and not await choose(b):break
	total_breaks=a.stats.breaks
	check(b.mode=="result" and a.result=="win","clear")
	check(seen_moves.size()==6 and bursts.size()==4 and shifts==2,"all attack and portrait cues")
	note("result")
	print("DUEL REEL seconds=",snappedf((frames-start)/float(rate),.001)," rounds=",a.round_no," actions=",actions," moves=",seen_moves.keys()," bursts=",bursts.keys()," breaks=",total_breaks)
	await hold(3.18)
	await end_reel()
