extends "res://qa/fixture_walk.gd"
## Registered cameras for art review. The shared planner, interaction volumes,
## lighting, depth buffer and materials are those used during exploration.
const SUBJECTS=[
	["hoop",2,Vector2(5.78,-6.3),Vector3(4.71,4.784,-8.163),.385],
	["sanctum",2,Vector2(.06,-12.97),Vector3(0.,3.042,-16.338),.535],
	["candles",2,Vector2(-3.88,-15.3),Vector3(-3.758,1.735,-17.822),.306],
	["copper",3,Vector2(-18.234,6.14),Vector3(-18.267,.966,4.154),.303],
	["arcade",2,Vector2(4.851,12.74),Vector3(4.946,3.153,7.49),.829],
	["votive",2,Vector2(-13.632,9.143),Vector3(-13.448,1.473,8.309),.427],
	["inn",3,Vector2(-19.675,6.252),Vector3(-19.409,1.162,3.483),.669]]
func run():
	args=OS.get_cmdline_user_args()
	for arg in args:
		if arg.begins_with("--out="):out=arg.substr(6)
		if arg.begins_with("--only="):only=Array(arg.substr(7).split(","))
	DirAccess.make_dir_recursive_absolute(out)
	check(app.proof and app.save_file!=app.SAVE,"save isolation")
	for row in SUBJECTS:
		if not only.is_empty() and row[0] not in only:continue
		app.camera_mode=false;app.pan=Vector3.ZERO
		place(row[1],row[2].x,row[2].y,3,row[4])
		app.camera_mode=true
		app.pan=row[3]-app.eye_goal
		for i in (3 if "--all" in args else 2):
			app.yaw=[0.,.278,-.278][i]
			app.bias_angle=[.0,.196,-.059][i]
			app.fresh=true;app.redraw(.0)
			check(app.eye_pos.distance_to(row[3])<.001,"registered shot "+row[0])
			await frame(row[0]+str(i))
	for entry in [[2,Vector3(-3.758,.751,-17.822)],[3,Vector3(-18.234,.022,4.888)]]:
		app.load_district(entry[0],entry[1],3)
		check(app.hero.distance_to(entry[1])<.59 and app.nav.can_step(app.hero,app.flat(app.hero)),"6.3 player standing at rebuilt fixture")
		if app.room==3:check(not app.closest.is_empty() and app.closest[0]=="rest","camp interaction retained")
	print("RELIEF QA checks=",checks," failures=",fails)
	get_tree().quit(int(fails>0))
