extends "res://tests/optics.gd"
## Checks real idle animation with the live pose, turn, burst, field and camera code.
## Only after each normal update do we hide the scenery and the other cards.
const CLOCK_STEP=.163
var normal=0
var frozen=0
var stable=0
var movement=0
var size_records={}
var animated_switches=0

# A fluttering wing is an authored change. Cache each exposed drawing by key
# and require byte equality on every return to it, including after a full loop.
func _same_cel(tag,frame,key):
	if frame==0:size_records.clear()
	var first=not size_records.has(key)
	if not first:
		original=size_records[key][0]
		audit_origin=size_records[key][1]
	var ok=await compare(tag+"_"+key,0 if first else frame)
	if ok and first:size_records[key]=[original,audit_origin]
	return ok
func _report(label,stationary,before,changes,diff):
	var moved=complete-before
	var valid=changes==size_changes and non_identical==diff
	check(valid,"pixels drifted inside "+label)
	if stationary:
		check(size_records.size()<=1,"still option changed the cel "+label)
		check(moved==0,"the still option moved "+label)
		frozen+=1
	else:
		check(moved>0,"inactive idle motion "+label)
		if size_records.size()>1:animated_switches+=1
		if label in ["beast_mantis","beast_jelly","beast_gargoyle"]:check(size_records.size()>=2,"idle cel did not animate "+label)
		normal+=1
		movement+=moved
	if valid:stable+=1
	print("IDLE ",label," static=",stationary," moved=",moved," identical=",valid)
func _stage_clip(s,index,tag,stationary=false,home=false):
	s.still_idle=stationary
	var lead=index if index<4 else 0
	var mode="title" if home else "fight"
	var units=app.battle.units
	for i in 21:s.frame(.058,units,lead,[4],{},0.,mode,false)
	for layer in s.room:layer.hide()
	var before=complete
	var changes=size_changes
	var diff=non_identical
	for i in (7 if stationary else (43 if tag=="beast_mantis" else 21)):
		s.frame(CLOCK_STEP,units,lead,[4],{},0.,mode,false)
		for j in s.actors.size():
			for k in 3:
				if j!=index or k!=0:s.actors[j][k].hide()
		if not await _same_cel(tag,i,s.poses[index]):break
	_report(tag,stationary,before,changes,diff)
func _field_clip(f,area,id,stationary=false):
	var a=f.Atlas
	var start=a.locate(area,id)
	if f.book.d.area!=area:f.travel(area,start,false)
	f.book.d.pos=start+Vector2(34.,33.)
	f.book.d.step=11
	f.book.mark("spool_l");f.book.mark("spool_r")
	f.book.d.defeated.clear()
	f.book.d.patrol.clear()
	var e=f.atlas.next_id[id]
	f._reset_follow()
	f.scene.settle=true
	f.app.still_idle=stationary
	var before=complete
	var changes=size_changes
	var diff=non_identical
	var mesh=f.scene.beasts[id].mesh
	for i in (7 if stationary else 21):
		f.scene.update_scene(CLOCK_STEP,f)
		for node in f.scene.holder.get_children():node.visible=node==mesh
		if not await _same_cel("field_live_"+id,i,f.scene.beasts[id].key):break
	_report("field_"+id,stationary,before,changes,diff)
func _model_clip(s,number,is_beast):
	app.left_tab=is_beast
	app.choice=number if is_beast else number%4
	app.transformed=not is_beast and number>=4
	app._viewfinder(true)
	# Changing from a wilderness-compatible stage can make the backdrop
	# visible again. Isolate the displayed sprite after selecting its stage.
	for layer in s.room:layer.hide()
	var label="archive_"+(app.ui.KINDS[number] if is_beast else "h"+str(number))
	var before=complete
	var changes=size_changes
	var diff=non_identical
	for tick in 21:
		app._update_viewfinder(CLOCK_STEP)
		for pair in s.actors:
			pair[1].hide()
			pair[2].hide()
		if not await _same_cel(label,tick,s.poses[s.archive_actor]):break
	_report(label,false,before,changes,diff)
	app._viewfinder(false)
func run():
	dst=ProjectSettings.globalize_path("user://idlecheck")
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--out="):dst=arg.substr(6)
	DirAccess.make_dir_recursive_absolute(dst)
	app.set_process(false)
	app.set_process_input(false)
	app.ui.hide()
	get_viewport().transparent_bg=true
	var s=app.stage
	await get_tree().process_frame
	RenderingServer.force_draw(false)
	print("LIVE VIEW ",get_viewport().get_texture().get_image().get_size())
	for j in 4:await _stage_clip(s,j,"title_"+str(j),false,true)
	app.enter_battle(2)
	app.skip_entry()
	for j in 8:
		var i=j%4
		app.battle.units[i].burst=0 if j<4 else 2
		await _stage_clip(s,i,"hero_"+str(j))
		await _stage_clip(s,i,"hero_"+str(j),true)
	for kind in s.HEIGHTS:
		app.battle.start(2,false,{},{"wave":[kind]})
		await _stage_clip(s,4,"beast_"+kind)
		await _stage_clip(s,4,"beast_"+kind,true)
	for phase in [2,3]:
		app.battle.start(2)
		app.battle.units[4].phase=phase
		await _stage_clip(s,4,"beast_dragon"+str(phase))
		await _stage_clip(s,4,"beast_dragon"+str(phase),true)
	app.page("archive")
	s.still_idle=false
	for j in 8:await _model_clip(s,j,false)
	for j in app.ui.KINDS.size():await _model_clip(s,j,true)
	var f=app.field
	f.start(true)
	var contacts=[[2,"mimic"],[2,"sparks"],[3,"cross"],[3,"scout"],[4,"lens"],[4,"sentinel"],[4,"eastwing"],[5,"wyrm"],[7,"custodian"]]
	for c in contacts:
		await _field_clip(f,c[0],c[1])
		await _field_clip(f,c[0],c[1],true)
	print("REAL IDLE DONE animated=",normal," locked=",frozen," multi_pose=",animated_switches," clean=",stable," comparisons=",samples," moved=",movement," size_changes=",size_changes," different_rgba=",non_identical," errors=",errors)
	app.sound.stop_all()
	for j in 16:await get_tree().process_frame
	get_tree().quit(int(errors>0 or size_changes>0 or non_identical>0 or normal!=49 or frozen!=28))
