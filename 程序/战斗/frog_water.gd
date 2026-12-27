extends RefCounted
# Each strip has its own clock. Ground sprites sort between shadows and actors.
const ROOT="res://特效/战斗特效/水蛙/"
const COUNTS={"ring":3,"jet":3,"trail":3,"bolt":4,"splash":4,"drops":3}
# 146 logical units for Luna. 880 / 1600 gives 80.3 effect pixels per height.
const GRID=Vector2i(880,495)
const DENSITY=880./1600.
var surface:SubViewport
var brush:Node2D
const Wake=preload("res://程序/战斗/frog_wake.gd")
var wake=Wake.new()
var sheen=Wake.new()
# Measure the round head without the painted wake or transparent margins.
const HEAD=[Vector2(50,49),Vector2(81,80),Vector2(111,108),Vector2(154,134)]
const PIVOTS=[Vector2(.58,.54),Vector2(.61,.54),Vector2(.69,.52),Vector2(.70,.56)]
const DIAMETER=80.
var display:ColorRect
var current={}
var flight={}
var wake_path={}
var reduced=false
var ring_cache={}
var strips={}
var rings=[]
var enabled={"ring":true,"jet":true,"trail":true,"bolt":true,"splash":true,"drops":true,"wake":true,"sheen":true}

func setup(stage):
	surface=SubViewport.new()
	surface.size=GRID
	surface.disable_3d=true
	surface.transparent_bg=true
	surface.render_target_update_mode=SubViewport.UPDATE_DISABLED
	stage.add_child(surface)
	brush=Node2D.new()
	brush.scale=Vector2.ONE*DENSITY
	brush.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	wake.name="DripWake"
	sheen.name="DripReflections"
	sheen.reflections=true
	for layer_node_2d in [wake,brush,sheen]:
		layer_node_2d.scale=brush.scale
		surface.add_child(layer_node_2d)
	wake.hide()
	sheen.hide()
	brush.draw.connect(_paint.bind(stage))
	var layer_node=CanvasLayer.new()
	layer_node.layer=2
	stage.add_child(layer_node)
	display=ColorRect.new()
	display.size=Vector2(1600.,900.)
	display.mouse_filter=Control.MOUSE_FILTER_IGNORE
	display.material=ShaderMaterial.new()
	display.material.shader=preload("res://特效/战斗特效/water_pixel.gdshader")
	display.material.set_shader_parameter("ink",surface.get_texture())
	display.hide()
	layer_node.add_child(display)
	for layer in COUNTS:
		strips[layer]=[]
		for i in COUNTS[layer]:
			var image=load(ROOT+layer+"/"+str(i)+".png").get_image()
			if image.is_compressed():image.decompress()
			image.generate_mipmaps()
			strips[layer].append(ImageTexture.create_from_image(image))
	for i in 4:
		var ring=Sprite3D.new()
		ring.name="WaterRing"+str(i)
		ring.rotation.x=-deg_to_rad(20.)
		ring.render_priority=2
		ring.no_depth_test=true
		ring.texture_filter=BaseMaterial3D.TEXTURE_FILTER_NEAREST
		ring.visible=false
		stage.add_child(ring)
		rings.append(ring)

func clear():
	current={}
	wake.hide()
	sheen.hide()
	wake_path={}
	display.hide()
	surface.render_target_update_mode=SubViewport.UPDATE_DISABLED
	for ring in rings:ring.hide()

func frame(stage,e,slow):
	if e.get("field_move","") not in ["drip","wave"]:
		if display.visible:clear()
		return
	current=e
	reduced=slow
	display.show()
	surface.render_target_update_mode=SubViewport.UPDATE_ONCE
	flight=trajectory(stage,e,slow)
	wake.hide()
	sheen.hide()
	if e.field_move=="drip" and not e.track[0].hits.is_empty():
		var elapsed=e.time-e.track[0].at
		if elapsed<=-.20:wake_path={}
		if not flight.is_empty():wake_path=flight
		var beads=Wake.emit(wake_path,elapsed,slow) if enabled.wake else []
		wake.sample(beads,{})
		if enabled.sheen:sheen.sample(beads,flight if enabled.bolt else {})
	else:wake_path={}
	brush.queue_redraw()
	for ring in rings:ring.hide()
	if not enabled.ring:return
	var wave=e.field_move=="wave"
	var age=e.time-e.track[0].at
	var t=(age-(0. if wave else .06))/(.54 if wave else .31)
	if t<0. or t>=1.:return
	for hit in e.track[0].hits:
		var ring=rings[hit.id]
		var p=stage._ground(stage.anchor(hit.id))
		ring.position=p
		var index=0 if t<.21 else (1 if t<.52 else 2)
		var width=roundi(lerpf(65.,310. if wave else 175.,sqrt(t))*DENSITY)
		var key=Vector2i(index,width)
		if not ring_cache.has(key):
			var im=strips.ring[index].get_image()
			im.clear_mipmaps()
			im.resize(width,roundi(float(width)*im.get_height()/im.get_width()),Image.INTERPOLATE_LANCZOS)
			ring_cache[key]=ImageTexture.create_from_image(im)
		ring.texture=ring_cache[key]
		ring.pixel_size=stage._depth(p)/stage.F/DENSITY
		ring.modulate=Color(1.2,1.45,1.55,1.-smoothstep(.55,1.,t))
		ring.show()

func stamp(ui,layer,i,p,size_px,opacity=1.,angle=0.,pivot=Vector2(.5,.5)):
	if not enabled[layer] or opacity<=.001:return
	var tex=strips[layer][i]
	ui.draw_set_transform(p,angle,Vector2.ONE)
	ui.draw_texture_rect(tex,Rect2(-size_px*pivot,size_px),false,Color(1.,1.,1.,opacity))
	ui.draw_set_transform(Vector2.ZERO,0.,Vector2.ONE)

func mouth(world,actor):
	var tex=world.textures[world.poses[actor]]
	return world.at(actor)+Vector2(.356,-.635)*tex.get_size()*world.height_at(actor)/tex.get_height()

func path_point(a,b,t,lift):
	return a.lerp(b,t)-Vector2(0.,4.*lift*t*(1.-t))

func stream(ui,a,b,t,lift):
	if not enabled.jet:return
	var tex=strips.jet[mini(2,int(t*4.5))]
	var points=PackedVector2Array()
	var uv=PackedVector2Array()
	var tail=smoothstep(.70,1.02,t)*.86
	var width=lerpf(56.,105.,smoothstep(0.,.64,t))
	for side in 2:
		for j in 25:
			var f=float(j if side==0 else 24-j)/24.
			var u=lerpf(tail,t,f)
			var normal=(b-a+Vector2(0.,4.*lift*(2.*u-1.))).normalized().orthogonal()
			points.append(path_point(a,b,u,lift)+normal*(side-.5)*width)
			uv.append(Vector2(f,side))
	for j in 24:
		var k=49-j
		ui.draw_colored_polygon(PackedVector2Array([points[j],points[j+1],points[k-1],points[k]]),Color.WHITE,PackedVector2Array([uv[j],uv[j+1],uv[k-1],uv[k]]),tex)

func trajectory(world,e,slow):
	var beat=e.track[0]
	var age=e.time-beat.at
	if beat.hits.is_empty() or age>=0.:return {}
	var wave=e.field_move=="wave"
	# Gate on the actual open-mouth drawing as well as the action clock.
	if world.poses[e.actor]!=("frog_wave8" if wave else "frog_drip5"):return {}
	var t=1.+age/(.26 if wave else .20)
	if t<=0.:return {}
	var a=mouth(world,e.actor)
	var b=Vector2.ZERO
	for hit in beat.hits:b+=world.pts[hit.id] if wave else world.at(hit.id,.52)
	b/=beat.hits.size()
	var lift=22. if slow else (105. if wave else 61.)
	var p=path_point(a,b,t,lift)
	var angle=(b-a+Vector2(0.,4.*lift*(2.*t-1.))).angle()
	return {"a":a,"b":b,"p":p,"angle":angle,"t":t,"lift":lift}

func _paint(world):
	if current.is_empty():return
	var e=current
	var ui=brush
	var beat=e.track[0]
	if beat.hits.is_empty():return
	var wave=e.field_move=="wave"
	var age=e.time-beat.at
	if age<0.:
		if flight.is_empty():return
		var t=flight.t
		var a=flight.a
		var b=flight.b
		var p=flight.p
		var lift=flight.lift
		var angle=flight.angle
		if wave:stream(ui,a,b,t,lift)
		var lag=maxf(0.,t-.13)
		if wave and t>.12:
			stamp(ui,"trail",mini(2,int(t*3.)),path_point(a,b,lag,lift),Vector2(148.,92.),smoothstep(.12,.35,t),angle+.23)
		if not wave:
			var i=mini(3,int(t*4.))
			var diameter=DIAMETER*lerpf(.53,1.,smoothstep(0.,.15,t))
			stamp(ui,"bolt",i,p,strips.bolt[i].get_size()/HEAD[i]*diameter,1.,angle,PIVOTS[i])
		if wave and t<.72:
			stamp(ui,"drops",mini(2,int(t*4.2)),a+Vector2(30.+45.*t,-8.),Vector2(84.,76.)*(.55+t),1.-smoothstep(.38,.72,t))
		return
	for hit in beat.hits:
		var base=world.pts[hit.id]-Vector2(0.,14.) if wave else world.at(hit.id,.52)+Vector2(0.,15.)
		var t=age/(.36 if wave else .29)
		var i=0 if t<.15 else (1 if t<.42 else (2 if t<.69 else 3))
		var scale_px=(.43 if wave else .51)*(.78 if reduced else 1.)
		stamp(ui,"splash",i,base,strips.splash[i].get_size()*scale_px,1.-smoothstep(.55,1.,t),0.,Vector2(.5,.75))
		var spray=(age-.032)/(.46 if wave else .33)
		if spray>0. and spray<1.:
			var span=lerpf(50.,215. if wave else 171.,sqrt(spray))*(.75 if reduced else 1.)
			var pos=base-Vector2(0.,12.+sin(PI*spray)*(57. if wave else 32.))
			stamp(ui,"drops",mini(2,int(spray*3.5)),pos,Vector2(span,span*.71),1.-smoothstep(.56,1.,spray),.2*hit.id)
