extends RefCounted
const CLAY=preload("res://地图/雪钟镇/永冬山城/材质/山城绘色.gdshader")
const GLASS=preload("res://地图/雪钟镇/永冬山城/材质/山城玻璃.gdshader")
const PAINT="res://地图/雪钟镇/永冬山城/材质/纹理/"
const SURF=preload("res://程序/系统/资源路径.gd")
const SWATCH={
"Powder":["wind_snow","f6f8ff",3.1,0.94,Vector3(0.8673,0.8779,0.9650)],
"HardSnow":["wind_snow","c9d9e5",3.1,0.94,Vector3(0.8673,0.8779,0.9650)],
"Snow":["wind_snow","f3f7ff",3.1,0.94,Vector3(0.8673,0.8779,0.9650)],
"Frost":["wind_snow","cddfea",3.1,0.94,Vector3(0.8673,0.8779,0.9650)],
"Hoar":["wind_snow","a4c8d7",3.1,0.94,Vector3(0.8673,0.8779,0.9650)],
"Path":["hearth_setts","ac9987",3.0,0.96,Vector3(0.5391,0.5172,0.5329)],
"Kerb":["hearth_setts","80787a",3.0,0.96,Vector3(0.5391,0.5172,0.5329)],
"Slab":["hearth_setts","b5a79c",3.0,0.96,Vector3(0.5391,0.5172,0.5329)],
"Under":["hearth_setts","505360",3.0,0.96,Vector3(0.5391,0.5172,0.5329)],
"Ice":["deep_ice","49a2b8",4.3,0.8,Vector3(0.0927,0.4733,0.5659)],
"Crystal":["deep_ice","c6e5f4",4.3,0.8,Vector3(0.0927,0.4733,0.5659)],
"ClearGlass":["deep_ice","83ccd9",4.3,0.8,Vector3(0.0927,0.4733,0.5659)],
"VaultGlass":["deep_ice","89c1d5",4.3,0.8,Vector3(0.0927,0.4733,0.5659)],
"Stone":["ashlar","958f8b",2.12,0.96,Vector3(0.5009,0.4982,0.5504)],
"Arch":["ashlar","beb7ac",2.12,0.96,Vector3(0.5009,0.4982,0.5504)],
"CutStone":["ashlar","878594",2.12,0.96,Vector3(0.5009,0.4982,0.5504)],
"Flint":["ashlar","827c78",2.12,0.96,Vector3(0.5009,0.4982,0.5504)],
"BlueRock":["ashlar","506071",2.12,0.96,Vector3(0.5009,0.4982,0.5504)],
"Rock":["ashlar","616b76",2.12,0.96,Vector3(0.5009,0.4982,0.5504)],
"Cliff":["ashlar","6d7480",2.12,0.96,Vector3(0.5009,0.4982,0.5504)],
"Cap":["ashlar","bfb4a3",2.12,0.96,Vector3(0.5009,0.4982,0.5504)],
"Lime":["chalk","eed7ad",2.6,0.85,Vector3(0.9134,0.8432,0.7473)],
"Plaster":["chalk","ead6b5",2.6,0.85,Vector3(0.9134,0.8432,0.7473)],
"Inside":["chalk","e8cba2",2.6,0.85,Vector3(0.9134,0.8432,0.7473)],
"Milk":["chalk","e3d9ba",2.6,0.85,Vector3(0.9134,0.8432,0.7473)],
"Enamel":["chalk","f8e6b7",2.6,0.85,Vector3(0.9134,0.8432,0.7473)],
"Fold":["chalk","ffe7c6",2.6,0.85,Vector3(0.9134,0.8432,0.7473)],
"Slate":["shingle","284960",2.22,0.99,Vector3(0.2730,0.3358,0.4124)],
"Roof":["shingle","2f5364",2.22,0.99,Vector3(0.2730,0.3358,0.4124)],
"Frame":["shingle","35455a",2.22,0.99,Vector3(0.2730,0.3358,0.4124)],
"Shadow":["shingle","282331",2.22,0.99,Vector3(0.2730,0.3358,0.4124)],
"Reveal":["shingle","463331",2.22,0.99,Vector3(0.2730,0.3358,0.4124)],
"Wood":["larch","ad6c42",2.15,0.97,Vector3(0.5796,0.3659,0.2438)],
"LightWood":["larch","c88d58",2.15,0.97,Vector3(0.5796,0.3659,0.2438)],
"Timber":["larch","75482f",2.15,0.97,Vector3(0.5796,0.3659,0.2438)],
"Oak":["larch","704328",2.15,0.97,Vector3(0.5796,0.3659,0.2438)],
"Beam":["larch","52322a",2.15,0.97,Vector3(0.5796,0.3659,0.2438)],
"Panel":["larch","b8744b",2.15,0.97,Vector3(0.5796,0.3659,0.2438)],
"Floor":["larch","b97d50",2.15,0.97,Vector3(0.5796,0.3659,0.2438)],
"Joint":["larch","69432d",2.15,0.97,Vector3(0.5796,0.3659,0.2438)],
"Post":["larch","71452e",2.15,0.97,Vector3(0.5796,0.3659,0.2438)],
"Rope":["larch","9f774d",2.15,0.97,Vector3(0.5796,0.3659,0.2438)],
"Bark":["larch","614238",2.15,0.97,Vector3(0.5796,0.3659,0.2438)],
"Branch":["larch","704536",2.15,0.97,Vector3(0.5796,0.3659,0.2438)],
"Banner":["oxblood","b33d30",2.16,0.9,Vector3(0.5378,0.2663,0.2319)],
"Blossom":["oxblood","f87169",2.16,0.9,Vector3(0.5378,0.2663,0.2319)],
"Golden":["brass","f2bc55",1.75,0.7,Vector3(0.7229,0.4956,0.2704)],
"Bronze":["brass","ad6c36",1.75,0.7,Vector3(0.7229,0.4956,0.2704)],
"Brass":["brass","c48a42",1.75,0.7,Vector3(0.7229,0.4956,0.2704)],
"Copper":["brass","ce6f36",1.75,0.7,Vector3(0.7229,0.4956,0.2704)],
"Glow":["brass","f2b34c",1.75,0.7,Vector3(0.7229,0.4956,0.2704)],
"Etch":["brass","68412c",1.75,0.7,Vector3(0.7229,0.4956,0.2704)],
"Metal":["rivets","3e4148",2.38,0.55,Vector3(0.3356,0.2538,0.2390)],
"Iron":["rivets","32343e",2.38,0.55,Vector3(0.3356,0.2538,0.2390)],
"Lead":["rivets","434b5a",2.38,0.55,Vector3(0.3356,0.2538,0.2390)],
"Wire":["rivets","493a35",2.38,0.55,Vector3(0.3356,0.2538,0.2390)],
"Recess":["rivets","28202a",2.38,0.55,Vector3(0.3356,0.2538,0.2390)],
"Fir":["wash","204c49",1.81,0.62,Vector3(0.8897,0.8345,0.7666)],
"Pine":["wash","225248",1.81,0.62,Vector3(0.8897,0.8345,0.7666)],
"Leaf":["wash","39754d",1.81,0.62,Vector3(0.8897,0.8345,0.7666)],
"Sage":["wash","71a754",1.81,0.62,Vector3(0.8897,0.8345,0.7666)],
"Sprout":["wash","a7c854",1.81,0.62,Vector3(0.8897,0.8345,0.7666)],
"Pane":["glass","3d6c83",1.91,0.6,Vector3(0.3680,0.3767,0.3889)],
"Glass":["glass","528492",1.91,0.6,Vector3(0.3680,0.3767,0.3889)],
}
const FIELD=preload("res://地图/雪钟镇/永冬山城/材质/积雪分布.res")
const SPRUCE=preload("res://地图/雪钟镇/永冬山城/街区/庭院雪松.res")
var cache={}
var materials={}
var glazing=[]
var owners={}
var coatings={}
var active_groups={}
# Compatibility allocates instance uniforms for hidden meshes, too. Share
# a material per finish within one building and retain shared texture RIDs.
func bind_group(pieces):
	var first=pieces[0]
	coatings[first]={}
	for mesh in pieces:
		owners[mesh]=first
		for i in mesh.mesh.get_surface_count():
			var base=mesh.get_active_material(i)
			if base is ShaderMaterial:
				mesh.set_surface_override_material(i,scoped(mesh,base))

func scoped(mesh,base):
	if not owners.has(mesh):return base
	var first=owners[mesh]
	var variants=coatings[first]
	if not variants.has(base):
		var m=base.duplicate()
		m.set_shader_parameter("lane_occluder",active_groups.has(first))
		m.set_shader_parameter("whole_building",indoor<0 and first in simplified)
		variants[base]=m
		if m.shader==GLASS:glazing.append(m)
	return variants[base]

func set_group(first,enabled):
	if enabled:active_groups[first]=true
	else:active_groups.erase(first)
	var whole=indoor<0 and first in simplified
	for m in coatings[first].values():
		m.set_shader_parameter("lane_occluder",enabled)
		m.set_shader_parameter("whole_building",whole)

var host
var world_rows=[]
var sun
var night=false
var indoor=-1
var active_floor=0
var viewmode=0
var floor_spec=Vector4.ZERO
var nav
func paint(tag,cut=0):
	var isglass=tag in ["VaultGlass","Crystal","ClearGlass"]
	var key=tag+"_"+str(cut)
	if cut!=0:key+="_"+str(floor_spec)
	if materials.has(key):return materials[key]
	var data=SWATCH.get(tag,SWATCH["Wood"])
	if not SWATCH.has(tag):print("UNMAPPED ",tag)
	var m=ShaderMaterial.new()
	m.shader=GLASS if isglass else CLAY
	m.set_shader_parameter("tint",Color(data[1]))
	m.set_shader_parameter("section",cut)
	m.set_shader_parameter("cut",floor_spec)
	if isglass:
		m.set_shader_parameter("density",.22 if tag=="ClearGlass" else .31)
	else:
		m.set_shader_parameter("valley_field",FIELD)
		var k=data[0]
		var local=k not in ["rivets","glass","wash"]
		if not cache.has(k):
			var albedo=PAINT+k+".png" if local else SURF.surface(k+".png")
			var nm=PAINT+k+"_n.png" if local else SURF.surface(k+"_n.png")
			cache[k]=[load(albedo),load(nm)]
		m.set_shader_parameter("paint_tex",cache[k][0])
		m.set_shader_parameter("relief",cache[k][1])
		m.set_shader_parameter("span",data[2])
		m.set_shader_parameter("contrast",data[3])
		m.set_shader_parameter("average",data[4])
		m.set_shader_parameter("grain",.22 if tag in ["Snow","Powder","Path","Frost"] else .59)
		m.set_shader_parameter("lamp",2. if tag=="Glow" else (1. if tag in ["Pane","Glass"] else 0.))
		m.set_shader_parameter("room_light",1. if cut!=0 or tag in ["Floor","Inside","Plaster"] else 0.)
		var finish=0
		if tag=="Path":finish=1
		elif k=="wind_snow":finish=2
		elif tag=="Ice":finish=3
		elif k=="larch":finish=4
		elif k=="chalk":finish=5
		elif k=="brass":finish=6
		elif k=="ashlar" or tag=="Kerb":finish=7
		m.set_shader_parameter("finish",finish)
	materials[key]=m
	return m
func update_light(dusk):
	night=dusk
	RenderingServer.global_shader_parameter_set("night_mix",1. if dusk else 0.)
func assign(o,code=0):
	if not o.mesh:return
	for i in o.mesh.get_surface_count():
		var mat=o.mesh.surface_get_material(i)
		if mat==null:continue
		var tag=str(mat.resource_name).get_slice(".",0)
		o.set_surface_override_material(i,scoped(o,paint(tag,code)))
		if tag in ["ClearGlass","VaultGlass","Crystal","Ice","Path","Hoar"]:o.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

func _terrain(t):
	t.clipmap_target=host
	t.mesh_size=256
	t.mesh_lods=3
	if DisplayServer.get_name()=="headless":return
	var rid=t.material.get_shader_rid()
	var code=RenderingServer.shader_get_code(rid)
	if not "ALBEDO = vec3(0.2);" in code:return
	code=code.replace("ALBEDO = vec3(0.2);","""
	float up_s=smoothstep(.43,.91,w_normal.y);
	float dust_s=.013*sin(v_vertex.x*1.71+sin(v_vertex.z*1.14))+.019*sin(v_vertex.z*.674);
	vec3 stone=texture(snow_rock,v_vertex.xz*.23).rgb;
	vec3 snow=texture(snow_diffuse,v_vertex.xz*.26).rgb;
	vec3 mountain=mix(stone*vec3(.87,.98,1.12),snow*vec3(.69,.76,.85),up_s)+dust_s;
	float mist=smoothstep(29.,91.,distance(CAMERA_POSITION_WORLD,v_vertex));
	ALBEDO=mountain*.69*(1.-mist);
	EMISSION=mix(mountain*mix(vec3(.50,.58,.71),vec3(.14,.20,.34),night_mix),mix(vec3(.72,.82,.92),vec3(.13,.19,.32),night_mix),mist);
	ROUGHNESS=.985;
	""")
	code=code.replace("shader_type spatial;","shader_type spatial;\nglobal uniform float night_mix;\nuniform sampler2D snow_diffuse:source_color,filter_linear_mipmap_anisotropic,repeat_enable;\nuniform sampler2D snow_rock:source_color,filter_linear_mipmap_anisotropic,repeat_enable;")
	RenderingServer.shader_set_code(rid,code)
	cache["mountains"]=[load(PAINT+"wind_snow.png"),load(SURF.surface("schist.png"))]
	var mr=t.material.get_material_rid()
	RenderingServer.material_set_param(mr,"snow_diffuse",cache["mountains"][0].get_rid())
	RenderingServer.material_set_param(mr,"snow_rock",cache["mountains"][1].get_rid())

var simplified=[]
var grouped={}
func combine(home,rows,k):
	# Cache a static display mesh per archetype. Every original furnishing, leaf and pivot stays available for section views.
	var tools={}
	var cached=grouped.has(k)
	for row in rows:
		var use=not (row[3] in ["Door","InteriorDoor","ClockFace","SnowBell"]) and (row[2]!=3 or k==7)
		row.append(use)
		if not use or cached:continue
		var owner=row[0]
		var meshes=owner.find_children("*","MeshInstance3D",true,false)
		if owner is MeshInstance3D:meshes.append(owner)
		for m in meshes:
			if not m.mesh:continue
			var tr=home.global_transform.affine_inverse()*m.global_transform
			for j in m.mesh.get_surface_count():
				var base=m.mesh.surface_get_material(j)
				if not base:continue
				var tag=str(base.resource_name).get_slice(".",0)
				if not tools.has(tag):
					var s=SurfaceTool.new()
					s.begin(Mesh.PRIMITIVE_TRIANGLES)
					tools[tag]=s
				tools[tag].append_from(m.mesh,j,tr)
	if not cached:
		var result=ArrayMesh.new()
		for key in tools:
			var s=tools[key]
			s.commit(result)
			result.surface_set_material(result.get_surface_count()-1,paint(key))
		grouped[k]=result
	var obj=MeshInstance3D.new()
	obj.name="StreetElevation"
	obj.mesh=grouped[k]
	home.add_child(obj)
	simplified.append(obj)

func install(scene):
	host=scene
	nav=host.nav
	sun=host.get_node_or_null("Sun")
	_terrain(host.get_node("Terrain3D"))
	host.get_node("Trees").find_child("GardenFirs",true,false).mesh=SPRUCE
	for name in ["Land","Houses","Village","Trees"]:
		for o in host.get_node(name).find_children("*","MeshInstance3D",true,false):assign(o)
	for i in nav.lots.size():
		var l=nav.lots[i]
		var obj=host.get_node("Houses/"+l.id)
		var building=obj.get_child(0)
		var cats={}
		var all_lanes=[]
		for item in l.model.parts:cats[item.id]=item
		for group in building.get_children():
			if group.name=="Outer" or group.name=="Inner":
				for floor_node in group.get_children():
					var fl=1 if "01" in floor_node.name else 0
					var roof="Roof" in floor_node.name
					all_lanes.append([floor_node,fl,0 if roof else (1 if group.name=="Outer" else 2),null])
			elif group.name=="Accessories":
				for obj2 in group.get_children():
					var part=cats.get(str(obj2.name))
					if part==null:continue
					var kind=0 if part.category in ["屋顶","钟楼"] else (3 if part.category in ["陈设","内门","楼梯"] else 4)
					all_lanes.append([obj2,int(part.floor),kind,part.type])
		world_rows.append(all_lanes)
		combine(obj,all_lanes,int(l.building))
	section(-1,0,0)
	update_light(Journey.dusk)
func section(i,f,mode):
	var at_door=(indoor<0)!=(i<0)
	indoor=i
	if at_door:
		for first in active_groups.keys():set_group(first,true)
	viewmode=mode
	active_floor=f
	for j in nav.lots.size():
		var current=i==j
		var lot=nav.lots[j]
		var pg=mode==1
		var off=mode==2
		var upper=f==1 and current
		var height=lot.org.y+(3.74 if upper else 0.)
		var r=lot.slabs[0]
		floor_spec=Vector4(lot.org.x,height,lot.org.z,(r[3]-r[1])*.5)
		var home=host.get_node("Houses/"+lot.id)
		home.visible=not off
		var fast=not pg and not current and not off
		simplified[j].visible=fast
		for row in world_rows[j]:
			var obj=row[0]
			var g=row[2]
			var fl=row[1]
			var code=0
			var vis=true
			if pg or current:
				vis=(g!=0 and fl<=(f if current else 0))
				if g in [1,2] or g==4:code=3 if pg else 1
				if g==4 and row[3] in ["BellSign","ShopSign","Chimney","Canopy","CanopyGlass","Shutter","ClockFace","Louvre"]:vis=false
				if upper and fl==0 and g in [3,4] and row[3] not in ["Stair","StairRail"]:vis=false
				if g==3 and row[3] in ["InteriorDoor"]:code=3 if pg else 1
			elif g==3 and int(lot.building)!=7:vis=false
			obj.visible=vis and not (fast and row[4])
			if obj.get_meta("section_code",0)!=code or (code!=0 and obj.get_meta("section_height",-100.)!=height):
				if obj is MeshInstance3D:assign(obj,code)
				for t in obj.find_children("*","MeshInstance3D",true,false):assign(t,code)
				obj.set_meta("section_code",code)
				obj.set_meta("section_height",height)
	host.get_node("Houses").visible=mode!=2
	host.get_node("Village").visible=mode==0
	host.get_node("Trees").visible=mode==0 and host.trees

# Transparent panes render after the lens in Compatibility. Match its
# feather and timing, without changing the glass of neighbouring houses.
func sync_glass(weather):
	if not weather.lane_cam:return
	var depth=weather.lens.get_shader_parameter("lane_depth")
	var opacity=weather.lens.get_shader_parameter("lane_opacity") if depth>0. else 0.
	for m in glazing:
		m.set_shader_parameter("lane_opacity",opacity)
		if opacity>0.:m.set_shader_parameter("lane_window",weather.lens.get_shader_parameter("lane_window"))
