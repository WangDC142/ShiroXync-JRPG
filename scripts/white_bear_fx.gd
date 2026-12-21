extends "res://scripts/fx.gd"
const SnowBear=preload("res://scripts/white_bear.gd")
const FROZEN_EDGE=Color("b8e8f2")
const EMBER_PINK=Color("fc988b")

func _core_shards(p,t,c,reach):
	if t<.0 or t>1.:return
	for j in 22:
		var angle=j*2.4+.17
		var v=Vector2(cos(angle),sin(angle))
		var size=(4.+j%6)*(1.-t)
		var end=p+v*reach*(.41+.176*(j%4))*sqrt(t)+Vector2.DOWN*107.*t*t
		tri(end+v*size*2.,end-v*size+v.orthogonal()*size*.58,end-v*size-v.orthogonal()*size*.6,alpha(c,1.-t*.86))
func _quarry_visuals(u):
	var st=app.stage
	if not st.ice_set or st.poses.size()<5 or not st.textures.has(st.poses[4]):return
	var t=st.cinema_time
	var cue=st.cinema
	var point=_socket(4,.561,.317)
	if u.broken:point=_socket(4,.55,.398)
	var phase=st.bear_phase
	var m=st.height_at(4)/269.
	var fade=1.-smoothstep(.48,.736,t) if cue=="bear_free" else 1.
	if cue=="bear_enter":fade=smoothstep(.13,1.01,t)
	if u.hp<=0 and cue!="bear_free":return
	var tone=EMBER_PINK if phase==3 else FROZEN_EDGE
	var pulse=.5+.5*sin(time*4.38)
	if phase==2 and fade>.01:
		for i in 8:
			var k=float(i)/7.
			var p=_socket(4,.27+k*.4,.273-.065*sin(PI*k))
			var height=(16.+9.*sin(i*3.47)+i%3*4.)*m
			var v=Vector2(-.33+k*.636,-1.)*height
			tri(p-Vector2(10.*m,.0),p+Vector2(9.*m,3.*m),p+v,alpha(Color("77aacd"),fade*.93))
			tri(p,p+Vector2(9.*m,3.*m),p+v,alpha(FROZEN_EDGE,fade*.9))
	if fade>.0:
		var r=(7.+pulse*1.16+phase*1.531)*m
		var rim=Vector2.UP
		for j in 4:
			var side=rim.rotated(j*PI*.5)
			tri(point,point+side*r*1.36,point+side.orthogonal()*r*1.36,alpha(Color("613e5b"),fade))
			tri(point,point+side*r,point+side.orthogonal()*r,alpha(tone.lightened(.21*j),fade))
		if phase==3:
			for j in 4:
				var v=Vector2.UP.rotated(j*PI*.5+.037*sin(time))
				var pt=point+v*(r*1.817+pulse*3.7)
				ln(pt.x,pt.y,(pt-v*6.).x,(pt-v*6.).y,alpha(BRASS,fade),2.76)
	var absorb=phase==2 and not u.broken and u.mode in ["draw","crush"]
	if absorb or cue=="bear_ice":
		var pos=st.cam.unproject_position(st.ice_set.fire_point)
		for j in 22:
			var f=fposmod(time*.663+j*.119,1.)
			var pt=pos.lerp(point,f)+Vector2(.0,-sin(f*PI)*(74.+sin(j*1.21)*34.))
			var size=3.+3.*sin(f*PI)
			box(roundf(pt.x),roundf(pt.y),size,size,alpha(BRASS if j%3 else FROZEN_EDGE,sin(f*PI)))
	if cue=="bear_free":
		_core_shards(point,(t-.581)*.797,EMBER_PINK,172.)
		if t>.66 and t<1.87:_ellipse(point,39.+(t-.66)*137.,.745,alpha(BRASS,1.-smoothstep(.7,1.83,t)),3.)
	if cue=="bear_ice" or cue=="bear_core":_core_shards(point,(t-.615)*.99,FROZEN_EDGE,138.)
	if cue=="bear_grass":
		var grass=st.cam.unproject_position(st.ice_set.growth_point)
		_core_shards(grass,(t-.422)*1.34,FROZEN_EDGE,76.)
	if cue=="bear_enter":_snow_spray(st.at(4),t-1.603,true)

func _quarry_cue(u):
	var st=app.stage
	var key=st.cinema;var t=st.cinema_time
	var span=SnowBear.CUES[key]
	var a=smoothstep(.06,.46,t)*(1.-smoothstep(span-.42,span,t))
	var words={"bear_enter":["旧采冰场","受侵蚀的白熊"],"bear_grass":["冰甲裂开","雪下有新芽"],"bear_ice":["汲取炉火","破盾打断蓄势"],"bear_core":["白熊正在抵抗","瞄准侵蚀核心"],"bear_free":["侵蚀解除","它回到林子里去了。"]}[key]
	if key=="bear_free":a*=smoothstep(1.49,2.26,t)
	gradient(Rect2(0.,649.,832.,251.),Color("05132300"),alpha(Color("061224"),.92*a))
	txt(words[0],115.,735.,19.,alpha(BRASS,a),590.,0,strong,true)
	txt(words[1],110.,796.,38.,alpha(RICE,a),612.,0,heavy,true)
	if key=="bear_enter":
		txt("跳过",1466.,844.,18.,alpha(RICE,a),87.,0,strong,true)
		clickable(Rect2(1417.,798.,143.,68.),"entry_skip")
func _quarry_status(u,act,selected,valid):
	if u.hp<=0:return
	if act and app.ev.actor==4:return
	var x=181.;var y=645.;var w=378.
	var st=app.stage
	if 4 in valid:
		var height=st.height_at(4)
		var width=height*st.textures[st.poses[4]].get_width()/st.textures[st.poses[4]].get_height()
		clickable(Rect2(st.at(4)-Vector2(width*.49,height),Vector2(width*.98,height)),"target",4)
		clickable(Rect2(x-14.,y-46.,w+34.,106.),"target",4)
		if 4 in selected:_hand(st.at(4,.566)-Vector2(width*.49,0.),BRASS)
	var c=[FROST,FROZEN_EDGE,EMBER_PINK][st.bear_phase-1]
	var ratio=clampf(float(u.hp)/u.max_hp,.0,1.)
	_fade_strip(x-52.,y-48.,w+123.,119.,Color("071424ce"),.19)
	txt(SnowBear.NAMES[st.bear_phase-1],x,y-12.,23.,RICE,198.,0,strong,true)
	txt(SnowBear.PHASES[st.bear_phase-1],x+183.,y-13.,17.,c,89.,0,strong,true)
	right(str(u.hp),x+w-89.,y-11.,89.,24.,MILK,small)
	box(x-2.,y-1.,w+4.,8.,JET);box(x,y,w*ratio,5.,c)
	for r in SnowBear.CUTS:box(x+w*r-1.56,y,3.12,5.,JET)
	battle_shield(Vector2(x+12.,y+32.),u.shield,u.broken,4 in selected)
	for j in u.weak.size():
		var el=Rules.Gear.silhouette(u,j)
		var p=Vector2(x+53.+j*28.,y+32.)
		draw_circle(p,11.8,Color("0b1727ee"))
		symbol(el,p,8.3,E[el])
	var word="失衡" if u.broken else ("重压将至 · 可打断" if u.mode=="crush" else u.intent)
	right(word,x+188.,y+40.,190.,18.,BRASS if u.broken or u.mode in ["crush","draw"] else MILK,strong)
func _quarry_attack(e):
	var st=app.stage
	var key=e.bear_move
	var origin=st.at(4,.38)
	if key in ["draw","resist"]:
		var color=BRASS if key=="draw" else EMBER_PINK
		for j in 3:
			var age=e.time-j*.14
			if age>.0 and age<1.12:_ellipse(st.at(4),53.+155.*(1.-age/1.12),.261,alpha(color,sin(age/1.12*PI)),3.2)
		if key=="resist":_core_shards(origin,(e.time-.459)*1.291,color,127.)
		return
	if key=="rush":_snow_spray(st.anchor(4),e.time-.54,true,true)
	for b in e.track:
		var t=e.time-b.at
		for hit in b.hits:
			var p=st.at(hit.id,.49)
			var ground=st.at(hit.id)
			if key in ["rush","sweep"]:
				for n in 3:
					_slash(p+Vector2(n*15.-15.,3.*n),-.963 if key=="rush" else .249,t/.39+.15-n*.046,112.,FROZEN_EDGE)
			elif key=="splinter" and t>-.79 and t<.05:
				var f=clampf((t+.79)/.79,.0,1.)
				var q=origin.lerp(p,f)-Vector2.UP.rotated(PI)*(-73.*sin(f*PI))
				var v=origin.direction_to(p)
				tri(q+v*33.,q-v*31.+v.orthogonal()*8.,q-v*27.-v.orthogonal()*7.,FROZEN_EDGE)
			elif key=="crush" and t>-.49 and t<.55:
				var f=clampf((t+.49)/.49,.0,1.)
				var top=ground+Vector2(.0,-334.*(1.-f))
				for k in 3:
					var q=top+Vector2((k-1)*39.,-abs(k-1)*29.)
					tri(q,q+Vector2(-24.,-104.),q+Vector2(22.,-138.),alpha(FROZEN_EDGE,1.-smoothstep(.0,.39,t)))
				if t>.0:_ellipse(ground,19.+t*267.,.26,alpha(BRASS,1.-t/.55),3.69)
			if t>.0 and t<.71:
				_snow_spray(ground,t,key=="crush")
				_sparkburst(p,FROZEN_EDGE,t/.376,.94,b.idx+hit.id)
				if key in ["crush","splinter"]:_core_shards(p,t/.727,FROZEN_EDGE,94.)

