extends RefCounted
## All outer shells, inner shells, fitted furniture and street furniture share this palette.
const MAIN = preload("res://地图/风铃渡/双溪镇/材质/河港表面.gdshader")
const TREE = preload("res://地图/风铃渡/双溪镇/材质/树影.gdshader")
const MAP = preload("res://地图/风铃渡/双溪镇/地形/街巷铺装.res")
const PAVEMENT = preload("res://地图/风铃渡/双溪镇/材质/街巷地表.gdshaderinc")
const KERB = preload("res://地图/风铃渡/双溪镇/材质/岸沿.gdshader")
const BORDERS = preload("res://地图/风铃渡/双溪镇/街区/街边花草.tres")
const CARDS = preload("res://地图/风铃渡/双溪镇/街区/植被.tres")
const TEX = "res://地图/公共资源/贴图/"
# Tile width in metres, natural pigment, tint, gain, surface family and relief.
const SURFACES={
	"SignFace":["其他/lacquer",1.84,.48,"8d4829",.77,0,.16],
	"Basket":["其他/basket",.82,.86,"e4bb93",1.,0,.27],
	"Ochre":["其他/sackcloth",.76,.36,"efa52f",1.03,10,.15],
	"CanvasTrim":["其他/sackcloth",.91,.56,"ffe3ae",.94,10,.17],
	"Roof":["屋顶/slate",2.22,1.,"ffffff",1.03,1,.52],
	"ClayRoof":["屋顶/tile",2.02,1.,"ffebe1",1.06,1,.51],
	"MossRoof":["屋顶/slate",2.22,1.,"b5e6be",1.16,1,.49],
	"SchoolRoof":["屋顶/slate",2.18,1.,"bbd8ff",1.11,1,.50],
	"Slate":["屋顶/slate",2.22,1.,"c7daff",1.04,1,.48],
	"Stone":["墙面/wall",2.12,1.,"fff9ee",1.08,0,.52],
	"Cap":["石材/granite",2.65,.73,"ffe5c0",1.14,0,.35],
	"Lime":["墙面/lime",2.60,1.,"fff9ed",1.01,0,.25],
	"Plaster":["墙面/lime",2.6,1.,"ffeddb",.96,0,.29],
	"Inside":["墙面/lime",2.6,1.,"ffe9c8",1.07,0,.24],
	"Wood":["木材/cedar",2.15,1.,"ffe5c0",.95,0,.32],
	"Oak":["木材/oak",2.15,1.,"fce4d1",.91,0,.36],
	"Frame":["木材/oak",2.15,1.,"d8c2b4",.79,0,.35],
	"Door":["木材/cedar",2.15,1.,"f8c391",.96,3,.43],
	"Floor":["木材/oak",2.8,1.,"ffedd2",1.24,0,.32],
	"Panel":["木材/oak",2.15,1.,"ffead4",1.06,2,.30],
	"Shutter":["木材/cedar",2.15,1.,"ffffff",1.,11,.36],
	"Lead":["石材/schist",1.81,.51,"6d7972",.78,0,.19],
	"Joint":["墙面/wall",2.1,.65,"706053",.77,0,.29],
	"Reveal":["木材/oak",2.,.85,"62443b",.75,0,.14],
	"Iron":["石材/schist",1.63,.4,"544b46",.76,0,.17],
	"Brass":["其他/bronzebell",.83,.61,"ffd792",.93,0,.21],
	"Cloth":["墙面/lime",1.35,.34,"fff0d3",1.13,10,.1],
	"Accent":["墙面/lime",1.8,.3,"347c7a",1.08,10,.12],
	"Russet":["墙面/lime",1.8,.28,"c44b31",1.06,10,.14],
	"Leaf":["地表/moss",1.72,1.,"eeffaf",1.34,0,.24],
	"Paper":["墙面/lime",1.54,.6,"ffe7b9",1.08,0,.11],
	"Glass":["石材/granite",1.62,.5,"ffffff",1.,8,.07],
	"StarGlass":["石材/granite",1.85,.46,"ffffff",1.,12,.05],
	"Lantern":["其他/lamp",1.,.18,"f4c67f",.91,0,.08],
	"Water":["水面与天空/ripples",2.2,.0,"ffffff",1.,9,.02],
	"Valley":["墙面/wall",2.12,1.,"fff9ee",1.03,4,.48],
	"Paving":["石材/granite",4.05,.77,"ffe7bd",.86,15,.26],
	"Bridge":["地表/setts",3.78,.93,"e1e7e9",.96,16,.34],
	"Cliff":["石材/schist",4.31,1.,"c6d3bb",.96,4,.44],
	"Pier":["木材/oak",2.15,1.,"ffe6ca",1.01,7,.41],
	"Falls":["地表/setts",2.,0.,"ffffff",1.,6,.0],
	"FountainPaving":["地表/setts",2.8,1.,"fff2dd",1.1,0,.37],
	"Apple":["墙面/lime",1.15,.24,"da4c28",1.18,13,.1],
	"Pear":["地表/moss",1.35,.35,"c7cb44",1.18,13,.1],
	"Apricot":["墙面/lime",1.35,.29,"ffa63a",1.21,13,.1],
	"Canvas":["其他/sackcloth",1.21,.53,"ffebc7",.84,14,.15],
	"WineCanvas":["其他/sackcloth",1.21,.47,"d85836",.95,14,.15],
	"TealCanvas":["其他/sackcloth",1.21,.47,"318582",.91,14,.15],
	"Violet":["墙面/lime",1.33,.29,"8863ac",1.1,10,.1],
	"Petal":["墙面/lime",.95,.28,"ffe9a4",1.3,0,.11]
}
const ENAMELS={"Enamel":"112b3e","Ridge":"68818b","Gold":"e8b45b","Ivory":"ffedb1","Bronze":"b67b42","Shade":"302933","Teal":"327072","GateTimber":"855239","GateDark":"463024"}
const ROOFS={"P01":"SchoolRoof","P02":"Roof","P03":"ClayRoof","P04":"MossRoof","P05":"ClayRoof","P06":"Roof","P08":"MossRoof","P09":"Slate","P11":"MossRoof","P12":"ClayRoof","P13":"Roof","P14":"ClayRoof","P15":"Roof","P16":"ClayRoof"}
var edge_material:ShaderMaterial
var finishes={}
var cards={}
var paths={}
var textures={}
var host
var section_floor=Vector3.ZERO
var section_span=Vector2.ZERO

func install(scene):
	host=scene
	var land=host.get_node("Terrain3D")
	land.clipmap_target=host
	land.mesh_size=256
	land.mesh_lods=3
	if DisplayServer.get_name()!="headless":
		_paint_land(land)
	for piece in host.get_node("Crossings").find_children("*","MeshInstance3D",true,false):
		var key="Valley"
		var label=str(piece.name)
		if label.begins_with("Edge_"):key="Edge"
		elif label=="Falls":key="Falls"
		elif label.begins_with("Pier"):key="Pier"
		elif label in ["BankRocks","Foothills","FallsRock"]:key="Cliff"
		elif label in ["B1_Orchard","B2_Scholars","B4_Lake"]:key="Bridge"
		elif "Steps" in label or "Stairs" in label or "Towpath_" in label:key="Paving"
		piece.material_override=edge_material if key=="Edge" else finish(key,0)
		if key=="Edge":piece.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for holder in [host.get_node("Houses"),host.get_node("Street")]:
		for mesh in holder.find_children("*","MeshInstance3D",true,false):
			apply(mesh,0)
	plant()

func _paint_land(land):
	# Keep the clipmap and terrain normals from Terrain3D. The same include paints
	# its geometry and the thin GLB strips at the banks, without an extra floor.
	var rid=land.material.get_shader_rid()
	var code=RenderingServer.shader_get_code(rid)
	if not code.contains("ALBEDO = vec3(0.2);"):
		push_warning("Terrain3D grey branch changed. Using its built-in clay material.")
		return
	code=code.replace("void fragment() {",PAVEMENT.code+"\nvoid fragment() {")
	code=code.replace("ALBEDO = vec3(0.2);","""
	vec3 town_bump;
	vec3 town_tint=brook_path(v_vertex.xz,town_bump);
	vec3 town_cliff=texture(town_rock,vec2(abs(w_normal.x)>abs(w_normal.z)?v_vertex.z:v_vertex.x,-v_vertex.y)/4.31).rgb;
	town_tint=mix(town_tint,town_cliff*vec3(.75,.79,.70),1.-smoothstep(.5,.925,w_normal.y));
	ALBEDO=town_tint*.94;
	EMISSION=town_tint*.053;
	NORMAL_MAP=town_bump;
	NORMAL_MAP_DEPTH=.32;
	ROUGHNESS=.97;
	""")
	RenderingServer.shader_set_code(rid,code)
	paths={"town_mask":MAP,"town_stone":load(TEX+"地表/setts.png"),"town_turf":load(TEX+"地表/moss.png"),"town_rock":load(TEX+"石材/schist.png"),"town_dirt":load(TEX+"地表/soil.png"),"stone_n":load(TEX+"地表/setts_n.png"),"grass_n":load(TEX+"地表/moss_n.png")}
	edge_material=ShaderMaterial.new()
	edge_material.shader=KERB
	for key in paths:
		RenderingServer.material_set_param(land.material.get_material_rid(),key,paths[key].get_rid())
		edge_material.set_shader_parameter(key,paths[key])

func finish(tag,mode):
	var key=tag+str(mode)
	if finishes.has(key):return finishes[key]
	var material=ShaderMaterial.new()
	material.shader=MAIN
	var spec=SURFACES.get(tag,["木材/cedar",2.15,.21,ENAMELS.get(tag,"c5a279"),1.16,0,.13])
	if tag in ["GateTimber","GateDark"]:spec=["木材/oak",2.15,.87,"ffdcba" if tag=="GateTimber" else "b29078",1.07,3,.33]
	for pair in [["paint",".png"],["relief","_n.png"]]:
		var path=TEX+spec[0]+pair[1]
		if tag=="Water" and pair[0]=="relief":path=TEX+"石材/granite_n.png"
		if not textures.has(path):textures[path]=load(path)
		material.set_shader_parameter(pair[0],textures[path])
	material.set_shader_parameter("repeat_m",spec[1])
	material.set_shader_parameter("pigment",spec[2])
	material.set_shader_parameter("dye",Color(spec[3]))
	material.set_shader_parameter("gain",spec[4])
	material.set_shader_parameter("family",spec[5])
	material.set_shader_parameter("relief_weight",spec[6])
	material.set_shader_parameter("luminous",{"Lantern":.26,"Gold":.086,"Brass":.036,"Ivory":.14,"Bronze":.09,"Glass":.08,"StarGlass":.15}.get(tag,.0))
	material.set_shader_parameter("slice",mode)
	if mode>0:
		material.set_shader_parameter("floor_point",section_floor)
		material.set_shader_parameter("span",section_span)
	finishes[key]=material
	return material

func apply(mesh,mode):
	var path=str(mesh.get_path())
	var lot=path.get_slice("/Houses/",1).get_slice("/",0)
	var outer="/Outer/" in path
	var stall="条篷果摊" in path
	for i in mesh.mesh.get_surface_count():
		var src=mesh.mesh.surface_get_material(i)
		var tag=str(src.resource_name) if src else "Stone"
		if tag=="Roof":tag=ROOFS.get(lot,"Roof")
		elif tag=="Glass":
			if "河灯" in path or "渡灯" in path:tag="Lantern"
			elif lot=="P01" or "RoseWindow" in path:tag="StarGlass"
		elif tag in ["Oak","Wood"] and outer:tag="Frame"
		elif "Shutter" in path and tag in ["Wood","Panel"]:tag="Shutter"
		elif "Door" in path and tag in ["Wood","Panel"]:tag="Door"
		elif "StarSeal" in path and tag in ["Cap","Lime"]:tag="Gold"
		elif "花槽" in path and tag=="Paper":tag="Petal"
		elif stall:
			# The original model shares one surface between fruit and pale canvas.
			# Family 14 splits them at counter height in the mesh's local space.
			if tag=="Accent":tag="WineCanvas" if fmod(absf(mesh.global_position.x),2.)<1. else "TealCanvas"
			elif tag=="Cloth":tag="Canvas"
			elif tag=="Brass":tag="Apricot"
			elif tag=="Leaf":tag="Pear"
		elif "客床" in path and tag=="Accent" and lot=="P03":tag="Russet"
		mesh.set_surface_override_material(i,finish(tag,mode))
func plant():
	var batches={}
	for row in CARDS.get_meta("cards")+BORDERS.get_meta("cards"):
		var key=row[0]
		if not batches.has(key):batches[key]=[]
		batches[key].append(row)
	for key in batches:
		var tex=load(TEX+"植被/"+key+".png")
		var mat=ShaderMaterial.new()
		mat.shader=TREE
		mat.set_shader_parameter("leaf_gain",{"ginkgo":.71,"maple":.8,"fir":.91,"bentpine":.91}.get(key,1.))
		mat.set_shader_parameter("card",tex)
		cards[key]=mat
		var mesh=QuadMesh.new()
		mesh.size=Vector2(float(tex.get_width())/tex.get_height(),1.)
		mesh.material=mat
		var mm=MultiMesh.new()
		mm.transform_format=MultiMesh.TRANSFORM_3D
		mm.mesh=mesh
		mm.instance_count=batches[key].size()
		for i in mm.instance_count:
			var r=batches[key][i]
			var pos=Vector3(r[1],r[2]+r[4]*.475,r[3])
			mm.set_instance_transform(i,Transform3D(Basis.IDENTITY.scaled(Vector3.ONE*r[4]),pos))
		var cluster=MultiMeshInstance3D.new()
		cluster.multimesh=mm
		cluster.name=key
		cluster.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_DOUBLE_SIDED if key in ["maple","bentpine","fir","ginkgo"] else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		host.get_node("Foliage").add_child(cluster)

func focus(at):
	for mat in finishes.values():mat.set_shader_parameter("focus_point",at)
	for mat in cards.values():mat.set_shader_parameter("focus_point",at)

func section(lot,house,level,entering):
	section_floor=house.position+Vector3.UP*3.74*level
	section_span=Vector2((lot.slabs[0][2]-lot.slabs[0][0])*.5,(lot.slabs[0][3]-lot.slabs[0][1])*.5)
	for mat in finishes.values():
		if mat.get_shader_parameter("slice")!=0:
			mat.set_shader_parameter("floor_point",section_floor)
			mat.set_shader_parameter("span",section_span)
	var shell=house.get_node("House")
	shell.get_node("Outer/Outer/Roof").visible=not entering
	house.get_node("Front").visible=not entering or level>0
	house.get_node("Room1").visible=entering and level==1
	house.get_node("Room0").visible=entering
	for path in ["Outer/Outer","Inner/Inner"]:
		var root=shell.get_node(path)
		if root.has_node("Floor_01"):root.get_node("Floor_01").visible=not entering or level==1
		for mesh in root.find_children("*","MeshInstance3D",true,false):
			var n=str(mesh.name)
			var cut=1
			if "Front" in n or "Canal" in n or "Bend" in n or "Court_" in n or "GardenWing" in n or "Arcade" in n or "Arch" in n or "Order" in n:cut=2
			if "Partition" in n:cut=3
			if "Slab" in n or "Landing" in n or "Walk" in n or "Apron" in n or "Steps" in n:cut=4
			apply(mesh,cut if entering else 0)
	for piece in shell.get_node("Accessories").get_children():
		var tag=piece.get_meta("kit","")
		var floor_no=piece.get_meta("storey",0)
		var service=tag in ["Lectern","LessonDesk","OfficeDesk","MagicBench","InteriorDoor"]
		var hide=tag in ["Chimney","AcademyPortal","RoofLight","GableVent","RainHood","Sign","RoseWindow","StarSeal","StreetPorch","CourtPorch","Bell"]
		if tag in ["Stair","StairRail"]:
			piece.visible=entering
			for mesh in piece.find_children("*","MeshInstance3D",true,false):
				apply(mesh,4 if entering else 0)
		elif service:piece.visible=entering
		# Display the complete façade below the cut, including the ground-floor entrance.
		elif entering:piece.visible=floor_no<level or (not hide and floor_no==level)
		else:piece.visible=true
		if tag in ["Window","Shutter","Door","Gallery","Balcony","InteriorDoor"]:
			var cut=1
			if is_equal_approx(piece.rotation.y,0.) and tag!="InteriorDoor":cut=2
			if tag=="InteriorDoor":cut=3
			if tag in ["Gallery","Balcony"]:cut=4
			for mesh in piece.find_children("*","MeshInstance3D",true,false):
				if mesh.name=="GalleryCover":mesh.visible=not entering
				apply(mesh,cut if entering else 0)