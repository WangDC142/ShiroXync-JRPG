extends RefCounted
## In-process fixtures for 4.0, 5.0, 6.0, 6.1, 6.2 and 6.3 -> 6.4. The project save names are never used as
## destinations, even if the script is attached without --linktest by mistake.
var qa
var dir=""
var old=""
var slot=""
var source=""
func setup(test,filename,previous="v4"):
	qa=test
	dir="user://upgrade_test_"+str(OS.get_process_id())
	old=dir+"/"+previous
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(old))
	slot=dir+"/"+filename
	source=old+"/"+filename
func finish():
	for file in [slot,source]:
		for ext in ["",".bak",".next"]:
			if FileAccess.file_exists(file+ext):DirAccess.remove_absolute(ProjectSettings.globalize_path(file+ext))
	for folder in [old,dir]:DirAccess.remove_absolute(ProjectSettings.globalize_path(folder))
	qa=null
func winter(test,a):
	setup(test,"winter.cfg")
	var original=a.save_file
	a.save_file=slot
	var c=ConfigFile.new()
	var pos=Vector3(.24236,.019,1.2862)
	c.set_value("game","room",0);c.set_value("game","position",pos)
	c.set_value("game","leader",2);c.set_value("game","face",3)
	c.set_value("game","format",1)
	c.set_value("game","night",[true,true,true,true,false,true,[0,1,2],["guide"],[],[]])
	c.set_value("view","depth",.59)
	c.save(source+".bak")
	var invalid=ConfigFile.new();invalid.set_value("game","format",0);invalid.save(source)
	var sha=[FileAccess.get_sha256(source),FileAccess.get_sha256(source+".bak")]
	var raw=a.read_progress(slot,old,slot)
	qa.check(raw[0]==0 and raw[1].is_equal_approx(pos) and raw[2]==3 and a.lead==2 and a.story.returned and is_equal_approx(a.lens_scale,.59),"old town location, lead, settings and quest from backup")
	qa.check(not FileAccess.file_exists(slot) and not a.allow_backup,"upgrade is read-only until saving")
	a.story.bread=true;a.book.mark("relay_e");a.save_progress()
	var saved=ConfigFile.new()
	qa.check(saved.load(slot)==OK and saved.has_section_key("trail","party") and saved.get_value("game","night")[4],"new save stores party without replacing old file")
	a.story.bread=false;a.book.fresh();a.read_progress(slot,old,slot)
	qa.check(a.story.bread and a.book.has("relay_e") and a.allow_backup,"version 6.4 primary outranks older backup")
	a.save_progress();invalid.save(slot);a.book.fresh()
	a.read_progress(slot,old,slot)
	qa.check(not a.allow_backup and a.book.has("relay_e"),"version 6.4 backup outranks old directory")
	qa.check(sha==[FileAccess.get_sha256(source),FileAccess.get_sha256(source+".bak")],"both original winter hashes unchanged")
	a.save_file=original;a.book.fresh();a.book.d.diary.clear()
	a.story=a.Night.new();a.story.places.append(a.room)
	a.rotate_leader(0);a.lens_scale=1.;a.startup=.0;a.toast_time=.0;a.allow_backup=false
	finish()
func snowtrail(test,a):
	setup(test,"winter.cfg","v5")
	var original=a.save_file
	var before=[a.room,a.hero,a.direction,a.lead,a.fight_info.duplicate(true),a.guide_mode,a.guided,a.zoom,a.snow,a.saved_at]
	a.save_file=slot
	var c=ConfigFile.new()
	var p=Vector3(-20.65655,2.338,-11.48658)
	c.set_value("game","room",3);c.set_value("game","position",p)
	c.set_value("game","leader",1);c.set_value("game","face",2)
	c.set_value("game","format",1)
	c.set_value("game","night",[true,true,true,true,true,true,[0,1,2,3],["guide"],[],[]])
	c.set_value("view","zoom",.91);c.set_value("view","compass",false)
	c.set_value("view","snow",false)
	c.set_value("trail","combat",{"speed":2,"slow":true,"idle":true,"levels":[4,8]})
	c.set_value("trail","tracking",1)
	var b=a.Records.new()
	b.fresh();b.d.diary.clear();b.mark("arrival");b.mark("relay_w")
	b.learn(0,0);b.add("c1");b.equip(0,"c1");b.add("kit",2)
	b.d.patrol.append("pine_wolf");b.d.defeated.append("sentinel");b.d.kills=2
	b.d.hp[2]=205;b.d.sp[1]=14
	c.set_value("trail","party",b.d);c.save(source+".bak")
	b.d.credits=549;c.set_value("trail","party",b.d);c.save(source)
	var sha=[FileAccess.get_sha256(source),FileAccess.get_sha256(source+".bak")]
	var raw=a.read_progress(slot,old,slot)
	qa.check(raw[0]==3 and raw[1].is_equal_approx(p) and raw[2]==2 and a.lead==1 and a.story.returned,"5.0 trail coordinates and town quest")
	qa.check(a.book.d==b.d and a.book.d.panel[0]==0 and a.book.d.equipment[0][0]=="c1" and a.book.count("kit")==5,"5.0 equipment, learned attack, HP, SP, bag, patrols and boss")
	qa.check(a.fight_info.speed==2 and a.fight_info.slow and a.fight_info.idle and a.fight_info.levels==[4,8] and not a.guided and not a.snow and a.guide_mode==1 and is_equal_approx(a.zoom,.91),"5.0 display, controls and audio preferences")
	qa.check(not a.allow_backup and not FileAccess.file_exists(slot),"5.0 read does not create or alter files")
	a.room=raw[0];a.hero=raw[1];a.direction=raw[2]
	a.book.mark("relay_e");a.save_progress();a.book.fresh()
	var saved=a.read_progress(slot,old,slot)
	qa.check(saved==raw and a.allow_backup and a.both_lit() and a.book.d.credits==549 and a.book.d.defeated==["sentinel"],"6.4 slot keeps both relays and exact trail position")
	qa.check(sha==[FileAccess.get_sha256(source),FileAccess.get_sha256(source+".bak")],"5.0 primary and backup hashes unchanged")
	a.room=before[0];a.hero=before[1];a.direction=before[2];a.rotate_leader(before[3]);a.fight_info=before[4]
	a.guide_mode=before[5];a.guided=before[6];a.zoom=before[7];a.snow=before[8];a.saved_at=before[9]
	a.save_file=original;a.book.fresh();a.book.d.diary.clear()
	a.story=a.Night.new();a.story.places.append(a.room)
	a.startup=.0;a.toast_time=.0;a.allow_backup=false
	finish()

func rime(test,a):
	# Build a miniature profile tree. Verify the order using real old and
	# backup files, without resolving any paths in the player's active save.
	setup(test,"winter.cfg","Rime63")
	var original=a.save_file
	a.save_file=slot
	var resolver=preload("res://game/legacy.gd")
	var dirs=resolver.sources(dir)
	var c=ConfigFile.new()
	c.set_value("game","format",1)
	c.set_value("game","room",3)
	c.set_value("game","position",Vector3(-23.3,.022,8.48))
	c.set_value("game","night",[true,true,true,true,true,true,[0,1,2,3],["guide"],[],[]])
	var hashes={}
	for i in dirs.size():
		var where=dirs[i]
		DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(where))
		for suffix in ["",".bak"]:
			var name=where.path_join("winter.cfg")+suffix
			var b=a.Records.new();b.fresh()
			b.d.credits=691-100*i-int(suffix!="")
			b.d.erase("research") # real pre-6.4 saves did not have a notebook
			if i==0:b.mark("cache_w");b.mark("relay_e")
			c.set_value("trail","party",b.d)
			c.save(name);hashes[name]=FileAccess.get_sha256(name)
	var list=resolver.paths(slot,slot,dirs)
	qa.check(list.size()==12 and list[0]==source and list[1]==source+".bak" and list[2].ends_with("/Rime62/winter.cfg") and list[4].ends_with("/Rime61/winter.cfg") and list[6].ends_with("/Rime/winter.cfg") and list[8].ends_with("/Snowtrail/winter.cfg") and list[10].ends_with("/Frostbell/winter.cfg"),"6.3 > 6.2 > 6.1 > 6.0 > 5.0 > 4.0 profile order")
	qa.check(resolver.paths(slot,original,dirs)==[slot,slot+".bak"],"explicit custom slot does not load old data")
	var raw=a.read_progress(slot,dirs,slot)
	qa.check(raw[0]==3 and a.book.d.credits==691 and a.book.has("cache_w") and a.book.has("relay_e") and a.book.d.research.is_empty(),"6.3 primary, opened chest and active relay restored")
	a.book.d.credits=192;a.book.d.research={"wolf":["双刀","火焰"]};a.book.learn(0,4);a.save_progress()
	a.book.fresh();a.read_progress(slot,dirs,slot)
	qa.check(a.book.d.credits==192 and a.book.d.research=={"wolf":["双刀","火焰"]} and 4 in a.book.d.skills[0] and a.allow_backup,"6.4 takes precedence after saving")
	for path in hashes:
		qa.check(hashes[path]==FileAccess.get_sha256(path),"upgrading leaves "+path.get_file()+" unchanged")
		if path!=source and path!=source+".bak":DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	for i in range(1,dirs.size()):DirAccess.remove_absolute(ProjectSettings.globalize_path(dirs[i]))
	a.save_file=original;a.book.fresh();a.book.d.diary.clear()
	a.story=a.Night.new();a.story.places.append(a.room)
	a.startup=.0;a.toast_time=.0;a.allow_backup=false
	finish()

func patrol(test,a):
	setup(test,"districts.cfg")
	var original=a.record_path
	var state=a._save_cfg
	a.record_path=slot
	var c=ConfigFile.new()
	c.set_value("record","cleared",2);c.set_value("record","best",["A","B","—"])
	c.set_value("settings","levels",[6,8])
	var data=a.field.book.d.duplicate(true);data.credits=404
	c.set_value("journey","autosave",data);c.set_value("journey","manual",data)
	c.save(source)
	var sha=FileAccess.get_sha256(source)
	var good=a._load_record(old,slot)
	qa.check(good and not a.can_backup and a._save_cfg.get_value("record","cleared")==2 and a._save_cfg.get_value("journey","manual").credits==404,"upgrade campaign and manual slot")
	a.field.load_progress(a._save_cfg)
	qa.check(a.field.has_save and a.field.manual.credits==404 and a.field.book.d.credits==404,"old patrol inventory accepted")
	a.field.book.d.credits=706;a.save()
	qa.check(a._load_record(old,slot) and a.can_backup and a._save_cfg.get_value("journey","autosave").credits==706 and sha==FileAccess.get_sha256(source),"new campaign takes priority, old file unchanged")
	a.record_path=original;a._save_cfg=state;a.can_backup=false
	a.field.has_save=false;a.field.book.fresh();a.field.manual={}
	finish()
