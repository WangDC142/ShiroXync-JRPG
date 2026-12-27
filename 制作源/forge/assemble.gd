extends SceneTree
## Convert the modelling kit's intermediate vertex streams into stock Godot assets.
const PAINT="res://特效/环境特效/paint.gdshader"
const RIVER="res://特效/环境特效/river.gdshader"
const TILES=["tidetile","brocade","moonsilk","orchid","basket","heron","sackcloth","starlead","waveglaze","sheafwood","lacquer","wash","cedar","scaleice","granite","winlog","searoof","saltbrick","hull","thatch","barnwood","adobe","leafroof","silkwood","rootfire","woven","fanset","copper","powder","floe","rainset","bark","duff","straw","verdigris","ivory","rivets","setts","wall","slate","tile","oak","lime","moss","soil","schist"]
const PLANTS=["snowfir","lichenfir","bentpine","rye","oats","reedbed","holly","rime","poppy","copse","canopy","wisteria","aroid","fiddle","heartvine","mushroom","pitcher","starlily","maple","fir","ginkgo","briar","crown","fern","daisy","lupine","ivy"]
const DECOR=["tideglass","tiderose","lakedoor","lakewin","lakeflag","frostdoor","frostwin","frostflag","hatch","seawin","buoy","barndoor","farmwin","farmflag","budwin","rosette","leafflag","clockface","bronzebell","waterlily","portal","glass","sunrose","pressure","cog","leafdoor","porthole","lotus","sailflag","door","lancet","shutter","dial","rose","standard","tankard","sheaf","lamp"]
const GLOWS={"tideglass":.92,"tiderose":.79,"lakedoor":.58,"lakewin":.81,"frostdoor":.45,"frostwin":1.03,"seawin":.82,"farmwin":.72,"budwin":.83,"rosette":.63,"lotus":1.05,"glass":.78,"sunrose":.94,"leafdoor":.65,"lancet":.89,"shutter":.82,"rose":.52,"lamp":1.04}
const ALT={
	"cabinlight":["porthole",27,.51],"darkglass":["seawin",28,.5],
	"lakepath":["fanset",1,.56],"pinepath":["soil",13,.54],"snowpath":["rainset",14,.47],"goldpath":["soil",15,.68],
	"grovepath":["setts",13,.58],"seapath":["rainset",16,.58],"tileice":["slate",17,.41],
	"fresnel":["floe",25,.22],"ember":["lime",18,.12],"aether":["lime",19,.12],"sunsail":["lime",20,.26],"seafoam":["lime",21,.11],
	"eastroad":["setts",12,.59],"step":["wall",11,.21],"path":["setts",1,.65],"trail":["soil",2,.77],"wood":["oak",0,.55],"canvas":["lime",8,.2],
	"metal":["schist",9,.31],"plain":["lime",10,.1],"paving":["setts",0,.6],"basalt":["wall",0,.93],
	"shingle":["slate",0,.91],"rock":["schist",0,1.14],"wheat":["moss",0,.32]}
var library={}
var dir
var architecture={}
func _initialize():
	dir=OS.get_environment("WIND_FORGE")
	if dir=="":dir=ProjectSettings.globalize_path("res://制作源/forge/.cache")
	var style_file=ProjectSettings.globalize_path("res://制作源/forge/architecture_styles.json")
	if FileAccess.file_exists(style_file):
		var parsed=JSON.parse_string(FileAccess.get_file_as_string(style_file))
		if parsed is Dictionary: architecture=parsed.get("districts",{})
	var args=OS.get_cmdline_user_args()
	for key in args:
		if not FileAccess.file_exists(dir.path_join(key+".bin")) or not FileAccess.file_exists(dir.path_join(key+".json")):
			push_error("Unbaked scene: "+key)
			quit(1)
			return
		compile_scene(key)
	print("Baked ",library.size()," shared materials")
	quit()

func shader_for(key):
	if library.has(key):return library[key]
	var m=ShaderMaterial.new()
	m.resource_name=key
	if key=="wind_bell":
		m.shader=load("res://特效/交互特效/wind_bell.gdshader")
	elif key=="lake_sky":
		m.shader=load("res://特效/环境特效/lake_sky.gdshader")
		m.set_shader_parameter("distant",load(preload("res://程序/系统/资源路径.gd").surface("lake_horizon.png")))
	elif key in ["river","fall","pool"]:
		m.shader=load(RIVER)
		m.set_shader_parameter("noise_map",load(preload("res://程序/系统/资源路径.gd").surface("ripples.png")))
		m.set_shader_parameter("flow",1 if key=="fall" else (2 if key=="pool" else 0))
	else:
		m.shader=load(PAINT)
		var stem=key
		var kind=0
		var strength=.46 if key in ["tile","slate","wall"] else .74
		if key in ["heron","brocade","moonsilk","sackcloth"]:strength=.32
		if key=="starlead":kind=26;strength=.39
		elif key=="rootfire":kind=24
		elif key in PLANTS:
			kind=3 if key in ["maple","ginkgo","fir","crown","snowfir","lichenfir","bentpine","copse","canopy"] else (7 if key in ["ivy","heartvine","wisteria"] else 4)
			strength=0.
			if key in ["rye","oats"]:kind=22
			if key in ["mushroom","starlily"]:kind=23
		elif key in DECOR:kind=6 if key in ["tiderose","rose","glass","sunrose","lotus","rosette","waterlily"] else 5
		elif ALT.has(key):
			var d=ALT[key];stem=d[0];kind=d[1];strength=d[2]
		elif key not in TILES:
			push_error("Unknown material "+key)
			stem="lime"
		m.set_shader_parameter("paint",load(preload("res://程序/系统/资源路径.gd").surface(stem+".png")))
		m.set_shader_parameter("relief",load(preload("res://程序/系统/资源路径.gd").surface(("lime" if key in PLANTS else stem)+"_n.png")))
		var turf={13:"duff",14:"powder",15:"straw",16:"rainset",17:"powder"}.get(kind,"moss")
		m.set_shader_parameter("grass",load(preload("res://程序/系统/资源路径.gd").surface(turf+".png")))
		if key=="eastroad":
			m.set_shader_parameter("outbound",load(preload("res://程序/系统/资源路径.gd").surface("soil.png")))
			m.set_shader_parameter("outbound_n",load(preload("res://程序/系统/资源路径.gd").surface("soil_n.png")))
		m.set_shader_parameter("grass_relief",load(preload("res://程序/系统/资源路径.gd").surface(turf+"_n.png")))
		m.set_shader_parameter("noise_map",load(preload("res://程序/系统/资源路径.gd").surface("ripples.png")))
		m.set_shader_parameter("family",kind)
		m.set_shader_parameter("weight",strength)
		m.set_shader_parameter("internal_light",float(GLOWS.get(key,0.)))
		m.set_shader_parameter("grain",.84 if key in PLANTS else .95)
		m.set_shader_parameter("clip_front",key not in ["lakepath","path","trail","soil","setts","moss","eastroad","grovepath","pinepath","snowpath","seapath","goldpath","powder","floe","duff","straw"])
	var path=preload("res://程序/系统/资源路径.gd").surface(key+".tres")
	assert(ResourceSaver.save(m,path)==OK)
	m.take_over_path(path)
	library[key]=m
	return m

func bell_cluster(m:ArrayMesh,levels:Array)->MultiMeshInstance3D:
	var node=MultiMeshInstance3D.new()
	node.set_script(load("res://程序/世界/bell_rows.gd"))
	node.multimesh=MultiMesh.new()
	node.multimesh.mesh=m
	node.extra_cull_margin=1.7
	return node

func compile_scene(key:String):
	var file=FileAccess.open(dir.path_join(key+".bin"),FileAccess.READ)
	var data=JSON.parse_string(FileAccess.get_file_as_string(dir.path_join(key+".json")))
	if not data is Array or data.is_empty() or file==null:
		push_error("Unreadable geometry: "+key)
		quit(1);return
	var root=Node3D.new()
	root.name=key.capitalize().replace(" ","")
	if architecture.has(key):
		root.set_meta("architecture_style",architecture[key])
		root.set_meta("architecture_family",architecture[key].get("family",""))
	var num=0
	var dest="res://"+preload("res://程序/系统/资源路径.gd").SCENES[key]+"/建模/"
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(dest))
	var groups={}
	for e in data:
		var m=ArrayMesh.new()
		m.resource_name=e.name
		for paint in e.materials:
			var n=file.get_32()
			var k=file.get_32()
			var a=[]
			a.resize(Mesh.ARRAY_MAX)
			a[Mesh.ARRAY_VERTEX]=file.get_buffer(n*12).to_vector3_array()
			a[Mesh.ARRAY_NORMAL]=file.get_buffer(n*12).to_vector3_array()
			a[Mesh.ARRAY_TANGENT]=file.get_buffer(n*16).to_float32_array()
			a[Mesh.ARRAY_TEX_UV]=file.get_buffer(n*8).to_vector2_array()
			a[Mesh.ARRAY_COLOR]=file.get_buffer(n*16).to_color_array()
			a[Mesh.ARRAY_TEX_UV2]=file.get_buffer(n*8).to_vector2_array()
			a[Mesh.ARRAY_INDEX]=file.get_buffer(k*4).to_int32_array()
			m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,a)
			var id=m.get_surface_count()-1
			m.surface_set_name(id,paint)
			m.surface_set_material(id,shader_for(paint))
			num+=k/3
		var savepath=dest+model_group(e.name, e.materials)+"/"+e.name+".res"
		DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(savepath.get_base_dir()))
		var err=ResourceSaver.save(m,savepath,ResourceSaver.FLAG_COMPRESS)
		if err!=OK:push_error("Mesh "+savepath+" error "+str(err))
		m.take_over_path(savepath)
		var obj
		if e.role=="windbell":obj=bell_cluster(m,e.options.levels)
		else:
			obj=MeshInstance3D.new()
			obj.mesh=m
		obj.name=e.name
		obj.position=Vector3(e.pivot[0],e.pivot[1],e.pivot[2])
		if e.role=="grainbucket":obj.rotation.z=e.options.initial
		var folder=e.options.get("folder",e.name.get_slice("_",0))
		if not groups.has(folder):
			var g=Node3D.new();g.name=folder;root.add_child(g);g.owner=root;groups[folder]=g
		groups[folder].add_child(obj)
		obj.owner=root
		if e.role!="static":
			obj.set_meta("action",e.role)
			obj.set_meta("params",e.options)
		if e.role=="water" or e.role=="cascade":
			obj.layers=2
			obj.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		elif e.options.get("noshadow",false):
			obj.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		elif e.options.get("double",false):obj.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_DOUBLE_SIDED
		if e.options.has("distance"):
			obj.visibility_range_end=e.options.distance;obj.visibility_range_end_margin=2.0
	file.close()
	var scene=PackedScene.new()
	assert(scene.pack(root)==OK)
	assert(ResourceSaver.save(scene,preload("res://程序/系统/资源路径.gd").scene(key)+".tscn")==OK)
	print(key," saved. ",num," triangles in ",data.size()," pieces")
	root.free()

static func model_group(label: String, paints: Array) -> String:
	var head = label.get_slice("_", 0)
	if head in ["Treasures", "Waymark", "Lantern", "Streetlights", "Dewlamp", "Market", "Crane", "Elevator", "MillWheel", "Highline", "FloodGauge", "OldCart", "Migrants"]: return "装饰"
	if head in ["Land", "Steps", "Bridges", "Walls", "Bank", "Water", "Quays", "Weir", "Backdrop", "Bedrock", "Shoreline", "Scree", "Escarpment", "Trestle", "Verge"]: return "地形"
	for token in ["_skiff", "_banner", "_supplies", "_beacon", "_cache", "_boat", "_cargo", "_wheel", "_axle", "_flume", "_splash", "_vane", "_rotor", "_sail"]:
		if label.to_lower().contains(token): return "装饰"
	if head in ["Houses"]: return "房屋"
	for paint in paints:
		if paint in ["lancet", "leafroof", "searoof", "thatch", "farmwin", "barnwood", "frostwin", "lakewin", "budwin", "leafdoor", "seawin", "barndoor", "lakedoor", "frostdoor", "door", "shutter", "porthole"]: return "房屋"
	if head in ["Understory", "Stand", "Flanks", "AshBelt", "Silver", "Greatwood", "Fanwood", "Tree", "Trees", "Thicket", "Groves", "Meadow"]: return "植被"
	for paint in paints:
		if paint in ["fir", "lichenfir", "snowfir", "bentpine", "ginkgo", "maple", "poppy", "canopy", "copse", "aroid", "fiddle", "starlily", "holly", "fern", "reedbed", "oats", "rye", "mushroom", "daisy", "lupine", "wisteria", "lotus"]: return "植被"
	if head in ["Pier"]: return "地形"
	for paint in paints:
		if paint in ["path", "eastroad", "soil", "snowpath", "goldpath", "seapath", "pinepath", "grovepath", "lakepath", "river", "paving", "setts", "trail"]: return "地形"
	if RegEx.create_from_string("(?i)^Houses_|house|cottage|_inn|tavern|chapel|cathedral|^barn|^attics|warehouse|shop|bakery|_home|villa|lodge|guild|dwelling|_hut|^boatworks_|^fishers_|^chandlery_|^coopers_|^pilots_|^foundry_|^gleaners_|^granary_|^glasshouse_|^hearth_|^inn_|^town_roof|^cabins?_|^silo_|^tower_|^shrines?_").search(label): return "房屋"
	if RegEx.create_from_string("(?i)tree|pine|grove|thicket|forest|orchard|fern|woodland|wood[s_]|flowers?|hedge|grass|reed|groundcover|maple|birch|beeches|vine|willow|larch|lotus|lily|spruce|bush|copse|petal|moss|magnolia|orchid|cypress|wheat|meadow|shrub|plant|canopy|garden|bloom|rye|oats|pasture|leaves|leaf").search(label): return "植被"
	if RegEx.create_from_string("(?i)backdrop|bank|bedrock|cliff|ridge|land|hill|rock|stone|wall|road|path|water|ground|shore|coast|slope|terrain|step|bridge|quay|pier|river|trail|floor|lake|canal|island|beach|field|peak|mount|plain|bluff|soil|sand|sea_|climb|route|ravine|scree|passage|drift|causeway|marsh|escarpment|levee|breakwater|berth|snow|glaci|ice_|knoll|verge|valley|climb|^far_|^deep_|^outer_|^highlands|^moor|^shelf|^skerries|^weir").search(label): return "地形"
	return "装饰"
