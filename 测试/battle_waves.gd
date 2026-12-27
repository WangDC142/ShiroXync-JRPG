extends SceneTree
const Roster=preload("res://程序/战斗/roster.gd")
const Rules=preload("res://程序/战斗/combat.gd")
func _initialize():
	call_deferred("run")

func run():
	var j=root.get_node("Journey")
	if not j.no_disk:quit(2);return
	var count=0
	for zone in j.surveys:
		for foe in j.surveys[zone].get("foes",[]):
			var r=Roster.new()
			r.foes=foe[6].duplicate()
			assert(r.valid())
			var spec=r.encounter()
			var sim=Rules.new()
			sim.start(spec.stage,false,r.party(),spec)
			for step in 500:
				if sim.result!="":break
				assert(sim.timeline.size()==8 and sim.timeline[0].id==sim.actor)
				assert(is_zero_approx(sim.timeline[0].av))
				for i in range(1,8):assert(sim.timeline[i].av>=sim.timeline[i-1].av-Rules.TIME_EPS)
				var pick=sim.recommend(true)
				var event=sim.act(pick[0],pick[1],pick[2])
				assert(not event.is_empty())
			assert(sim.result!="")
			print(zone," ",foe[0]," ",sim.result," round=",sim.round_no)
			count+=1
	print("Resolved encounters ",count)
	quit()
