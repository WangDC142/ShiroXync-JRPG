extends Node3D
## A narrow two-runner work sled in the same ground plane as the party.
## The coloured faces are baked once. Only the ember, sprouts and tracks change.
const U=.035
const PAL=["2c2a39","434051","745147","97664d","c18d5e","d9af78","844645","b65142","c7d7e4","edf2f2","5c697b","89624a","725545","5b3d3c","a9bfcc","797e88","444e5f","748766","5e9168","9ebb72","d5db89","6e879a","273747","6d9b9c"]
var sled:Node3D
var sprouts:Node3D
var bulb:MeshInstance3D
var marks=[]
var fire_point:Vector3
var growth_point:Vector3
var builder:SurfaceTool
var tones=[]
var state=-1.
const NORMALS=[Vector3.RIGHT,Vector3.BACK,Vector3.UP]
const SHADE=[.82,.94,1.13]
func _start():
	builder=SurfaceTool.new()
	builder.begin(Mesh.PRIMITIVE_TRIANGLES)
func _brick(x,y,z,w,h,d,idx):
	var dims=Vector3(w,h,d)*(.5*U)
	var at=Vector3(x,y,z)*U
	for j in 3:
		var side=dims*NORMALS[j]
		var a=dims*NORMALS[(j+1)%3]
		var b=dims*NORMALS[(j+2)%3]
		for sign_ in [-1.,1.]:
			var pos=at+side*sign_
			var col=tones[idx]*(SHADE[j] if sign_>0 else .71)
			col.a=1.
			builder.set_color(col)
			for off in [-a-b,a-b,a+b,-a-b,a+b,-a+b]:
				builder.add_vertex(pos+off)
func _end(parent):
	var obj=MeshInstance3D.new()
	var paint=StandardMaterial3D.new()
	paint.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	paint.vertex_color_use_as_albedo=true
	paint.vertex_color_is_srgb=true
	paint.cull_mode=BaseMaterial3D.CULL_DISABLED
	obj.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	obj.mesh=builder.commit()
	obj.material_override=paint
	parent.add_child(obj)
	builder=null
	return obj
func build(st):
	for c in PAL:tones.append(Color(c))
	sled=Node3D.new()
	sled.name="HearthSled"
	add_child(sled)
	sled.position=st._ground(Vector2(753,636))
	sled.rotation.y=-.43
	fire_point=sled.to_global(Vector3(-3.,21.,.0)*U)
	_start()
	# Dull shadows between the runners and the deck.
	_brick(0,.22,0,44,.23,21,21)
	_brick(0,.33,0,40,.27,17,10)
	for side in [-1.,1.]:
		var z=side*10.
		_brick(0,1.27,z,49,2.5,2.64,0)
		_brick(1.,2.48,z,47,1.1,2.72,4)
		for j in 5:
			_brick(24.+j,1.92+j,z,2.,2.8,2.7,0)
			_brick(23.+j,3.3+j,z,2.,1.,2.8,5)
		for x in [-16.,-2.,15.]:
			_brick(x,5.,z,3.4,5.,2.7,2)
			_brick(x,4.,z+side,1.2,1.2,2.,4)
		_brick(0.,7.,z,46,3.,2.,13)
		_brick(0.,9.,z,46,2.,2.23,3)
		for x in [-20.,-13.,7.,19.]:
			_brick(x,9.,z,2.1,5.,3.2,0)
			_brick(x,9.,z+side*1.62,.92,1.,.42,5)
	for j in 9:
		_brick(-19.+4.76*j,8.5,0,4.66,2.2,20.1,[3,4,2,3][j%4])
		if j in [0,2,5,8]:_brick(-19.+4.76*j,10.,7,4.58,1.1,5.,8)
	for z in [-8.,8.]:
		_brick(19.,14.,z,2.4,11.,2.3,12)
		_brick(19.,19.,z,2.74,2.1,2.57,5)
		_brick(18.,13.,z,3.1,2.6,2.56,7)
	_brick(19.,19.1,.0,2.7,2.6,18.,2)
	_brick(19.,20.5,2.,2.8,.8,13.,9)
	# Copper stove with a riveted iron cage. A taper on each end softens
	# the profile without relying on smoothed normals or reflective metal.
	for ring in [[11.,19.,3.,0],[13.,18.,2.,3],[14.,17.,1.,5],[16.,15.,3.,1],[17.,16.,1.,4],[24.,16.,1.,4],[26.,17.,3.,1],[27.,19.,1.,5],[28.,15.,2.,3],[30.,11.,2.,0],[31.,7.,1.,4],[33.,6.,3.,1],[35.,9.,1.,4]]:
		var w=ring[1]
		_brick(-3.,ring[0],.0,w,ring[2],w*.69,ring[3])
		_brick(-3.,ring[0],.0,w*.69,ring[2]+.08,w,ring[3])
	for x in [-8.,-3.,2.]:
		for z in [-6.2,6.2]:
			_brick(x,20.6,z,1.1,9.,1.2,0)
			_brick(x,20.6,z+.29,.54,8.,1.,4)
			for y in [15.,25.]:_brick(x,y,z+.52,1.,1.,1.65,5)
	for x in [-9.,3.]:
		for z in [-5.5,5.5]:
			_brick(x,20.8,z,2.2,18.,2.,1)
			for y in [12.,19.,23.,28.]:_brick(x,y,z,2.5,1.5,2.43,4)
	for j in 4:
		_brick(-18.,11.8+j*1.72,-.32,7.1-j*.51,1.97,13.-j,[6,7,6,3][j])
	_brick(-18.2,14.38,-.16,1.5,8.3,14.,5)
	_brick(-8.,28.93,1.2,5.1,1.4,7.5,8)
	_brick(-9.,29.24,2.,3.,1.23,5.,9)
	_end(sled)
	_start()
	_brick(-3.,20.8,0,12.1,8.7,11.5,9)
	_brick(-3.,20.8,0,13.,8.7,6.5,9)
	bulb=_end(sled)
	sprouts=Node3D.new()
	sprouts.name="FirstGreen"
	add_child(sprouts)
	sprouts.position=st._ground(Vector2(510.,573.))
	growth_point=sprouts.position
	_start()
	for j in 4:
		var x=[-10.,2.,13.,6.][j]
		var z=[-1.,.31,-4.,6.][j]
		_brick(x,.36,z,15.,.5,6.,21)
		_brick(x-.6,.7,z,11.1,.58,4.74,16)
		_brick(x-.32,1.,z,9.4,.6,3.76,17)
		for k in [-1.,1.]:
			var h=4+(j+int(k))%3
			for t in h:
				_brick(x+t*k*1.32,1.3+t*1.37,z+.52*t,2.26,1.88,2.1,18 if t<h-2 else 19)
			_brick(x+(h-1)*k*1.32,1.85+(h-1)*1.37,z+.52*(h-1),1.25,1.81,2.27,20)
		_brick(x,5.7,z-1.,1.94,9.,1.6,18)
		_brick(x+.56,9.73,z-1.,2.39,3.96,1.94,19)
	_end(sprouts)
	for j in 8:
		_start()
		_brick(.0,.78,.0,7.8,.85,7.,21)
		_brick(.0,1.16,.0,6.3,.31,5.4,10)
		for k in 4:
			_brick(-4.57-1.06*sin(k*.97),.85,-4.5+k*3.,2.8,.88,2.15,21)
		var step=_end(self)
		step.position=st._ground(Vector2(397.-j*52.,549.-j*21.+11.*(j%2)))
		step.rotation.y=-.75
		marks.append(step)
func animate(clock,u,cue,t):
	var heat=.91+.086*sin(clock*3.2)
	if cue=="bear_free":heat*=1.-smoothstep(.32,1.13,t)
	elif u.mode=="crush" and not u.broken:heat*=.53
	if absf(heat-state)>.009:
		state=heat
		bulb.material_override.albedo_color=Color("55444b").lerp(Color("ffc161"),heat)
	var growth=1. if u.shows_grass or cue=="bear_free" else 0.
	if cue=="bear_grass":growth=smoothstep(.18,.91,t)
	sprouts.visible=growth>.011
	sprouts.scale.y=maxf(.001,growth)
	for j in marks.size():
		marks[j].visible=cue=="bear_free" and t>2.38+.26*j

