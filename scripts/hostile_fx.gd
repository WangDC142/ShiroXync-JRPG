extends "res://scripts/battle_ui.gd"
## Nature-specific VFX. Only draw on the animation clock and use the emitter
## point of the current cel. Never scale, displace or modulate the body texture.
## Each sequence peaks on age=0, the same instant that changes hp and shields.

const GRID=Vector2(3.,3.)

func _chip(point,radius,color):
	if radius<1. or color.a<.012:return
	var p=point.snapped(GRID)
	var unit=maxf(1.,roundf(radius/3.))
	box(p.x-3.*unit,p.y-unit,6.*unit,3.*unit,color)
	box(p.x-2.*unit,p.y-3.*unit,4.*unit,2.*unit,color)
	box(p.x-unit,p.y+2.*unit,2.*unit,unit,color)

func _filament(a,b,index,phase,drift):
	var stroke=PackedVector2Array()
	var dir=(b-a).normalized().orthogonal()
	var n=clampi(roundi(a.distance_to(b)/21.),5,53)
	for j in n+1:
		var f=float(j)/n
		var amp=sin(f*PI)
		var wave=sin(f*17.44+index*2.28+phase*1.39)*.697+sin(f*38.61+phase*.41+index)*.32
		var jag=(fposmod(sin(j*37.349+phase*53.12+index*11.39)*653.944,1.)-.5)*1.14
		stroke.append((a.lerp(b,f)+dir*(amp*drift*(wave+jag))).snapped(GRID))
	return stroke

func _electric_tendril(socket,dest,age):
	if age<-.195 or age>.195:return
	var w=smoothstep(-.188,-.117,age)*(1.-smoothstep(.06,.179,age))
	var center=socket
	var charge=clampf((age+.195)/.172,.0,1.)
	var phase=floor((age+.195)*22.)
	var c=Color("7ad7fb")
	var arc=Color("b7a7ff")
	if app.reduce_motion:phase=1.
	for j in 3:
		var ang=TAU*j/3.+charge*2.32
		var p=center+Vector2.from_angle(ang)*lerpf(41.,8.,charge)
		_chip(p,6.,alpha(arc,w*.81))
	_chip(center,15.+6.*w,alpha(c,.52*w))
	_chip(center,8.+5.*w,alpha(WHITE,w))
	if age<-.119:return
	var jump=clampf((age+.119)/.119,.0,1.)
	var tip=center.lerp(dest,1.-pow(1.-jump,2.7))
	var path=_filament(center,tip,3.,phase,29.)
	if path.size()<2 or tip.distance_squared_to(center)<39.:return
	draw_polyline(path,alpha(Color("527acb"),.19*w),21.,true)
	draw_polyline(path,alpha(c,.68*w),8.,false)
	draw_polyline(path,alpha(Color("f4fbff"),.96*w),3.,false)
	if not app.reduce_motion:
		for j in 4:
			var index=mini(path.size()-1,roundi(path.size()*(.147+.194*j)))
			var start=path[index]
			var aim=start+(dest-center).normalized()*(50.+j*17.)+Vector2(8.,(44.+22.*sin(j+phase))*(1. if j%2==0 else -1.))
			var fork=_filament(start,aim,7.+j,phase,13.)
			draw_polyline(fork,alpha(arc,.91*w),4.,false)
			draw_polyline(fork,alpha(FROST,.76*w),1.6,false)
			_chip(aim,4.,alpha(FROST,w*.83))
	if age>-.014:
		for j in 3:
			var p=dest+Vector2.from_angle(j*TAU/3.+phase*.87)*62.
			draw_polyline(_filament(dest,p,2.+j,phase,11.),alpha(c,.86*w),3.,false)

func _silk_snare(lens,dest,age,index):
	if age<-.215 or age>.407:return
	var thread=Color("fc9ba2")
	var bright=Color("ffddd2")
	var toss=clampf((age+.197)/.197,.0,1.)
	var knot=lens.lerp(dest,1.-pow(1.-toss,2.06))
	var taut=smoothstep(-.205,-.126,age)*(1.-smoothstep(.024,.157,age))
	if taut>.02 and knot.distance_squared_to(lens)>16.:
		var normal=(knot-lens).normalized().orthogonal()
		var line=PackedVector2Array()
		for j in 19:
			var f=j/18.
			var bias=(1.-toss)*sin(PI*f)*(.64*sin(f*8.1+index*5.4)+.896)*69.
			line.append((lens.lerp(knot,f)+normal*bias).snapped(Vector2(1.5,1.5)))
		draw_polyline(line,alpha(Color("ad243e"),.245*taut),9.,true)
		draw_polyline(line,alpha(thread,.845*taut),2.3,true)
		_chip(knot,8.,alpha(bright,taut))
	var unfold=smoothstep(-.165,-.009,age)
	var close=smoothstep(.006,.246,age)
	var fade=unfold*(1.-smoothstep(.201,.404,age))
	if fade<.01:return
	var r=(93.-39.*close)*(.16+.84*unfold)
	var spokes=[]
	var step=TAU/7.
	var angle=-.28+index*.37+close*.192
	var center=knot.snapped(GRID)
	for j in 7:
		var point=Vector2.from_angle(angle+j*step)*Vector2(1.04,.846)*r*(.95+.15*sin(j*38.29))
		spokes.append(point)
		draw_line(center,(center+point*1.15).snapped(GRID),alpha(thread,.76*fade),2.,true)
	for loop in [.51,.94]:
		var path=PackedVector2Array()
		for j in 7:
			var point=spokes[j]*loop
			var next=spokes[(j+1)%7]*loop
			path.append((center+point).snapped(GRID))
			path.append((center+(next+point)*.408).snapped(GRID))
		path.append(path[0])
		draw_polyline(path,alpha(Color("992643"),.232*fade),6.,true)
		draw_polyline(path,alpha(bright if loop>.6 else thread,.91*fade),2.1,true)
	for j in 7:
		var point=center+spokes[j]*(.972+smoothstep(.166,.36,age)*.692)
		_chip(point,4.8,alpha(bright,.937*fade))

func _can_volley(socket,dest,age,index):
	if age<-.204 or age>.355:return
	var col=[Color("ea6746"),Color("69bac9"),Color("cea450"),Color("ad89cb")][index%4]
	var v=clampf((age+.204)/.204,.0,1.)
	if age<.013:
		var radius=86.+(3-index)*44.
		for j in range(5,-1,-1):
			var q=maxf(0.,v-.033*j)
			var p=socket.lerp(dest,q)-Vector2(.0,sin(q*PI)*radius)
			if j>0:
				_chip(p+Vector2(.0,sin(j*1.77+index)*13.),maxf(2.,9.-j*1.3),alpha(col,.76-j*.098))
				continue
			var roll=roundf((v*8.01+index*.34)*8./PI)*PI/8.
			draw_set_transform(p.round(),roll,Vector2.ONE)
			box(-12.,-15.,24.,30.,Color("291f32"))
			box(-10.,-18.,20.,36.,Color("291f32"))
			box(-9.,-14.,18.,28.,col.darkened(.22))
			box(-9.,-11.,14.,21.,col)
			box(-6.,-9.,3.,16.,col.lightened(.62))
			box(-8.,-16.,16.,4.,MILK);box(-8.,11.,16.,4.,MILK)
			box(-3.,-16.,6.,2.,MIST)
			box(-4.,-5.,10.,9.,Color("faf1bf"));box(-2.,-3.,5.,5.,Color("cc6036"))
			draw_set_transform(Vector2.ZERO,.0,Vector2.ONE)
	if age>.0:
		var t=age/.355
		for j in 10:
			var a=TAU*j/10.+index
			var p=dest+Vector2.from_angle(a)*t*(74.+j*6.)+Vector2(0.,142.*t*t-89.*t)
			_chip(p,6.4-3.3*t,alpha(col if j%3 else FROST,1.-t*t))

# A single breath opens into the whole formation. Keep the centre opaque only
# near the throat. Discrete heat, ember and ash layers separate at the far end.
var cinder_layer:ColorRect
func prepare_breath():
	if cinder_layer:return
	cinder_layer=ColorRect.new()
	cinder_layer.name="EmberFront"
	cinder_layer.mouse_filter=Control.MOUSE_FILTER_IGNORE
	cinder_layer.show_behind_parent=true
	var shader_material=ShaderMaterial.new()
	shader_material.shader=preload("res://shaders/cinder.gdshader")
	cinder_layer.material=shader_material
	cinder_layer.hide()
	add_child(cinder_layer)

func _heat_front(muzzle,targets,age):
	if age<-.20 or age>.391 or targets.is_empty():return
	prepare_breath()
	var bright=smoothstep(-.197,-.114,age)*(1.-smoothstep(.062,.28,age))
	var center=Vector2.ZERO
	for p in targets:center+=p
	center/=targets.size()
	var to=center+Vector2(58.,-8.)
	var n=(to-muzzle).normalized().orthogonal()
	var spread=.0
	for point in targets:spread=maxf(spread,absf((point-center).dot(n)))
	spread=clampf(spread+28.,63.,179.)
	if app.reduce_motion:bright*=.54
	var x0=floorf(muzzle.x/3.)*3.-24.
	var y0=floorf((minf(muzzle.y,to.y)-369.)/3.)*3.
	var size_px=Vector2(ceilf((to.x-x0+237.)/3.)*3.,ceilf((absf(muzzle.y-to.y)+738.)/3.)*3.)
	cinder_layer.position=Vector2(x0,y0)
	cinder_layer.size=size_px
	var mat=cinder_layer.material
	mat.set_shader_parameter("extent",size_px)
	mat.set_shader_parameter("vent",muzzle-cinder_layer.position)
	mat.set_shader_parameter("aim",to-cinder_layer.position)
	mat.set_shader_parameter("age",age)
	mat.set_shader_parameter("flow_time",-1.)
	mat.set_shader_parameter("spread",spread)
	mat.set_shader_parameter("intensity",bright)
	cinder_layer.visible=bright>.0
	var t=floorf((age+.21)*34.)/34.
	for j in 73:
		var u=clampf((t-fposmod(j*.0873,.157))/.357,.0,1.)
		if u<=.0 or u>=1.:continue
		var radial=sin(j*73.471)*(.66+.41*sin(j*.6))
		var p=muzzle.lerp(to,u)+n*u*((spread+38.)*radial+23.*sin(u*15.+j))-Vector2(.0,185.*u*u)
		var r=1.76+fposmod(j*13.77,3.45)
		var col=Color("ffdd85") if j%2 else Color("fe874d")
		var gain=.63 if app.reduce_motion else 1.
		_chip(p,r,alpha(col,gain*sin(u*PI)*.96))
		if j%3==0:box(snappedf(p.x,3.)-11.,snappedf(p.y,3.),9.,3.,alpha(col,.68*gain*sin(u*PI)))

func _drain_pulse(start,core,age,index):
	if age<-.161 or age>.409:return
	var t=clampf((age+.161)/.534,.0,1.)
	var dir=(core-start).normalized()
	var n=dir.orthogonal()
	var col=Color("a4efd5")
	for j in 4:
		var now=clampf((t-.067*j)*1.284,.0,1.)
		if now<=.0 or now>=1.:continue
		var stream=PackedVector2Array()
		for trail in 7:
			var f=maxf(.0,now-.024*trail)
			var p=start.lerp(core,f)+n*(sin(f*PI)*(56.+49.*sin(j*1.784+index))+sin(17.*f+j*2.8)*10.)
			stream.append(p.snapped(GRID))
		draw_polyline(stream,alpha(col,.32*sin(PI*now)),3.,false)
		_chip(stream[0],6.+2.*sin(j+now*8.),alpha(col,.93*sin(PI*now)))
		_chip(stream[0],3.,alpha(FROST,sin(PI*now)))
	if age>.063:
		var fade=sin(PI*clampf((age-.063)/.342,.0,1.))
		_chip(core,16.,alpha(col,.413*fade))
