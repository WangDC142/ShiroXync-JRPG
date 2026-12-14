extends Node
var app
var out=""
var args=[]
const POSES=[
	["east",0,10.278,5.05,2],["bridgehead",0,14.478,5.05,2],
	["pine",3,-23.3,8.48,2],["camp",3,-20.44,6.48,3],["wolf",3,-17.7,9.63,2],
	["ford",3,-8.127,8.711,2],["span",3,-1.34,8.537,2],["rise",3,-12.342,-1.771,3],
	["westlamp",3,-17.318,-9.967,3],["rope",3,-2.063,-9.226,2],["wheel",3,2.493,-8.926,1],
	["meadow",3,10.588,9.758,2],["eastlamp",3,21.13,7.457,3],["hidden",3,15.3,13.81,2],
	["spire",3,16.988,-10.732,3],["bear",3,13.38,-9.271,2],["tower",3,16.41,-21.388,3],["console",3,16.615,-22.744,3],["towerpath",3,16.61,-18.134,3],["westbridge",3,-26.118,8.498,1],
	["porch",1,.031,-6.713,0],["doorway",1,.116,-9.593,3],["hill",1,-.15,8.98,3],["steps",1,.06,2.602,3],["portal",1,-.116,-7.294,0],["keeper",1,-7.79,5.312,3],
	["hearth",1,-7.741,1.597,3],["lane",0,.88,4.773,3],["trader",0,-9.148,1.383,0],["look",0,-5.22,-5.497,0],["bell",0,-4.475,-7.059,3],["bakehouse",0,-10.689,3.644,3],["inn",0,9.348,.861,3],["turn",0,-3.943,6.671,1],["valley",0,-1.413,-3.514,0],
	["entry",2,.0,14.9,3],["nave",2,.0,11.405,3],["mid",2,.0,4.174,3],["chairs",2,4.647,8.574,3],["desk",2,-.638,-4.956,3],["shrine",2,.0,-12.995,0],["chapel",2,-14.196,9.061,3],["west",2,-14.481,11.824,3],["crossing",2,-9.799,11.537,1]]
func _ready():call_deferred("run")
func save(key):
	app.interface.queue_redraw()
	for j in 3:await get_tree().process_frame
	RenderingServer.force_draw(false)
	var image=get_viewport().get_texture().get_image()
	var err=image.save_png(out.path_join(key+".png"))
	if err!=OK:printerr("SHOT FAILED ",err)
func run():
	args=OS.get_cmdline_user_args()
	var only=[]
	for a in args:
		if a.begins_with("--out="):out=a.substr(6)
		if a.begins_with("--only="):only=Array(a.substr(7).split(","))
		if a.begins_with("--zoom="):app.zoom=clampf(float(a.substr(7)),.675,1.32)
	DirAccess.make_dir_recursive_absolute(out)
	app.interface.visible="--hud" in args or "--titles" in args
	app.startup=0.
	app.clock=9.18
	for row in POSES:
		if only.size()>0 and row[0] not in only:continue
		if row[1]!=app.room:app.load_district(row[1],app.START[row[1]],3)
		app.direction=row[4]
		app.yaw=.234 if "--orbit" in args else .0
		app.bias_angle=.065 if "--orbit" in args else .0
		var pos=Vector2(row[2],row[3])
		app.hero=app.at_xy(pos)
		print(row[0]," hero ",app.hero)
		if app.hero.y< -50.:printerr("POI UNREACHABLE ",row[0]);continue
		app.fresh=true;app.reset_party();app.redraw(.02);app.update_near()
		if row[1]==3 and row[2]>12. and row[3]<-16.:
			var floor_points=[]
			for member in app.travellers:floor_points.append(snappedf(app.screen(member.pos).y/900.,.001))
			print("STAIRS SCREEN Y ",floor_points," zoom=",app.zoom)
		app.arrival=2.17 if "--titles" in args else 0.
		await save(row[0])
	print("WINTER CAPTURE DONE")
	get_tree().quit()
