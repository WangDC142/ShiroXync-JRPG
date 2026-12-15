extends "res://qa/trailqa.gd"
## Run through the same F6 entrance, commands, result and retry as a player.
var b
var seen={}
var rendered={}
var only=[]
var observed=0
var bad_frame=""
const MARKS={
	"entry":[.8,1.32,1.79,2.12,2.79,3.53,4.3],
	"talon":[.37,.83,1.04,1.19,1.62,1.96,2.43],
	"breath":[.66,1.23,1.48,1.78,2.15,2.49],
	"prism":[.76,1.06,1.41,1.72,2.26],
	"thunder":[1.2,1.73,1.94,2.15,2.43],
	"quake":[.87,1.18,1.48,1.86,2.32],
	"midnight":[.91,1.66,2.03,2.43,3.16,3.48,3.98],
	"shift_2":[.79,.34,.52,1.15],"shift_3":[.79,.34,.52,1.15],"defeat":[.36,.97,1.47]
}
func tap(actor,key):
	var press=InputEventKey.new();press.keycode=key;press.pressed=true;actor._input(press)
	press.pressed=false;actor._input(press)
func photo_once(label):
	if rendered.has(label) or not graphic or not only.is_empty() and label not in only:return
	rendered[label]=true
	await capture(label)
func inspect_clip(tag,t):
	if not graphic:return
	for i in MARKS[tag].size():
		if t>=MARKS[tag][i] and t<MARKS[tag][i]+.08:await photo_once(tag+str(i))
func inspect_body():
	if b.mode!="fight" or b.stage.cinema!="" or b.stage.inspection_zoom!=1.:return
	var unit=b.battle.units[4] if b.ev.is_empty() else b.ev.shown[4]
	if unit.hp<=0 or not b.stage.actors[4][0].visible:return
	observed+=1
	var pose=b.stage.poses[4]
	var expected=unit.phase if b.ev.is_empty() or not b.ev.has("phase_shift") else b.ev.before[4].phase
	if not pose.begins_with(b.stage.Wyrm.FORM[expected-1]) or (expected==1 and pose.length()>6 and pose[6]!="_"):
		bad_frame="wrong form "+pose+" expected "+str(expected)
	if unit.broken!=(pose==b.stage.Wyrm.cel(expected,"dragon_hurt")):
		bad_frame="pose "+pose+" broken "+str(unit.broken)+" at "+str(b.play_time)
	var at=b.stage.at(4);var h=b.stage.height_at(4)
	var tex=b.stage.textures[pose];var r=tex.get_width()*.5*h/tex.get_height()
	if at.x-r<.0 or at.x+r>1600. or at.y-h<.0 or at.y>900.:
		if bad_frame=="":bad_frame="clipped "+pose+" "+str([at,r,h,b.play_time])
func run():
	for a in args:
		if a.begins_with("--only="):only=Array(a.substr(7).split(","))
	app.startup=.0;app.entrance=.0;app.interface.show()
	app.load_district(3,app.START[3],2)
	var snapshot=app.book.d.duplicate(true)
	tap(app,KEY_F6);tap(app,KEY_UP)
	frames(22)
	check(app.panel=="practice" and app.practice_row==8 and app.drill_info(8).wave==["dragon"],"solo drill from F6")
	await photo_once("roster")
	tap(app,KEY_ENTER)
	if not await settled(true):finish();return
	b=host.encounter
	check(b.in_drill() and b.battle.living(false)==[4],"one live combatant")
	check(b.stage.cinema=="entry" and not b._can_order(),"entry suspends commands")
	b.speed=2 if "--fast" in args else 1
	b.reduce_motion="--gentle" in args;b._apply_settings()
	b._process(.03)
	tap(b,KEY_P)
	var before=b.stage.cinema_time
	for k in 30:b._process(.05)
	check(b.stage.cinema_time==before,"pause freezes the opening")
	tap(b,KEY_ESCAPE)
	var prior={}
	var span=.0
	var last_phase=1
	var shifts=0
	var interrupts=0
	var actions=0
	var hit_frames=0
	var first=true
	var woken=false
	var ko=false
	var clock=.0
	var rate=60. if "--dense" in args else 30.
	for i in 24000:
		var dt=1./rate
		b._process(dt)
		clock+=dt
		if b.mode=="result":break
		inspect_body()
		if b.stage.cinema!="":
			var name=b.stage.cinema
			if name=="shift":
				var form=b.stage.previous_form if b.stage.cinema_time<b.stage.Wyrm.MOLT else b.battle.units[4].phase
				if b.stage.dragon_form!=form:bad_frame="shift on wrong beat"
				if b.battle.units[4].broken and b.stage.poses[4]!=b.stage.Wyrm.cel(form,"dragon_hurt"):bad_frame="shift broke collapse"
				name+="_"+str(b.battle.units[4].phase)
				if last_phase!=b.battle.units[4].phase:shifts+=1;last_phase=b.battle.units[4].phase
			if name=="defeat":ko=true
			await inspect_clip(name,b.stage.cinema_time)
			continue
		if b.ev.is_empty() and b.battle.actor<4:
			if b.battle.units[4].broken:await photo_once("stun")
			elif b.battle.units[4].mode in ["thunder","midnight"]:await photo_once("warn_"+b.battle.units[4].mode)
			if span<.44:
				span+=dt*b.speed
				continue
			if first:
				await photo_once("orders");first=false
				tap(b,KEY_F1);tap(b,KEY_UP)
				check(b.overlay=="guide" and b.menu==4,"dragon tactics in guide")
				await photo_once("guide")
				tap(b,KEY_ESCAPE)
			var plan=b.battle.recommend(true)
			b._set_skill(plan[0])
			b.selected_id=plan[1]
			for k in plan[2]:b._boost(1)
			b.confirm()
			if b.picking:
				await photo_once("select")
				b.confirm()
			check(not b.ev.is_empty(),"hero action "+str(actions))
			actions+=1;span=.0
		if not b.ev.is_empty():
			var e=b.ev
			if not is_same(e,prior):
				if not prior.is_empty():check(prior.launches==prior.track.size() and prior.landed==prior.track.size()-1,"complete prior event "+prior.name)
				if e.has("interrupted"):interrupts+=1
				prior=e
			if e.has("dragon_move"):
				seen[e.dragon_move]=true
				await inspect_clip(e.dragon_move,e.time)
				if e.dragon_move=="prism" and not woken and e.time>.81:
					var old=e.time
					b.push_overlay("pause")
					for k in 12:b._process(.05)
					b.pop_overlay()
					check(e.time==old,"pause mid-flight");woken=true
				for beat in e.track:
					if e.time>=beat.at and e.time<beat.at+.021:check(beat.landed and e.shown[beat.hits[0].id].hp==e.frames[e.landed][beat.hits[0].id].hp,"timed HP")
			else:
				if e.burst and b.ev_time>.5 and b.ev_time<.59:await photo_once("burst"+str(e.actor))
				if e.last_hit.has(4):
					var age=e.time-e.last_hit[4][0]
					if not e.shown[4].broken and age<.14:
						hit_frames+=1
						if age>.043:await photo_once("flinch")
						if b.stage.poses[4]!=b.stage.Wyrm.cel(e.before[4].phase,"dragon_flinch"):bad_frame="missing recoil"
					if e.last_hit[4][1].broken and age>.132 and age<.22:await photo_once("crack")
	check(b.mode=="result" and b.battle.result=="win" and ko,"victory after collapse")
	check(bad_frame=="" and observed>900 and hit_frames>5,"no false knockdowns and full sprite in frame "+str(observed)+" "+bad_frame)
	check(shifts==2 and woken,"both phase changes")
	check(seen.size()==6,"all six moves "+str(seen.keys()))
	check(app.book.d==snapshot,"no drill rewards or overwritten progress")
	print("DUEL METRICS rounds=",b.battle.round_no," partyActions=",actions," roundsWithBoss=",b.battle.units[4].age," breaks=",b.battle.stats.breaks," shift=",shifts," interruptions=",interrupts," poses=",observed," commands@1.6=",clock*b.speed+actions*1.16)
	for j in 45:b._process(1./60.)
	await photo_once("victory")
	if b.mode=="result":
		var discovered=b.battle.notebook.duplicate(true)
		tap(b,KEY_RIGHT);tap(b,KEY_ENTER)
		check(discovered.size()>=3 and b.battle.notebook==discovered and b.battle.units[4].tried==discovered.get("dragon_1",[]),"retry keeps discoveries across phases")
		check(b.stage.cinema=="entry" and b.battle.units[4].phase==1,"retry restarts intro and phase")
		tap(b,KEY_ENTER);b._process(.02)
		check(b.stage.cinema=="" and b.ev.is_empty() and b.battle.stats.actions==0,"skip entry has no free attack")
		tap(b,KEY_ESCAPE);tap(b,KEY_UP);tap(b,KEY_ENTER);tap(b,KEY_RIGHT);tap(b,KEY_ENTER)
		if await settled(false):check(app.panel=="practice" and app.book.d==snapshot,"leave to unmodified roster")
	print("DRAGON QA COMPLETE")
	finish()
