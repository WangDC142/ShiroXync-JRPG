extends Node
## Isolated runtime checks for authored run frames, multi-target strikes and breaks.
var app
var f
var out=""
var errors=0
var checks=0
var fast=false
const Motion=preload("res://scripts/hero_motion.gd")
const CONTACTS={
	"瞬斩":[2,4,5,4],"交叉刃":[2,4],"回风刃":[5,4],"破晓三式":[2,4,5],"苍蓝守界":[4,2,5],
	"脉冲弹":[3,5,4,2],"弧光连射":[5,3,4],"穿云五连":[5,3,2,4,5],"磁暴连锁":[3,5],"霓虹乱流":[1,5,3,2,1],
	"星屑":[3,5,"a",0],"月相回旋":["r",3],"月陨天幕":[3,0],"坠星":[2,"a",0],"银海潮汐":[3,"r"],
	"电流针":[0,"r","a",5]
}
func _ready():call_deferred("run")
func verify(success,msg):
	checks+=1
	if not success:
		errors+=1
		printerr("MOTION FAILED ",msg)
func snap(label):
	if fast:return
	app.ui.queue_redraw()
	await get_tree().process_frame
	await get_tree().process_frame
	RenderingServer.force_draw(false)
	var im=get_viewport().get_texture().get_image()
	verify(im.save_png(out.path_join(label+".png"))==OK,label)
func step_until(when):
	var left=when-app.ev_time
	while left>.000001 and not app.ev.is_empty():
		var s=minf(.016666667,left/app.speed)
		app._process(s)
		left-=s*app.speed
func battle(who,skill,speed,shield,name,targets=1,boost=0,lesson=-1):
	app.enter_battle(0,false,true)
	app.intro=0.
	app.speed=speed
	app.battle.actor=who
	app.battle.order.erase(who)
	app.battle.order.push_front(who)
	app.battle.units[who].sync=100
	app.battle.units[who].bp=4
	if lesson>=0:app.battle.units[who].custom=f.Records.ABILITIES[who][lesson].duplicate(true)
	for j in 3:
		var u=app.battle.units[j+4]
		u.hp=8000 if j<targets else 0
		u.max_hp=8000
		u.weak=app.battle.ELEMENTS.duplicate()
		u.shield=shield
		u.max_shield=shield
	for i in 26:app._process(.016)
	var pred=app.battle.forecast(skill,4,boost)
	app.execute(skill,4,boost)
	var e=app.ev
	verify(not e.is_empty(),"event "+name)
	if e.is_empty():return
	verify(e.track.size()==pred[4].hits,"segment count")
	var hp=8000
	var n=0
	var last=""
	for b in e.track:
		step_until(app.cut+b.at-.144)
		verify(e.shown[4].hp==hp,"following strike prematurely changed HP")
		var prep=Motion.key_at(Motion.KEYS[e.name],b.base-.144)[0]
		verify(app.stage.poses[who]==Motion.pose_name(who,prep,e.burst,e.sheet),"wind-up "+name+" "+str(b.idx)+" "+app.stage.poses[who])
		if n==0 and name in ["double","burst"]:await snap(name+"_wind")
		step_until(app.cut+b.at+.009)
		verify(e.landed==n and e.launches==n+1,"one launch per strike")
		var cur=app.stage.poses[who]
		var expected_pose=Motion.pose_name(who,CONTACTS[e.name][b.cue],e.burst,e.sheet)
		verify(cur!=last and cur==expected_pose,"contact pose "+e.name+" "+cur+" expected "+expected_pose)
		last=cur
		var layers=(n+1)*e.tags.size()
		verify(e.shown[4].shield==maxi(0,shield-layers),"visible shield "+name)
		verify(e.shown[4].hp<hp,"visible hp decreases")
		verify(e.break_sounds==int(layers>=shield),"break should only sound once per group")
		verify(e.break_count==int(layers>=shield)*targets,"each enemy shatters once")
		hp=e.shown[4].hp
		verify(b.hits.size()==targets,"target count")
		for h in b.hits:
			verify(h.hp==e.shown[h.id].hp and h.shield==e.shown[h.id].shield,"hit snapshot")
		if name in ["double","burst","moon"]:await snap(name+"_"+str(n))
		if b.crack:
			step_until(app.cut+b.at+.168)
			if name in ["double","burst","moon"]:await snap(name+"_crack")
		n+=1
	verify(8000-hp==pred[4].total,"totals match forecast")
	app._advance_frame(5.)
	verify(app.ev.is_empty(),"finishes cleanly")
	print("ACTION ",name," beats=",n," damage=",8000-hp," breaks=",e.break_count," sounds=",e.break_sounds)
func safe_composition():
	var least=9999.
	var when=""
	var total=0
	for arena in [0,1,2]:
		for actor in [0,1,2]:
			for shield in [1,2,3]:
				app.enter_battle(arena,false,true)
				app.skip_entry()
				app.intro=0.;app.speed=1
				app.battle.actor=actor
				app.battle.order.erase(actor)
				app.battle.order.push_front(actor)
				app.battle.units[actor].sync=100
				var target=app.battle.units[4]
				target.shield=shield
				target.weak=app.battle.ELEMENTS.duplicate()
				for t in 19:app._process(1./60.)
				app.execute(4,4)
				var evt=app.ev
				var count=0
				while not app.ev.is_empty() and count<320:
					app._process(1./60.)
					count+=1
					for i in 7:
						var stage=app.stage
						if not stage.actors[i][0].visible:continue
						var frame=stage.textures[stage.poses[i]].get_size()
						var radius=stage.heights[i]*.5*(frame.x/frame.y+(.053 if evt.shown[i].broken else 0.))
						var edge=minf(stage.locs[i].x,1600.-stage.locs[i].x)-radius
						total+=1
						if edge<least:
							least=edge
							when=str([arena,actor,shield,count,i])
					if arena==2 and actor==1 and shield==3 and count==144:await snap("dragon_burst")
				verify(count<320,"composition event completion")
	verify(least>=6.,"camera clipped actors "+str(least)+" "+when)
	print("COMPOSITION bounds=",total," minimum horizontal margin=",least," at ",when)

func run():
	f=app.field
	app.set_process(false);app.set_process_input(false)
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--out="):out=arg.substr(6)
	fast=DisplayServer.get_name()=="headless" or "--logic" in OS.get_cmdline_user_args()
	if out=="":out=ProjectSettings.globalize_path("user://motion")
	DirAccess.make_dir_recursive_absolute(out)
	await battle(0,1,1,2,"double")
	await battle(1,4,1,3,"burst")
	await battle(2,1,1,2,"moon",3)
	await battle(3,0,2,3,"needle",1,3)
	await battle(0,4,2,3,"guard",3)
	await battle(1,1,2,8,"arc")
	for hero in 3:
		for variant in 2:
			var move=f.Records.ABILITIES[hero][variant]
			await battle(hero,1,1+variant,2,move[0],3 if move[2]=="enemies" else 1,0,variant)
	await battle(2,4,1,1,"moonfall",3)
	for hero in 4:await battle(hero,0,1,2,"boost"+str(hero),1,3)
	app.enter_battle(0,false,true)
	app.battle.units[4].hp=1
	app.battle.actor=0;app.battle.order=[0,1,2,3,4,5,6]
	app.execute(1,4,0)
	verify(app.ev.track.size()==1,"stop on kill")
	app._advance_frame(5.)
	app.enter_battle(2,false,true)
	app.skip_entry()
	app.battle.actor=1;app.battle.order=[1,2,3,4,0]
	app.battle.units[1].sync=100
	app.battle.units[4].shield=2
	app.execute(4,4,0)
	var saved=app.ev
	app._advance_frame(5.)
	verify(saved.launches==5 and saved.landed==4 and saved.break_sounds==1,"oversized dt")
	await safe_composition()
	f.start(true)
	f.travel(1,Vector2(430,626),false)
	f.test_run=true;f.busy=0.;f.spawn_time=0.
	f.simulated=Vector2.RIGHT
	var keys=[{},{},{},{}]
	for j in 126:
		app._process(1./60.)
		for i in 4:
			var key=f.scene.party[i].key
			if j>21:keys[i][key]=true
		if j in [39,47,53,72,104]:await snap("running_"+str(j))
	for i in 4:verify(keys[i].size()==6,"all distinct run poses "+str(keys[i]))
	f.test_run=false;app._process(.0167)
	for u in f.scene.party:verify(not u.key.contains("_run"),"walk changes immediately")
	f.change_leader(1);f.activate_talent();app._process(.0167)
	for u in f.scene.party:verify(u.key.contains("_run"),"dash triggers independent cycle")
	f.simulated=Vector2.ZERO;app._process(.0167)
	for u in f.scene.party:verify(not u.key.contains("_run"),"stop returns to idle")
	f.test_run=true;f.simulated=Vector2.RIGHT
	app._process(.0167);f.open_panel("gear");app._process(.0167)
	for u in f.scene.party:verify(not u.key.contains("_run"),"menu stops feet")
	for spec in [[1,Vector2(1297,626),Vector2.LEFT,1],[7,Vector2(793,918),Vector2.UP,3],[7,Vector2(793,344),Vector2.DOWN,0]]:
		f.travel(spec[0],spec[1],false)
		f.change_leader(0)
		f.test_run=true;f.busy=0.;f.spawn_time=0.
		f.simulated=spec[2]
		var found=[{},{},{},{}]
		var row=[0,1,1,2][spec[3]]
		for j in 127:
			app._process(1./60.)
			if j<=60:continue
			for i in 4:
				var ob=f.scene.party[i]
				var expected="hero%d_run"%i
				if ob.key.begins_with(expected):
					var n=int(ob.key.trim_prefix(expected))
					if n>=row*6 and n<row*6+6:found[i][n]=true
				verify(ob.mirror_x==(spec[3]==2),"flip dir="+str(spec[3])+" hero="+str(i))
			if j==101:await snap("direction_"+str(spec[3]))
		print("RUN direction=",spec[3]," end=",f.book.d.pos," frame counts ",found.map(func(v):return v.size()))
		for i in 4:verify(found[i].size()==6,"row "+str(row)+" six frames hero "+str(i))
		f.simulated=Vector2.ZERO;app._process(1./60.)
		for ob in f.scene.party:verify(not ob.key.contains("_run"),"halt "+str(spec[3]))
	print("MOTION QA DONE checks=",checks," errors=",errors," horizontal poses=",keys.map(func(v):return v.size()))
	app.sound.stop_all()
	for i in 10:await get_tree().process_frame
	get_tree().quit(int(errors>0))
