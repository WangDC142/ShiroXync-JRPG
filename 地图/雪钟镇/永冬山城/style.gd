extends RefCounted
const CLAY=preload("res://地图/雪钟镇/永冬山城/材质/白瓷.gdshader")
const GLASS=preload("res://地图/雪钟镇/永冬山城/材质/薄玻璃.gdshader")
const TONES={
"Powder":"f9fbff","HardSnow":"d6dfe3","Snow":"fbfcff","Frost":"d7e2e6","Roof":"8c9ba6","Slate":"657786","Slab":"b4bdc4","Fir":"647a81","Bark":"655e5a","Branch":"737474","Cliff":"8895a0","Rock":"778591","BlueRock":"667684","Ice":"829da8","Hoar":"b1c7d2","Path":"b6b1a9","Kerb":"a2a7a9","CutStone":"b4b8ba","Arch":"d5d7d5","Under":"727e87","Timber":"887f76","LightWood":"b5a99a","Panel":"b4b2aa","Iron":"4f5b64","Metal":"536370","Lead":"74818a","Wire":"6f7982","Bronze":"a28b70","Copper":"ac8568","Glow":"ffd594","Fold":"f6e6d1","Blossom":"d89384","Banner":"8a635e","Golden":"dbb179","Etch":"778992","Rope":"837865","Flint":"99a1a6","Stone":"b5b8b7","Lime":"ebe8df","Oak":"877e76","Wood":"a19789","Frame":"65717c","Brass":"a28c76","Enamel":"efeee6","Inside":"dfded6","Plaster":"dfdfd8","Floor":"c1b9ac","Joint":"919797","Cap":"ced1ce","Beam":"747674","Pane":"788994","Shadow":"454f5a","Reveal":"737c83","Glass":"8193a0","Crystal":"ccdde5","ClearGlass":"b3c6cf","VaultGlass":"aabec8","Leaf":"778781","Sage":"88988c","Sprout":"adb6a3","Pine":"95998f","Milk":"dddcd5"}
var materials={}
var runtime=[]
var host
var world_rows=[]
var sun
var night=false
var indoor=-1
var active_floor=0
var viewmode=0
var floor_spec=Vector4.ZERO
var nav
func paint(tag,cut=0,collider=true):
	var isglass=tag in ["VaultGlass","Crystal","ClearGlass"]
	var key=tag+"_"+str(cut)+"_"+str(collider)
	if cut!=0:key+="_"+str(floor_spec)
	if materials.has(key):return materials[key]
	var m=ShaderMaterial.new()
	m.shader=GLASS if isglass else CLAY
	m.set_shader_parameter("tint",Color(TONES.get(tag,"b3b8b9")))
	m.set_shader_parameter("section",cut)
	m.set_shader_parameter("cut",floor_spec)
	m.set_shader_parameter("street",collider)
	m.set_shader_parameter("dark",1. if night else 0.)
	if isglass:
		m.set_shader_parameter("density",.24 if tag=="ClearGlass" else .36)
	else:
		var v=0
		if tag=="Path":v=1
		elif tag in ["Snow","HardSnow","Powder"]:v=2
		elif tag=="Ice":v=3
		elif tag in ["Cliff","Rock","BlueRock"]:v=4
		m.set_shader_parameter("finish",v)
		if tag in ["Glow","Glass","Pane","Enamel","Golden"]:
			m.set_shader_parameter("glow",1.13 if tag=="Glow" else (.072 if tag in ["Pane","Glass"] else .026))
	materials[key]=m
	runtime.append(m)
	return m

func update_light(dusk):
	night=dusk
	for key in materials:
		var m=materials[key]
		m.set_shader_parameter("dark",1. if night else .0)
		if key.begins_with("Glass_") or key.begins_with("Pane_"):
			m.set_shader_parameter("tint",Color("ffd49c" if night else "8193a0"))
			m.set_shader_parameter("glow",.81 if night else .072)
	var sky=host.get_node("Sky").environment
	sky.ambient_light_color=Color("a1b5d1" if night else "d1e0f2")
	sky.ambient_light_energy=.415 if night else .545
	sky.background_color=Color("4a6079" if night else "d2e1e8")
	sky.fog_light_color=Color("5c7391" if night else "c9dce6")
	sun.light_color=Color("a5bfe9" if night else "fff2d8")
	sun.light_energy=.265 if night else .535

func assign(o,code=0):
	if not o.mesh:return
	for i in o.mesh.get_surface_count():
		var mat=o.mesh.surface_get_material(i)
		if mat==null:continue
		var tag=str(mat.resource_name).get_slice(".",0)
		o.set_surface_override_material(i,paint(tag,code))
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
	ALBEDO=mix(vec3(.43,.48,.54),vec3(.778,.814,.84),up_s)+dust_s;
	ROUGHNESS=.985;
	""")
	RenderingServer.shader_set_code(rid,code)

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
			var paintbase=paint(key)
			var artmat=paintbase.duplicate()
			var bounds=nav.types[k-1].bounds
			artmat.set_shader_parameter("mass",Vector4(bounds[0][0],bounds[1][0],bounds[0][2],bounds[1][1]))
			materials[key+"_mass"+str(k)]=artmat
			runtime.append(artmat)
			result.surface_set_material(result.get_surface_count()-1,artmat)
		grouped[k]=result
	var obj=MeshInstance3D.new()
	obj.name="StreetElevation"
	obj.mesh=grouped[k]
	home.add_child(obj)
	simplified.append(obj)

func install(scene):
	host=scene
	nav=host.nav
	sun=host.get_node("Sun")
	_terrain(host.get_node("Terrain3D"))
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
	update_light(false)
func section(i,f,mode):
	indoor=i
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

func focus(point):
	for m in runtime:m.set_shader_parameter("eye",point)
