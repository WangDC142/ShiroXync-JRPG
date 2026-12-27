extends SceneTree
## Fixed-Y billboards at the same root must have distinct depths from every walking pitch.
const GROVE = "res://地图/望雁古道/探索场景/古道/grove.json"
const SCENE = "res://地图/望雁古道/探索场景/场景配置/passage.tscn"

func _initialize():
	call_deferred("run")

func run():
	var journey = root.get_node("Journey")
	if not journey.no_disk or not journey.allow_qa:
		quit(45)
		return
	var scene = load(SCENE).instantiate()
	root.add_child(scene)
	var rows = JSON.parse_string(FileAccess.get_file_as_string(GROVE))
	var groups = {}
	var faults = 0
	for i in rows.size():
		var row = rows[i]
		if row[0] == "stone": continue
		var sprite = scene.flora[i][0]
		if not sprite is Sprite3D or sprite.texture.resource_path.get_file() != row[0] + ".png":
			faults += 1
			continue
		var key = Vector2(row[1], row[3])
		if not groups.has(key): groups[key] = []
		groups[key].append(sprite)
	var clusters = 0
	var pairs = 0
	var yaw = deg_to_rad(journey.surveys.passage.camera[2])
	var axis = Vector3(sin(yaw), 0, cos(yaw))
	for group in groups.values():
		if group.size() < 2: continue
		clusters += 1
		for i in group.size():
			for k in i:
				pairs += 1
				# The billboard is vertical. Raising one sprite cannot resolve a coplanar pair.
				var gap = absf(axis.dot(group[i].position - group[k].position))
				if gap < .005: faults += 1
	print("PASSAGE FOLIAGE groups=", clusters, " pairs=", pairs, " faults=", faults)
	scene.queue_free()
	await process_frame
	quit(0 if faults == 0 else 1)
