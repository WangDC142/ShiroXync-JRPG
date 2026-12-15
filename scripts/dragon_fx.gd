extends "res://scripts/hostile_fx.gd"
## The dial sits between the landscape and the dragon's silhouette. Its
## hands and particles share the battle clock, including pause and 2x.
const Wyrm=preload("res://scripts/dragon.gd")
const SUN=Color("ffbf78")
const ICE=Color("88e5ee")
const EMBER=Color("ef7357")
const JADE=Color("8be1bc")
const AMETHYST=Color("bdadff")
var dial_layer:ColorRect

func _dial(mid,r,ink,fade,seconds,close=.0,eclipse=.0):
	if fade<.004:return
	if not dial_layer:
		dial_layer=ColorRect.new()
		dial_layer.name="EchoDial"
		dial_layer.mouse_filter=Control.MOUSE_FILTER_IGNORE
		dial_layer.show_behind_parent=true
		dial_layer.material=ShaderMaterial.new()
		dial_layer.material.shader=preload("res://shaders/astral_dial.gdshader")
		add_child(dial_layer)
	var stage=app.stage
	var side=roundf(r*2.36/6.)*6.
	dial_layer.position=(mid-Vector2.ONE*(side*.5)).round()
	dial_layer.size=Vector2.ONE*side
	var mat=dial_layer.material
	var tex=stage.textures["dragon"]
	var mask=.0
	var size=Vector2.ONE
	var origin=Vector2.ZERO
	if stage.actors[4][0].visible and stage.textures.has(stage.poses[4]):
		tex=stage.textures[stage.poses[4]]
		size=tex.get_size()*stage.height_at(4)/tex.get_height()
		origin=stage.at(4)-size*Vector2(.5,1.)-dial_layer.position
		mask=stage.actors[4][0].material_override.get_shader_parameter("fade")
	mat.set_shader_parameter("actor",tex)
	mat.set_shader_parameter("silhouette_origin",origin)
	mat.set_shader_parameter("silhouette_size",size)
	mat.set_shader_parameter("extent",dial_layer.size)
	mat.set_shader_parameter("mask_alpha",mask)
	mat.set_shader_parameter("tick",seconds if not app.reduce_motion else .57)
	mat.set_shader_parameter("amount",fade*(.74 if app.reduce_motion else 1.))
	mat.set_shader_parameter("closed",close)
	mat.set_shader_parameter("eclipse",eclipse)
	mat.set_shader_parameter("ink",ink)
	dial_layer.show()

func _arc_px(p,r,squash,color,weight=3.,start=.0,end=TAU):
	if r<2. or color.a<.018:return
	var v=PackedVector2Array()
	var n=clampi(ceili(r*(end-start)/9.),12,160)
	for i in n+1:
		var a=lerpf(start,end,i/float(n))
		var s=(p+Vector2(cos(a),sin(a)*squash)*r).snapped(GRID)
		if v.is_empty() or v[-1]!=s:v.append(s)
	if v.size()>1:draw_polyline(v,color,weight,false)

func _nova(q,r,tint,fade):
	if fade<.015 or r<1.:return
	var center=q.snapped(GRID)
	for j in 4:
		var sz=snappedf(r*(1.-j*.232),3.)
		if sz<1.:continue
		var color=alpha(tint,fade*(.045+j*.045))
		draw_circle(center,sz,color,false,3.,false)
		_chip(center,.82*sz,color)
	_chip(center,maxf(3.,r*.19),alpha(FROST,fade))
	box(center.x-r,center.y-1.5,2.*r,3.,alpha(FROST,.83*fade))
	box(center.x-1.5,center.y-.67*r,3.,1.35*r,alpha(FROST,.77*fade))

func _splinters(at,age,life,reach,ink,n,seed=1.,gravity=.7):
	if age<.0 or age>=life:return
	var t=floorf(age*36.)/(36.*life)
	var swing=1.-pow(1.-t,2.39)
	var opacity=1.-smoothstep(.31,1.,t)
	if app.reduce_motion:reach*=.56
	for i in n:
		var a=i*2.39996+seed
		var speed=.29+.71*absf(sin(i*7.93+seed))
		var d=Vector2(cos(a),sin(a)*.74)
		var p=(at+reach*(d*speed*swing+Vector2(.0,gravity*(t*t-t*.6)))).snapped(GRID)
		var len0=3.*(1.+i%4)*(1.-.61*t)
		var color=alpha(ink if i%4 else FROST,opacity*(.55+speed*.42))
		if i%3==0:
			var tail=(p-d*len0*1.8).snapped(GRID)
			draw_line(tail,p,color,3.,false)
		else:_chip(p,maxf(2.,len0*.6),color)

func _dragon_scales(at,age,j,broken):
	if age<.0 or age>.368:return
	var point=at+Vector2(57.+24.*sin(1.7*j),-5.+19.*cos(j*4.1))
	_splinters(point,age,.365,91.,BRASS if broken else Wyrm.HUES[app.stage.dragon_form-1],13,j*3.3,1.12)

func _ground_wave(at,age,life,radius,color,shake=false):
	if age<.0 or age>life:return
	var t=age/life
	var fall=1.-smoothstep(.13,1.,t)
	var r=radius*(.16+.84*(1.-pow(1.-t,2.6)))
	_arc_px(at,r,.236,alpha(color,.76*fall),4.)
	_arc_px(at,r*.73,.236,alpha(FROST,.49*fall),2.)
	for n in 19:
		var a=n*2.399
		var p=at+Vector2(cos(a),sin(a)*.236)*r
		var grav=sin(clampf((t-.023*(n%7))*1.13,.0,1.)*PI)
		p.y-=grav*(14.+.23*radius*absf(sin(3.73*n)))
		_chip(p,3.+n%5,alpha(color,.81*fall))
	if shake:call("_snow_spray",at,age,true)

func _seals(mid,r,sec,ink,k,n=33):
	if k<.015:return
	for j in n:
		var a=TAU*j/n+sec*(.09+.044*(j%3))
		var d=Vector2.from_angle(a)
		var phase=fposmod(sec*.386+sin(36.341*j),1.)
		var p=(mid+d*r*(1.18-.69*phase)).snapped(GRID)
		var op=sin(phase*PI)*k
		if j%3==1:
			box(p.x,p.y,3.,9.,alpha(ink,op));box(p.x+3.,p.y+6.,3.,3.,alpha(ink,op))
		else:_chip(p,3.+(j%2)*2.,alpha(ink,op))

func _dragon_cue(u):
	var st=app.stage
	var mode=st.cinema
	var t=st.cinema_time
	var end=Wyrm.CUES[mode]
	var fade=smoothstep(.0,.24,t)*(1.-smoothstep(end-.37,end,t))
	var color=Wyrm.HUES[u.phase-1]
	var home=st.cam.unproject_position(st._ground(st.anchor(4)))
	var mid=home-Vector2(.0,196.)
	var scale=1. if not app.reduce_motion else .39
	var band=roundf(fade*(73. if mode=="entry" else 39.))
	box(0.,.0,1600.,band,Color("040c17"))
	box(0.,900.-band,1600.,band+1.,Color("040c17"))
	if mode=="entry":
		var wake=smoothstep(.14,1.21,t)*(1.-smoothstep(3.28,4.36,t))
		_dial(mid,213.+64.*smoothstep(.3,2.23,t),color,wake*.78,t,smoothstep(1.18,2.07,t))
		_seals(mid,287.,t,color,wake*.88,55)
		if t<2.05 and not app.reduce_motion:
			for j in 38:
				var phase=fposmod(t*1.23+j*.658,1.)
				var p=Vector2(phase*1120.-138.,109.+fposmod(j*79.77,509.))
				var a=sin(phase*PI)*wake
				box(p.x,p.y,25.+(j%9)*6.,3.,alpha(MILK,.24*a))
		_ground_wave(home,t-2.05,.96,378.,MILK,true)
		_splinters(home,t-2.05,1.06,236.,MILK,42,1.23,1.43)
		for j in 3:
			var v=(t-2.64-j*.14)/.727
			if v<=.0 or v>=1.:continue
			var start=st.at(4,.86)+Vector2(88.,11.)
			_arc_px(start,41.+v*280.*scale,.84,alpha(color,.72*(1.-v)),4.,-1.41,1.14)
		var reveal=smoothstep(1.94,2.42,t)*(1.-smoothstep(3.87,4.43,t))
		if reveal>.009:
			var y=727.+(1.-reveal)*21.
			gradient(Rect2(.0,555.,1600.,289.),Color("04091600"),alpha(Color("040916"),reveal*.89))
			_dragon_caption("代码巨龙","回 声 井   •   守 门 者",y,color,reveal,true)
		if t>.41:
			var hot=clickable(Rect2(1378.,830.,207.,58.),"entry_skip")
			right(("A" if app.using_pad else "Enter")+"   跳过",1383.,869.,164.,18.,BRASS if hot else MILK,strong)
	elif mode=="shift":
		_dial(mid,235.+23.*smoothstep(.21,.81,t),color,fade*.94,t*2.,1.-smoothstep(.42,1.4,t))
		_seals(mid,300.,t*2.,color,fade)
		_molting(home,t,u.phase,fade,u.broken)
		_ground_wave(home,t-.56,.76,319.,color)
		_splinters(mid,t-.52,1.02,286.,color,46,2.,.16)
		var heading=("Ⅱ    " if u.phase==2 else "Ⅲ    ")+Wyrm.PHASES[u.phase-1]
		_dragon_caption(heading,"弱点变化",696.,color,fade,false)
		for i in u.weak.size():
			var el=Rules.Gear.silhouette(u,i)
			var p=Vector2(800.+(i-.5*(u.weak.size()-1))*50.,739.)
			draw_circle(p,16.,alpha(MUTED_INK,fade*.8))
			symbol(el,p,11.,alpha(E[el],fade))
	else:
		var factor=smoothstep(.0,.24,t)*(1.-smoothstep(.6,1.97,t))
		_dial(mid,260.*(1.-.61*smoothstep(.53,1.55,t)),color,factor*.81,t,1.)
		_splinters(mid,t-.27,1.73,361.,color,103,1.73,-.26)
		_splinters(mid,t-.62,1.42,287.,SUN,58,1.1,-.56)
		for j in 39:
			var q=clampf((t-.21-.017*j)/1.19,.0,1.)
			if q<=.0 or q>=1.:continue
			var p=(mid+Vector2(192.*cos(j*3.45)*(1.+q*.41),136.*sin(j*7.19)-q*q*157.)).snapped(GRID)
			box(p.x,p.y,3.*(j%5+1),3.,alpha(color,sin(q*PI)*.88))
		_nova(mid,93.,color,sin(PI*clampf((t-.18)/1.42,.0,1.))*.67)
		_ground_wave(home,t-.62,1.,317.,color)

func _dragon_caption(title,sub,y,ink,a,large):
	var w=(248. if large else 173.)*a
	_fade_strip(800.-w*1.62,y-117.,w*3.24,184.,alpha(Color("071120"),a*.63),.36)
	var h=60. if large else 45.
	var sub_y=y-(76. if large else 59.)
	center(sub,551.,sub_y,498.,19.,alpha(ink,a),strong)
	center(title,528.,y+2.,544.,h,alpha(Color("040915"),a),heavy)
	center(title,528.,y,544.,h,alpha(FROST,a),heavy)
	for side in [-1.,1.]:
		var x=800.+side*w
		var v=y-h*.36
		var len0=74. if large else 47.
		_pip(Vector2(x,v),6.,alpha(ink,a))
		_pip(Vector2(x,v),3.,alpha(JET,a))
		ln(x-side*11.,v,x-side*len0,v,alpha(ink,a),2.)
		ln(x+side*12.,v,x+side*41.,v,alpha(ink,a*.61),1.5)

func _dragon_status(u,acting,selected,valid):
	if u.hp<=0:return
	var st=app.stage
	var chosen=4 in selected
	var boss_act=acting and app.ev.actor==4
	if acting and app.ev.has("phase_shift") and u.phase!=st.dragon_form:
		# HP and guard are live. The new weakness symbols arrive with the skin.
		u=u.duplicate()
		for key in ["weak","phase","intent","mark","second","mode"]:
			u[key]=app.ev.before[4][key]
	var tint=Wyrm.HUES[u.phase-1]
	var x=397.
	var y=650.
	var aim=st.at(4,.59)
	if 4 in valid:
		var h=st.height_at(4);var tex=st.textures[st.poses[4]]
		var w=h*tex.get_width()/tex.get_height()
		var at=st.at(4)
		clickable(Rect2(at.x-w*.5,at.y-h,w,h),"target",4)
		clickable(Rect2(x-206.,y-33.,412.,117.),"target",4)
		if chosen:_hand(Vector2(at.x-w*.472-17.,aim.y),BRASS)
	if boss_act:return
	var width=349.
	var start=x-width*.5
	var life=float(u.hp)/u.max_hp
	var bar=Color("ed9874") if life<=.34 else tint
	_fade_strip(start-62.,y-36.,width+124.,93.,Color("081422b5"),.22)
	txt("代码巨龙",start,y-8.,22.,FROST,116.,0,strong,true)
	txt(Wyrm.PHASES[u.phase-1],start+105.,y-9.,17.,tint,85.,0,strong,true)
	right(str(u.hp),start+width-94.,y-8.,94.,23.,MILK,small)
	box(start-1.,y,width+2.,7.,JET)
	box(start,y+1.,width*life,4.,bar)
	if chosen and 4 in valid:
		var info=app.predict().get(4,{})
		var loss=clampf(float(info.get("total",0))/u.max_hp,.0,life)
		if loss>.0:box(start+width*(life-loss),y+1.,width*loss,4.,FROST)
	for ratio in Wyrm.PIVOTS:
		var k=start+ratio*width
		box(k-1.6,y,3.,7.,JET);_pip(Vector2(k,y+2.5),2.,BRASS)
	var row=y+32.
	battle_shield(Vector2(start+14.,row),u.shield,u.broken,chosen)
	if u.broken:
		var interrupted="已打断" if u.severed else "破防"
		txt(interrupted+"   ·   第 %d 回合恢复"%u.recover_round,start+41.,row+6.,18.,BRASS,264.,0,strong,true)
		return
	for i in u.weak.size():
		var el=Rules.Gear.silhouette(u,i)
		var at=Vector2(start+48.+i*27.,row)
		draw_circle(at,12.,MUTED_INK)
		symbol(el,at,9.,E[el])
		if chosen and 4 in valid and el in app.battle.skills()[app.active_skill].tags:
			draw_arc(at,12.,.0,TAU,24,BRASS,1.5)
	var warn=Wyrm.heavy(u.mode)
	var msg=u.intent
	if u.mark>=0:
		msg+=" › "+Rules.NAMES[u.mark]
		if u.second>=0:msg+="、"+Rules.NAMES[u.second]
	else:msg+=" · 全体"
	var left=start+41.+u.weak.size()*27.
	txt(msg,left,row+6.,17.,RUST if warn else MILK,width+10.-(left-start),0,strong,true)
	if warn:
		_fade_strip(x-160.,y+57.,320.,34.,Color("251622db"),.26)
		center("破盾打断　或用掩护减伤",x-156.,y+80.,312.,17.,SUN,strong,true)
	if not acting and u.mark>=0:
		for i in [u.mark,u.second]:
			if i<0:continue
			var point=st.at(i)+Vector2(22.,11.)
			_pip(point,6.,RUST)
			_pip(point,3.,JET)

# The aim stays at the party's foot pivot when a defensive pose changes height.
func _mark_ground(at,color,q,index,wide=false):
	if q<=.0 or q>=1.:return
	var w=sin(PI*pow(q,.77))
	var r=(89. if wide else 64.)*(1.34-.46*q)
	_arc_px(at,r,.276,alpha(color,.81*w),3.)
	for i in 4:
		var a=i*TAU*.25+index*.54+q*1.875
		var p=(at+Vector2(cos(a),sin(a)*.276)*r).snapped(GRID)
		_pip(p,5.4,alpha(FROST,w))
		_arc_px(at,r+11.,.276,alpha(color,.84*w),3.,a-.3,a+.32)
	if q>.7:
		for j in 7:
			var p=at+Vector2(sin(j*2.399)*(r-9.),-18.-fposmod(j*53.63+q*451.,131.))
			_chip(p,3.,alpha(color,.9*w))

func _dragon_attack(e):
	var st=app.stage
	var t=e.time
	var mode=e.dragon_move
	var legs=st.pts[4]
	var targets=[]
	for h in e.hits:
		if h.id not in targets:targets.append(h.id)
	var tint={"talon":SUN,"breath":EMBER,"prism":ICE,"thunder":AMETHYST,"quake":JADE,"midnight":SUN}[mode]
	match mode:
		"talon":
			var origin=st.cam.unproject_position(st._ground(st.anchor(4)))
			_ground_wave(origin,t-.47,.57,154.,MILK,true)
			var target=st.at(targets[0],.52)
			_mark_ground(st.pts[targets[0]],tint,t/1.14,0)
			for beat in e.track:_rake(target,t-beat.at,beat.idx)
		"breath":_breath(e,t,targets)
		"prism":_prism(e,t)
		"thunder":_thunder(e,t,targets)
		"quake":_quake(e,t,legs,targets)
		"midnight":_midnight(e,t,targets)
	for beat in e.track:
		var age=t-beat.at
		if age<.0 or age>.68:continue
		for h in beat.hits:
			var p=st.at(h.id,.53)
			var power=.75 if mode in ["breath","prism"] else 1.
			_splinters(p,age,.55,119.*power,tint,16,h.id+beat.idx*4.,.62)
			var flare=1.-smoothstep(.02,.279,age)
			if flare>.01:_nova(p,59.*power,tint,flare*.83)

func _rake(center,age,index):
	if age<-.36 or age>.58:return
	var tint=SUN if index==0 else ICE
	var flip=-1. if index==0 else 1.
	for j in 3:
		var t=clampf((age+.25-.039*j)/.63,.0,1.)
		if t<=.0 or t>=1.:continue
		var head=smoothstep(.0,.51,t)
		var tail=smoothstep(.39,1.,t)
		var bright=sin(PI*pow(t,.7))
		var path=PackedVector2Array()
		for i in 26:
			var s=lerpf(tail,head,i/25.)
			var p=center+Vector2((s-.5)*234.+40.*sin(s*PI),flip*(.5-s)*298.)+Vector2((j-1)*24.,(j-1)*11.*flip)
			path.append(p.snapped(GRID))
		draw_polyline(path,alpha(tint,bright*.22),21.,false)
		draw_polyline(path,alpha(tint,bright*.76),10.,false)
		draw_polyline(path,alpha(FROST,bright),4.,false)
		_chip(path[-1],8.,alpha(tint,bright))
	if age>.0:_ground_wave(center+Vector2(.0,59.),age,.47,108.,tint,true)

func _breath(e,t,targets):
	var stage=app.stage
	var pos=stage.at(4,.72)+Vector2(92.,.0)
	if t<1.02:
		var k=smoothstep(.09,.82,t)*(1.-smoothstep(.84,1.04,t))
		if stage.poses[4]==stage.Wyrm.cel(stage.dragon_form,"dragon_wind"):pos=call("_socket",4,.736,.147)
		_seals(pos,127.,t*3.,SUN,k,32)
		_nova(pos,56.,SUN,k)
	for i in targets:_mark_ground(stage.pts[i],EMBER,t/1.43,i)
	if t<1.016 or t>2.79:return
	var muzzle=call("_socket",4,.921,.549)
	var aim=[]
	for i in targets:aim.append(stage.at(i,.51))
	# Advance and reheat one uninterrupted column of fire across both beats.
	# The original short cast is still used for legacy multi-enemy diagnostics.
	var age=lerpf(-.199,.009,clampf((t-1.016)/.414,.0,1.))
	if t>1.43:age=.009+.017*clampf((t-1.43)/.64,.0,1.)
	if t>2.07:age=.026+(t-2.07)*.719
	if t<2.54:
		_heat_front(muzzle,aim,age)
		if cinder_layer and cinder_layer.visible:
			cinder_layer.material.set_shader_parameter("flow_time",t)
		_nova(muzzle,44.,SUN,smoothstep(1.016,1.24,t)*(1.-smoothstep(2.05,2.44,t)))
		for n in 55:
			var progress=fposmod(t*1.15+n*.618,1.)
			var p=muzzle.lerp(aim[n%aim.size()],progress)
			p.y+=sin(progress*PI)*(sin(n*3.838+t*6.)*48.-17.)
			var k=sin(PI*progress)*smoothstep(1.13,1.5,t)*(1.-smoothstep(2.1,2.46,t))
			_chip(p,4.+n%3,alpha(SUN if n%2 else FROST,.74*k))
	for beat in e.track:
		var d=t-beat.at
		if d<.0 or d>.68:continue
		for i in targets:
			_ground_wave(stage.pts[i],d,.53,88.,SUN)
			for n in 9:
				var k=clampf((d-.015*n)/.51,.0,1.)
				var p=stage.pts[i]+Vector2(76.*sin(6.73*n+2.*i+k),-k*(117.+68.*absf(cos(n*3.31))))
				_chip(p,6.+n%4,alpha(EMBER if n%2 else SUN,sin(k*PI)*.77))

func _gem(p,dir,span,col,w):
	if w<.008:return
	var normal=dir.orthogonal()
	var a=p+dir*span;var b=p-dir*span*.71
	var c=p+normal*span*.29-dir*span*.262
	var d=p-normal*span*.29-dir*span*.262
	var f=p-dir*span*.37
	tri(a,c,b,alpha(col.darkened(.47),w))
	tri(a,b,d,alpha(col,w))
	tri(a,f,d,alpha(FROST,w*.79))
	draw_line(a,c,alpha(col,w),2.6,false)
	draw_line(a,d,alpha(FROST,w),2.6,false)

func _prism(e,t):
	var stage=app.stage
	var root=stage.cam.unproject_position(stage._ground(stage.anchor(4)))
	for beat in e.track:
		var i=beat.idx
		var spawn=root+Vector2(135.+i*86.,-389.+(i-1)*(i-1)*56.)
		var target=stage.at(beat.hits[0].id,.55)
		var color=[ICE,AMETHYST,JADE][i]
		var reveal=smoothstep(.084+i*.191,.445+i*.208,t)
		var launch=beat.start
		var f=clampf((t-launch)/(beat.at-launch),.0,1.)
		var arch=Vector2(33.-31.*i,-102.-27.*i)
		var q=spawn.lerp(target,f)+sin(f*PI)*arch
		var dir=((target-spawn)+arch*PI*cos(f*PI)).normalized()
		if t<beat.at:
			_mark_ground(stage.pts[beat.hits[0].id],color,f,i)
			_arc_px(spawn,37.*reveal,1.,alpha(color,reveal*(1.-smoothstep(.0,.4,f))),2.)
			if f>.0:
				var ribbon=PackedVector2Array()
				for n in 13:
					var a=maxf(.0,f-.019*n)
					var r=spawn.lerp(target,a)+sin(a*PI)*arch
					ribbon.append(r.snapped(GRID))
					if n%2==0:_chip(r+dir.orthogonal()*sin(n*2.83)*13.,7.-n*.35,alpha(color,.69))
				draw_polyline(ribbon,alpha(color,.19),19.,false)
				draw_polyline(ribbon,alpha(color,.79),4.,false)
			_gem(q,dir,49.*reveal,color,reveal)
			_nova(q-dir*13.,26.,color,reveal*.69)
		else:_splinters(target,t-beat.at,.59,140.,color,27,12.+i,.91)

func _thunder(e,t,targets):
	var st=app.stage
	var age=t-e.track[0].at
	var power=smoothstep(.18,.93,t)*(1.-smoothstep(.16,.91,age))
	var apex=Vector2(1118.,193.)
	_dial(apex,122.+power*16.,AMETHYST,power*.78,t,clampf(t*.57,.0,1.))
	_seals(apex,182.,t*1.32,AMETHYST,power*.9)
	var frame=1. if app.reduce_motion else floorf(t*14.)
	if t>.27 and age<.26:
		var orb=st.at(4,.83)+Vector2(91.,-9.)
		var k=smoothstep(.27,1.44,t)*(1.-smoothstep(1.71,1.96,t))
		var p=orb.lerp(apex,k)
		var line=_filament(orb,p,.76,frame,28.)
		draw_polyline(line,alpha(AMETHYST,.57*k),5.,false)
		_nova(p,53.,AMETHYST,k)
	for i in targets:
		var at=st.pts[i]
		_mark_ground(at,AMETHYST,t/e.track[0].at,i,true)
		if t<.52:continue
		var begin=apex+Vector2(70.*sin(i*2.33),18.+39.*i)
		var seq=clampf((age+.25-.023*i)/.183,.0,1.)
		var tip=begin.lerp(at,seq)
		var energy=smoothstep(-.25,.0,age)*(1.-smoothstep(.11,.596,age))
		if energy>.01:
			var bolt=_filament(begin,tip,5.+i,frame,30.)
			draw_polyline(bolt,alpha(AMETHYST,.26*energy),27.,false)
			draw_polyline(bolt,alpha(AMETHYST,.87*energy),10.,false)
			draw_polyline(bolt,alpha(FROST,energy),4.,false)
			for n in 2:
				var mid=bolt[roundi((bolt.size()-1)*(.29+.35*n))]
				var branch=mid+Vector2((-1. if (n+i)%2 else 1.)*(41.+9.*n),33.+14.*n)
				draw_polyline(_filament(mid,branch,n,frame,17.),alpha(ICE,energy*.86),3.,false)
			_nova(tip,36.,ICE,energy)
		_ground_wave(at,age,.74,138.,AMETHYST)
		if age>.0 and age<.75:
			for j in 2:
				var x=at+Vector2(61.*cos(j*2.39+frame*.63),-6.)
				draw_polyline(_filament(x,x-Vector2(23.,55.+27.*j),i,frame,17.),alpha(AMETHYST,.75*(1.-age/.75)),3.,false)

func _quake(e,t,legs,targets):
	var st=app.stage
	for beat in e.track:
		var age=t-beat.at
		var stamp=.54 if beat.idx==0 else .39
		var color=JADE if beat.idx==0 else SUN
		var q=clampf((age+stamp)/stamp,.0,1.)
		var pad=legs+Vector2(109.,-8.)
		if age>=-stamp and age<.0:
			var to=pad.lerp(Vector2(1343.,539.),q)
			_arc_px(to,85.+58.*q,.63+q*.31,alpha(color,.62),6.,-1.57,1.57)
			for j in 13:
				var p=to+Vector2(-17.*j,cos(j*7.91)*59.)
				_chip(p-Vector2(.0,26.*sin(PI*q)),7.,alpha(color,(1.-j*.061)*.77))
		_ground_wave(pad,age+stamp,.77,229.,color,true)
		for i in targets:
			var at=st.pts[i]
			_mark_ground(at,color,q,i)
			_ground_wave(at,age,.66,122.,color,true)
			if age<-.139 or age>.78:continue
			var key=i*4+beat.idx*37
			# A seam of light races along the frozen ground just before the
			# impact. The two waves lift different strata of the same ice.
			var split=smoothstep(-.135,.035,age)*(1.-smoothstep(.11,.53,age))
			for j in 5:
				var dir=Vector2.from_angle(j*TAU/5.+i*3.31+beat.idx)
				var reach=Vector2(113.,36.)*dir
				var line=_filament(at,at+reach,j,0.,9.)
				draw_polyline(line,alpha(Color("0b1c32"),split),7.,false)
				draw_polyline(line,alpha(color,split),3.,false)
			for n in [-2,2,-1,1,0]:
				var seed=key+17*n
				var k=clampf((age+.128-.026*abs(n)-.021*cos(seed))/.658,.0,1.)
				var h=smoothstep(.0,.164,k)*(1.-smoothstep(.325,.887,k))
				if h<.04:continue
				var base=(at+Vector2(32.*n+sin(seed*1.87)*10.,13.*cos(n+i))).snapped(GRID)
				var height=(37.+53.*absf(sin(seed*1.714+.35)))*(1. if n!=0 else .58)
				_ice_shard(base,height,n*11.+8.*sin(seed*3.12),h,color.lerp(ICE,.26 if beat.idx==0 else .17),seed)
				if n!=0:_splinters(base-Vector2(.0,height*.6),age-.04,.56,62.,color,6,seed,1.44)

# Stepped cross sections lock the bevel, dark core and reflected edge to the
# same 3px grid as the fracture. Extrusion does not stretch the pixel pattern.
func _ice_shard(base,height,lean,h,col,seed):
	var rows=maxi(1,roundi(height*h/3.))
	var deep=Color("1a2c4b").lerp(col,.14)
	var shade=deep.lerp(col,.3)
	var rim=col.lerp(FROST,.63)
	var span=2.72+absf(sin(seed*3.92))*2.1
	var cut=.456+.169*cos(seed*2.09)
	var fade=smoothstep(.0,.27,h)
	for j in rows:
		var q=j/float(rows)
		var slope=smoothstep(cut,1.,q)
		var edge=roundi(lean*q*h/3.)
		var width=maxi(1,roundi(span*(1.-slope*.87-q*.115)))
		var left=edge-width+int(j%7==2)
		var right=edge+width-int(j%9==5)
		var ridge=clampi(edge+roundi(sin(q*4.+seed)*width*.37),left+1,right)
		var band=posmod(seed+j,11)
		var y=base.y-3.*(j+1)
		box(base.x+3.*(left-1),y,(right-left+2)*3.,3.,alpha(deep,fade))
		box(base.x+3.*left,y,(ridge-left)*3.,3.,alpha(rim if q>.79 or band==0 else (col.lerp(deep,.36) if q<.23 or band==8 else col),fade))
		if right>ridge:box(base.x+3.*ridge,y,(right-ridge)*3.,3.,alpha(col if q>.74 else (deep if band==1 or q<.13 else shade),fade))
		if j>0 and band!=2:box(base.x+3.*(left-1),y,3.,3.,alpha(rim,fade))
		if q>.24 and q<.56 and band<6:box(base.x+3.*(ridge-1),y,3.,3.,alpha(FROST,.67*fade))
	box(base.x+3.*roundf(lean*h/3.)-3.,base.y-(rows+1)*3.,6.,3.,alpha(FROST,fade))

func _midnight(e,t,targets):
	var st=app.stage
	var mid=Vector2(895.,244.)
	var power=smoothstep(.05,.93,t)*(1.-smoothstep(3.03,3.79,t))
	var lock=smoothstep(.79,2.05,t)
	var r=181.+44.*lock-54.*smoothstep(2.83,3.37,t)
	_dial(mid,r,SUN,power,t*1.68,lock,smoothstep(.47,1.74,t))
	_seals(mid,r*1.27,t*1.49,SUN,power*.88,68)
	if t>.44 and t<3.49:
		for j in 10:
			var angle=j*TAU*.1-.71*t
			var p=mid+Vector2.from_angle(angle)*r*(.91+.21*sin(j*7.91+t))
			_gem(p,Vector2.from_angle(angle+1.571),16.+6.*sin(t+j),SUN,power*.87)
	for beat in e.track:
		var age=t-beat.at
		var end=beat.idx==2
		var tint=SUN if end else (AMETHYST if beat.idx==0 else ICE)
		var q=clampf((t-beat.start)/(beat.at-beat.start),.0,1.)
		if t<beat.start or age>.93:continue
		for i in targets:
			var home=st.pts[i]
			var dst=home-Vector2(.0,27.)
			var start=mid+Vector2.from_angle(i*1.9+beat.idx*2.31)*r*.447
			var a=Vector2(127.-82.*(i%2),-169.-24.*i)
			var fall=q*q
			var p=start.lerp(dst,fall)+a*sin(q*PI)
			var dir=((dst-start)*maxf(.15,2.*q)+a*PI*cos(PI*q)).normalized()
			if age<.0:
				_mark_ground(home,tint,q,i,true)
				for j in 9:
					var f=maxf(0.,q-.016*j)
					var s=(start.lerp(dst,f*f)+a*sin(f*PI)).snapped(GRID)
					_chip(s,(26. if end else 16.)*(1.-.092*j),alpha(tint,.79-j*.065))
				_gem(p,dir,56. if end else 31.,tint,1.)
				_nova(p,53. if end else 32.,tint,.95)
			_ground_wave(home,age,.85,174. if end else 98.,tint,true)
			if end:_splinters(dst,age,.93,201.,SUN,34,i,1.52)

# Rime grows towards the spine, then old plates shear outwards. In the last
# phase the falling plates are hot on one edge and split into drifting cinders.
func _molting(feet,t,phase,opacity,down):
	var hot=phase==3
	var col=Color("ff9861") if hot else Color("9be8ff")
	var lo=Color("ae303d") if hot else Color("3a79be")
	var origin=feet-Vector2(0.,112. if down else 201.)
	var burst=clampf((t-.56)/.941,.0,1.)
	var rise=smoothstep(.012,.55,t)
	var swell=1.-pow(1.-burst,2.64)
	var faint=opacity*(1.-smoothstep(.54,.98,burst))
	if app.reduce_motion:faint*=.57
	for k in 23:
		var a=k*2.39996+.39
		var d=Vector2(cos(a),sin(a))
		var orbit=Vector2(d.x,d.y*(.43 if down else .89))
		var speed=93.+76.*sin(1.96*k)
		var dist=343.-158.*rise+(51.+speed)*swell
		var pos=origin+orbit*dist
		pos.y+=burst*burst*(127. if not hot else -103.)
		var dir=d.rotated((.19 if hot else -.08)+burst*(3.+(k%5)))
		var width=dir.orthogonal()*(5.+k%6)*faint
		var len0=(17.+21.*absf(cos(k*.91)))*faint
		var tip=(pos+dir*len0).snapped(GRID)
		var root=(pos-dir*len0*.688).snapped(GRID)
		var mid=(pos+width).snapped(GRID)
		var back=(pos-width).snapped(GRID)
		if faint>.08:
			tri(tip,mid,root,alpha(lo,.83*faint))
			tri(tip,root,back,alpha(col,.91*faint))
			draw_line(back,tip,alpha(FROST,faint),2.8,false)
			if hot:_chip(tip,3.8,alpha(SUN,faint))
	if hot:
		_splinters(origin,t-.48,.85,324.,EMBER,37,4.2,-.78)
	else:
		for i in 3:
			var z=clampf((t-.48-i*.035)/.72,.0,1.)
			if z>.0 and z<1.:
				_arc_px(origin,156.+i*19.+111.*z,.85,alpha(col,.75*sin(PI*z)),3.,i*2.06+z,i*2.06+z+1.43)
