extends "res://qa/trailqa.gd"
## Choreography bench inside the actual F6 snowtrail practice scene. These
## fixtures do not write the field book. dragon_play tests normal play separately.
const HM=preload("res://scripts/hero_motion.gd")
const Learn=preload("res://scripts/rpg/records.gd")
const SHOTS=[
	[.23,.393,.658,.824,1.21,1.435,1.752,2.057,2.205,2.359,2.584,2.841],
	[.32,.548,.717,.906,1.238,1.538,1.844,2.099,2.279,2.41,2.54,2.756],
	[.27,.536,.796,1.02,1.244,1.487,1.76,1.98,2.254,2.441,2.609,2.887],
	[.24,.536,.797,1.044,1.332,1.527,1.702,1.886,2.023,2.237,2.51,2.809]]
var b
var only=[]
var samples={}
var signatures={}
var inspected=0
var min_edge=5000.
var smallest=""
var invalid=""
var tested=0

func fixture(actor,idx,form,sync,shield,dmg=false):
	b.battle.start(2)
	b.ev={};b.stage.cinema="";b.stage.cinema_time=.0
	b.auto_play=false;b.mode="fight";b.intro=.0
	var c=b.battle
	c.order.erase(actor);c.order.push_front(actor)
	c.actor=actor
	var d=c.units[4]
	d.phase=form;d.weak=c.Dragon.WEAK[form-1].duplicate()
	d.hp=[14000,9400,4550][form-1];d.shield=shield
	c._plan(d)
	var skill=[0,1,2,1,1,4,3,5,0,1,2,6,6][idx]
	var u=c.units[actor]
	u.sync=100;u.bp=3
	u.learned=[4,5]
	if idx in [8,9,10,12]:c.stance(1)
	if sync:u.burst=2
	if idx==3 or idx==4:u.custom=Learn.ABILITIES[actor][idx-3].duplicate(true)
	if dmg:
		d.hp=1
		d.shield=1
	var item=c.skills()[skill]
	var target=4
	if item.scope in ["allies","ally","self"]:
		target=actor if item.scope=="self" else 0
		if item.element=="治疗":
			for i in 4:
				c.units[i].hp=85
				if i!=actor or idx==5:c.units[i].sp=13
			if item.revive and actor!=0:c.units[0].hp=0
	b.open_turn()
	b.stage.slots.clear()
	for i in 31:b._process(1./60.)
	b.execute(skill,target,3 if idx in [0,8] else 0)
	return b.ev

func inspect_actor(id,name):
	var st=b.stage
	var code=st.poses[id]
	var h=st.height_at(id)
	var sz=st.textures[code].get_size()
	var p=st.at(id)
	var w=h*sz.x/sz.y
	var edge=minf(minf(p.x-w*.5,1600.-p.x-w*.5),minf(p.y-h,900.-p.y))
	if edge<min_edge:min_edge=edge;smallest=name+" "+code+" @ "+str(b.ev.time)
	if edge<0 and invalid=="":invalid=name+" clipped "+str(id)+" "+code+" @ "+str(b.ev.time)
	if id==b.ev.actor and not samples.has(code):samples[code]=1
	inspected+=1

func act(actor,idx,sync,form,scars=12,lethal=false):
	var name="h%d_%d"%[actor,idx]+("_b" if sync else "")
	if lethal:name+="_short"
	if not only.is_empty() and name not in only:return
	var e=fixture(actor,idx,form,sync,scars,lethal)
	check(not e.is_empty(),"loaded "+name)
	if e.is_empty():return
	var marks=[]
	if idx==5:marks=SHOTS[actor]
	else:
		for beat in e.track:
			marks.append(lerpf(beat.start,beat.at,.625))
			marks.append(beat.at+.061)
		marks.append(e.track[-1].at+.263)
	var cols=[]
	var shot=0
	var last=""
	var froze=false
	for frame in 390:
		if b.ev.is_empty():break
		b._process(1./60.)
		if b.ev.is_empty():break
		if b.ev_time<b.cut:continue
		for i in 5:inspect_actor(i,name)
		var pose=b.stage.poses[actor]
		if pose!=last:cols.append(pose);last=pose
		if e.time>.48 and not froze and idx==5:
			var previous=e.time
			var at=b.stage.at(actor)
			b.push_overlay("pause")
			if not b.sound.logic_only:
				var voice=b.sound.scene_voice
				var path=b.sound.ARIAS[actor]
				check(b.sound.scene_key==path and voice.stream_paused,"paused score "+name)
				b.sound.scene_rate(3-b.speed)
				check(voice.stream==b.sound.scene_clips[path][2-b.speed] and voice.stream_paused,"paused rate change "+name)
				b.sound.scene_rate(b.speed)
			for n in 6:b._process(.04)
			check(e.time==previous and at.is_equal_approx(b.stage.at(actor)),"freeze "+name)
			b.pop_overlay()
			if not b.sound.logic_only:check(not b.sound.scene_voice.stream_paused,"score resumed "+name)
			froze=true
		if graphic and shot<marks.size() and e.time>=marks[shot]:
			await capture(name+"_"+str(shot));shot+=1
		if "--render-all" in args:await get_tree().process_frame
	check(e.launches==e.track.size() and e.landed==e.frames.size()-1 and b.ev.is_empty(),"unique markers "+name)
	check(e.track.size()==e.frames.size() and (not lethal or e.frames.size()==1),"no ghost beat "+name)
	if lethal:check(e.track[0].cue==HM.SCORE[e.name][0].size()-1,"abbreviated finale "+name)
	if not lethal and idx not in [6,7]:
		var sig=",".join(cols)
		check(not signatures.has(sig) and cols.size()>=4,"different pose chain "+e.name+" "+sig)
		signatures[sig]=name
	tested+=1

func run():
	for arg in args:
		if arg.begins_with("--only="):only=Array(arg.substr(7).split(","))
	if "--logic" in args:graphic=false
	app.startup=.0;app.entrance=.0;app.interface.show()
	app.load_district(3,app.START[3],2)
	app.panel="practice";app.practice_row=8;app.begin_drill()
	if not await settled(true):finish();return
	b=host.encounter
	check(app.save_file!=app.SAVE and b.stage.plate_name=="snowtrail" and b.stage.wild_model!=null and b.in_drill(),"isolated snowtrail")
	b.skip_entry()
	b.speed=2 if "--fast" in args else 1
	b.reduce_motion="--gentle" in args;b._apply_settings()
	var book=app.book.d.duplicate(true)
	for hero in 4:
		for idx in [5,0,1,2,3,4,6,7,8,9,10,11,12]:
			await act(hero,idx,false,[2,3,1,3][hero] if idx==5 else hero%3+1)
			if idx<5 or idx>=8:await act(hero,idx,true,(hero+idx)%3+1,2)
		if hero<3:await act(hero,5,false,3,1,true)
	if only.is_empty():
		var missing=[]
		# Every new equipped cel must be reached by an actual normal or
		# Overdrive attack, independent of the legacy pose viewer.
		for group in ["twin","heavy","sidearm","volley","staff","dagger"]:
			for i in 12:
				var label="%s_%02d"%[group,i]
				if label not in samples:missing.append(label)
		check(missing.is_empty(),"all 72 weapon poses animated "+str(missing))
		missing.clear()
		# Keep the previous 48 illustrations playable in the gallery.
		for actor in 8:
			for i in 6:
				var key="p%d_%d"%[actor,i]
				var id=actor%4
				b.stage.archive_actor=id
				b.stage.archive_pose=5+i
				b.battle.units[id].burst=2 if actor>=4 else 0
				b.battle.units[id].hp=99
				b.stage.frame(.0,b.battle.units,-1,[],{},.0,"display",true)
				if b.stage.poses[id]!=key:missing.append(key)
			for k in range(HM.GALLERY.size(),HM.titles(actor%4).size()):
				b.stage.archive_pose=k
				b.stage.frame(.0,b.battle.units,-1,[],{},.0,"display",true)
				var col=k-HM.GALLERY.size()
				var page=HM.COLLECTION[actor%4][floori(col/6.)]
				check(b.stage.poses[actor%4]==HM.pose_name(actor%4,col%6,actor>=4,page),"gallery "+page+" "+str(k))
		b.stage.archive_actor=-1
		check(missing.is_empty(),"all 48 gallery cels played "+str(missing))
		check(tested==95,"full command battery")
	if not b.sound.logic_only:
		b.sound.mute()
		check(not b.sound.scene_voice.playing and b.sound.note_players.all(func(p):return not p.playing),"mute stops all character audio")
		b.sound.mute()
	check(book==app.book.d,"no rewards or save changes")
	check(invalid=="" and min_edge>3.,"composition "+invalid)
	print("ENCORE QA moves=",tested," frames=",inspected," unique=",signatures.size()," edge=",min_edge," ",smallest)
	finish()
