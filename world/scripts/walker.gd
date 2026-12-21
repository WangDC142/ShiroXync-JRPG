extends Node3D
## Sprite origins are at the soles, including the atlas frames with uneven trimming.
const PEOPLE={
	"burgher":[[1,149,30,74],[65,149,36,74],[33,149,30,74],[103,149,36,74],[141,149,32,74]],
	"ceramist":[[57,363,38,76],[373,135,36,72],[97,363,38,76],[411,135,36,72],[449,135,32,72]],
	"pilot":[[81,239,38,78],[1,79,32,78],[121,239,38,78],[35,79,32,78],[149,1,30,76]],
	"scholar":[[81,360,38,76],[173,208,34,74],[41,360,38,76],[209,208,34,74],[1,284,32,74]],
	"page":[[217,209,34,68],[361,209,32,68],[337,139,32,68],[395,209,32,68],[435,69,42,68]],
	"keeper":[[121,377,38,76],[201,377,38,76],[161,377,38,76],[37,145,36,72],[75,145,36,72]],
	"trader":[[45,155,34,78],[187,77,34,76],[81,155,34,78],[261,77,34,76],[113,77,34,76]],
	"weaver":[[95,1,30,72],[1,1,28,74],[127,1,30,72],[159,1,30,76],[293,1,32,76]],
	"guard":[[371,75,40,74],[327,75,42,72],[413,75,40,74],[47,151,42,74],[91,151,40,74]],
	"bard":[[43,148,30,74],[141,73,32,72],[75,148,30,74],[105,73,34,72],[211,73,32,72]],
	"child":[[331,1,34,68],[135,1,36,68],[209,1,34,66],[367,1,36,68],[405,1,36,68]],
	"miller":[[121,1,30,74],[1,81,32,78],[153,1,30,74],[35,81,32,76],[69,81,34,74]],
	"sailor":[[121,245,38,80],[201,245,38,80],[161,245,38,80],[135,81,34,76],[171,81,34,76]]
}
# Uniform dyes are chosen per resident. The atlas keeps its original outlines, hair and skin tones.
const WARDROBE={
	"north_guide":"58849c","north_caster":"90462c","north_baker":"b87b42","north_trade":"23847c","north_braid":"ba4b4b","north_fiddle":"467780","north_pupil":"d38235","north_care":"376588","north_kiln":"935477","north_guard":"3d6362",
	"fen_guide":"457b7d","col_wagon":"87583a","col_ward":"3e6480","mist_whistle":"486e63","levee_oiler":"256774",
	"lake_mender":"536e58","lake_blue":"356884","lake_dryer":"ac452e","lake_fisher":"b74328","lake_gear":"557776","lake_wagon":"b07c45","lake_fire":"b95444",
	"snow_priest":"384e87","snow_hearth":"8b463c","snow_garden":"2b658a","snow_tinker":"40395e","snow_kid":"41698a","snow_post":"426387",
	"port_old":"376276","port_grand":"206466","port_kid":"aa4e3c","port_lamp":"29546b","port_steam":"887552","port_supplies":"314d86",
	"gold_arch":"bf6927","gold_puff":"659363","gold_clerk":"7c6140","gold_bread":"bb5236","gold_pedal":"a76526","gold_sheaf":"758539",
	"downs_driver":"ab7047","root_guide":"365c4c","crown_scout":"2f684e","crown_morn":"427f6a","crown_raindrop":"638a3b",
	"crown_spindle":"876599","crown_child":"64985a","crown_tale":"427d75","crown_flax":"487340"
}
const ACTOR=preload("res://world/shaders/actor.gdshader")
const SHADOW=preload("res://world/shaders/footshade.gdshader")
const Beast=preload("res://scripts/beast_motion.gd")
const BASE="res://world/actors/"
var figure:MeshInstance3D
var shade:MeshInstance3D
var ink:ShaderMaterial
var cloth={}
var cel_key=""
var foot_y=0.
var stature=1.62
var npc_id=""
var species=""
var label=""
var avatar=false
var monster=false
var idle_face=0
var face=0
var walk_time=0.
var idle_time=0.
var beat=0.
var birth=Vector3.ZERO
var was_moving=false
var attentive=false
var _shape=Vector2.ONE
var motion=false
var drift=0.
var phase=0.
var lift=0.
var ordinary=0.
var changing=0.
var _last_look=false
var sylvan=false

func build(id,style,title,h,dir=0,enemy=false):
	name="Walker_"+id
	avatar=id=="player"
	npc_id=id;species=style;label=title;stature=h
	monster=enemy
	face=dir;idle_face=dir
	phase=fposmod(float(id.hash()%3000)*.0117,9.)
	figure=MeshInstance3D.new()
	figure.name="PaperFigure"
	figure.mesh=QuadMesh.new()
	figure.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_DOUBLE_SIDED
	ink=ShaderMaterial.new()
	ink.shader=ACTOR
	ink.set_shader_parameter("npc",.0 if avatar else 1.)
	ink.set_shader_parameter("pixel_grid",.0)
	figure.material_override=ink
	figure.rotation.x=-.204
	add_child(figure)
	shade=MeshInstance3D.new()
	shade.name="GroundContact"
	shade.mesh=PlaneMesh.new()
	var rr=stature*(.89 if enemy else .649)
	shade.mesh.size=Vector2(rr,rr*.697)
	shade.position.y=.021
	shade.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	shade.material_override=ShaderMaterial.new()
	shade.material_override.shader=SHADOW
	shade.material_override.render_priority=-9
	add_child(shade)
	if avatar:
		cloth["luna"]=preload("res://world/actors/luna_idle_walk_4dir.png")
	elif monster:
		Beast.load_cels(cloth,species)
		ordinary=cloth[species].get_height()
	else:
		cloth[style]=load(BASE+style+".png")
		if WARDROBE.has(id):
			ink.set_shader_parameter("livery",Color(WARDROBE[id]))
			ink.set_shader_parameter("dyed",true)
		sylvan=id.begins_with("crown_") or id=="root_guide"
		if sylvan:
			ink.set_shader_parameter("leafborn",true)
			ink.set_shader_parameter("ear_row",.322 if style=="child" else (.272 if style in ["scholar","guard","weaver"] else .282))
	birth=position
	_set_frame(0)
	return self

func _set_frame(step):
	var key=0
	var flip=face==2
	var tex:Texture2D
	var rect=Rect2()
	var size_y=stature
	if avatar:
		# Face codes are front, left, right, back. The sheet swaps the last two.
		var view=[0,1,3,2][face]
		var row=view+1 if motion else 0
		var col=step if motion else view
		key=row*4+col
		flip=false
		tex=cloth["luna"]
		rect=Rect2(col*212,row*320,212,320)
		var dip=[2.,0.,4.,0.][step] if motion and face==2 else 0.
		size_y=stature*320./307.*(1.-dip/306.)
	elif monster:
		key=Beast.patrol(species,idle_time,walk_time,motion,attentive,false)
		tex=cloth[key]
		flip=face==1
		size_y=stature*tex.get_height()/ordinary
	else:
		var has_side=face==1 or face==2
		key=1 if has_side else 0
		if not has_side and step==2:key=2
		if motion and has_side:key=[1,3,1,4][step]
		var v=PEOPLE[species][key]
		rect=Rect2(v[0],v[1],v[2],v[3])
		tex=cloth[species]
		size_y=stature*(v[3]/float(PEOPLE[species][0][3]) if motion else 1.)
	var signature=str(key)+str(flip)
	if signature==cel_key:return
	cel_key=signature
	if rect.size.x==0.:rect=Rect2(Vector2.ZERO,tex.get_size())
	var dim=tex.get_size()
	ink.set_shader_parameter("sheet",tex)
	ink.set_shader_parameter("frame",Vector4(rect.position.x/dim.x,rect.position.y/dim.y,rect.size.x/dim.x,rect.size.y/dim.y))
	ink.set_shader_parameter("direction",-1. if flip else 1.)
	_shape=Vector2(rect.size.x/rect.size.y*size_y,size_y)
	if sylvan:
		ink.set_shader_parameter("profile",key==1 or key>=3)
		ink.set_shader_parameter("pixel_span",rect.size*.5)
		_shape.x*=1.68
	if avatar:_shape.x=stature*212./307.
	figure.mesh.size=_shape

func pose(direction:Vector2,travel:float,dt:float,running:bool=false):
	var moving=travel>.0001
	if moving:
		if absf(direction.x)>.68 and absf(direction.x)>=absf(direction.y)*.9:face=1 if direction.x<0 else 2
		else:face=3 if direction.y<0 else 0
		walk_time+=dt*(9. if running else 6.) if avatar else travel*2.18
	elif was_moving:walk_time=0.
	was_moving=moving
	motion=moving
	idle_time+=dt
	_set_frame(posmod(floori(walk_time+0.000001),4) if moving else 0)
	lift=.0 if moving else .009*sin(idle_time*2.656)
	_align()

func civil(dt:float,target:Vector3,chosen:bool,chatting=false):
	idle_time+=dt
	attentive=chosen
	var offset=target-position
	var waiting=chosen or chatting
	var t=phase+idle_time
	motion=false
	if monster:
		face=1 if offset.x<0 else 2
		_set_frame(0)
		lift=(.23+.087*sin(t*2.57)) if species in ["jelly","gargoyle"] else maxf(.0,sin(t*2.03))*.024
	else:
		if waiting:face=0 if absf(offset.x)<maxf(.46,absf(offset.z)*.53) else (1 if offset.x<0 else 2)
		else:face=idle_face
		# The child and artisan stroll a few steps and stop when approached.
		if npc_id in ["aya","hugh","poet","crop"] and not waiting:
			var range_x=.493 if npc_id=="aya" else .67
			if npc_id=="poet":range_x=.425
			var mark=clampf(sin(.684*t)*1.57,-1.,1.)*range_x
			var pending=move_toward(position.x,birth.x+mark,dt*.607)
			if absf(pending-position.x)>.00009 and absf(target.x-pending)+absf(target.z-position.z)>.865:
				motion=true
				face=1 if pending<position.x else 2
				walk_time+=absf(position.x-pending)*5.14
				position.x=pending
			elif not waiting:face=0
		var step=posmod(floori(walk_time),4) if motion else 0
		if not motion and fposmod(t,4.761)<.126 and face==0 and species!="page":step=2
		_set_frame(step)
		lift=.013*maxf(.0,sin(t*2.31))
	ink.set_shader_parameter("charge",.157 if chosen else .0)
	_align()

func _align():
	var half=_shape.y*.5
	if avatar:
		# Align by the opaque foot line, including the rightward dip.
		var sole=(317. if motion else 318.) if face==2 else 315.
		half*=sole/160.-1.
	figure.position=Vector3(0.,half*.979+lift-.01,-.202*half)
	if monster and species in ["jelly","gargoyle"]:figure.position.y+=.061
