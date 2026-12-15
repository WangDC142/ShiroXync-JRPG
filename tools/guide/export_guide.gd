extends SceneTree
## Run with --headless --path [Godot project] --script [this file] -- [output json]
## The offline guide uses the same walkable floor, object list and paths as the game.
const Atlas=preload("res://scripts/field/atlas.gd")
const Rules=preload("res://scripts/combat.gd")
const Book=preload("res://scripts/rpg/records.gd")
const Files=preload("res://scripts/rpg/cases.gd")
const Tour=preload("res://scripts/field/expedition.gd")
const Hero=preload("res://scripts/hero_motion.gd")
const Gear=preload("res://scripts/arsenal.gd")
const Motion=preload("res://scripts/beast_motion.gd")
const KINDS=["wolf","jelly","tortoise","gargoyle","mantis","bear","vendor","spider","dragon"]
func media(path,lossless=false):
	var source=Image.load_from_file(ProjectSettings.globalize_path("res://art/"+path+".png"))
	assert(source!=null)
	var bytes=source.save_webp_to_buffer(not lossless,.89)
	assert(bytes.size()>30)
	return "data:image/webp;base64,"+Marshalls.raw_to_base64(bytes)
func pair(p):return [roundi(p.x),roundi(p.y)]
func loot_note(prize):
	var lines=["%d 信用点"%prize[0],"%d EXP"%prize[1]]
	if prize[2]>0:lines.append("每人 %d JP"%prize[2])
	for it in prize[3]:lines.append(Book.ITEMS[it][0]+" × "+str(prize[3][it]))
	return "　·　".join(lines)
func _initialize():
	var args=OS.get_cmdline_user_args()
	if args.is_empty():printerr("Specify a path for the guide data.");quit(1);return
	var output={"areas":[],"people":[],"enemies":[],"cases":[],"items":Book.ITEMS,"main":Atlas.MAIN_HINT}
	var areas=output.areas
	var points=0
	var pair_count=0
	for i in Atlas.NAMES.size():
		var a=Atlas.new()
		a.setup(i)
		var h=Atlas.HOMES[i]
		var ob=[{"id":"start","name":"转乘落点","at":pair(h),"role":"home"}]
		var area={"name":a.NAMES[i],"en":a.EN[i],"label":a.DISTRICTS[i],"weather":a.WEATHER[i],"lv":a.RECOMMEND[i],"text":a.CARDS[i],"size":pair(a.bounds),"img":media("field/survey/"+a.FILES[i]),"nodes":ob,"paths":{}}
		for pt in a.objects:
			var data={"id":pt.id,"name":pt.label,"at":pair(pt.pos),"role":pt.role}
			if pt.id in Atlas.PORTS:data.link=Atlas.PORTS[pt.id][0]
			if pt.id in Atlas.CHESTS:data.loot=loot_note(Atlas.CHESTS[pt.id])
			if pt.id in Atlas.COMMUTES:data.mobile=true
			ob.append(data)
		for mob in a.mobs:
			var order=[]
			for s in mob.wave:order.append(Rules.BESTIARY[s][0])
			var data={"id":mob.id,"name":mob.title,"at":pair(mob.pos),"role":"boss" if mob.boss else "foe","pack":"、".join(order),"weak":"、".join(Rules.BESTIARY[mob.wave[0]][4])}
			ob.append(data)
		for j in ob.size():
			for k in range(j+1,ob.size()):
				var start=Vector2(ob[j].at[0],ob[j].at[1])
				var end=Vector2(ob[k].at[0],ob[k].at[1])
				var path=a.path_between(start,end,true)
				if path.size()==0 and start.distance_to(end)>28.:
					printerr("No path ",i," ",ob[j].id," ",ob[k].id)
					quit(2);return
				var coords=[]
				for cell in path:coords.append(pair(cell))
				area.paths[str(j)+"-"+str(k)]=coords
				pair_count+=1
		points+=ob.size()-1
		areas.append(area)
	for i in 4:
		var info={"name":Rules.NAMES[i],"en":Rules.EN[i],"role":Rules.ROLES[i],"talent":Tour.TALENTS[i],"hint":Tour.TALENT_HINTS[i],"ultimate":Rules.UT[i],"skills":Book.LESSONS[i],"base":media("party/h"+str(i),true),"burst":media("party/h"+str(i+4),true)}
		info.motion=[]
		info.actions=Hero.TITLES[i]
		info.disciplines=Gear.PAGES[i]
		info.arts=Gear.ARTS[i]
		info.armory=[]
		for key in Hero.COLLECTION[i]:
			var outfit={"name":Hero.WEAPON_TITLES[key][0].get_slice(" · ",0),"names":[],"frames":[]}
			for name in Hero.WEAPON_TITLES[key]:outfit.names.append(name.get_slice(" · ",1))
			for n in 12:outfit.frames.append(media("armory/%s_%02d"%[key,n],true))
			info.armory.append(outfit)
		if i==3:
			var drone={"name":"无人机","names":["收拢","升空","跟随","放电","扫描","救援"],"frames":[]}
			for n in 6:drone.frames.append(media("armory/medic_%02d"%n,true))
			info.armory.append(drone)
		for form in 2:
			var set=[]
			for cel in 6:set.append(media("encore/p%d_%d"%[i+4*form,cel],true))
			info.motion.append(set)
		output.people.append(info)
	for kind in KINDS:
		var r=Rules.BESTIARY[kind]
		var images=[]
		for suffix in Motion.poses_for(kind):images.append(media("enemy/"+kind+suffix,true))
		if kind in Motion.LOOPS:
			for k in 6:images.append(media("enemy/"+kind+"_walk"+str(k),true))
		output.enemies.append({"id":kind,"name":r[0],"rank":r[1],"guard":r[3],"weak":r[4],"description":r[6],"cels":images,"poses":Motion.titles_for(kind),"walk":kind in Motion.LOOPS})
		if kind=="dragon":
			var boss=output.enemies[-1]
			boss.forms=[images]
			boss.phases=Rules.Dragon.PHASES
			boss.shields=Rules.Dragon.PLATES
			boss.weaknesses=Rules.Dragon.WEAK
			for phase in [2,3]:
				var cels=[]
				for suffix in Motion.poses_for(kind):cels.append(media("enemy/dragon"+str(phase)+suffix,true))
				boss.forms.append(cels)
	for i in Files.SIDE.size():
		output.cases.append({"name":Files.SIDE[i],"from":Files.GIVERS[i],"steps":Files.TASKS[i],"reward":loot_note(Files.PRIZES[i])})
	var file=FileAccess.open(args[0],FileAccess.WRITE)
	if file==null:printerr("Cannot open guide output");quit(3);return
	file.store_string(JSON.stringify(output))
	file.close()
	print("GUIDE  areas=",areas.size()," points=",points," connections=",pair_count," enemy=",output.enemies.size())
	quit(0)
