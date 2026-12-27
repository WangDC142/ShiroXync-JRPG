extends Node3D
var land
var bridge=[]
var upper=[]
var boat=Node3D.new()
var surfaces={
 "oldroad":preload("res://地图/望雁古道/探索场景/古道/美术/setts.png"),
 "turf_map":preload("res://地图/望雁古道/探索场景/古道/美术/moss.png"),
 "dirt_map":preload("res://地图/望雁古道/探索场景/古道/美术/soil.png"),
 "cliff_map":preload("res://地图/望雁古道/探索场景/古道/美术/schist.png"),
 "sand_map":preload("res://地图/望雁古道/探索场景/古道/地表/河滩.png"),
 "splat_map":preload("res://地图/望雁古道/探索场景/古道/地表/分布.png")}
func _ready():
 land=$Goosefall/Terrain3D
 var anchor=Node3D.new()
 add_child(anchor)
 anchor.position=Vector3(38.4,1,38.4)
 land.clipmap_target=anchor
 land.mesh_size=256
 land.mesh_lods=3
 land.show_checkered=false
 land.show_grey=true
 var code=RenderingServer.shader_get_code(land.material.get_shader_rid())
 # Fixed relief for the reveal camera. Only the lens follows the traveller.
 # These profiles are anchored to the landings in routes.json, in world metres.
 code=code.replace("void vertex() {","global uniform vec3 player_world;\nvarying float cut_depth;\nvoid vertex() {\n cut_depth=0.;")
 code=code.replace("v_vertex.y = h;", """
 if(CAMERA_VISIBLE_LAYERS==262147u) {
  float x=v_vertex.x, z=v_vertex.z;
  float cap=h;
  // West chest, ridge above the switchback and high road.
  float west=smoothstep(6.4,8.6,x)*(1.-smoothstep(25.1,26.6,x))
    *smoothstep(31.65,33.08,z)*(1.-smoothstep(43.6,45.1,z));
  cap=mix(cap,min(cap,2.35+.035*max(z-33.,0.)),west);
  // Shore trail and the east bridge approach.
  float shore=smoothstep(10.4,12.5,x)*(1.-smoothstep(32.,34.,x))*smoothstep(46.5,47.8,z);
  cap=mix(cap,min(cap,-1.14+.04*max(z-47.,0.)),shore);
  float east=smoothstep(44.,45.9,x)*(1.-smoothstep(51.7,53.7,x))*smoothstep(34.5,36.,z);
  cap=mix(cap,min(cap,2.35+.04*max(z-36.,0.)),east);
  // The low trail curves behind the high bridge's east abutment.
  // Ease into its fixed profile under the span, leaving the upper road intact.
  if (player_world.y<2.35 && player_world.z<33.5) {
   float bend=3.*(1.-smoothstep(62.5,67.,x));
   float trail=smoothstep(61.,63.25,x)*(1.-smoothstep(71.25,73.5,x))
     *smoothstep(25.,26.75,z-bend)*(1.-smoothstep(30.5,33.5,player_world.z));
   cap=mix(cap,min(cap,.55+.025*max(z-32.,0.)),trail);
  }
  cut_depth=h-cap;
  h=cap;
 }
 v_vertex.y = h;""")
 code=code.replace("void fragment() {","""

uniform sampler2D oldroad : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D turf_map : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D dirt_map : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D cliff_map : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D sand_map : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D splat_map : filter_linear, repeat_disable;
uniform bool painted = true;
void fragment() {""")
 code=code.replace("ALBEDO = vec3(0.2);","""
 if(v_vertex.y < -3.56) { discard; }
 if(CAMERA_VISIBLE_LAYERS==262147u) {
  vec3 face=normalize(cross(dFdx(v_vertex),dFdy(v_vertex)));
  if(face.y<0.) face=-face;
  w_normal=normalize(mix(w_normal,face,smoothstep(.0,.12,cut_depth)));
  NORMAL=mat3(VIEW_MATRIX)*w_normal;
 }
 vec3 pt5=v_vertex;
 vec2 patch5=pt5.xz;
 vec3 masks5=texture(splat_map,patch5/76.8+vec2(.00048828125)).rgb;
 // The flattened bank must not inherit paving from the road overhead.
 if(patch5.x>60. && cut_depth>0.) masks5.r*=1.-smoothstep(.1,.85,cut_depth);
 bool east11=patch5.x>40.;
 float reach11=east11 ? patch5.x-74.88 : 9.6-patch5.x;
 float path11=(east11 ? 42.48 : 41.46)-2.7*smoothstep(1.,9.,reach11)-5.*smoothstep(10.,19.,reach11)+.5*smoothstep(19.,24.,reach11);
 float gap11=abs(patch5.y-path11)+.095*sin(patch5.x*2.7+patch5.y*3.1)+.065*cos(patch5.y*8.13-patch5.x*4.1);
 float dirt11=(1.-smoothstep(.90,1.66,gap11))*(1.-smoothstep(16.,21.,reach11));
 masks5=mix(masks5,vec3(dirt11,0.,.81+.07*cos(patch5.x*.82+patch5.y)),smoothstep(-1.65,.05,reach11));
 vec2 tile5=pt5.xz/2.8;
 vec3 grass5=texture(turf_map,tile5).rgb;
 vec3 path5=texture(dirt_map,tile5*.87).rgb;
 vec3 sand5=texture(sand_map,tile5*1.07).rgb;
 vec3 nw5=pow(abs(w_normal),vec3(4.0));
 nw5/=max(.001,nw5.x+nw5.y+nw5.z);
 vec3 rock5=texture(cliff_map,vec2(pt5.z,-pt5.y)/3.68).rgb*nw5.x
   +texture(cliff_map,vec2(pt5.x,-pt5.y)/3.68).rgb*nw5.z
   +texture(cliff_map,pt5.xz/3.68).rgb*nw5.y;
 float grit5=(grass5.g-.31)*.44;
 float field5=texture(turf_map,tile5*.257+vec2(.24,.6)).g;
 grass5*=mix(vec3(.82,.92,.98),vec3(1.17,1.14,1.06),smoothstep(.31,.72,field5));
 path5*=vec3(1.08,1.06,1.02);
 sand5*=vec3(.86,.93,1.);
 rock5*=vec3(.84,.85,.85);
 float stone5=1.-smoothstep(.61,.91,w_normal.y+grit5*.55);
 vec3 paving6=texture(oldroad,pt5.xz/3.).rgb;
 float worn6=smoothstep(.28,.49,field5+.12*sin(pt5.x*1.63+pt5.z*.5)+.18*cos(pt5.z*1.5-.4*pt5.x));
 path5=mix(path5,paving6,.68*worn6*smoothstep(.25,.9,masks5.r)*smoothstep(-.6,2.25,pt5.y));
 float pathweight5=smoothstep(.14,.86,masks5.r-grit5);
 float beach5=smoothstep(.05,.88,masks5.g+grit5*.52);
 vec3 soil5=mix(grass5,path5,pathweight5);
 soil5=mix(soil5,sand5,beach5*(1.-.64*pathweight5));
 soil5=mix(soil5,rock5,stone5*(1.-.84*pathweight5*smoothstep(.62,.79,w_normal.y)));
 soil5*=mix(vec3(.49,.61,.63),vec3(1.),smoothstep(-1.44,-.64,pt5.y));
 soil5*=.49+.62*masks5.b;
 ALBEDO=painted ? soil5 : mix(vec3(.36,.38,.395),vec3(.53,.535,.525),smoothstep(.56,.99,w_normal.y));
 """)
 RenderingServer.shader_set_code(land.material.get_shader_rid(),code)
 var surface_rid=land.material.get_material_rid()
 for key in surfaces:RenderingServer.material_set_param(surface_rid,key,surfaces[key].get_rid())
 var mm=StandardMaterial3D.new()
 mm.albedo_color=Color("b7b8b6")
 mm.roughness=1
 mm.cull_mode=BaseMaterial3D.CULL_DISABLED
 for m in $Goosefall/structures.get_children():
  if m is MeshInstance3D:
   if m.name.begins_with("Bridge"):bridge.append(m)
   if m.name.begins_with("Crossing") or m.name.begins_with("Pier"):upper.append(m)
   if m.name.begins_with("CaveShadow"):
    var dark=mm.duplicate()
    dark.albedo_color=Color("202626")
    m.material_override=dark
   elif m.name.begins_with("Water") or m.name.begins_with("Falls"):
    var water=mm.duplicate()
    water.albedo_color=Color("819fa6")
    m.material_override=water
   elif m.name.begins_with("CaveEdge"):
    var shade=mm.duplicate()
    shade.albedo_color=Color("44494a")
    m.material_override=shade
   elif m.name.begins_with("Islets"):
    var rock=mm.duplicate()
    rock.albedo_color=Color("959b9a")
    m.material_override=rock
   elif m.name.begins_with("Dock") or m.name.begins_with("Bollard"):
    m.free()
   else:m.material_override=mm
 setup_boat()
 compose()
 var events={}
 for e in Journey.surveys.passage.events:events[e[0]]=Vector3(e[2],e[3],e[4])
 # Seat the arch on the rear terrace, centred on the stair landing.
 $Ruins.position=Vector3(51.15,events.pilgrim.y,23.03)-Vector3(12.829,4.605,-16.108)
 _index_cover(grove)
 _index_cover($Ruins)
 for chest in $Treasures.get_children():
  if chest.get_meta("action","")!="chest":continue
  var shift=events[chest.get_meta("params").tag]-chest.position
  $Treasures.get_node(str(chest.name)+"_lid").position+=shift
  chest.position+=shift
# Ground dressing is indexed separately from the large objects that trigger the lens.
var dressing={}
var cover_boxes=[]
var cover_nodes=[]
var hidden_cover={}
func _index_cover(group):
 if group in bridge or group in upper:
  var box=AABB()
  for part in group.get_children():
   if part is MeshInstance3D:
    var b=part.global_transform*part.get_aabb()
    box=b if not box.has_volume() else box.merge(b)
  cover_boxes.append(box.grow(.5))
  cover_nodes.append(group)
  return
 for node in group.get_children():
  if node is Sprite3D or (node is MeshInstance3D and node.mesh==face_rock):
   var key=floori(node.global_position.x/4.)
   if not dressing.has(key):dressing[key]=[]
   dressing[key].append(node)
  if node is Sprite3D:
   var h=node.pixel_size*node.texture.get_height()
   if h>1.1:
    var half=Vector3(h*.42,h*.5,.1)
    cover_boxes.append(AABB(node.global_position-half,half*2.).grow(.35))
    cover_nodes.append(node)
  elif node is MeshInstance3D:
   var bounds=node.global_transform*node.get_aabb()
   if bounds.size.y>.9:
    cover_boxes.append(bounds.grow(.35))
    cover_nodes.append(node)
  else:_index_cover(node)

func _cover_layer(node,mask):
 if node is GeometryInstance3D:node.layers=mask
 else:
  for part in node.get_children():
   if part is GeometryInstance3D:part.layers=mask

# Blend in the continuous lower view before the eastern span covers the bend.
func trail_reveal(anchor):
 return (1.-smoothstep(1.7,2.35,anchor.y))*smoothstep(59.,61.,anchor.x)*(1.-smoothstep(68.,70.,anchor.x))*smoothstep(23.,25.,anchor.z)*(1.-smoothstep(33.,36.,anchor.z))

func terrain_occludes(anchor,eye):
 # Broad phase only. The lens checks the actual depth under the actor.
 var ray=(eye-anchor).normalized()
 var feet=anchor.y-.835
 var on_deck=(absf(anchor.z-33.)<1.78 and anchor.x>57.25 and anchor.x<67.55 and absf(feet-5.4)<.24) or (absf(anchor.z-34.2)<1.8 and anchor.x>31.35 and anchor.x<46.65 and absf(feet-2.22)<.31)
 var side=Vector3(ray.z,0.,-ray.x).normalized()*.37
 var start=anchor-Vector3.UP*.73
 var hits={}
 var from=anchor+ray*.48
 for i in cover_boxes.size():
  var bounds=cover_boxes[i]
  # Keep the complete deck and its railings when approaching from either landing.
  if cover_nodes[i] in upper and feet>4.85:continue
  if cover_nodes[i] in bridge and feet>1.78:continue
  if bounds.end.z<from.z or bounds.position.x>maxf(from.x,eye.x) or bounds.end.x<minf(from.x,eye.x):continue
  if bounds.intersects_segment(from,eye)!=null and bounds.get_center().z>anchor.z+.31:
   hits[cover_nodes[i]]=true
 # The imported piers sit outside the rebuilt deck's node tree. Keep them
 # together in the reveal view throughout the bend, even between ray hits.
 if trail_reveal(anchor)>0.:
  for part in upper:hits[part]=true
 var blocked=not hits.is_empty()
 # Include small plants and stones across the whole feathered window, even
 # when only the hill beneath them touches the centre ray.
 for k in range(floori((minf(anchor.x,eye.x)-4.)/4.),floori((maxf(anchor.x,eye.x)+4.)/4.)+1):
  for obj in dressing.get(k,[]):
   var delta=obj.global_position-anchor
   if delta.z<.28 or delta.z>eye.z-anchor.z:continue
   if absf(delta.x*ray.z-delta.z*ray.x)<4.8*absf(ray.z):
    hits[obj]=true
 # Layer 8 remains visible to the main camera and shadow maps, outside the lane mask.
 for node in hidden_cover:
  if not hits.has(node):_cover_layer(node,1)
 for node in hits:
  if not hidden_cover.has(node):_cover_layer(node,8)
 hidden_cover=hits
 # The low fence and uphill road never cover the traveller on this open approach.
 var on_ramp=feet>5.1 and anchor.x>69.2 and anchor.x<72.9 and anchor.z>36.5 and anchor.z<43.3
 # The switchback has a permanent sightline. Its low plants and sign should not
 # repeatedly switch the cutaway on and off as the camera passes the landing.
 var on_stairs=anchor.x>26.5 and anchor.x<32.6 and anchor.z>35.35 and anchor.z<41.22
 if on_deck or on_ramp or on_stairs:return false
 if blocked:return true
 for i in range(2,108):
  var p=start+ray*(.25*i)
  if p.y>18. or p.z>60.:break
  if land.data.get_height(p)>p.y or land.data.get_height(p+side)>p.y or land.data.get_height(p-side)>p.y:return true
 return false

func follow(anchor,cam,weather,focal):
 var axis=cam.global_basis.z
 for tree in farwoods:tree.visible=(tree.position-anchor).dot(axis)< -4.5
 var env=weather.sky
 env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
 env.ambient_light_color=Color("ccdcf4").lerp(Color("6488bc"),weather.night)
 env.ambient_light_energy=lerpf(.59,.37,weather.night)
 env.fog_mode=Environment.FOG_MODE_DEPTH
 env.fog_enabled=true
 env.fog_density=.97
 env.fog_depth_curve=.88
 env.fog_light_color=Color("bfd4c9").lerp(Color("344e72"),weather.night)
 env.fog_depth_begin=focal+4.
 env.fog_depth_end=focal+43.
 for lit in lamps:lit.light_energy=lerpf(.32,3.25,weather.night)
 for river in rivers:
  river.set_shader_parameter("night_mix",weather.night)
  river.set_shader_parameter("trip_focus",focal)
func world(v):
 return Vector3(38.4+1.2*v.x,v.y,38.4+1.2*v.z)
func solid(parent,s,p,col):
 var a=MeshInstance3D.new()
 a.mesh=BoxMesh.new()
 a.mesh.size=s
 var m=StandardMaterial3D.new()
 m.albedo_color=Color(col)
 m.roughness=1
 a.material_override=m
 a.position=p
 parent.add_child(a)
 return a
func setup_boat():
 const Ferry=preload("res://地图/望雁古道/探索场景/古道/ferry.gd")
 add_child(boat)
 boat.position=Vector3(Ferry.MOOR.x,Ferry.LEVEL,Ferry.MOOR.y)
 solid(boat,Vector3(1.12,.16,2.22),Vector3(0,.065,0),"876647")
 for k in [-1,1]:
  solid(boat,Vector3(.13,.36,2.32),Vector3(k*.54,.22,0),"b5895f")
  solid(boat,Vector3(1.12,.16,.23),Vector3(0,.345,k*.63),"dfc798")
  solid(boat,Vector3(1.04,.28,.14),Vector3(0,.18,k*1.09),"af815a")
  for j in [-1,1]:
   var rail=solid(boat,Vector3(.13,.39,.86),Vector3(k*.295,.24,j*1.45),"b5895f")
   rail.rotation.y=-k*j*.6
var rivers=[]
var water_surface
var grove=Node3D.new()
var distant=Node3D.new()
var farwoods=[]
var lamps=[]
var textures={}
var timbers={}
var flora=[]
const FOLIAGE_GAP = .015 # metres between billboards sharing a planting point
var dice=RandomNumberGenerator.new()
var face_rock
var box6=BoxMesh.new()
func tex6(n):
 if not textures.has(n):textures[n]=load("res://地图/望雁古道/探索场景/古道/美术/"+n+".png")
 return textures[n]
func finish6(key):
 if timbers.has(key):return timbers[key]
 var m=StandardMaterial3D.new()
 m.cull_mode=BaseMaterial3D.CULL_DISABLED
 m.albedo_texture=tex6(key)
 m.texture_filter=BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
 m.uv1_triplanar=true
 m.uv1_world_triplanar=true
 m.uv1_scale=Vector3.ONE*(.37 if key in ["schist","setts","granite"] else .62)
 if key in ["oak","granite","setts","schist"]:
  m.normal_enabled=true
  m.normal_texture=tex6(key+"_n")
  m.normal_scale=.32
 m.albedo_color=Color("ccc5ac") if key in ["granite","schist"] else Color("efddc9")
 timbers[key]=m
 return m
func block6(parent,p,size,key="oak"):
 var m=MeshInstance3D.new()
 m.mesh=box6
 m.material_override=finish6(key)
 parent.add_child(m)
 m.position=p
 m.scale=size
 return m
func beam6(parent,a,b,width,key="oak"):
 var m=block6(parent,(a+b)*.5,Vector3(width,width,a.distance_to(b)+.015),key)
 m.look_at_from_position((a+b)*.5,b,Vector3.UP if abs((b-a).normalized().y)<.999 else Vector3.RIGHT)
 return m
func place6(x,y,z):return world(Vector3(x,y,z))
func rock6(p,sz):
 var b=MeshInstance3D.new()
 b.mesh=face_rock
 b.material_override=finish6("schist")
 grove.add_child(b)
 b.position=p
 b.rotation=Vector3(dice.randf_range(-.34,.34),dice.randf()*6.,dice.randf_range(-.3,.3))
 b.scale=sz
 return b
func tree6(parent,n,p,h,flip):
 var a=Sprite3D.new()
 a.texture=tex6(n)
 a.pixel_size=h/a.texture.get_height()
 a.billboard=BaseMaterial3D.BILLBOARD_FIXED_Y
 a.alpha_cut=SpriteBase3D.ALPHA_CUT_DISCARD
 a.alpha_scissor_threshold=.45
 a.texture_filter=BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
 a.shaded=true
 a.double_sided=true
 a.flip_h=flip
 a.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_DOUBLE_SIDED if h>.6 and parent==grove else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 a.modulate=Color(.94,.96,.95)*dice.randf_range(.79,1.01)
 a.modulate.a=1.
 a.position=p+Vector3.UP*(h*.46)
 parent.add_child(a)
 return a
func lamp6(parent,p,h):
 block6(parent,p+Vector3.UP*h*.5,Vector3(.145,h,.145))
 block6(parent,p+Vector3.UP*.17,Vector3(.37,.37,.37),"granite")
 var c=p+Vector3.UP*h
 for k in [-1.,1.]:
  block6(parent,c+Vector3.UP*k*.245,Vector3(.46,.081,.46),"copper")
  for j in [-1.,1.]:block6(parent,c+Vector3(k*.158,0,j*.158),Vector3(.038,.47,.038),"oak")
 var glass=solid(parent,Vector3(.29,.43,.29),c,"ffce70")
 glass.material_override.emission_enabled=true
 glass.material_override.emission=Color("ffc86b")
 glass.material_override.emission_energy_multiplier=1.3
 block6(parent,c+Vector3.UP*.345,Vector3(.29,.14,.29),"slate")
 block6(parent,c+Vector3.UP*.48,Vector3(.102,.15,.102),"copper")
 var lit=OmniLight3D.new()
 lit.position=c+Vector3.UP*.03
 lit.light_color=Color("ffb24e")
 lit.omni_range=5.1
 lit.light_energy=.32
 parent.add_child(lit)
 lamps.append(lit)
func build_span(upper6):
 var group=Node3D.new()
 grove.add_child(group)
 if upper6:upper.append(group)
 else:bridge.append(group)
 var start=16. if upper6 else -5.25
 var end=24. if upper6 else 5.9
 var z0=-4.5 if upper6 else -3.5
 var ht=5.4 if upper6 else 2.35
 var count=28 if upper6 else 40
 var width=2.99 if upper6 else 3.11
 var len6=(end-start)*1.2/count
 var prev=[Vector3.ZERO,Vector3.ZERO]
 for i in range(count+1):
  var t=float(i)/count
  var dip=0. if upper6 else 1.12*t*(1-t)
  var pos=place6(lerp(start,end,t),ht-dip,z0)
  if i<count:
   var deck=block6(group,pos+Vector3(len6*.5,-.062,0),Vector3(len6-.014,.15,width+dice.randf_range(-.07,.07)),"cedar" if i%6==1 else "oak")
   deck.rotation.z=0. if upper6 else atan((2.*t-1.)*1.12/(count*len6))
  if i%4==0:
   for j in 2:
    var base=pos+Vector3(0,0,(j*2.-1.)*(width*.5-.11))
    var endpoint=i==0 or i==count
    var post=1.38 if endpoint else .87
    block6(group,base+Vector3.UP*(post*.5-.19),Vector3(.18,post+.39,.18),"oak")
    block6(group,base+Vector3.UP*post,Vector3(.23,.09,.23),"copper")
    for off in [.13,.76]:block6(group,base+Vector3.UP*off,Vector3(.192,.08,.192),"woven")
    if i:
     for level in [.42,.83]:
      beam6(group,prev[j]+Vector3.UP*level,base+Vector3.UP*level,.085 if upper6 else .065,"oak" if upper6 else "woven")
     beam6(group,prev[j]-Vector3.UP*.21,base-Vector3.UP*.21,.19,"oak")
    prev[j]=base
    if endpoint and j==0:lamp6(group,base,1.93)
 if upper6:
  for zz in [-5.42,-3.58]:
   for i in [-1.,1.]:
    beam6(group,place6(20+i*2.96,2.87,zz),place6(20+i*1.28,5.17,zz),.24)
func compose():
 dice.seed=7154
 $Goosefall.add_child(grove)
 add_child(distant)
 for part in $Goosefall/structures.get_children():
  if not part is MeshInstance3D:continue
  var n=str(part.name)
  if not (n.begins_with("Water") or n.begins_with("Falls") or n.begins_with("Bridge") or n.begins_with("Crossing")):
   var tool6=SurfaceTool.new()
   tool6.create_from(part.mesh,0)
   tool6.deindex()
   tool6.generate_normals()
   tool6.generate_tangents()
   part.mesh=tool6.commit()
  if n.begins_with("Bridge") or n.begins_with("Crossing"):
   bridge.erase(part)
   upper.erase(part)
   part.visible=false
  elif n.begins_with("Water") or n.begins_with("Falls"):
   var water6=ShaderMaterial.new()
   water6.shader=preload("res://地图/望雁古道/探索场景/古道/美术/river.gdshader")
   water6.set_shader_parameter("noise_map",tex6("ripples"))
   water6.set_shader_parameter("flow",1 if n.begins_with("Falls") else 0)
   if n.begins_with("Water"):
    part.layers=2
    if water_surface:water6=water_surface
    else:water_surface=water6
   part.material_override=water6
   if not rivers.has(water6):rivers.append(water6)
  elif n.begins_with("CaveShadow"):part.material_override.albedo_color=Color("100f19")
  elif n.begins_with("Cave") or n.begins_with("Islets"):part.material_override=finish6("schist")
  elif n.begins_with("Step"):part.material_override=finish6("granite")
  else:part.material_override=finish6("setts")
 face_rock=SphereMesh.new()
 face_rock.radial_segments=7
 face_rock.rings=3
 face_rock.height=1.
 face_rock.radius=.5
 build_span(false)
 build_span(true)
 for row in JSON.parse_string(FileAccess.get_file_as_string("res://地图/望雁古道/探索场景/古道/grove.json")):
  var p=place6(row[1],row[2],row[3])
  var h=row[4]
  var a
  if row[0]=="stone":a=rock6(p,Vector3(h*1.49,h*.88,h))
  else:
   var floor_y=land.data.get_height(p)
   if is_finite(floor_y) and floor_y> -3.55:
    if row[0] in ["maple","ginkgo","fir"]:
     p.y=floor_y+.022*h
    elif floor_y>p.y+.12:p.y=floor_y
   a=tree6(grove,row[0],p,h,bool(row[5]))
  flora.append([a,h])
 details6()
 _separate_foliage()

func _separate_foliage():
 # Fixed-Y billboards share a vertical plane even when their heights differ.
 # Keep the tallest plant rooted and bring shorter layers towards the camera
 # once, before cover is indexed. Preserve the original height samples and RNG.
 var clusters={}
 for entry in flora:
  var plant=entry[0]
  if not plant is Sprite3D:continue
  var at=Vector2(plant.position.x,plant.position.z)
  if not clusters.has(at):clusters[at]=[]
  clusters[at].append(entry)
 for stack in clusters.values():
  if stack.size()<2:continue
  stack.sort_custom(func(a,b):return a[1]>b[1])
  for i in range(1,stack.size()):
   stack[i][0].position.z+=i*FOLIAGE_GAP

func details6():
 # Short landing at the reed bank.
 for i in 7:
  block6(grove,Vector3(35.31+i*.242,-.738,42.3),Vector3(.237,.16,1.42),"oak")
 for dz in [-.61,.61]:
  block6(grove,Vector3(36.64,-1.095,42.3+dz),Vector3(.14,1.4,.14),"cedar")
 block6(grove,place6(-24.9,3.03,1.17),Vector3(.14,1.57,.14))
 block6(grove,place6(-24.9,3.6,1.17),Vector3(1.34,.41,.12),"cedar")
 for row in [[-18.5,2.35,.1],[-10.6,2.35,-6.78],[-3.24,-.65,-8.5],[8.4,2.35,-5.5],[13.4,3.65,-12.95],[21.95,.55,-10.1],[28.82,6.4,1.96],[-19.95,-1.15,5.39]]:
  lamp6(grove,place6(row[0],row[1],row[2]),2.02)
 for row in [[-16.4,2.35,-2.85],[10.75,2.35,-3.56],[-4.36,-.65,2.84],[30.17,6.4,1.91]]:
  var p=place6(row[0],row[1],row[2])
  if row[0]>29.:p.y=land.data.get_height(p)-.04
  block6(grove,p+Vector3.UP*.87,Vector3(.13,1.88,.13))
  for i in [-1.,1.]:
   var c=p+Vector3(i*.15,1.35+i*.19,0)
   block6(grove,c,Vector3(1.15,.276,.12),"cedar")
   for j in [-1.,1.]:beam6(grove,c+Vector3(.41*i,0,.076),c+Vector3(.24*i,j*.085,.076),.04,"copper")
 for i in [-1.,1.]:
  var p=place6(24+i*1.56,.55,-10.55)
  beam6(grove,p,p+Vector3(-i*.39,2.9,-.03),.26,"oak")
  beam6(grove,p+Vector3(-i*.26,1.96,.17),p+Vector3(-i*1.13,2.99,.17),.21)
  for j in 4:rock6(p+Vector3(i*(.05+j*.32),.03,-.06+j*.15),Vector3(.94,1.3-j*.17,.92))
 beam6(grove,place6(22.47,3.42,-10.59),place6(25.48,3.54,-10.59),.31,"oak")
 for i in 9:
  var h=dice.randf_range(.37,.98)
  tree6(grove,"ivy",place6(22.47+i*.39,3.66-h,-10.39),h,i%2==0)
 for plank in boat.get_children():plank.material_override=finish6("cedar")
 for row in [[-23.9,-2.45,-19.4,-2.36,2.35],[-14.7,-6.21,-11.67,-6.43,2.35],[10.78,-12.79,13.7,-12.88,3.65],[-20.42,3.66,-18.3,3.05,2.35],[14.32,2.62,16.77,3.45,.68]]:
  var a=place6(row[0],row[4],row[1]);var b=place6(row[2],row[4],row[3])
  for i in 4:
   var p=a.lerp(b,i/3.)
   block6(grove,p+Vector3.UP*.31,Vector3(.13,1.22,.14),"oak")
  for level in [.32,.69]:beam6(grove,a+Vector3.UP*level,b+Vector3.UP*level,.11)
 for row in [[-24.2,2.25,-.02,4.65,"ginkgo"],[-20.,2.27,-2.46,5.55,"maple"],[-15.53,2.25,-6.85,5.72,"fir"],[8.04,2.22,-6.13,4.83,"maple"],[13.27,3.52,-12.88,4.38,"ginkgo"]]:
  var p=place6(row[0],row[1],row[2])
  var yy=land.data.get_height(p)
  if is_finite(yy):p.y=yy-.14
  flora.append([tree6(grove,row[4],p,row[3],false),row[3]])
 for i in 340:
  var angle=dice.randf()*TAU
  var radius=dice.randf_range(1.04,1.31)
  var pos=Vector3(41.+cos(angle)*68.*radius,-3.8,33.+sin(angle)*35.*radius)
  var h=dice.randf_range(9.,19.)+sin(angle*7.)*2.
  var far6=tree6(distant,["fir","fir","fir","ginkgo","maple"][i%5],pos,h,i%2==0)
  far6.modulate=Color(.62,.67,.68,1.)
  farwoods.append(far6)
 for i in 8:
  var a=i*.83
  for k in [-1.,1.]:
   rock6(place6(.5+k*(2.68+.28*cos(a*3.)),3.96-.82*i,-11.75+.146*i),Vector3(1.66+.53*sin(a*2.),2.2,2.96))
 # Outcrops divide the lip into two chutes, with a recessed dark seam.
 for q in [[37.8,4.29,22.3,1.52],[38.12,3.94,24.05,1.13],[38.13,3.61,24.06,.97],[41.44,4.05,23.98,1.6],[36.64,4.42,23.4,1.35]]:
  rock6(Vector3(q[0],q[1],q[2]),Vector3(q[3],1.68,2.24))
 # Stagger the headwater between mossy banks.
 for q in [[36.3,4.64,20.8,3.6],[37.7,4.37,19.46,2.7],[41.25,4.52,20.2,3.1],[42.04,4.34,21.87,2.72],[39.53,4.29,18.93,2.14]]:
  rock6(Vector3(q[0],q[1],q[2]),Vector3(q[3],1.71,2.52))
 for i in 22:
  var p=Vector3(dice.randf_range(29.,49.),0.,dice.randf_range(10.,18.))
  p.y=land.data.get_height(p)
  tree6(grove,["fir","maple","fir","ginkgo"][i%4],p,dice.randf_range(4.,7.),i%2==0)
 for sign11 in [-1.,1.]:
  var origin11=74.88 if sign11>0. else 9.6
  var z11=42.48 if sign11>0. else 41.46
  for offset11 in [4.9,12.8]:
   var pos11=Vector3(origin11+sign11*offset11,0.,z11-2.7*smoothstep(1.,9.,offset11)-5.*smoothstep(10.,19.,offset11)-1.86)
   pos11.y=land.data.get_height(pos11)-.08
   lamp6(grove,pos11,1.88)
  var prev11=Vector3.ZERO
  var posts11=[1.6,3.25,4.9,6.55] if sign11>0. else [2.55,4.25,5.95]
  for d11 in posts11:
   var post11=Vector3(origin11+sign11*d11,0.,z11-2.7*smoothstep(1.,9.,d11)+2.23)
   post11.y=land.data.get_height(post11)-.12
   block6(grove,post11+Vector3.UP*.46,Vector3(.145,1.08,.145),"oak")
   if prev11!=Vector3.ZERO:
    for level11 in [.46,.83]:beam6(grove,prev11+Vector3.UP*level11,post11+Vector3.UP*level11,.105,"oak")
   prev11=post11
 _forest_verges()
 _downstream()
 var ground6=block6(distant,Vector3(39,-5.42,31),Vector3(160,1,160),"moss")
 ground6.cast_shadow=0




func _forest_verges():
 for direction in [-1.,1.]:
  var x0=74.88 if direction>0. else 9.6
  var z0=42.48 if direction>0. else 41.46
  for i in 218:
   var reach=dice.randf_range(.5,30.)
   var z=z0-2.7*smoothstep(1.,9.,reach)-5.*smoothstep(10.,19.,reach)
   var gap=dice.randf_range(2.1,9.7)
   if i%3==0:gap=-gap
   var p=Vector3(x0+direction*reach,0.,z+gap)
   p.y=land.data.get_height(p)
   if not is_finite(p.y) or p.y< -1.:continue
   if i%5==0 and (gap< -2.8 or reach>12. or gap>7.8):
    var h=dice.randf_range(3.3,6.7)
    if gap>0. and reach<16.:h=clampf((gap-2.)*.49,1.35,3.5)
    tree6(grove,"copse" if h<2.55 else ["ginkgo","fir","maple"][i%3],p+Vector3.UP*.02*h,h,i%2==0)
   elif i%7==0:rock6(p,Vector3(.89,.64,.67))
   else:
    tree6(grove,["copse","fern","lupine","briar","daisy"][i%5],p,dice.randf_range(.39,1.06),i%2==0)


func _downstream():
 # The imported river ends at z=53.4. Share its material and water level.
 var reach=MeshInstance3D.new()
 reach.name="Downstream"
 reach.mesh=PlaneMesh.new()
 reach.mesh.size=Vector2(16.,28.)
 reach.position=Vector3(39.15,-1.43,67.4)
 reach.layers=2
 reach.cast_shadow=0
 reach.material_override=water_surface
 grove.add_child(reach)
 dice.seed=79163
 for i in 320:
  var p=Vector3(dice.randf_range(8.,54.),0.,dice.randf_range(52.4,68.))
  p.y=land.data.get_height(p)
  if not is_finite(p.y) or p.y< -1.39:continue
  if p.y< -.56:
   tree6(grove,"reedbed",p,dice.randf_range(.51,1.12),i%2==0)
  elif i%8==0:
   rock6(p,Vector3(1.45,1.16,1.31))
  elif i%6==0 and p.z>55.:
   tree6(grove,["maple","fir","ginkgo"][(i/6)%3],p,dice.randf_range(2.6,4.8),i%3==0)
  else:
   tree6(grove,["copse","fern","briar","lupine"][i%4],p,dice.randf_range(.46,1.32),i%2==0)



