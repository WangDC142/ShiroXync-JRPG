extends SceneTree

func _initialize():
	call_deferred("run")

func run():
	var j=root.get_node("Journey")
	if not j.no_disk:
		quit(2)
		return
	var passed=true
	for area in ["lake","chimes","estuary"]:
		j.area=area
		var spawn=j.surveys[area].spawn
		j.foot=Vector2(spawn[0],spawn[1])
		var w=load("res://voyage.tscn").instantiate()
		root.add_child(w)
		w.set_process(false)
		w._camera(0.,true)
		var birds={}
		for item in w.weather.moving_parts:
			if item[1]=="gulls":birds[item[0]]=item[0].global_transform
		var start=w.player.position
		var drift=0.
		for dx in [-6.,6.,0.]:
			w.player.position=start+Vector3.RIGHT*dx
			w._camera(0.,true)
			for bird in birds:
				drift=maxf(drift,bird.global_position.distance_to(birds[bird].origin))
				if not bird.global_transform.is_equal_approx(birds[bird]):passed=false
		w._camera(.5,true)
		var flying=0
		for bird in birds:
			if bird.global_position.distance_to(birds[bird].origin)>.01:flying+=1
		print(area," drift=",drift," flying=",flying,"/",birds.size())
		if flying!=birds.size() or flying!=(2 if area=="estuary" else 4):passed=false
		w.music.stop_all()
		await create_timer(.19,true,false,true).timeout
		w.queue_free()
		await process_frame
		await process_frame
	quit(0 if passed else 1)
