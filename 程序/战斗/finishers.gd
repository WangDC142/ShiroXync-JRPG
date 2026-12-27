extends "res://程序/战斗/armory_fx.gd"
## Four set pieces on the actual field. All lights, summons, projectiles and
## environmental reactions take their time from the same score as the actors.
func _finisher(e):
	var st=app.stage
	var ink=SIGNATURE[e.actor]
	var final=e.track[-1].at
	var t=e.time
	var w=_window(t,.012,.311,final+.14,e.duration-.043)
	var actor=st.at(e.actor,.5)
	_glow(st.pts[e.actor],223.,ink,.58*w,.37)
	_glow(actor,188.,ink,.282*w,1.,.33,t)
	var band=29.*w
	gradient(Rect2(0.,0.,1600.,106.),alpha(Color("020812"),.74*w),Color("02081200"))
	gradient(Rect2(0.,778.,1600.,122.),Color("03071600"),alpha(Color("030716"),.81*w))
	box(0.,0.,1600.,band,alpha(Color("030714"),w))
	box(0.,900.-band,1600.,band+.25,alpha(Color("030714"),w))
	match e.actor:
		0:_azure_aegis(e,t,st)
		1:_neon_hunt(e,t,st)
		2:
			_lunar_collapse(e,t,st)
			return
		3:_daybreak(e,t,st)
	if e.actor==3:return
	# Splash, splinters and floor light are attached to each *actual* hit.
	for beat in e.track:
		var age=t-beat.at
		if age<.0 or age>.794:continue
		var last=beat==e.track[-1]
		for h in beat.hits:
			var p=st.at(h.id,.491)
			var amplitude=1.-smoothstep(.017,.41 if last else .215,age)
			_glow(p,233. if last else 125.,ink,.72*amplitude,1.1,1.,t)
			_splinters(p,age,.679 if last else .458,246. if last else 151.,ink,35 if last else 19,h.id+3.1*beat.idx,.87)
			_shine(p,61. if last else 28.,PEARL,amplitude)
			if last:
				_ground_wave(st.pts[h.id],age,.684,293.,ink,true)
				_splinters(st.pts[h.id],age,.646,194.,PEARL,27,h.id,1.82)

func _facet(p,d,length,width,front,side,a):
	if a<.02 or length<3.:return
	var q=p.snapped(GRID)
	var top=(q+d*length).snapped(GRID)
	var hip=q+d*length*.196
	var s=d.orthogonal()*width
	tri(top,(hip-s).snapped(GRID),q,alpha(side,a))
	tri(top,(hip+s).snapped(GRID),q,alpha(front,a))
	draw_line((hip+s).snapped(GRID),top,alpha(FROST,.82*a),2.4,false)

func _plumes(p,age,ink,span,count,gravity=1.):
	if age<.0 or age>1.:return
	var t=floorf(age*48.)/48.
	var amp=sin(PI*pow(t,.69))
	for i in count:
		var angle=i*2.399+1.1
		var d=Vector2(cos(angle),sin(angle)*.82)
		var r=span*(.39+.61*absf(sin(i*5.81)))*(1.-pow(1.-t,2.68))
		if app.reduce_motion:r*=.65
		var q=p+d*r+Vector2(.0,gravity*(t*t-.55*t)*147.)
		var v=d.rotated(t*(1.17+i%5))
		_facet(q,v,amp*(16.+i%4*9.),(3.+i%5)*amp,ink,FROST,amp*.89)

func _barrier(st,now,intensity):
	for id in st.team:
		var p=st.at(id,.49)
		var k=clampf((now-.048*id)/.266,.0,1.)
		var intensity0=k*intensity
		var mid=p+Vector2(-49.,7.+26.*(1.-k))
		_glow(mid,102.,AQUILA,intensity0*.45)
		_sigil(1,mid,82.,intensity0,.0,false,-1,.34*(1.-k),k)
		_ground_wave(st.pts[id],now-.042*id,.53,81.,AQUILA)

func _azure_aegis(e,t,st):
	var hero=st.at(0,.52)
	var enemy=e.track[-1].hits[0].id
	var feet=st.pts[enemy]
	var point=st.at(enemy,.499)
	var shield=_window(t,.024,.286,.678,.979)
	var k=smoothstep(.409,.794,t) if e.track.size()>1 else .0
	var charge=hero+Vector2(-120.,-11.)
	var crest=charge.lerp(point+Vector2(54.,25.),k)
	if shield>.0:
		_glow(crest,229.,AQUILA,.662*shield,1.,.61,t)
		_sigil(1,crest,246.+39.*k,shield,-.06*k,false,0,.36*k,smoothstep(.015,.314,t),smoothstep(.773,1.021,t))
		for j in 7:
			var part=fposmod(.94*t+j*.147,1.)
			var reach=36.+168.*(1.-part)
			var angle=TAU*j/7.+t*.257
			var pos=crest+Vector2.from_angle(angle)*reach
			_shine(pos,8.+7.*part,PEARL,shield*sin(part*PI))
	for beat in e.track:
		var age=t-beat.at
		if age<-.404 or age>.805:continue
		for hit in beat.hits:
			var p=st.at(hit.id,.52)
			var root=st.pts[hit.id]
			match beat.cue:
				0:
					_edge(p,-.155,191.,66.,age,AQUILA,41.,.487)
					_edge(p+Vector2(0.,25.),-.223,182.,42.,age-.041,PEARL,17.,.448)
					_ground_wave(root,age,.509,208.,SPARK,true)
					_plumes(p,age/.67,AQUILA,202.,21)
				1:
					_edge(p,-1.042,218.,98.,age,AQUILA,41.,.546)
					_edge(p+Vector2(19.,37.),-.879,223.,88.,age-.055,PEARL,15.,.53)
					_splinters(root,age,.64,247.,AQUILA,38,1.391,1.53)
				2:
					_ice_break(root,age)
					_plumes(p,age/.74,SPARK,318.,32,1.68)
	var blade=_window(t,1.335,1.712,2.399,2.848)
	var come=smoothstep(1.354,1.866,t)
	var fall=pow(smoothstep(1.97,2.338,t),1.91)
	var impact=_window(t,2.251,2.328,2.366,2.632)
	var apex=Vector2(feet.x+45.,261.)+Vector2(35.*(1.-come),-16.*(1.-come))
	var length=367.+54.*come
	var down=Vector2(feet.x+19.,feet.y-length*.427)
	var mid=apex.lerp(down,fall)
	if blade>.0:
		_glow(mid,337.,AQUILA,.655*blade,1.23,.61,t*.67)
		var tip=mid+Vector2(0.,length*.443)
		var guard=mid-Vector2(0.,length*.21)
		_sigil(0,mid,length,blade,-.061*(1.-come),false,-1,.47*impact+.27*(1.-fall),come,smoothstep(2.418,2.805,t))
		for j in 2:
			var s=1.-2.*j
			var pp=guard+Vector2(s*117.,0.)
			_shine(pp,31.+impact*26.,PEARL,blade)
			var p0=pp+Vector2(s*179.*come,0.)
			tri(pp-Vector2(0.,3.),pp+Vector2(0.,3.),p0,alpha(PEARL,blade*.66))
		_shine(tip,46.,AQUILA,blade)
		for i in 18:
			var w=fposmod(i*.618+t*.842,1.)
			var x=(-1. if i%2 else 1.)*(49.+109.*absf(cos(i*4.93)))
			var pt=Vector2(mid.x+x,86.+w*443.)
			var size=18.+37.*(i%4)
			tri(pt-Vector2(2.,size),pt+Vector2(2.,size*.09),pt-Vector2(1.,size*.08),alpha(AQUILA,.62*blade*sin(w*PI)))
			_chip(pt,3.+i%3,alpha(FROST,sin(w*PI)*blade))
		_beam_line(Vector2(mid.x,67.),feet,29.+37.*impact,AQUILA,impact*.87)
	_barrier(st,t-2.334,_window(t,2.316,2.643,2.878,3.202))

func _ice_break(feet,age):
	if age<.0 or age>.711:return
	_glow(feet,355.,AQUILA,_window(age,.0,.049,.142,.511)*.91,.29)
	for side in [-1.,1.]:
		for i in 7:
			var k=clampf((age-.023*i)/.498,.0,1.)
			var f=sin(PI*pow(k,.656))
			var p=feet+Vector2(side*(37.+i*34.),11.*cos(i*2.03))
			var d=Vector2(side*(.05+.127*i),-1.).normalized()
			var len0=(101.+87.*sin(i*4.78+side*3.24))*f
			_facet(p,d,len0,(15.+i%4)*f,SPARK,Color("3173b9"),f)
			_chip(p+d*len0,5.,alpha(FROST,f))

func _outrider(origin,n,t,merge,focus):
	var slot=[Vector2(-97.,-178.),Vector2(-135.,48.),Vector2(104.,-202.),Vector2(123.,47.)][n]
	var q=smoothstep(.039+n*.038,.395+n*.058,t)
	var rail=origin+Vector2(42.,-95.)+slot*q
	rail+=Vector2(sin(t*5.6+n)*19.,cos(t*4.6+n*1.63)*22.)
	var angle=TAU*n/4.+.78+t*.51
	var pack=focus+Vector2(cos(angle),sin(angle)*.88)*128.
	return rail.lerp(pack,merge)

func _neon_hunt(e,t,st):
	var lung=st.cam.unproject_position(st._ground(st.anchor(1)))
	var tip=st.emitter(1)
	var dest_id=e.hits[0].id
	var target=st.at(dest_id,.451)
	var focus=Vector2(846.,334.)
	var merge=smoothstep(1.58,2.031,t)
	var accent=Color("ff489b")
	var group=_window(t,.26,.74,1.873,2.134)
	for i in 4:
		var active=_window(t,.035+i*.059,.298+i*.071,1.98,2.317)
		var pos=_outrider(lung,i,t,merge,focus)
		var energy=.0
		for b in e.track:
			if b.cue!=i:continue
			var age=t-b.at
			var f=clampf((t-b.start)/(b.at-b.start),.0,1.)
			energy=_window(t,b.start-.083,b.start,b.start+.067,b.at+.023)
			pos.x+=28.*energy
			var hit=target+Vector2(21.*sin(3.29*i),[-84.,61.,-12.,39.][i])
			var muzzle=pos-Vector2(54.,0.)
			if f>.0 and f<1.:
				var bend=Vector2(-19.,(1.-2.*(i%2))*58.)
				var aim=_dart(muzzle,hit,f,bend,accent,193.,16.,true)
				_bolt_path(muzzle,aim,i,f*.24,19.,NEON,.62)
				_glow(aim,87.,accent,.83)
				_shine(aim,29.,FROST,.91)
			if age>=.0 and age<.346:
				var k=1.-smoothstep(.054,.326,age)
				_edge(hit,-.46+i*.281,114.+i*13.,33.,age,NEON,18.,.381)
				_splinters(hit,age,.327,125.,SPARK,13,i*1.33)
				_glow(hit,121.,NEON,k*.48)
			if energy>.0:
				_beam_line(tip,muzzle,2.,NEON,.28*energy)
				_shine(tip,36.,SPARK,energy)
				_shine(muzzle,49.,NEON,energy)
		_sigil(2,pos,121.+29.*energy,active,-.045+.069*sin(4.*t+i),false,-1,energy,.0+smoothstep(.024,.253+i*.031,t),smoothstep(2.031,2.286,t))
		_glow(pos,105.,accent,active*(.34+.34*energy))
		if merge>.0:
			_bolt_path(pos,focus,i,t,22.,NEON,active*merge)
		elif group>.0 and not app.reduce_motion:
			var before=_outrider(lung,i,t-.14,.0,focus)
			_beam_line(before+Vector2(82.,0.),pos+Vector2(28.,0.),3.,accent,.55*group)
	var charged=_window(t,1.59,1.984,2.084,2.337)
	_glow(focus,294.,accent,.71*charged,1.,1.,t*2.4)
	_shine(focus,126.*charged,NEON,charged,.73)
	for n in 3:
		var a=t*(4.1+.37*n)+TAU*n/3.
		var r=171.-126.*merge
		_arc_px(focus,r,.89,alpha(NEON,charged),5.,a,a+1.84)
	if t<1.85:return
	# The fifth shot locks all four rails to the path of a single beast.
	# Its muzzle (left edge), not the centre of the texture, reaches the mark.
	var rush=smoothstep(2.084,2.797,t)
	var bright=_window(t,1.867,2.114,2.527,2.897)
	var end=Vector2(target.x-43.,target.y-9.)
	var base=focus+Vector2(143.,5.)
	var p=base.lerp(end,rush)
	p.y-=46.*sin(PI*rush)
	var extent=lerpf(259.,551.,smoothstep(1.942,2.407,t))
	var mouth=p+Vector2(-extent*.407,extent*.125)
	_glow(p,395.,accent,bright*.65,.67,.33,t)
	_glow(mouth,153.,accent,.45*bright)
	_sigil(3,p,extent,bright,.0,false,1,.13+.43*charged,smoothstep(1.832,2.102,t),smoothstep(2.60,2.827,t))
	if bright>.0:
		for j in 22:
			var q=fposmod(t*2.13+j*.618,1.)
			var k=sin(PI*q)*bright
			var x=extent*(.19+.87*q)
			var offset=Vector2(x,sin(j*2.379)*extent*.29)
			var h=(p+offset).snapped(GRID)
			var length=(53.+absf(cos(j*4.96))*136.)*(.52+_rush_length(t))
			tri(h-Vector2(0.,4.),h+Vector2(0.,4.),h+Vector2(length,-16.),alpha(NEON,.57*k))
			if j%3==1:_beam_line(h,h+Vector2(length*.69,-9.),3.,SPARK,k*.76)
		_shine(mouth,47.*bright,NEON,bright)
	var since=t-e.track[-1].at
	if since<-.141:return
	for j in 3:
		_edge(target+Vector2(-57.+j*59.,-7.+11.*j),-1.147+j*.091,224.-16.*j,69.,since-.042*j,NEON if j!=1 else PEARL,29.,.522)
	_plumes(target,since/.601,NEON,359.,28,.09)

func _rush_length(t):
	return .72*smoothstep(2.067,2.54,t) if not app.reduce_motion else .0

func _falling_stars(t,w):
	# Seeded constant trails keep the sky still between frames and during pause.
	if w<.015:return
	for i in 69:
		var speed=(43.+i%7*12.)*(.37 if app.reduce_motion else 1.)
		var pos=Vector2(41.+fposmod(i*373.33-t*speed*.51,1517.),59.+fposmod(i*71.71+t*speed,595.))
		var a=sin(clampf((pos.y-59.)/595.,.0,1.)*PI)*w
		var col=PEARL if i%4==1 else NOVA
		if i%6==0:_shine(pos,10.+i%8,col,a,1.2)
		else:_chip(pos,3.+i%3,alpha(col,a*.84))

# The lunar disc is a separate layer underneath the attack strokes and combat labels.
var lunar_disc: ColorRect
func _lunar_body(p,r,t,veil,fracture,k):
	if k<.01:return
	if not lunar_disc:
		lunar_disc=ColorRect.new()
		lunar_disc.name="LunarEclipse"
		lunar_disc.mouse_filter=Control.MOUSE_FILTER_IGNORE
		lunar_disc.show_behind_parent=true
		lunar_disc.material=ShaderMaterial.new()
		lunar_disc.material.shader=preload("res://特效/战斗特效/lunar_eclipse.gdshader")
		add_child(lunar_disc)
	lunar_disc.size=Vector2.ONE*roundf(3.6*r)
	lunar_disc.position=(p-lunar_disc.size*.5).round()
	var mat=lunar_disc.material
	mat.set_shader_parameter("power",k)
	mat.set_shader_parameter("clock_s",t)
	mat.set_shader_parameter("spin",t*(.15 if app.reduce_motion else .52))
	mat.set_shader_parameter("eclipse",veil)
	mat.set_shader_parameter("rupture",fracture)
	mat.set_shader_parameter("pixel_span",maxf(48.,lunar_disc.size.x/3.))
	lunar_disc.show()

var lunar_field: ColorRect
var lunar_gate: ColorRect

func _moon_layer(label,shader):
	var layer=ColorRect.new()
	layer.name=label
	layer.show_behind_parent=true
	layer.mouse_filter=Control.MOUSE_FILTER_IGNORE
	layer.material=ShaderMaterial.new()
	layer.material.shader=shader
	add_child(layer)
	return layer

func _moon_space(origin,ground,age,quake,dim):
	if not lunar_field:
		lunar_field=_moon_layer("TidalLens",preload("res://特效/战斗特效/lunar_tide.gdshader"))
		lunar_field.size=Vector2(1600,900)
	lunar_field.material.set_shader_parameter("locus",origin)
	lunar_field.material.set_shader_parameter("floor_pos",ground)
	lunar_field.material.set_shader_parameter("age",age)
	lunar_field.material.set_shader_parameter("quake",quake)
	lunar_field.material.set_shader_parameter("motion",.0 if app.reduce_motion else 1.)
	lunar_field.material.set_shader_parameter("dim",dim)
	lunar_field.show()

func _moon_gate(p,r,t,k,unfold):
	if k<.005:return
	if not lunar_gate:
		lunar_gate=_moon_layer("MoonGate",preload("res://特效/战斗特效/lunar_seal.gdshader"))
	lunar_gate.size=Vector2.ONE*roundf(r*2.44)
	lunar_gate.position=(p-lunar_gate.size*.5).round()
	lunar_gate.material.set_shader_parameter("scale_px",lunar_gate.size.x/2.35)
	lunar_gate.material.set_shader_parameter("clock_s",t*(.24 if app.reduce_motion else 1.))
	lunar_gate.material.set_shader_parameter("strength",k)
	lunar_gate.material.set_shader_parameter("reveal",unfold)
	lunar_gate.show()

# Fragments start on the surface and continue along the same trajectory through the lens.
func _moon_debris(p,age):
	if age<.052 or age>1.82:return
	var u=age-.052
	for i in (34 if app.reduce_motion else 88):
		var a=i*2.39996
		var d=Vector2.from_angle(a)
		var speed=157.+fposmod(i*113.7,402.)
		var life=.62+fposmod(i*.417,1.09)
		var fade=1.-smoothstep(life*.52,life,u)
		if fade<.01:continue
		var depth=.58+.42*absf(cos(i*3.1))
		var dist=(44.+fposmod(i*44.83,105.)+speed*u*(1.-.38*u))
		var q=p+Vector2(d.x,d.y*.76)*dist+Vector2(0.,-171.*u+246.*u*u)
		var twist=a+u*(2.+i%7)*(-1. if i%2 else 1.)
		var span=(12.+i%6*8.)*fade*depth
		var axis=Vector2.from_angle(twist)
		_facet(q-axis*span*.4,axis,span,span*.43,Color("b98dff"),Color("512b98"),fade)
		if i%3==0:_shine(q,11.*fade,PEARL,fade)
		if u<.42:_beam_line(q,q-d*speed*.086,3.,NOVA,fade*(1.-u/.42))

func _moon_quake(p,age):
	if age<.0 or age>=1.11:return
	var f=clampf(age/1.08,0.,1.)
	var reach=70.+755.*(1.-pow(1.-f,2.))
	var fade=1.-smoothstep(.36,1.,f)
	for j in 3:
		var r=reach-46.*j
		_arc_px(p,r,.317,alpha(PEARL if j==0 else NOVA,fade*(.91-j*.18)),6.-j*1.5)
	for i in 20:
		var a=i*2.39996
		var ray=Vector2(cos(a),sin(a)*.32)
		var root_pos=p+ray*53.
		var stop=210.+fposmod(i*83.6,463.)
		for j in 9:
			var dist=53.+(stop-53.)*(j+1)/9.
			if dist>reach:break
			var q=p+ray*dist+Vector2(sin(i*31.+j*14.3)*14.,cos(i*13.+j*4.)*6.)
			draw_line(root_pos,q,alpha(Color("291942"),fade),9.,false)
			draw_line(root_pos,q,alpha(NOVA if j%3 else PEARL,fade),3.,false)
			root_pos=q
		var v=p+ray*reach
		var height=sin(f*PI)*(24.+fposmod(63.8*i,102.))
		for j in 4:
			var dust=v-ray*(14.+j*17.)+Vector2(0.,-height*absf(sin(i*12.3+j*4.)))
			_chip(dust,6.+j*2.,alpha(Color("b296bd"),fade*.82))
		_facet(v,Vector2(.38*cos(a),-1.),height,13.,Color("9475bd"),Color("342349"),fade)
		_chip(v-Vector2(0.,height+16.),7.,alpha(PEARL,fade))

func _lunar_collapse(e,t,st):
	var first=e.track[0]
	var collision=first.at
	var second=collision+.86 if e.track.size()==1 else e.track[-1].at
	var age=t-collision
	var quake=t-second
	var ground=Vector2.ZERO
	for h in first.hits:ground+=st.pts[h.id]
	ground/=float(first.hits.size())
	var center=ground-Vector2(0.,134.)
	var portal=Vector2(673.,292.)
	var opening=smoothstep(.0,1.12,t)
	var gate=_window(t,.0,.98,1.96,2.61)
	var w=_window(t,.0,.81,second+.22,e.duration-.05)
	_moon_space(center,ground,age,quake,w*.82)
	_moon_gate(portal,26.+212.*opening,t,gate,smoothstep(.0,.86,t))
	_falling_stars(t,w*.72)
	var birth=smoothstep(.83,1.84,t)
	var fall=pow(smoothstep(1.91,collision,t),1.67)
	var moon=portal.lerp(center,fall)+Vector2(-24.,-69.)*sin(PI*fall)
	var crack=smoothstep(.0,.154,age)
	var broken=smoothstep(.084,.306,age)
	var r=(6.+141.*birth+24.*fall)*(1.+.33*broken)
	var body=birth*(1.-broken)
	_lunar_body(moon,r,t,.0,crack,body)
	if lunar_field.get_index()!=0:move_child(lunar_field,0)
	if gate>.01:
		for i in 48:
			var a=i*2.39996+t*.58
			var z=fposmod(i*.618+t*.82,1.)
			var p=portal+Vector2.from_angle(a)*(37.+z*276.)*opening
			_shine(p,(3.+i%6)*sin(z*PI),PEARL,gate)
	if age<.0 and fall>.001:
		for i in 27:
			var axis=(portal-center).normalized()
			var offset=axis.rotated((i-13)*.108)*r*1.015
			var head=moon+offset
			var tail=head+axis*(54.+i%5*36.)*fall
			_beam_line(head,tail,3.+i%4,NOVA,fall*.84)
		_arc_px(ground,65.+fall*171.,.31,alpha(NOVA,fall),4.)
	if age>=.0:
		_moon_debris(center,age)
		var spark=_window(age,.03,.145,.17,.56)
		_shine(center,152.*spark,PEARL,spark,.73)
		for i in 18:
			var ray=Vector2.from_angle(i*2.39996)
			_beam_line(center+ray*46.,center+ray*(115.+i%6*39.),5.,FROST,spark*.72)
		var pull=_window(age,.18,.41,.63,.96)
		for i in 7:
			var a=i*TAU/7.+age*3.1
			var size=64.+age*217.+sin(i*4.)*32.
			_arc_px(center,size,.88,alpha(NOVA if i%2 else FROST,pull*.78),3.,a,a+.67)
	_moon_quake(ground,quake)
	for beat in e.track:
		var dt=t-beat.at
		if dt<.0 or dt>.69:continue
		for h in beat.hits:
			var p=st.at(h.id,.52)
			var feet=st.pts[h.id]
			var strength=1.-smoothstep(.02,.39,dt)
			_glow(p,201.,NOVA,.54*strength,1.07,.71,t)
			_shine(p,58.*strength,FROST,strength)
			_splinters(p,dt,.62,204.,NOVA,23,h.id,.98)
			if beat.idx>0:_ground_wave(feet,dt,.63,195.,PEARL,true)


func _daybreak(e,t,st):
	var feet=st.pts[3]
	var heart=st.at(3,.484)
	var mirror=feet+Vector2(.0,6.)
	var k=_window(t,.032,.523,2.159,2.948)
	var span=smoothstep(.51,1.13,t)
	var full=_window(t,.672,1.006,2.103,2.692)
	var beat=e.track[0]
	var age=t-beat.at
	var chime=_window(age,-.331,-.018,.064,.548)
	var blossom=mirror-Vector2(.0,58.+23.*span)
	var colour=Color("82fff2")
	var open=smoothstep(.045,.827,t)
	var size=130.+113.*open+29.*chime
	_glow(mirror,395.,colour,.46*k,.381)
	_glow(heart,307.,PEARL,.383*k,1.1,.96,t*.53)
	_glow(blossom,244.,JADEITE,.46*k)
	for m in 3:
		var r=73.+m*39.+span*47.
		var start=.0 if app.reduce_motion else t*(.719-.86*m)+m*.381
		for n in 4:
			var a=start+n*TAU/4.
			_arc_px(mirror,r,.271,alpha(PEARL if m==1 else colour,k*.78),3.,a,a+1.21)
			_chip(mirror+Vector2(cos(a),sin(a)*.271)*r,4.+m*2.,alpha(FROST,k))
	# Wing pivot at the shoulder. The feather fan has a distinct upstroke,
	# hold, inward tuck and release. The artist's cel is never stretched.
	var fold=_window(t,1.214,1.612,1.643,1.924)
	var spread=224.+32.*span-39.*fold+26.*chime
	var tilt=.28-.472*span-.141*fold+.323*chime
	for side in [-1.,1.]:
		var hinge=heart+Vector2(11.*side,23.)
		var offset=Vector2(side*.431,-.389).rotated(side*tilt)*spread
		var wing_center=hinge+offset
		_glow(wing_center,161.,SPARK,full*.39,1.16)
		_sigil(6,wing_center,spread,full,side*tilt,side<.0,3,.24*chime,span,smoothstep(2.25,2.706,t))
		var edge=wing_center+offset*.8
		_shine(edge,35.,PEARL,full*.88)
		for n in 10:
			var v=fposmod(t*.716+n*.141,1.)
			var pos=hinge.lerp(edge,v)+Vector2(side*53.*sin(n),v*87.+31.+31.*cos(n*7.71))
			_shine(pos,9.+n%3*5.,colour,sin(v*PI)*full)
	var halo=heart-Vector2(0.,100.)
	_arc_px(halo,58.+11.*chime,.25,alpha(PEARL,full),5.)
	_arc_px(halo,47.+9.*chime,.25,alpha(FROST,full),2.)
	_sigil(7,blossom,size,k,.0,false,3,.14*chime,open,smoothstep(2.456,2.933,t))
	_shine(blossom-Vector2(0.,size*.171),38.+32.*chime,PEARL,k)
	# The visible links arrive successively, but there is only one party-wide
	# recovery / revive marker in the combat model.
	for h in beat.hits:
		var id=h.id
		var to=st.pts[id]
		var anchor_point=st.at(id,.41)
		var f=clampf((t-1.097-id*.084)/.485,.0,1.)
		var alive=_window(t,1.124+id*.084,1.655+id*.084,2.153,2.773)
		if id!=3 and f>.0:
			var curve=Vector2(24.,-111.-19.*id)
			var path=PackedVector2Array()
			for j in 34:
				var v=f*j/33.
				path.append((blossom.lerp(to,v)+curve*sin(v*PI)).snapped(GRID))
			draw_polyline(path,alpha(JADEITE,.22*alive),10.,false)
			draw_polyline(path,alpha(PEARL,.77*alive),3.,false)
			_shine(path[-1],28.,colour,alive)
		if id!=3:_glow(anchor_point,157.,PEARL,.337*chime,.947,1.16,t)
		if id!=3:
			_sigil(7,to-Vector2(.0,34.),98.,alive,.0,false,id,chime*.76,smoothstep(.32,1.,f),smoothstep(2.31,2.704,t))
			_arc_px(to,59.+chime*26.,.25,alpha(PEARL,alive),3.)
		if age>=.0:
			_ground_wave(to,age,.744,117.,JADEITE)
			_plumes(anchor_point,age/.847,PEARL,143.,16,-.41)
			for n in 7:
				var r=clampf((age-n*.039)/.471,.0,1.)
				var point=to+Vector2(89.*sin(n*2.4),-r*218.)
				_shine(point,9.+n%4*6.,PEARL if n%2 else colour,sin(r*PI))
	for n in 41:
		var u=fposmod(n*.617+t*.5,1.)
		var end=Vector2(735.+fposmod(n*173.85,786.),601.+139.*sin(n*4.7))
		var point=end+Vector2(cos(n+t*1.27)*21.,-u*452.)
		var fade=sin(u*PI)*k
		if n%4==0:_shine(point,14.,PEARL,fade*.78)
		else:_chip(point,4.+n%3,alpha(colour,fade*.821))
