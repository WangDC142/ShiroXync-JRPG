extends "res://scripts/hero_fx.gd"
## Weapon silhouettes, rune impacts and the mobile healer share the strike
## timeline. Every shape is drawn in the same snapped grid as the snow spray.
const COAL=Color("dc5239")
const FORGE=Color("ff9d45")
const RIME=Color("88eaff")
const GLASS=Color("4685d5")
const IRIS=Color("c895ff")
const FLASH=Color("ffe881")
const METAL_INK=Color("beceec")
const WEAPON_INK={"双刀":AQUILA,"大剑":METAL_INK,"机枪":NEON,"手枪":SPARK,"法杖":PEARL,"匕首":JADEITE}
const INFUSED={"火焰":FORGE,"冰霜":RIME,"神秘":IRIS,"闪电":FLASH}

var tongues=[]
var used_flames=0
func _reset_spells():
	super._reset_spells()
	for i in used_flames:tongues[i].hide()
	used_flames=0

# The drone is the only member sprite drawn by the UI. Keep it sharp when
# inspected without changing text, trails or the healing halo. Cache just
# these six texture wrappers for the lifetime of the fight.
var pilot_ink={}
func _pilot_ink(source):
	if not pilot_ink.has(source):
		var pixel=CanvasTexture.new()
		pixel.diffuse_texture=source
		pixel.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
		pilot_ink[source]=pixel
	return pilot_ink[source]

func _pilot_bounds(pos,extent):
	var to_screen=get_screen_transform()
	var pixels=to_screen.get_scale()*extent
	var half_pixels=(pixels*.5).round().max(Vector2.ONE)
	var center_px=(to_screen*pos).round()
	var back=to_screen.affine_inverse()
	return Rect2(back*(center_px-half_pixels),back.basis_xform(half_pixels*2.))

func _pilot(e={}):
	var st=app.stage
	var live=not e.is_empty()
	var mind=st.at(3,.84)
	# On the bottom step the overhead slot is occupied by the middle
	# teammate's boots. Let the drone hover just outside Ema's right ear.
	var rear=not live and st.lead in [0,1,2] and mind.x>=1200.
	var shift=Vector2(-72.,-19.) if live or mind.x<1200. else Vector2(77.,12.) if rear else Vector2(68.,-21.)
	var tick=st.clock
	var n=2
	var link=.0
	var power=.65
	if live:
		tick=e.time
		var b=e.track[0]
		link=_window(tick,.0,b.start+.03,e.track[-1].at+.06,e.duration-.03)
		var heal=e.element=="治疗"
		var seek=e.name=="光谱扫描"
		if seek:shift+=link*Vector2(-138.,-35.)
		elif heal:
			var focus=st.at(e.hits[0].id,.72)
			var delta=focus-mind
			shift+=link*Vector2(clampf(delta.x*.22,-40.,112.),-72.)
		else:shift+=link*Vector2(-44.,-27.)
		n=5 if heal else (4 if seek else 3)
		if link<.18:n=1
		elif link<.49:n=2
		power+=link*.27
	else:
		n=2 if app.still_idle or app.reduce_motion or fposmod(tick,2.8)>.28 else 1
	if not app.still_idle and not app.reduce_motion:shift.y+=snappedf(3.*sin(tick*3.1),1.)
	var lens=st.inspection_zoom if app.photo and not live else 1.
	if app.photo and not live:shift.x=-72. if st.lead==3 else (77. if rear else 68.)
	var p=(mind+shift*lens).round()
	var tex=st.textures["medic_%02d"%n]
	var scale=1.66*lens if not live else 1.9
	var bounds=_pilot_bounds(p,tex.get_size()*scale)
	var size=bounds.size
	var col=JADEITE if n!=4 else IRIS
	_glow(p,(44.+link*25.)*lens,col,(.142+.229*link)*power)
	draw_texture_rect(_pilot_ink(tex),bounds,false,Color.WHITE)
	if live and link>.01:
		var mid=p+Vector2(-2.,size.y*.41)
		_pulse_line(st.emitter(3),mid,link*1.42,JADEITE,.51*link)
		if e.name in ["群体修复","返航信标","晨星复苏"]:
			for j in 3:
				var a=tick*2.4+j*TAU/3.
				_arc_px(p,28.+4.*link,.72,alpha(col,.6*link),3.,a,a+1.06)
	return p

func _hero_action(e):
	if e.burst:
		super._hero_action(e)
		if e.actor==3:_pilot(e)
		return
	var drone=e.get("weapon","")=="治疗无人机"
	if drone and e.element=="治疗":
		_aid(e,_pilot(e))
		return
	var physical=e.get("sheet","") in ["heavy","volley","dagger","staff"]
	if not physical and not drone and e.name not in ["燎原双刃","焰尾弹","燎火环","冰棱雨"]:
		super._hero_action(e)
		return
	var st=app.stage
	var palm=_pilot(e) if drone else st.emitter(e.actor)
	var hue=INFUSED.get(e.affinity,WEAPON_INK.get(e.weapon,SIGNATURE[e.actor]))
	if e.name=="电流针":hue=JADEITE
	if e.sheet=="volley" and e.affinity=="" and e.before[1].burst==0:hue=SPARK
	var melee=Score.close_range(e)
	if melee:
		call("_snow_spray",st.cam.unproject_position(st._ground(st.anchor(e.actor))),e.time-.13,false,true)
	for beat in e.track:
		var j=beat.idx
		var age=e.time-beat.at
		if e.time<beat.start-.197 or age>.687:continue
		var launch=beat.get("origin",palm)
		if drone:launch=palm
		var f=clampf((e.time-beat.start)/(beat.at-beat.start),.0,1.)
		var wind=_window(e.time,beat.start-.18,beat.start,beat.start+.033,beat.start+.165)
		if wind>.01:
			_glow(palm,77.+e.boost*7.,hue,.51*wind)
			_shine(palm,(11.+12.*wind) if not melee else 31.,hue,wind)
		for hit in beat.hits:
			var p=st.at(hit.id,.5)+Vector2(24.*sin(j*2.4),17.*cos(j*2.76)-7.)
			var floor_at=st.pts[hit.id]
			var last=j==e.track.size()-1
			match e.name:
				"燎原双刃":
					_ember_cut(p,age,j)
					if j==1:_fire_circle(floor_at,age,.84,hit.id)
				"重斩","山崩斩","横断","霜落断岳":_cleave(e,j,p,floor_at,age,last)
				"点射","逐光扫射","冷凝弹幕","雷光齐射","焰尾弹":_salvo(e,j,launch,p,floor_at,age,f,hue)
				"杖击","星轨叩击","霜花杖":_staff_blow(e,j,p,floor_at,age)
				"燎火环":
					if f>.0 and f<.95:_dart(launch,floor_at,f,Vector2(0.,-211.),FORGE,91.,9.)
					_fire_circle(floor_at,age,1.08,hit.id)
				"冰棱雨":_hail(p,floor_at,age,j,f)
				"突刺","夜缝","闪切","薄冰回刃":_knife(e,j,p,floor_at,age,hue,last)
				"光谱扫描":_probe_wave(palm,p,age,f)
				"电流针":_needle(e,j,age,launch,p,f)
			if age<.0:continue
			var impact=1.-smoothstep(.017,.25,age)
			var weight=1.4 if e.sheet=="heavy" else 1.
			_glow(p,119.*weight,hue,.58*impact)
			_splinters(p,age,.391,102.*weight,hue,14,j*1.4+hit.id,.64)
			_shine(p,(33.+4.*e.boost)*weight,hue,impact,1.26)
			if melee:call("_snow_spray",floor_at,age,e.sheet=="heavy" and last)

func _ember_cut(p,age,j):
	var tilt=-.88 if j==0 else 1.08
	var side=1. if j==0 else -1.
	for i in 3:
		var base=p+Vector2((i-1)*12.,(i-1)*7.)
		_edge(base,tilt+.09*(i-1),149.-i*5.,side*(48.-i*10.),age-.036*i,[COAL,FORGE,PEARL][i],30.-i*9.,.446)
	if age<-.113 or age>.433:return
	for i in 23:
		var u=i/22.
		var t=age+.13-u*.16
		if t<.0 or t>.299:continue
		var d=Vector2.from_angle(tilt)
		var at=p+d*(u-.5)*266.+d.orthogonal()*(u*u-.79*u)*111.
		at+=Vector2(19.*sin(i*1.9),-t*(97.+121.*sin(i*.7)*sin(i*.7)))
		_chip(at,4.+4.*sin(1.8*i),alpha(FORGE if i%3 else PEARL,1.-t/.30))

func _fire_circle(p,age,k,seed):
	var a=_window(age,-.286,-.061,.091,.471)
	if a<=.008:return
	var rise=smoothstep(-.128,.103,age)*(1.-smoothstep(.14,.451,age))
	var radius=(74.+80.*smoothstep(-.24,.039,age))*k
	_glow(p-Vector2(0.,31.),radius*1.31,FORGE,a*.47,.57)
	for i in 3:
		var rot=age*5.+i*2.094
		_arc_px(p,radius,.23,alpha(FORGE,a),6.,rot,rot+1.85)
		_arc_px(p,radius*.88,.23,alpha(PEARL,a*.78),3.,rot-.55,rot+1.19)
	if used_flames>=tongues.size():
		var slice=ColorRect.new()
		slice.name="FireRing"+str(used_flames)
		slice.show_behind_parent=true
		slice.mouse_filter=Control.MOUSE_FILTER_IGNORE
		slice.material=ShaderMaterial.new()
		slice.material.shader=preload("res://shaders/forge.gdshader")
		add_child(slice)
		tongues.append(slice)
	var flames=tongues[used_flames]
	used_flames+=1
	flames.size=Vector2(2.12*radius,232.*k).snapped(GRID)
	flames.position=(p-flames.size*Vector2(.5,.758)).snapped(GRID)
	var mat=flames.material
	mat.set_shader_parameter("cells",flames.size/GRID)
	mat.set_shader_parameter("tick",age)
	mat.set_shader_parameter("drift",seed*.826)
	mat.set_shader_parameter("scale_y",.113+.829*rise)
	mat.set_shader_parameter("amount",a*.912)
	flames.show()
	for j in 18:
		var t=fposmod(age*2.14+j*1.47,1.)
		var origin=p+Vector2(sin(j*83.+seed)*radius*.914,cos(j*3.78)*radius*.18)
		var top=origin+Vector2(29.*sin(j+3.*t),-(47.+143.*rise)*t)
		_chip(top,3.+3.*(1.-t),alpha(PEARL if j%3==1 else FORGE,a*sin(t*PI)))
	if age>.0:_splinters(p,age,.49,162.,FORGE,32,seed,-.62)

func _cleave(e,j,p,floor_at,age,last):
	var heavy=e.name=="山崩斩"
	var ice=e.name=="霜落断岳"
	var flat=e.name=="横断" or (e.name=="重斩" and j==1)
	var tilt=.035 if flat else (-.883 if ice and j==0 else 1.24+(j%2)*.24)
	var col=RIME if ice else (Color("ffd59d") if heavy else METAL_INK)
	var edge=206. if heavy or ice else 161.
	_edge(p,tilt,edge,-91. if flat else 47.,age,col,37.,.516)
	_edge(p+Vector2(-18.,6.),tilt+.054,edge*.89,26.,age-.046,GLASS if ice else AQUILA,15.,.459)
	if age>=.0 and (flat or last):
		_ground_wave(floor_at,age,.515,227. if heavy else 164.,col,true)
		_splinters(floor_at,age,.492,175.,col,29,1.47,1.19)
	if ice:_frost_crown(floor_at,age,1.23 if last else .66,j+1)
	if heavy and age>=.0 and age<.416:
		for i in 8:
			var a=i*2.394
			var dist=192.*smoothstep(.0,.141,age)
			var tip=floor_at+Vector2(cos(a),sin(a)*.244)*dist
			var mid=floor_at.lerp(tip,.46)+Vector2(8.*cos(a*3.),17.*sin(a*3.))
			var c=alpha(PEARL,1.-smoothstep(.119,.416,age))
			draw_polyline(PackedVector2Array([floor_at,mid.snapped(GRID),tip.snapped(GRID)]),c,3.,false)


func _ice_spike(base,vec,width,opacity):
	if vec.length()<6. or width<1. or opacity<.021:return
	var side=vec.normalized().orthogonal()*width
	var tip=(base+vec).snapped(GRID)
	var l=(base+vec*.134-side).snapped(GRID)
	var r=(base+vec*.161+side).snapped(GRID)
	var mid=(base+vec*.32+side*.23).snapped(GRID)
	tri(l,tip,mid,alpha(RIME,opacity))
	tri(mid,tip,r,alpha(GLASS,opacity))
	tri(l,mid,base,alpha(GLASS,opacity))
	tri(mid,r,base,alpha(Color("95b9eb"),opacity))
	draw_line(l,tip,alpha(FROST,.9*opacity),3.,false)
	draw_line(mid,tip,alpha(RIME,.88*opacity),2.,false)

func _frost_crown(at,age,k,offset):
	if age<-.052 or age>=.623:return
	var intensity=1.-smoothstep(.178,.55,age)
	for i in 9:
		var d=i-4.
		var t=age+.047-absf(d)*.022
		if t<.0:continue
		var rise=smoothstep(.0,.114,t)
		var base=(at+Vector2(d*33.,11.*sin(i*3.92+offset))).snapped(GRID)
		var vec=Vector2(d*17.,-144.+absf(d)*17.+28.*sin(i*1.68+offset))*k*rise
		if rise*intensity>.021:_ice_shard(base,-vec.y,vec.x,intensity,RIME if i%3 else Color("92baff"),i+offset)
		if t>.127:
			var pt=base+vec*.88
			_shine(pt,11.,FROST,intensity,.93)
	_splinters(at,age-.105,.461,189.*k,RIME,23,offset,-.63)

func _hail(p,floor_at,age,j,f):
	var start=p+Vector2([-95.,163.,23.][j],-337.)
	start.y=maxf(111.,start.y)
	var a=_window(age,-.426,-.234,-.01,.165)
	var travel=clampf(f*f,.0,1.)
	var end=start.lerp(p,travel)
	var d=(p-start).normalized()
	var tail=end-d*(109.+16.*j)
	if f<1.:
		_arc_px(start,38.+21.*f,.38,alpha(RIME,a),3.)
		_ice_spike(tail,end-tail,18.+j*2.,a)
		_glow(end,83.,RIME,.52*a)
		for s in [-1.,1.]:
			var side=Vector2(21.*s,17.*s)
			_ice_spike(tail+side,d*62.,7.,.84*a)
	else:
		_splinters(p,age,.391,151.,RIME,23,j)
		_frost_crown(floor_at,age,.98 if j==2 else .43,j)

func _salvo(e,j,from,p,floor_at,age,f,hue):
	var arc=e.name=="雷光齐射"
	var frost=e.name=="冷凝弹幕"
	var fan=e.name=="逐光扫射"
	var flame=e.name=="焰尾弹"
	var active=f>.0 and f<1.
	var a=1.-smoothstep(.049,.291,age)
	var n=3 if fan or frost else 1
	var speed=137. if arc else 101.
	for k in n:
		var shift=k-(n-1)*.5
		var tip=p+Vector2(11.*sin(k+2.1*j),shift*(46. if fan else 26.))
		var bend=Vector2(-18.*absf(shift),shift*(95. if fan else 42.)+(-88. if flame else sin(j*2.58)*31.))
		if active:
			var end=_dart(from,tip,f,bend,hue,speed,8. if not flame else 14.,true)
			if flame:
				_glow(end,97.,FORGE,.79)
				for i in 5:
					var u=maxf(.0,f-i*.031)
					var tail=from.lerp(tip,u)+bend*sin(PI*u)+Vector2(0.,8.*sin(i*1.97+f*7.))
					_chip(tail,12.-i*1.54,PEARL if i<2 else COAL)
			if arc:
				_bolt_path(from,end,j,f*.17,17.,SPARK,.81)
				_shine(end,23.,PEARL,.9)
			if frost:_ice_spike(end+(from-tip).normalized()*59.,(tip-from).normalized()*59.,8.,.9)
		elif age>=.0:
			_splinters(tip,age,.313,91.,hue,8,3.*j+k)
			if fan or n==1:_arc_px(tip,19.+age*136.,.85,alpha(hue,a),3.)
	if age>=.0:
		if arc and age<.324:
			var aim=p+Vector2(72.*sin(j*2.3),-169.+j*21.)
			_bolt_path(aim,p,7+j,age,41.,FLASH,a*.94)
			_bolt_path(p,floor_at+Vector2(-91.+56.*j,.0),2+j,age,29.,SPARK,a)
		if frost:_frost_crown(floor_at,age,.71+j*.18,3-j)
		if flame:_fire_circle(floor_at,age,.8,4)

func _staff_blow(e,j,p,floor_at,age):
	var frost=e.name=="霜花杖"
	var orbit=e.name=="星轨叩击"
	var ink=RIME if frost else (IRIS if orbit else PEARL)
	var flat=j==1 and not frost and not orbit
	var tilt=.0 if flat else (-1.16 if j==2 or (j==0 and orbit) else 1.33)
	var t=_window(age,-.19,-.021,.057,.354)
	var center=p+Vector2(17.,18.)
	_edge(center,tilt,133.,58. if flat else 37.,age,ink,15.,.429)
	if orbit:
		for i in 5:
			var theta=TAU*i/5.+age*5.9
			var radius=97.+age*96.
			var at=p+Vector2(cos(theta),sin(theta)*.62)*radius
			_shine(at,16.,PEARL,t)
			_arc_px(p,radius,.62,alpha(ink,.85*t),4.,theta-.65,theta)
	if age>=.0:
		_ground_wave(floor_at,age,.472,156. if frost else 113.,ink,true)
		_nova(center,89.,ink,t*.88)
		if frost:_frost_crown(floor_at,age,.76+.26*j,j*3)
		else:
			for i in 8:
				var d=Vector2.from_angle(TAU*i/8.+.13)
				var offset=d*(53.+age*213.)
				var q=p+offset
				if i%2==0:_shine(q,11.,ink,t)
				else:_chip(q,8.,alpha(ink,t))

func _knife(e,j,p,floor_at,age,hue,last):
	var shade=e.name=="夜缝"
	var storm=e.name=="闪切"
	var ice=e.name=="薄冰回刃"
	var tilt=[-.19,.39,-.81,1.146][j]
	if shade:tilt=-.423 if j==0 else 1.162
	elif ice:tilt=[-.61,.092,1.368][j]
	var power=_window(age,-.13,-.022,.05,.305)
	_edge(p,tilt,120. if not storm else 162.,19. if not ice else 52.,age,hue,14.,.327)
	if storm:
		var a=p-Vector2(164.,21.)
		_bolt_path(a,p+Vector2(141.,-45.),j,age,38.,JADEITE,power)
		_bolt_path(a+Vector2(26.,-31.),p+Vector2(83.,21.),j+3,age,33.,FLASH,power*.68)
	elif shade:
		var begin=PI if j else .0
		for k in 3:
			var theta=begin+age*6.+k*2.094
			_arc_px(p,119.+age*135.,.55,alpha(IRIS,power*.76),5.,theta,theta+1.25)
			_shine(p+Vector2(cos(theta),sin(theta)*.55)*(119.+age*135.),13.,IRIS,power)
	elif ice:
		var d=Vector2.from_angle(tilt)
		_edge(p+Vector2(.0,-14.),tilt,97.,26.,age-.04,JADEITE,7.,.332)
		if age>=.0:
			for k in 5:
				var spread=d.rotated((k-2.)*.34)
				var at=p-spread*(49.+age*265.)
				_ice_spike(at,-spread*(32.+7.*k),8.,power)
			if last:_frost_crown(floor_at,age,.87,3)
	elif age>=.0:
		_arc_px(p,31.+age*141.,.615,alpha(hue,power),3.)

func _probe_wave(origin,p,age,f):
	var a=_window(age,-.491,-.312,.133,.487)
	var y=lerpf(-99.,94.,smoothstep(-.397,.048,age))
	var mark=p+Vector2(0.,y)
	for sign_x in [-1.,1.]:
		var end=mark+Vector2(sign_x*86.,0.)
		_beam_line(origin,end,2.,IRIS,a*.72)
		_chip(end,8.,alpha(PEARL,a))
	if a>.03:
		tri(origin,mark-Vector2(86.,.0),mark+Vector2(86.,.0),alpha(IRIS,a*.11))
		_beam_line(mark-Vector2(86.,.0),mark+Vector2(86.,.0),4.,JADEITE,a)
	for n in 4:
		var angle=n*PI*.5+age*.62
		_arc_px(p,141.-37.*f,1.,alpha(IRIS,a),4.,angle,angle+.68)
	if age>=.0:_nova(p,119.,JADEITE,a)
