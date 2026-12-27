extends "res://程序/战斗/dragon_fx.gd"
## The named move determines its visual grammar, then each actual combat
## marker launches exactly one stroke. Still frames, recoil, shields and
## floating numbers continue to use the same authoritative per-target clock.
const Score=preload("res://程序/战斗/hero_motion.gd")
const AQUILA=Color("64caff")
const NEON=Color("ff689f")
const NOVA=Color("b38aff")
const PEARL=Color("fff1ba")
const JADEITE=Color("6bf4c4")
const SPARK=Color("80ecff")
const SIGNATURE=[AQUILA,NEON,NOVA,JADEITE]
const SEALS=[preload("res://人物/主角/律/战斗/seal0.png"),preload("res://人物/主角/悠/战斗/seal1.png"),
	preload("res://人物/主角/露娜/战斗/seal2.png"),preload("res://人物/主角/绘茉/战斗/seal3.png"),
	preload("res://人物/主角/律/战斗/seal4.png"),preload("res://人物/主角/悠/战斗/seal5.png"),
	preload("res://人物/主角/露娜/战斗/seal6.png"),preload("res://人物/主角/绘茉/战斗/seal7.png")]
var seals=[]
var pools=[]
var seal_count=0
var pool_count=0

func _reset_spells():
	for n in seal_count:seals[n].hide()
	for n in pool_count:pools[n].hide()
	seal_count=0;pool_count=0

func _glow(p,r,hue,power,stretch=1.,beams=.0,sec=.0):
	if power<.01 or r<2.:return
	if pool_count>=pools.size():
		var glow=ColorRect.new()
		glow.name="SpellLight"+str(pool_count)
		glow.show_behind_parent=true
		glow.mouse_filter=Control.MOUSE_FILTER_IGNORE
		glow.material=ShaderMaterial.new()
		glow.material.shader=preload("res://特效/战斗特效/spell_light.gdshader")
		add_child(glow)
		move_child(glow,0)
		pools.append(glow)
	var layer=pools[pool_count]
	pool_count+=1
	layer.size=(Vector2(2.,2.*stretch)*r).round()
	layer.position=(p-layer.size*.5).round()
	layer.material.set_shader_parameter("tone",alpha(hue,power*(.55 if app.reduce_motion else 1.)))
	layer.material.set_shader_parameter("beams",beams)
	layer.material.set_shader_parameter("tick",sec if not app.reduce_motion else .0)
	var st=app.stage
	var dist=r+69.
	var nearest=-1
	for i in st.team:
		var d=st.at(i,.5).distance_to(p)
		if d<dist:dist=d;nearest=i
	var region=Vector4.ZERO
	if nearest>=0:
		var sprite=st.textures[st.poses[nearest]]
		var box_size=sprite.get_size()*st.height_at(nearest)/sprite.get_height()
		var corner=st.at(nearest)-box_size*Vector2(.5,1.)
		region=Vector4(corner.x,corner.y,box_size.x,box_size.y)
		layer.material.set_shader_parameter("actor_mask",sprite)
	layer.material.set_shader_parameter("actor_rect",region)
	layer.show()

# The seal is a discrete animated object. Child sprites sit behind the HUD,
# with an optional foreground actor cut out in the same projected space.
func _sigil(n,p,span,power=1.,angle=.0,mirror=false,mask=-1,shine=.0,reveal=1.,scatter=.0):
	if power<.01 or span<2.:return
	if seal_count>=seals.size():
		var obj=Sprite2D.new()
		obj.name="Invocation"+str(seal_count)
		obj.show_behind_parent=true
		obj.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
		obj.material=ShaderMaterial.new()
		obj.material.shader=preload("res://特效/战斗特效/summon.gdshader")
		add_child(obj)
		seals.append(obj)
	var item=seals[seal_count]
	seal_count+=1
	item.texture=SEALS[n]
	item.flip_h=mirror
	item.position=p.round()
	item.scale=Vector2.ONE*roundf(span)/maxf(item.texture.get_width(),item.texture.get_height())
	item.rotation=angle
	var mat=item.material
	var region=Vector4.ZERO
	if mask>=0:
		var st=app.stage
		var tex=st.textures[st.poses[mask]]
		var size=tex.get_size()*st.height_at(mask)/tex.get_height()
		var origin=st.at(mask)-size*Vector2(.5,1.)
		region=Vector4(origin.x,origin.y,size.x,size.y)
		mat.set_shader_parameter("occluder",tex)
	mat.set_shader_parameter("silhouette",region)
	mat.set_shader_parameter("glint",alpha([AQUILA,AQUILA,NEON,NEON,NOVA,PEARL,SPARK,PEARL][n],power))
	mat.set_shader_parameter("shine",shine)
	mat.set_shader_parameter("seed",n*2.19)
	mat.set_shader_parameter("reveal",reveal)
	mat.set_shader_parameter("unravel",scatter)
	item.show()

func _window(sec,a,b,c,d):
	return smoothstep(a,b,sec)*(1.-smoothstep(c,d,sec))

func _shine(p,r,col,power,stretch=1.):
	if power<.011 or r<2.:return
	var pivot=p.snapped(GRID)
	for j in 4:
		var unit=Vector2.from_angle(j*PI*.5)
		var axis=unit*r*(stretch if j%2==1 else 1.)
		var side=unit.orthogonal()*minf(.227*r,10.)
		tri(pivot-side,pivot+side,pivot+axis,alpha(col,power*.923))
		tri(pivot-side*.48,pivot+side*.48,pivot+axis*.749,alpha(FROST,power))
	_chip(pivot,maxf(3.,r*.16),alpha(FROST,power))

func _beam_line(a,b,size,col,power):
	if power<.01 or a.distance_squared_to(b)<.49:return
	var left=a.snapped(GRID);var right=b.snapped(GRID)
	draw_line(left,right,alpha(col,.16*power),size*3.3,false)
	draw_line(left,right,alpha(col,.78*power),size*1.51,false)
	draw_line(left,right,alpha(FROST,power),maxf(2.,size*.49),false)

func _bolt_path(from,to,index,age,width,ink,opacity):
	if opacity<.015:return
	var tick=.0 if app.reduce_motion else floorf(age*23.)
	var track=_filament(from,to,index,tick,width)
	draw_polyline(track,alpha(ink,.18*opacity),16.,false)
	draw_polyline(track,alpha(ink,.92*opacity),6.,false)
	draw_polyline(track,alpha(FROST,opacity),2.5,false)

func _dart(a,b,f,arc,ink,l,weight,white=false):
	var p=a.lerp(b,f)+sin(f*PI)*arc
	var end=maxf(0.,f-l/maxf(1.,a.distance_to(b)))
	var tail=a.lerp(b,end)+sin(end*PI)*arc
	var d=(p-tail).normalized()
	var side=d.orthogonal()*weight
	tri(tail,p-side*1.47,p+side*1.47,alpha(ink,.41))
	tri(tail,p-side*.74,p+side*.74,ink)
	tri(tail.lerp(p,.34),p-side*.44,p+side*.44,FROST)
	_chip(p,weight*1.16,FROST if white else ink)
	return p

func _hero_ink(e):
	if e.actor==1 and not e.burst and e.before[1].burst==0:return SPARK
	return SIGNATURE[e.actor]

func _hero_action(e):
	if e.burst:
		call("_finisher",e)
		return
	var st=app.stage
	var ink=_hero_ink(e)
	var palm=st.emitter(e.actor)
	if e.element in ["治疗","防御"]:
		_aid(e,palm)
		return
	if e.actor==0:
		call("_snow_spray",st.cam.unproject_position(st._ground(st.anchor(0))),e.time-.168,false,true)
	if e.name=="磁暴连锁":_coils(e,palm)
	if e.name=="雷云坠落":_thunderhead(e)
	if e.name=="坠星":_starmark(e)
	for beat in e.track:
		var j=beat.idx
		var age=e.time-beat.at
		if age<beat.start-beat.at-.165 or age>.607:continue
		var charge=_window(e.time,beat.start-.151,beat.start-.025,beat.start+.015,beat.start+.123)
		if charge>.01:
			_glow(palm,73.+e.boost*7.,ink,.48*charge)
			_shine(palm,18.+9.*charge,ink,charge)
		var source=beat.get("origin",palm)
		var flight=clampf((e.time-beat.start)/(beat.at-beat.start),.0,1.)
		for hit in beat.hits:
			var dest=st.at(hit.id,.53)
			var ground=st.pts[hit.id]
			var pt=dest+Vector2(17.*sin(j*2.24),18.*sin(j*4.57))
			match e.actor:
				0:_vanguard(e,j,age,pt,ground)
				1:_striker(e,j,age,source,pt,ground,flight,ink)
				2:_starcaster(e,j,age,source,pt,ground,flight)
				3:_needle(e,j,age,source,pt,flight)
			if age>=.0:
				var impact=1.-smoothstep(.008,.248,age)
				var colour=ink if e.name!="雷云坠落" else PEARL
				_glow(pt,101.+12.*e.boost,colour,.594*impact)
				_splinters(pt,age,.322,86.+9.*e.boost,colour,12,j*1.4+hit.id,.64)
				_shine(pt,34.+5.*e.boost,colour,impact,1.18)

# A tapered arc is made of two colour bands with a travelling bright edge.
# Low horizontal sweeps and vertical launchers use different centres and arcs.
func _edge(p,angle,length,curve,age,col,weight=18.,life=.401):
	var f=clampf((age+.115)/life,.0,1.)
	if f<=.0 or f>=1.:return
	var v=Vector2.from_angle(angle)
	var normal=v.orthogonal()
	var head=1.-pow(1.-clampf(f*2.1,.0,1.),1.59)
	var tail=pow(smoothstep(.285,1.,f),1.53)
	var alpha0=sin(PI*pow(f,.738))
	var prev=Vector2.ZERO;var prev2=Vector2.ZERO
	var path=PackedVector2Array()
	for i in 21:
		var t=lerpf(tail,head,i/20.)
		var x=(2.*t-1.)
		var q=(p+length*v*x+normal*curve*(x*x-.29)).snapped(GRID)
		var inner=q+normal*weight*sin(PI*i/20.)*alpha0
		if i>0:
			tri(prev,prev2,q,alpha(col,alpha0*.85))
			tri(prev2,inner,q,alpha(col,alpha0*.85))
		prev=q;prev2=inner;path.append(q)
	draw_polyline(path,alpha(col,.3*alpha0),weight*.87,false)
	draw_polyline(path,alpha(FROST,alpha0),4.,false)
	_chip(prev,6.,alpha(WHITE,alpha0))

func _vanguard(e,j,age,p,ground):
	var ink=AQUILA if e.before[0].burst==0 else Color("a596ff")
	match e.name:
		"瞬斩":
			var tilt=[-.218,-1.13,.09,1.04][j]
			_edge(p,tilt,115.+e.boost*7.,49.,age,ink,16.)
			if j==3:_ground_wave(ground,age,.421,147.,ink,true)
		"交叉刃":
			_edge(p,-.858 if j==0 else .846,154.,24.,age,ink if j==0 else PEARL,27.,.49)
			if j==1:
				_edge(p,-.858,144.,-12.,age-.04,SPARK,10.,.441)
				if age>.0:_splinters(p,age,.462,176.,PEARL,14,2.44)
		"回风刃":
			var a=clampf((age+.211)/.593,.0,1.)
			var w=sin(a*PI)
			var from=(TAU*a-.88)*(1. if j==0 else -1.)
			for n in 3:
				var mid=p+Vector2(.0,(n-1)*15.)
				var r=(128.+n*13.)*(.77+a*.55)
				var pos=from+2.23*n
				_arc_px(mid,r,.24+n*.046,alpha(ink,w*.43),12.,pos,pos+2.72)
				_arc_px(mid,r,.24+n*.046,alpha(FROST,w),3.,pos+.43,pos+2.64)
				_chip(mid+Vector2(cos(pos),sin(pos)*(.24+n*.046))*r,7.,alpha(PEARL,w))
			_edge(p,PI if j else .0,149.,38.,age,ink)
		"破晓三式":
			var dawn=Color("ffc47d")
			var tilt=[-1.23,.175,1.458][j]
			var len0=[147.,175.,225.][j]
			_edge(p,tilt,len0,50.-j*17.,age,dawn,24.+j*6.,.48)
			_edge(p+Vector2(18.,-8.),tilt+.093,len0*.89,41.-j*17.,age-.045,ink,13.,.39)
			if j==2:
				_ground_wave(ground,age,.585,224.,dawn,true)
				_splinters(ground,age,.54,171.,dawn,29,2.,1.6)
	if age>=.0:call("_snow_spray",ground,age,false)

func _coils(e,p):
	var st=app.stage
	var target=st.at(e.hits[0].id,.49)
	for n in 2:
		var spot=target+Vector2(75.+n*53.,-135.+n*204.)
		var q=clampf((e.time-.07-n*.058)/.312,.0,1.)
		var a=smoothstep(.0,.21,q)*(1.-smoothstep(e.track[-1].at,e.duration-.09,e.time))
		spot=p.lerp(spot,q)-Vector2(0.,sin(PI*q)*62.)
		var ink=SPARK if n==0 else Color("ff9ba6")
		for m in 2:
			var angle=e.time*5.+PI*m
			_arc_px(spot,27.-m*7.,.88,alpha(ink,a),4.,angle,angle+4.19)
		_chip(spot,10.,alpha(ink,a))
		_glow(spot,73.,ink,.54*a)

func _striker(e,j,age,origin,p,ground,f,ink):
	var active=f>.0 and f<1.
	var val=1.-smoothstep(.04,.281,maxf(.0,age))
	match e.name:
		"脉冲弹":
			if active:
				var tip=_dart(origin,p,f,Vector2(.0,[-10.,16.,-21.,13.][j]),ink,96.,12.)
				_arc_px(tip,13.,.87,alpha(FROST,.95),3.)
				_glow(tip,58.,ink,.68)
			if age>.0:_arc_px(p,15.+age*216.,.91,alpha(ink,val),4.)
		"霓虹散射":
			for k in 5:
				var a=k-2.
				var end=p+Vector2(absf(a)*6.,a*27.)
				if active:
					var tip=_dart(origin,end,f,Vector2(-17.*absf(a),a*41.),ink if k%2==0 else NEON,88.,7.,true)
					_chip(tip,5.,FROST)
				elif age>=.0:_splinters(end,age,.339,77.,NEON if k%2 else ink,6,k)
		"弧光连射":
			var col=[SPARK,Color("83aaff"),Color("ffe683")][j]
			if active:
				var offset=Vector2(-33.,[-119.,51.,-62.][j])
				var tip=_dart(origin,p,f,offset,col,117.,9.)
				_bolt_path(origin,tip,j,f*.18,31.,col,.74)
			if age>=0. and age<.25:
				for k in 3:
					var v=Vector2.from_angle(TAU*k/3.+j*.87)
					_bolt_path(p,p+v*(68.+age*179.),j+k*6,age,21.,col,val)
		"磁暴连锁":
			var a=_window(age,-.201,-.061,.062,.269)
			var node=app.stage.at(e.hits[0].id,.49)+Vector2(75.+j*53.,-135.+j*204.)
			_bolt_path(node,p,j,age,29.,NEON if j else SPARK,a)
			_bolt_path(p,ground+Vector2(-80.+j*134.,0.),j+5,age,31.,ink,a*.78)
			if age>0.:_ground_wave(ground,age,.39,162.,ink)
		"穿云五连":
			var off=Vector2(-12.,(j-2)*29.)
			var color=ink if j<4 else PEARL
			var a=_window(age,-.247,-.142,.011,.211)
			var end=p+off
			var reticle=41.-22.*smoothstep(-.203,.04,age)
			for z in 4:
				var angle=z*PI*.5+j*.41
				_arc_px(end,reticle,1.,alpha(color,a),3.,angle,angle+.78)
			if active:
				var tip=_dart(origin,end,f,Vector2(0.,(j-2)*22.),color,178.,12. if j==4 else 7.,true)
				_shine(tip,16.,ink,.9)
			if j==4 and age>.0:_edge(p,1.51,142.,6.,age,PEARL,18.)

func _thunderhead(e):
	var st=app.stage
	var p=st.at(e.hits[0].id,.59)
	p.y=maxf(142.,p.y-247.)
	var a=_window(e.time,.029,.359,.597,1.03)
	_glow(p,188.,Color("797cf9"),a*.461,.57)
	for k in 13:
		var pt=p+Vector2((k-6)*23.,sin(k*3.293)*19.)
		var s=23.+fposmod(k*33.1,31.)
		_chip(pt,s,alpha(Color("1c2144"),a*.83))
		_chip(pt+Vector2(0.,s*.39),s*.75,alpha(Color("785db7"),a*.74))
	for k in 4:
		var angle=k*PI*.5+e.time*5.
		var end=p+Vector2(cos(angle)*134.,sin(angle)*44.)
		_bolt_path(p,end,k,e.time,23.,PEARL,a*.92)

func _starmark(e):
	var st=app.stage
	var p=st.at(e.hits[0].id,.53)
	for k in e.track.size():
		var age=e.time-e.track[k].at
		var at=p+Vector2([196.,-159.,91.][k],-238.+k*22.)
		at.y=maxf(at.y,124.)
		var a=_window(age,-.641,-.322,-.227,-.066)
		_shine(at,31.,PEARL,a,1.32)
		_arc_px(at,25.,1.,alpha(NOVA,a),3.)

func _starcaster(e,j,age,origin,p,ground,f):
	var active=f>.0 and f<1.
	var color=NOVA
	match e.name:
		"星屑":
			if active:
				var tilt=Vector2(-19.,-61.+36.*(j%2))
				var tip=_dart(origin,p,f,tilt,Color("d4a6ff"),107.,8.)
				_shine(tip,28.,PEARL,1.,1.19)
				for n in 4:
					var q=maxf(.0,f-n*.059)
					_chip(origin.lerp(p,q)+sin(q*PI)*tilt+Vector2(0.,13.*sin(n*2.3)),5.,PEARL)
			if age>=.0:
				for n in 5:
					var q=clampf(age/.358,.0,1.)
					var d=Vector2.from_angle(n*TAU/5.-1.57)
					_shine(p+d*(13.+q*69.),13.*(1.-q),PEARL,1.-q)
		"月相回旋":
			var rise=1. if j==0 else -1.
			var a=_window(age,-.223,-.127,.051,.349)
			var mid=origin.lerp(p,f)+Vector2(0.,-123.*sin(f*PI)*rise)
			if age>.0:mid.x-=age*217.
			var radius=49.+43.*f
			var tilt=-2.86+rise*age*7.
			for n in 4:
				_arc_px(mid,radius-n*4.,.85,alpha(PEARL if n==0 else NOVA,a*(1.-n*.141)),5.,tilt+n*.19,tilt+3.63-n*.19)
			for n in 5:
				var ang=tilt+.61*n
				_shine(mid+Vector2(cos(ang),sin(ang)*.85)*radius,13.,FROST,a)
			_glow(mid,122.,NOVA,.38*a)
		"雷云坠落":
			var branch=Vector2(p.x,maxf(142.,app.stage.at(e.hits[0].id,.59).y-247.))
			var a=_window(age,-.153,-.02,.067,.36)
			var top=branch+Vector2(0.,-7.)
			var end=top.lerp(ground,smoothstep(-.134,.0,age))
			for n in 3:
				_bolt_path(top+Vector2((n-1)*65.,0.),end+Vector2((n-1)*19.,0.),n*8,age,61.,PEARL if n==1 else NOVA,a)
			if age>=0.:
				_ground_wave(ground,age,.495,194.,PEARL,true)
				_splinters(ground,age,.469,171.,PEARL,23,0.,1.74)
		"坠星":
			var a=_window(age,-.34,-.206,.0,.166)
			var from=app.stage.at(e.hits[0].id,.53)+Vector2([196.,-159.,91.][j],-238.+j*22.)
			from.y=maxf(from.y,124.)
			var end=from.lerp(p,f*f)
			if active:
				_sigil(5,end,94.+27.*f,a,.0,j==1)
				_glow(end,88.,NOVA,.55*a)
			if age>.0:_splinters(p,age,.43,131.,PEARL,25,j*1.3,1.3)
		"银海潮汐":
			var tide=Color("8fdbfa")
			var a=_window(age,-.301,-.139,.081,.47)
			var base=Vector2(origin.x,ground.y).lerp(ground,f)+Vector2(minf(.0,-age*210.),0.)
			for k in 12:
				var r=k/11.
				var foot=base+Vector2(-113.+r*221.,sin(k*1.92)*14.)
				var high=(86.+78.*j)*sin(r*PI)*a*(.87+.13*sin(e.time*21.+k*.81))
				var crest=foot+Vector2(-46.-j*13.,-high)
				tri(foot-Vector2(16.,0.),crest,foot+Vector2(17.,0.),alpha(tide if k%2 else NOVA,.58*a))
				if high>2.:_chip(crest,7.,alpha(FROST,a))
			if age>=0.:_ground_wave(ground,age,.44,191.,tide)

func _needle(e,j,age,origin,dest,f):
	var green=Color("70ffcc")
	var dir=(dest-origin).normalized()
	var angle=[-.24,.21,-.091,.08][j]
	var head=dest+Vector2(.0,(j-1.5)*16.)
	if f>.0 and f<1.:
		var tip=_dart(origin,head,f,Vector2(.0,sin(angle)*218.),green,88.,4.,true)
		var end=tip-dir*46.
		_beam_line(end,tip,3.,FROST,.91)
		_chip(end,8.,green)
		_bolt_path(origin,end,j,f*.19,12.,green,.67)
	if age>=.0 and age<.304:
		var a=1.-smoothstep(.068,.304,age)
		var b=head-dir.rotated(angle)*48.
		_beam_line(head,b,3.,FROST,a)
		_chip(b,8.,alpha(green,a))
		for n in 2:
			var side=Vector2.from_angle(PI*n+angle*4.21)
			_bolt_path(b,head+side*59.,j+n,age,17.,green,a)

func _pulse_line(a,b,t,ink,amount,reverse=false):
	if amount<.01:return
	var lead=clampf(t,.0,1.)
	var path=PackedVector2Array()
	var side=(b-a).normalized().orthogonal()
	for i in 44:
		var u=lead*i/43.
		var pos=a.lerp(b,u)+side*sin(PI*u)*(31. if reverse else -32.)
		var z=fposmod(u*3.-t*1.25,1.)
		var ecg=(maxf(.0,1.-absf(z-.38)*14.)-maxf(.0,1.-absf(z-.49)*12.)*.66)*18.
		path.append((pos+side*ecg*sin(PI*u)).snapped(GRID))
	if lead>.0:
		draw_polyline(path,alpha(ink,.27*amount),9.,false)
		draw_polyline(path,alpha(ink,amount),3.,false)
		_shine(path[-1],14.,ink,amount)

func _heal_cross(p,r,ink,a):
	if r<2. or a<.012:return
	var w=maxf(3.,snappedf(r*.53,3.))
	var c=p.snapped(GRID)
	box(c.x-w*.5,c.y-r,w,r*2.,alpha(ink,a))
	box(c.x-r,c.y-w*.5,2.*r,w,alpha(ink,a))

func _aid(e,hand):
	var st=app.stage
	var beat=e.track[0]
	var age=e.time-beat.at
	var f=clampf((e.time-beat.start)/(beat.at-beat.start),.0,1.)
	var a=_window(e.time,.05,beat.at-.04,beat.at+.082,e.duration-.063)
	var ink=AQUILA if e.element=="防御" else JADEITE
	var source=beat.get("origin",hand)
	var strength=1.-smoothstep(.056,.469,maxf(age,.0))
	var clock=e.time
	if e.name=="群体修复" or e.name=="返航信标":
		var middle=st.pts[3]
		if e.name=="群体修复":
			_glow(middle,242.,ink,a*.35,.38)
			for j in 3:
				var angle=clock*3.+j*TAU/3.
				_arc_px(middle,64.+f*69.,.27,alpha(ink,a),4.,angle,angle+1.43)
		else:
			for i in 3:
				var r=fposmod(clock*1.99+i/3.,1.)
				_arc_px(middle,36.+r*226.,.296,alpha(PEARL,a*(1.-r)),3.)
	for hit in beat.hits:
		var id=hit.id
		var head=st.at(id,.57)
		var foot=st.pts[id]
		match e.name:
			"防御":
				for k in 2:
					_arc_px(head,56.+k*8.+9.*f,1.3,alpha(ink,a),4.,1.96,4.35)
				_shine(head-Vector2(60.,0.),22.,ink,a)
			"掩护阵列":
				var mid=head+Vector2(-53.,-4.)
				_sigil(1,mid,73.+14.*f,a,.0,false,-1,strength*.31,f)
				_glow(mid,97.,ink,a*.33)
				if age>.0:_ground_wave(foot,age,.435,81.,ink)
			"急救包":
				var pack=source.lerp(head,f)-Vector2(.0,sin(f*PI)*97.)
				if f>.0 and f<1.:
					box(pack.x-15.,pack.y-12.,30.,24.,Color("396156"))
					_heal_cross(pack,10.,FROST,a)
				if age>=.0:_heal_cross(head-Vector2(.0,age*117.),26.*strength,ink,strength)
			"生命回路":
				_pulse_line(hand,head,(clock-beat.start)/.23,ink,a)
				for n in 2:
					var t=clock*6.+PI*n
					var at=foot+Vector2(cos(t)*46.,-99.*f+sin(t)*16.)
					_heal_cross(at,13.,ink,a)
				_arc_px(foot,58.,.28,alpha(ink,a),3.)
			"双向接驳":
				_pulse_line(hand,head,(clock-beat.start)/.29,ink,a)
				_pulse_line(head,hand,(clock-beat.start-.071)/.24,SPARK,a,true)
				for i in 2:
					var mid=[head,hand][i]
					var rad=28.+19.*sin(f*PI)
					for m in 4:
						var z=m*PI*.5+clock*3.*(1.-i*2.)
						_arc_px(mid,rad,.99,alpha([SPARK,ink][i],a),3.,z,z+1.09)
			"群体修复":
				if id!=3:_pulse_line(hand,head,f,ink,.54*a)
				for i in 3:
					var v=fposmod(i*.33+clock*1.42+id*.17,1.)
					var p=foot+Vector2((i-1)*46.,-18.-v*133.)
					_heal_cross(p,7.+6.*sin(v*PI),ink,sin(v*PI)*a)
			"返航信标":
				var p=foot-Vector2(.0,175.+f*13.)
				for k in 3:
					var theta=k*PI*.67+clock*2.
					var q=foot+Vector2(cos(theta)*45.,sin(theta)*11.)
					_beam_line(q,q-Vector2(.0,160.*f),3.,PEARL if k==0 else JADEITE,a*.58)
				_shine(p,25.,PEARL,a,1.31)
				_arc_px(foot,69.,.31,alpha(PEARL,a),3.)
		if age>=.0:
			_glow(head,102.,ink,a*.45,1.14)
			if e.element=="治疗":
				_splinters(head,age,.415,91.,ink,12,id*1.61,-.55)
				_ground_wave(foot,age,.385,69.,ink)
