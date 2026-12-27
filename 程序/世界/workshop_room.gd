extends "res://程序/世界/academy_room.gd"

var host=Vector2(.53,-2.24)
var service=Vector2(.53,-.29)
var fire
var forge_material
var forge_spill
var flames=[]
var herbs=[]
var cat

func build_shop(id):
 room_key=id
 if id=="herbal":room_w=7.10
 assemble(load("res://地图/风铃渡/风铃渡城镇/建模/房屋/室内/"+id+".scn"))

func install_details():
 if room_key=="herbal":
  optics.shader=preload("res://特效/环境特效/herbal_lens.gdshader")
  optics.set_shader_parameter("focus",19.45)
  optics.set_shader_parameter("border",.186)
  for part in hall.get_children():
   for i in part.mesh.get_surface_count():
    var m=part.get_active_material(i)
    if m.shader.resource_path.get_file() in ["herbal_room.gdshader","herbal_blender.gdshader","herbal_craft.gdshader"]:
     m.set_shader_parameter("herb_cast",preload("res://地图/风铃渡/风铃渡城镇/建模/房屋/室内/herbal_cast.res"))
    if m.shader.resource_path.ends_with("herbal_room.gdshader"):
     var plaster=part.mesh.surface_get_name(i)=="lime"
     m.set_shader_parameter("relief",load("res://地图/公共资源/贴图/墙面/lime_n.png" if plaster else "res://地图/公共资源/贴图/木材/oak_n.png"))
    elif part.mesh.surface_get_name(i)=="granite":
     m.set_shader_parameter("weight",.89)
  cat=hall.get_node("Tabby")
  for i in 5:herbs.append(hall.get_node("Mint_"+str(i)))
 else:
  if room_key=="smith":
   forge_material=ShaderMaterial.new()
   forge_material.shader=load("res://特效/环境特效/smith_hearth.gdshader")
   var chimney=hall.get_node("Chimney")
   var noise_map=chimney.get_active_material(0).get_shader_parameter("noise_map")
   forge_material.set_shader_parameter("paint",chimney.get_active_material(0).get_shader_parameter("paint"))
   forge_material.set_shader_parameter("grain_map",noise_map)
   for surface in chimney.mesh.get_surface_count():chimney.set_surface_override_material(surface,forge_material)
   for key in ["Anvil_Stump","Anvil","Repair_Hammer","Tool_Rail","Water_Tub"]:
    var part=hall.get_node(key)
    var finish=ShaderMaterial.new()
    finish.shader=load("res://特效/环境特效/smith_station.gdshader")
    finish.set_shader_parameter("origin",part.position)
    finish.set_shader_parameter("paint",forge_material.get_shader_parameter("paint"))
    finish.set_shader_parameter("grain_map",noise_map)
    finish.set_shader_parameter("oak_map",load("res://地图/公共资源/贴图/木材/oak.png"))
    for i in part.mesh.get_surface_count():part.set_surface_override_material(i,finish)
   for key in ["Right_Display","Rear_Sideboard"]:
    var stand=hall.get_node(key)
    var display=ShaderMaterial.new()
    display.shader=load("res://特效/环境特效/smith_display.gdshader")
    display.set_shader_parameter("showcase",key=="Right_Display")
    display.set_shader_parameter("paint",forge_material.get_shader_parameter("paint"))
    display.set_shader_parameter("grain_map",noise_map)
    display.set_shader_parameter("oak_map",load("res://地图/公共资源/贴图/木材/oak.png"))
    for i in stand.mesh.get_surface_count():stand.set_surface_override_material(i,display)
   var counter_parts=["Service_Counter","Toolbench","Ledger","Cash_Box"]
   for key in counter_parts+["Steel_Billets","Repair_Tools"]:
    var item=hall.get_node(key)
    var intake=ShaderMaterial.new()
    intake.shader=load("res://特效/环境特效/smith_intake.gdshader")
    intake.set_shader_parameter("piece",{"Steel_Billets":0,"Repair_Tools":1}.get(key,counter_parts.find(key)))
    intake.set_shader_parameter("paint",forge_material.get_shader_parameter("paint"))
    intake.set_shader_parameter("grain_map",noise_map)
    intake.set_shader_parameter("oak_map",load("res://地图/公共资源/贴图/木材/oak.png"))
    for i in item.mesh.get_surface_count():item.set_surface_override_material(i,intake)
   for key in ["Armory","Greatsword_-1","Greatsword_1","Crest"]:
    var fixture=hall.get_node(key)
    var trophy=ShaderMaterial.new()
    trophy.shader=load("res://特效/环境特效/smith_trophy.gdshader")
    trophy.set_shader_parameter("origin",fixture.position)
    trophy.set_shader_parameter("paint",forge_material.get_shader_parameter("paint"))
    trophy.set_shader_parameter("grain_map",noise_map)
    trophy.set_shader_parameter("oak_map",load("res://地图/公共资源/贴图/木材/oak.png"))
    for i in fixture.mesh.get_surface_count():fixture.set_surface_override_material(i,trophy)
   var entry_parts=["Cask_L","Tub_L","Cask_R","Tub_R"]
   for key in entry_parts+["Delivery_Shield"]:
    var crate=hall.get_node(key)
    var entry_mat=ShaderMaterial.new()
    entry_mat.shader=load("res://特效/环境特效/smith_entry.gdshader")
    entry_mat.set_shader_parameter("item",2 if key=="Delivery_Shield" else entry_parts.find(key))
    entry_mat.set_shader_parameter("paint",load("res://地图/公共资源/贴图/木材/oak.png"))
    for i in crate.mesh.get_surface_count():crate.set_surface_override_material(i,entry_mat)
   var slate=hall.get_node("Floor_Slate")
   forge_spill=ShaderMaterial.new()
   forge_spill.shader=load("res://特效/环境特效/smith_slate.gdshader")
   forge_spill.render_priority=-116
   for i in slate.mesh.get_surface_count():
    if slate.mesh.surface_get_name(i)!="granite":continue
    var stone=slate.get_active_material(i).duplicate()
    forge_spill.set_shader_parameter("paint",stone.get_shader_parameter("paint"))
    stone.next_pass=forge_spill
    slate.set_surface_override_material(i,stone)
   for i in 3:
    var ribbon=hall.get_node("ForgeFlame"+str(i))
    var mat=ShaderMaterial.new()
    mat.shader=load("res://特效/环境特效/smith_flame.gdshader")
    mat.set_shader_parameter("paint",noise_map)
    mat.set_shader_parameter("layer",float(i))
    mat.render_priority=-110+i
    ribbon.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    ribbon.set_surface_override_material(0,mat)
    flames.append(mat)
  else:
   for i in 9:flames.append(hall.get_node("Fire_"+str(i)))
  fire=OmniLight3D.new()
  fire.position=Vector3(-4.09,1.56,-2.71)
  fire.light_color=Color("ff8a39")
  fire.omni_range=4.64
  if forge_material:
   fire.position=Vector3(-4.09,1.19,-2.62)
   fire.omni_range=3.92
   fire.light_color=Color("ff8236")
  add_child(fire)

func animate_details():
 if forge_material:
  var heat=1.+.047*sin(clock*4.8)+.024*sin(clock*8.13+.7)
  fire.light_energy=4.24*heat
  forge_material.set_shader_parameter("heat",heat)
  forge_spill.set_shader_parameter("heat",heat)
  for mat in flames:mat.set_shader_parameter("phase",clock)
 elif cat:
  optics.set_shader_parameter("hero_uv",lens.unproject_position(hero.global_position+Vector3.UP*.92)/lens.get_viewport().get_visible_rect().size)
  optics.set_shader_parameter("focus_strength",Journey.lens*.82)
  cat.scale.y=1.+.032*sin(clock*2.71)
  for i in herbs.size():herbs[i].rotation.z=.049*sin(clock*1.66+i*.72)
 else:
  fire.light_energy=2.02+.21*sin(clock*7.23)+.14*sin(clock*14.)
  for i in flames.size():
   flames[i].scale.y=.95+.19*sin(clock*6.7+i*3.4)+.11*sin(clock*10.3+i)
   flames[i].rotation.z=.13*sin(clock*5.1+.87*i)


func install_lamps():
 super.install_lamps()
 if room_key=="herbal":
  for light in get_children():
   if light is OmniLight3D:light.position.x-=signf(light.position.x)*.5
