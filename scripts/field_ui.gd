extends "res://scripts/fx.gd"
const Atlas=preload("res://scripts/field/atlas.gd")
const Data=preload("res://scripts/rpg/records.gd")
const Cases=preload("res://scripts/rpg/cases.gd")
const Frame=preload("res://scripts/field/expedition.gd")
const MIDNIGHT=Color("07121ff8")
const VELLUM=Color("e7f3f2")
const MINT=Color("7af1d9")
const AMBER=Color("ffcf81")
const SMOKE=Color("8bb0c588")
const LILAC=Color("d4b8ff")
var map_cache={}
var resident_portraits={}
const CITIZEN_ART={"雷欧":0,"军需官 · 桐":1,"值班医师":2,"外勤警员":3,"阿满":4,"青禾":5,"程站长":6,"雨衣客":7,"巡线员冯叔":8,"折枝":9,"抢修员 · 苇":10,"街边的住民":11}
func _portrait_art(id):
	if not id in resident_portraits:resident_portraits[id]=load("res://art/dialogue/citizen%d.png"%id)
	return resident_portraits[id]
func _citizen(id,cx,top,h,soft_end=false):
	var tex=_portrait_art(id)
	var w=h*tex.get_width()/tex.get_height()
	var flip=-1. if id in [0,1,2,3,8,9] else 1.
	draw_set_transform(Vector2(cx,top),0.,Vector2(flip,1.))
	if soft_end:
		var edge=.73
		crop_tex(tex,Rect2(-w*.5,0.,w,h*edge),Rect2(0.,0.,tex.get_width(),tex.get_height()*edge))
		var corners=PackedVector2Array([Vector2(-w*.5,h*edge),Vector2(w*.5,h*edge),Vector2(w*.5,h),Vector2(-w*.5,h)])
		var uv=PackedVector2Array([Vector2(0,edge),Vector2(1,edge),Vector2(1,1),Vector2(0,1)])
		draw_polygon(corners,PackedColorArray([Color.WHITE,Color.WHITE,Color(1,1,1,0),Color(1,1,1,0)]),uv,tex)
	else:draw_texture_rect(tex,Rect2(-w*.5,0.,w,h),false)
	draw_set_transform(Vector2.ZERO,0.,Vector2.ONE)

func _exploration():
	var e=app.field
	if e.formation.is_empty():return
	var d=e.book.d
	_air(e)
	if e.panel=="":
		_path(e)
		_pins(e)
		_location(e)
		_party_strip(e)
		_interact_hint(e)
		_radar(e)
		if e.spawn_time>0.:_arrival(e)
	elif e.panel=="talk":_conversation(e)
	elif e.panel=="contact":_crossing(e)
	elif e.panel=="ask":_ask(e)
	else:_terminal(e)
func _air(e):
	var a=e.book.d.area
	if app.reduce_motion:return
	var col=Atlas.SKIES[a]
	if a in [1,4]:
		for j in (128 if a==4 else 66):
			var k=specks[j]
			var y=fposmod(k.y+time*(420.+k.z*365.),950.)-25.
			var x=fposmod(k.x-y*.092-e.scene.look.x*.42,1670.)-30.
			var opacity=.12 if a==4 else .074
			ln(x,y,x-2.-k.w*1.9,y+12.+k.w*16.,alpha(Color("daefff"),opacity*k.z),1.1)
		for j in 17:
			var k=specks[130+j]
			var t=fposmod(k.w*14.+time*(.67+.5*k.z),1.)
			var p=Vector2(fposmod(k.x-e.scene.look.x*.7,1740.)-60.,648.+k.w*204.)
			draw_set_transform(p,0,Vector2(1.,.32))
			draw_arc(Vector2.ZERO,5.+17.*t,.18,TAU,24,alpha(Color("e1faff"),(1.-t)*.22),1.35,true)
			draw_set_transform(Vector2.ZERO,0,Vector2.ONE)
	if a==7:
		for j in 76:
			var k=specks[j]
			var x=fposmod(k.x+sin(time*.7+j)*24.-e.scene.look.x*.38,1650.)-22.
			var y=fposmod(k.y+time*(25.+53.*k.z)-e.scene.look.y*.44,958.)-22.
			draw_circle(Vector2(x,y),.76+k.w*1.72,alpha(Color("d3f6ff"),.28+k.z*.46))
	if a==3:
		for j in 24:
			var s=specks[43+j]
			var q=Vector2(fposmod(s.x+time*(9.+s.w*10.)-e.scene.look.x,1700.)-50.,fposmod(s.y+sin(j+time)*12.+time*(11.+s.w*14.),990.)-33.)
			draw_set_transform(q,sin(time*2.+j)*1.64,Vector2.ONE)
			diamond(0,0,1.8+2.6*s.z,alpha(Color("fff0b8"),.7))
			draw_set_transform(Vector2.ZERO,0,Vector2.ONE)
	for j in (56 if a==5 else 24):
		var k=specks[54+j]
		var t=time*.52+j*19.9
		var px=fposmod(k.x+sin(t)*19.-e.scene.look.x*.32,1660.)-30.
		var py=fposmod(k.y-time*(5.+19.*k.w)-e.scene.look.y*.33,974.)-32.
		var s=(1.+k.z*1.36)
		var l=(.55+.44*sin(t*2.3))
		if a==5 and j%4==0:star(px,py,s*2.9,alpha(col,.68*l))
		else:
			draw_circle(Vector2(px,py),s*2.1,alpha(col,.068*l))
			box(px,py,s,s,alpha(col,.6*l))
func _plate(id):
	if not id in map_cache:
		var key=Atlas.FILES[id]+".png"
		var path="res://art/field/survey/"+key
		map_cache[id]=load(path)
	return map_cache[id]
func _arrival(e):
	if e.nav_tip or e.panel!="" or app.toast_time>0.:return
	var t=e.spawn_time
	var l=smoothstep(0.,.49,t)*(1.-smoothstep(2.42,2.82,t))
	if l<.01:return
	var d=e.book.d
	var y=187.+(1.-l)*13.
	gradient(Rect2(509,y-47,291,98),alpha(BLACK,0),alpha(BLACK,.51*l),true)
	gradient(Rect2(800,y-47,291,98),alpha(BLACK,.51*l),alpha(BLACK,0),true)
	var name=Atlas.NAMES[d.area]
	var w=heavy.get_string_size(name,HORIZONTAL_ALIGNMENT_LEFT,-1,44).x+28.
	tape(800.-w*.5,y+21.,w,9.,alpha(ACC,l),13.,2.)
	center(name,485,y+24,630,44,alpha(BONE,l),heavy)
	center(Atlas.EN[d.area],490,y-19.,620,19,alpha(BONE,l),small)
func _location(e):
	var d=e.book.d
	var area=d.area
	gradient(Rect2(0,0,1600,116),Color("0607116b"),Color("06071100"))
	gradient(Rect2(0,0,390,116),Color("08081874"),Color("08081800"),true)
	var over=clickable(Rect2(25,19,243,43),"f_menu",5)
	wing(48,41,32,ACC)
	txt(Atlas.NAMES[area],73,51,26,HOT if over else BONE,236,0,heavy,true)
	var weather=Atlas.WEATHER[area] if area!=0 or d.time=="黄昏" else "清晨"
	if over:
		tag_hint(Atlas.DISTRICTS[area]+"   /   "+weather,155.,121.)
	var what=e.atlas.next_id.get(e.next_marker,{})
	var focus=not what.is_empty() or e.marker_set
	var accent=LILAC if e.marker_set else (GOLD if d.tracked<0 else AQUA)
	var title="自定标记" if e.marker_set else (what.get("label",what.get("title","")) if focus else _case_name(e))
	title=title.replace("升降梯 · ","").replace("阶梯 · ","").replace("电梯 · ","").replace("站门 · ","")
	var nr=Rect2(31,65,207,37)
	var job=clickable(nr,"f_menu",4)
	glyph("marker" if not e.nav_tip else "compass",49.,82.,20.,accent)
	txt(title,70,88,18,accent if job else WHITE,164,0,strong,true)
	var dist=strong.get_string_size(title,HORIZONTAL_ALIGNMENT_LEFT,-1,18).x
	var xpos=83.+minf(dist,164.)
	var nav=clickable(Rect2(xpos-5,63,43,36),"f_nav")
	if focus:keycap("G",xpos,69.,24.,ACC if nav or e.nav_tip else BONE,WHITE if nav or e.nav_tip else BLACK)
	if job:tag_hint(("主线   /   "+_case_name(e)) if d.tracked<0 else "委托   /   "+Cases.SIDE[d.tracked],145,109)
	elif nav:tag_hint("取消标记" if e.marker_set else ("收起路线" if e.nav_tip else "指引路线"),xpos+12.,103.)
	if e.last_save>.1:
		var l=smoothstep(0.,.42,e.last_save)
		draw_arc(Vector2(1403,56),16.,time*5.,time*5.+4.5,25,alpha(AQUA,.8*l),2.,true)
		glyph("save",1403.,56.,18.,alpha(WHITE,l))
func _case_name(e):
	var d=e.book.d
	if d.step==11 and not e.book.has("bell_read"):return "第八声铃"
	return Atlas.MAIN_TITLE[d.step]
func _path(e):
	if e.skill_pulse>0. and not app.reduce_motion:
		var amt=1.-e.skill_pulse/.86
		var center_point=e.scene.screen(e.book.d.pos)
		draw_set_transform(center_point,0.,Vector2(1.,.48))
		for k in 2:
			var radius=36.+(232.-k*72.)*(1.-pow(1.-amt,2.))
			draw_arc(Vector2.ZERO,radius,0.,TAU,94,alpha(C[e.skill_color],.89*(1.-amt)),2.4,true)
		draw_set_transform(Vector2.ZERO,0.,Vector2.ONE)
	var scan=e.scan_left>0. and not e.scan_points.is_empty()
	if e.target_path.size()<2 and (not e.nav_tip or e.route_points.size()<2) and not scan and not e.marker_set:return
	var nav=e.target_path if e.target_path.size()>1 else (e.scan_points if scan else e.route_points)
	var accent=MINT if e.target_path.size()>1 else (Color("80d7ff") if scan else AMBER)
	if e.marker_set and not scan and e.target_path.size()<2:
		nav=e.mark_path;accent=LILAC
		var icon=e.scene.screen(e.waypoint)
		if Rect2(20,30,1560,766).has_point(icon):
			draw_arc(icon,14.+sin(time*3.)*1.5,0.,TAU,32,LILAC,2.,true)
			diamond(icon.x,icon.y,6.,LILAC)
	var last=Vector2(-10,-10)
	for j in nav.size():
		var p=e.scene.screen(nav[j])
		if last.distance_to(p)<19. or not Rect2(19,23,1559,853).has_point(p):continue
		if nav[j].distance_to(e.book.d.pos)<17.:continue
		last=p
		var pulse=.36+.2*cos(j*.43-time*3.5)
		draw_circle(p,4.3,alpha(INK,.62))
		diamond(p.x,p.y,3.2,alpha(accent,.52+pulse*.73))
	if not e.target_path.is_empty():
		var end=e.scene.screen(e.target_path[-1])
		draw_set_transform(end,0,Vector2(1.,.6))
		draw_arc(Vector2.ZERO,13.+3.*sin(time*4.),0,TAU,38,alpha(MINT,.89),2.,true)
		draw_set_transform(Vector2.ZERO,0,Vector2.ONE)
func _pin_icon(kind,p,col,size=1.):
	if kind=="talk":
		draw_circle(p,10.5,Color("0d0d14c5"),true,-1.,true)
		for i in [-1,0,1]:draw_circle(p+Vector2(4.*i,0.),1.3,BONE)
		tri(p+Vector2(-3,8),p+Vector2(3,8),p+Vector2(-3,13),Color("0d0d14c5"))
		return
	var bright=kind in ["main","side"]
	var c=ACC if kind=="main" else col
	if bright:
		tape(p.x-13,p.y-17,27,33.,c,8.)
		center("!",p.x-11,p.y+9,22,26,BLACK,small)
	elif kind=="read" or kind=="item":
		star(p.x,p.y,10.1,BLACK);star(p.x,p.y,7.6,BONE)
	else:
		draw_circle(p,13.*size,Color("100f16df"),true,-1.,true)
		glyph({"rest":"heal","exit":"exit","shop":"shop","relay":"relay"}.get(kind,"talk"),p.x,p.y,17.*size,c,2.35)
func _reserved(e,r):
	if r.intersects(Rect2(19,12,253,98)):return true
	if r.intersects(Rect2(1400,18,179,177)):return true
	if e.last_save>.1 and r.intersects(Rect2(1205,17,157,49)):return true
	if app.toast_time>.01 and r.intersects(Rect2(425,122,750,55)):return true
	if e.spawn_time>.22 and not e.nav_tip and r.intersects(Rect2(531,111,538,137)):return true
	return false
func _pins(e):
	var d=e.book.d
	var frame=Rect2(15,15,1570,870)
	var focus=e.scan_id if e.scan_left>0. else e.next_marker
	var edge_pt=Vector2.ZERO
	var edge=false
	var at_index=-1
	var accent=Color("80d7ff") if e.scan_left>0. else (AMBER if d.tracked<0 else MINT)
	var pinned=[]
	for j in e.atlas.objects.size():
		var o=e.atlas.objects[j]
		if not e.object_visible(o):continue
		var pos=e.scene.screen(o.pos)
		var head=e.scene.head(o.id)
		var pin=head+Vector2(0.,-19.)
		var near=e.nearest==o.id
		var current=o.id==focus
		if current and not Rect2(49,70,1502,674).has_point(pin):
			edge_pt=pos;edge=true;at_index=j
		if not frame.has_point(pin) and not frame.has_point(pos):continue
		var rect=Rect2(pin.x-32,pin.y-22,64,maxf(58,pos.y-pin.y+35))
		var over=clickable(rect,"f_hot",j)
		if o.role=="chest" and d.cases.has(o.id):continue
		if _reserved(e,Rect2(pin.x-16,pin.y-16,32,32)):continue
		var badge_kind=e.cases.next_mark(o.id)
		if badge_kind.is_empty():badge_kind=o.role
		var col=AMBER if badge_kind=="main" and d.tracked<0 else (MINT if badge_kind in ["main","side","rest"] else (AMBER if badge_kind in ["item","chest","shop"] else WHITE))
		if o.role=="exit" and d.step<Atlas.PORTS[o.id][2] and not current:col=DIM
		var pulse=2.*sin(time*3.2+j*.6)
		if o.role=="chest":
			star(pin.x+4,pin.y+19,8.+pulse,alpha(GOLD,.94))
			star(pin.x+12,pin.y+11,4.,WHITE)
		elif current or near or over or badge_kind in ["main","side","exit","shop","rest","item","relay"] or o.pos.distance_to(d.pos)<238.:
			_pin_icon(badge_kind,pin+Vector2(0.,pulse),col,1.13 if current else 1.)
		if (over or (current and e.nav_tip)) and pin.y>57 and pin.x>20 and pin.x<1580:
			var tw=clampf(strong.get_string_size(o.label,HORIZONTAL_ALIGNMENT_LEFT,-1,17).x+28.,76.,261.)
			var xx=clampf(pin.x-tw*.5,14.,1586.-tw)
			var yy=pin.y-52.
			var r=Rect2(xx,yy,tw,30)
			if _reserved(e,r):continue
			if pinned.any(func(v):return r.grow(3.).intersects(v)):continue
			pinned.append(r)
			tape(xx,yy,tw,30.,Color("100f16ec"),8.)
			center(o.label,xx,yy+21,tw,16,col if current else WHITE,strong)
			clickable(r,"f_hot",j)
	for j in e.atlas.mobs.size():
		var m=e.atlas.mobs[j]
		if not e.enemy_visible(m):continue
		var x=e.atlas.objects.size()+j
		var p=e.scene.head(m.id)-Vector2(0.,14.)
		var pos=e.scene.screen(m.pos)
		if focus==m.id and not Rect2(50,75,1500,690).has_point(p):edge=true;edge_pt=pos;at_index=x
		if not frame.has_point(p) and not frame.has_point(pos):continue
		var w=maxf(64.,e.scene.screen_size(e.scene.beasts[m.id].width))
		var over=clickable(Rect2(p.x-w*.5,p.y-29,w,pos.y-p.y+48),"f_hot",x)
		var boss=m.boss
		var alert=m.warn>.07 and not boss
		if alert or m.id==focus or boss or over:
			var tag=m.title if over else Rules.BESTIARY[m.wave[0]][0]
			if alert:tag="！  "+tag
			var tw=strong.get_string_size(tag,HORIZONTAL_ALIGNMENT_LEFT,-1,17).x+36.
			var xx=clampf(p.x-tw*.5,14.,1586.-tw)
			var rect=Rect2(xx,p.y-26,tw,31)
			if _reserved(e,rect) or pinned.any(func(v):return rect.grow(3.).intersects(v)):continue
			pinned.append(rect)
			tape(xx,p.y-26,tw,31.,Color("861e22e9"),8.)
			center(tag,xx,p.y-4,tw,17,WHITE,strong)
		else:
			tri(p+Vector2(-7,-5),p+Vector2(7,-5),p+Vector2(0,4),Color("ff806d"))
	if edge and at_index>=0:
		var dir=(edge_pt-Vector2(800,450)).normalized()
		var t=minf(728./maxf(.0001,absf(dir.x)),316./maxf(.0001,absf(dir.y)))
		var tip=Vector2(800,450)+dir*t
		tip.y=clampf(tip.y,252. if tip.x>1280 or tip.x<403 else 92.,726.)
		if _reserved(e,Rect2(tip-Vector2(22,22),Vector2(44,44))):tip.y=265.
		draw_circle(tip,22.,Color("081724e8"))
		draw_arc(tip,21.,0,TAU,40,accent,1.2,true)
		var normal=dir.orthogonal()
		tri(tip+dir*13.,tip-dir*7.+normal*8.,tip-dir*7.-normal*8.,accent)
		clickable(Rect2(tip-Vector2(24,24),Vector2(48,48)),"f_hot",at_index)
var nav_cache={}
func _radar(e):
	# Clip a small overhead survey to a circle. The player stays at its centre.
	var d=e.book.d
	var center_pos=Vector2(1485.,108.)
	var radius=70.
	var over=clickable(Rect2(1409,30,153,168),"f_menu",5)
	var extent=Vector2(762.,762.) if e.atlas.bounds.x>1680. else Vector2(742.,742.)
	if not nav_cache.has(d.area):
		var dims=Vector2i((e.atlas.bounds/6.).ceil())
		var img=Image.create_empty(dims.x,dims.y,false,Image.FORMAT_RGBA8)
		img.fill(Color.TRANSPARENT)
		for j in dims.y:
			for i in dims.x:
				var pt=Vector2(i,j)*6.
				if e.atlas.walkable(pt):img.set_pixel(i,j,Color("fff2d7ac"))
		nav_cache[d.area]=ImageTexture.create_from_image(img)
	draw_circle(center_pos,radius+2.,Color("080913b8"),true,-1.,true)
	var verts=PackedVector2Array();var texcoord=PackedVector2Array()
	for j in 72:
		var q=Vector2.from_angle(TAU*j/72.)
		verts.append(center_pos+q*radius)
		texcoord.append((d.pos+q*extent.x*.5)/e.atlas.bounds)
	draw_polygon(verts,PackedColorArray([Color("c0c5cdca")]),texcoord,nav_cache[d.area])
	draw_arc(center_pos,radius+3.,-1.38,4.50,72,Color("e8e3d495") if not over else BONE,1.35,true)
	for j in 12:
		var u=Vector2.from_angle(TAU*j/12.)
		if j!=9:draw_line(center_pos+u*radius,center_pos+u*(radius-4.5),Color("e8e3d473"),1.4,true)
	center("N",1469,40,32,16,BONE,small,true)
	for key in e.atlas.next_id:
		var o=e.atlas.next_id[key]
		if o.role=="foe":
			if not e.enemy_visible(o):continue
		elif not e.object_visible(o):continue
		var delta=(o.pos-d.pos)/extent*radius*2.
		var focus=key==e.next_marker and not e.marker_set
		if delta.length()>radius-4. and not focus:continue
		var p=center_pos+delta.limit_length(radius-4.)
		if focus or (key==e.scan_id and e.scan_left>0.):
			diamond(p.x,p.y,7.,BLACK);diamond(p.x,p.y,5.2,AMBER)
		elif o.role=="foe":
			draw_circle(p,4.4,BLACK);draw_circle(p,3.1,ACC)
		elif o.role in ["exit","shop","rest"]:
			draw_circle(p,4.1,BLACK);draw_circle(p,2.7,AQUA if o.role!="exit" else WHITE)
		elif o.role=="chest" and not d.cases.has(key) and delta.length()<31.:diamond(p.x,p.y,3.2,WHITE)
	if e.marker_set:
		var m=center_pos+((e.waypoint-d.pos)/extent*radius*2.).limit_length(radius-4.)
		diamond(m.x,m.y,5.,LILAC)
	var dir=[Vector2.DOWN,Vector2.LEFT,Vector2.RIGHT,Vector2.UP][e.formation[0].dir]
	var p=center_pos
	draw_circle(p,7.6,Color("141319"))
	tri(p+dir*8.,p-dir*5.2+dir.orthogonal()*5.,p-dir*5.2-dir.orthogonal()*5.,AQUA)
	keycap("M",1519,161,26.,ACC if over else BONE)
	if over:
		var total=0;var found=0
		for o in e.atlas.objects:
			if o.role=="chest":total+=1;found+=int(o.id in d.cases)
		tag_hint("区域地图    /    补给 %d·%d"%[found,total],1481,200.)
func _party_strip(e):
	var d=e.book.d
	gradient(Rect2(0,788,1600,112),Color("03030a00"),Color("04040ba2"))
	var hovered=-1
	for j in range(3,-1,-1):
		var k=posmod(j+d.leader,4)
		var x=36.+(73.+(j-1)*53. if j>0 else 0.)
		var w=68. if j==0 else 52.
		var r=Rect2(x,871.-w,w,w)
		var over=clickable(r,"f_leader",k)
		if over:hovered=k
		var tint=C[k]
		if j==0 or over:
			tape(x-3,r.position.y+8.,w+5.,w-6.,ACC if over else BLACK,14.,5.)
		else:tape(x-2,r.position.y+5.,w+5.,w-3.,Color("13121ac8"),10.,3.)
		avatar(k,Rect2(x-2.,r.position.y-4.,w+5.,w),false,WHITE if j==0 or over else Color("c4c1c5e8"),w*.155)
		var stat=e.book.stats(k)
		var rate=clampf(float(d.hp[k])/stat.hp,0.,1.)
		slant(Rect2(x,867.,w-3.,4.),BLACK,1.)
		if rate>.01:slant(Rect2(x,867.,(w-3.)*rate,3.),tint if rate>.28 else ACC,1.)
		if j==0:wing(x+5,r.position.y+9,18.,ACC)
	if hovered>=0:
		var name=Rules.NAMES[hovered]
		tag_hint("%s   ·   体力 %d    SP %d"%[name,d.hp[hovered],d.sp[hovered]],162.,757.)
	var leader=d.leader
	var ready=e.talent_ready()
	var active=[e.scan_left,e.dash_left,e.ice_left,0.][leader]
	var aimed=clickable(Rect2(285,813,73,63),"f_talent")
	var paint=C[leader] if ready or active>0. else HAZE
	var pos=Vector2(319.,844.)
	draw_circle(pos,24.,alpha(BLACK,.82),true,-1.,true)
	draw_arc(pos,24.,-.93,4.81,38,paint,2.2,true)
	glyph(["relay","run","learn","heal"][leader],319,843,25.,ACC if aimed else paint)
	keycap("R",331,853,21.,paint)
	if not ready and leader<3:center("%d"%ceili(d.field_cd[leader]),282,850,21,18,WHITE,small,true)
	if aimed:tag_hint(Frame.TALENTS[leader]+"    /    "+Frame.TALENT_HINTS[leader],304.,761.,519.)
	var actions=[[4,"J","任务"],[1,"K","技能"],[2,"U","装备"],[3,"I","背包"],[0,"TAB","队伍"]]
	for j in actions.size():
		var info=actions[j]
		var x=1292.+j*60.
		var over=clickable(Rect2(x-26.,805,55,75.),"f_menu",info[0])
		if over:tape(x-27.,803.,57.,71.,ACC,15.)
		glyph(SIGNALS[info[0]],x,831. if over else 834.,27.,BONE,2.3)
		center(info[1],x-25.,869.,50,16,BONE,small,true)
		if over:tag_hint(info[2],x,760.)
func _interact_hint(e):
	var line=""
	var interact=e.nearest!=""
	if interact:
		var o=e.atlas.next_id[e.nearest]
		line=o.label
		if o.role=="chest" and o.id in e.book.d.cases:line="已开启"
	elif e.tip_left>0.:line=e.tip
	elif e.grace>1.8:line="暂时脱离接触"
	if line=="":return
	var w=clampf(strong.get_string_size(line,HORIZONTAL_ALIGNMENT_LEFT,-1,19).x+(93. if interact else 47.),133.,752.)
	var x=800.-w*.5;var y=798. if interact else 819.
	var r=Rect2(x,y,w,46)
	tape(x+6,y+4,w,44,ACC if interact else alpha(BLACK,.37),14.,3.)
	tape(x,y,w,44,Color("111017f5"),14.,3.)
	if interact:
		var hi=clickable(r,"f_interact")
		keycap("F",x+17.,y+11.,27.,ACC if hi else BONE)
		txt(line,x+56,y+30,19,BONE,w-79,0,heavy)
	else:center(line,x+14,y+30,w-28,18,WHITE,strong)
func _conversation(e):
	var l=e.lines[e.line_index];var who=l[0];var words=l[1]
	var i=Rules.NAMES.find(who)
	var accent=C[i] if i>=0 else GILT
	gradient(Rect2(0,0,1600,203),Color("050912ce"),Color("03132300"))
	gradient(Rect2(0,381,1600,519),Color("02112600"),Color("061020eb"))
	var np={"投递机 04":10,"投递机 03":10,"芝麻":11,"伴随终端 07":15,"撑伞的女孩":23,"赶车的上班族":19,"拼桌的常客":19}
	var shift=0. if app.reduce_motion else maxf(0.,1.-e.line_time*6.)*38.
	if i>=0:
		staff_print(i,Rect2(839.+shift,65.,787.,1180.5),ACC,e.line_index%2)
	elif CITIZEN_ART.has(who):
		gradient(Rect2(0,103,713,516),Color("04112696"),Color("06111c00"),true)
		_citizen(CITIZEN_ART[who],369.-shift,61.,699.,true)
	elif np.has(who):
		var tex=e.scene.cache["n"+str(np[who])]
		var h=201. if np[who]>=16 else 143.
		var w=h*tex.get_width()/tex.get_height()
		var p=Vector2(248.,620.)
		portrait_orbit(p-Vector2(0.,88.),109.,accent,.43)
		draw_texture_rect(tex,Rect2(p.x-w*.5,p.y-h,w,h),false)
	glyph("pin",77.,64.,27.,accent)
	txt(Atlas.NAMES[e.book.d.area],105,73,23,RICE,290,0,heavy,true)
	var skip=clickable(Rect2(1388.,37.,165.,53.),"f_skip")
	tab_key("Y" if app.using_pad else "TAB",1408.,73.,"跳过",skip)
	brush(Rect2(52.,600.,1486.,242.),alpha(ACC,.92),61.,20.)
	brush(Rect2(38.,609.,1506.,227.),Color("0b101af8"),68.,23.)
	dots(Vector2(1234.,644.),24,12,11.,Color("bed0ea0f"),false)
	var span=maxf(190.,dimension(who,heavy,31.)+105.)
	pick_stroke(133.,582.,span,64.,true)
	txt(who,174.,626.,31,RICE,span-62.,0,heavy)
	var count=mini(floori(e.line_time*40.),words.length())
	paragraph(words.left(count),175.,704.,1215.,26,RICE,14.)
	if count==words.length():
		tab_key("A" if app.using_pad else "F",1313.,795.,"继续")
		glyph("next",1416.+sin(time*5.)*3.,786.,22.,accent)
	for j in e.lines.size():
		if e.lines.size()<=16:kite(Vector2(177.+j*19.,796.),4.4,accent if j==e.line_index else METAL)
	clickable(Rect2(51.,577.,1498.,275.),"f_accept")

func _crossing(e):
	var amount=clampf(1.-e.combat_transition/.48,0.,1.)
	var h=450.*smoothstep(.12,1.,amount)
	var m=e.encounter
	slant(Rect2(-150,0,1840,h+2.),Color("030b18ee"),139.)
	slant(Rect2(-130,900.-h,1850,h+2.),Color("030b18ee"),139.)
	var w=1160.*smoothstep(0.,.47,amount)
	if w>1:
		gradient(Rect2(800-w*.5,385,w*.5,125),alpha(INK,0),alpha(INK,.96),true)
		gradient(Rect2(800,385,w*.5,125),alpha(INK,.96),alpha(INK,0),true)
		ln(800-w*.37,389,800+w*.37,389,alpha(AMBER,.62))
		ln(800-w*.37,506,800+w*.37,506,alpha(AMBER,.62))
		center("先制接敌" if m.get("preempt",false) else "故障兽接触",470,433,660,20,GOLD,strong,true)
		center(m.title,470,482,660,37,WHITE,strong,true)
func _ask(e):
	var a=e.prompt
	var face={"quest:0":4,"quest:1":7,"quest:2":5,"quest:4":9,"quest:5":4,"supper":4,"help":11,"rest":2}.get(a.op,-1)
	box(0.,0.,1600.,900.,Color("040916a9"))
	gradient(DUMMY_SIZE,Color("06091500"),Color("080e18de"),true)
	var left=697. if face>=0 else 414.
	shape([Vector2(left-95.,0.),Vector2(1600.,0.),Vector2(1600.,900.),Vector2(left-314.,900.)],Color("0a101cec"))
	dots(Vector2(left+533.,462.),36,44,12.,Color("b6cdea10"),false)
	if face>=0:
		portrait_orbit(Vector2(318.,421.),230.,GILT,.2)
		_citizen(face,331.,131.,711.,true)
	glyph("talk",left+21.,298.,48.,ACC)
	txt(a.title,left+72.,313.,42,RICE,752.,0,heavy)
	paragraph(a.body,left+8.,401.,749.,23,PAPER,14.)
	for j in 2:
		var x=left+328.*j
		var hi=clickable(Rect2(x-10.,532.,303.,73.),"f_answer",j)
		action_pill("check" if j==0 else "back",x,545.,274.,a.yes if j==0 else a.no,e.row==j or hi,24)
	tab_key("A" if app.using_pad else "F",left+6.,802.,"确认")
	tab_key("B" if app.using_pad else "ESC",left+133.,802.,"返回")
func _terminal(e):
	var kind=e.panel
	var d=e.book.d
	var pad=app.using_pad
	var person=kind in ["squad","study","gear","bag","shop"]
	var split=760. if person else 658.
	box(0.,0.,1600.,900.,Color("080d17ee"))
	gradient(DUMMY_SIZE,Color("12202fe5"),Color("0b121bef"),true)
	shape([Vector2(split,0.),Vector2(1600.,0.),Vector2(1600.,900.),Vector2(split-198.,900.)],Color("0b111bfc"))
	ln(split-6.,0.,split-204.,900.,alpha(GLACIER,.38),1.55)
	dots(Vector2(0.,166.),29,49,12.,Color("c6e5fa14"))
	dots(Vector2(1197.,695.),39,25,11.,Color("d9e7ff0e"),false)
	if kind in Frame.TABS:
		for j in 7:
			var x=59.+j*155.
			var r=Rect2(x,37.,144.,50.)
			var on=kind==Frame.TABS[j]
			var over=clickable(r,"f_menu",j)
			if on:pick_stroke(x,37.,141.,50.,true)
			var ink=RICE if on or over else CHALK
			glyph(["squad","learn","gear","bag","journal","map","settings"][j],x+29.,63.,25.,ink)
			txt(Frame.LABELS[j],x+50.,71.,23,ink,70.,0,heavy if on else strong)
			if over and not pad:tag_hint(Frame.SHORTCUTS[j],x+73.,104.,126.)
	elif kind=="shop":
		page_mark("shop",Data.SHOP_NAMES[e.merchant],"",61.,91.)
		for j in 2:
			var x=763.+j*167.
			var selected=int(e.selling)==j
			var over=clickable(Rect2(x,42.,155.,55.),"f_trade",j)
			action_pill("shop" if j==0 else "cash",x,45.,145.,["购买","出售"][j],selected or over)
	else:page_mark("tip","探索说明","FIELD MANUAL",61.,98.)
	corner_back("f_close",1511.,63.,pad)
	if kind!="help":
		glyph("cash",1242.,65.,25.,GILT)
		num(str(d.credits),1268.,74.,25.,RICE)
	match kind:
		"squad":_roster(e)
		"study":_learn(e)
		"gear","bag","shop":_inventory(e)
		"journal":_journal(e)
		"map":_map_page(e)
		"system":_save_page(e)
		"help":_help_page(e)
	if kind=="help":return
	gradient(Rect2(0.,764.,1600.,136.),Color("090e1700"),Color("090e17e8"))
	var x=76.
	if kind in Frame.TABS:
		tab_key("LB RB" if pad else "Q E",x,850.,"换页")
		x+=169.
	if kind in ["study","gear","bag","shop"]:
		tab_key("← →" if pad else "A D",x,850.,"买卖" if kind=="shop" else "换人");x+=176.
	if kind=="journal" and not pad:tab_key("G",x,850.,"追踪")
	if kind=="map" and not pad:txt("点击当前地图可设标记" if e.row==d.area else "首次到达后解锁转乘",x,850.,18,CHALK)
	tab_key("A" if pad else "F",750.,850.,"确认")
	tab_key("B" if pad else "ESC",886.,850.,"返回")
	if kind in ["squad","study","gear","bag","shop","system"]:
		right("LV. %02d     /    %d EXP"%[d.lv,d.xp] if d.lv<Data.MAX_LEVEL else "LV. MAX",1132.,847.,387.,22,CHALK,small)

func _row(rect,selected,op,n):
	var over=clickable(rect,op,n)
	if selected:pick_stroke(rect.position.x,rect.position.y,rect.size.x,rect.size.y,true)
	elif over:brush(rect,Color("2a3a4be3"),13.,3.)
func _bar(x,y,w,h,v,c):
	meter(x,y,w,h,v,c)
func _hero_rail(e,x=740.,y=129.):
	for i in 4:
		var r=Rect2(x+i*83.,y,71.,62.)
		var on=i==e.hero
		var active=clickable(r,"f_hero",i)
		slant(r.grow(2.),RICE if on else METAL,10.)
		slant(r,ACC if on else DUSK,10.)
		avatar(i,r,false,Color.WHITE if on or active else Color("a3afbf"),10.)
		if on:ln(r.position.x,r.end.y+4.,r.end.x-10.,r.end.y+2.,ACC,3.1)
func _hero_summary(e):
	var d=e.book.d;var i=e.row if e.panel=="squad" else e.hero
	var mid=Vector2(318.,409.)
	draw_circle(mid,236.,Color("293d50"),true,-1.,true)
	draw_arc(mid,215.,-.76,4.5,89,alpha(CARBON,.34),29.,true)
	portrait_orbit(mid,262.,C[i],.3+time*.015)
	staff_print(i,Rect2(-85.,137.,803.,1204.5),ACC)
	gradient(Rect2(0.,425.,668.,475.),Color("0b111b00"),Color("0c131ffb"))
	brush(Rect2(59.,598.,215.,43.),ACC,13.,4.)
	txt(Rules.ROLES[i],86.,629.,22,RICE,170.,0,heavy)
	txt(Rules.NAMES[i],58.,720.,76,RICE,298.,0,heavy,true)
	italic(Rules.EN[i],70.,765.,44.,C[i])
	if i==d.leader:
		glyph("flag",364.,706.,29.,GILT)
		txt("领队",388.,716.,23,GILT,110.,0,heavy,true)
	if e.panel!="squad":_hero_rail(e)
func _roster(e):
	var d=e.book.d;var i=e.row
	_hero_summary(e)
	glyph("squad",761.,161.,35.,GLACIER)
	txt("队伍",796.,174.,35,RICE,240.,0,heavy)
	right("战斗  %d      补给  %d / %d"%[d.kills,d.cases.size(),Atlas.CHESTS.size()],1101.,172.,390.,20,CHALK,strong)
	for j in 4:
		var stat=e.book.stats(j)
		var y=207.+j*84.
		var on=i==j
		_row(Rect2(739.,y,748.,72.),on,"f_row",j)
		avatar(j,Rect2(755.,y+6.,74.,61.),false,Color.WHITE if on else Color("b6c3d3"),9.)
		txt(Rules.NAMES[j],847.,y+47.,27,RICE,116.,0,heavy)
		if j==d.leader:glyph("flag",938.,y+38.,23.,RICE if on else GILT)
		for n in 2:
			var x=988.+n*184.
			var val=d.hp[j] if n==0 else d.sp[j]
			var maxval=stat.hp if n==0 else stat.sp
			num("HP" if n==0 else "SP",x,y+35.,19.,RICE if on else CHALK)
			right("%d / %d"%[val,maxval],x+29.,y+36.,121.,22,RICE,small)
			meter(x,y+46.,151.,5.,float(val)/maxval,AQUA if n==0 else GLACIER,CARBON,2.)
		right("%d JP"%d.jp[j],1353.,y+45.,107.,21,RICE if on else GILT,small)
	dash_line(Vector2(742.,556.),Vector2(1484.,556.),alpha(METAL,.54))
	for j in 3:
		var x=748.+j*244.
		var id=d.equipment[i][j]
		glyph(["chip","gear","gem"][j],x+10.,603.,27.,GLACIER)
		txt(Data.ITEMS[id][0] if id!="" else Data.SLOT[j]+"  —",x+36.,611.,20,RICE if id!="" else CHALK,201.,0,strong)
	tab_key("R3" if app.using_pad else "R",744.,676.,Frame.TALENTS[i],true)
	txt(Frame.TALENT_HINTS[i],744.,715.,18,CHALK,460.)
	if e.book.has("well_fed"):txt("夜班套餐  /  下场同步 +15",745.,753.,18,GILT)
	primary("当前领队" if d.leader==i else "设为领队",Rect2(1234.,673.,247.,58.),"f_accept")
func _learn(e):
	_hero_summary(e)
	var d=e.book.d;var i=e.hero
	right("%d JP"%d.jp[i],1168.,174.,311.,28,GILT,small)
	dash_line(Vector2(742.,214.),Vector2(1482.,214.),alpha(METAL,.62))
	for j in Data.LESSONS[i].size():
		var info=Data.LESSONS[i][j]
		var y=226.+j*53.
		var known=j in d.skills[i]
		var eq=d.panel[i]==j
		var mark="已装配" if eq else (("已习得" if j>=4 else "常驻" if j%2 else "可装配") if known else ("%d JP"%info[2] if d.lv>=info[1] else "Lv. %d"%info[1]))
		var icon="lock" if d.lv<info[1] else ("spark" if j in [1,3] else ["sword","shock","learn","heal"][i])
		table_row(737.,y,750.,49.,j==e.row,icon,info[0],mark,d.lv<info[1])
		clickable(Rect2(730.,y,766.,51.),"f_row",j)
	var now=Rules.MOVES[i][1][0] if d.panel[i]<0 else Data.LESSONS[i][d.panel[i]][0]
	var info=Data.LESSONS[i][e.row]
	var known=e.row in d.skills[i]
	var action=("换回原招" if d.panel[i]==e.row else ("已习得" if e.row>=4 else "已生效" if e.row%2 else "装配")) if known else "学习"
	brush(Rect2(740.,564.,89.,34.),GLACIER,9.,1.)
	center("研习" if e.row>=4 else "被动" if e.row%2 else "主动",741.,589.,83.,19,CARBON,heavy)
	txt(info[0],847.,593.,30,RICE,514.,0,heavy)
	paragraph(info[3],743.,644.,735.,21,PAPER,12.)
	txt(("加入"+Rules.Gear.PAGES[i][e.row-4]+"页   ·   战斗中切换武器" if e.row>=4 else "当前战技   /   "+now),743.,732.,18,GLACIER,459.,0,strong)
	primary(action,Rect2(1230.,696.,249.,53.),"f_accept",0,d.lv>=info[1] and (known or d.jp[i]>=info[2]))

func _inventory(e):
	var d=e.book.d;var kind=e.panel;var shop=kind=="shop"
	var list=e.list_data();var index=e.row
	var sel=list[index] if index>=0 and index<list.size() else ""
	var slot=str(sel).begins_with("@")
	var item=d.equipment[e.hero][index] if slot else sel
	var itemdata=Data.ITEMS.get(item,["空栏位",4,0,"从背包中选择装备进行替换。",{}])
	if not shop:_hero_summary(e)
	else:
		var id={"supply":1,"tech":5,"noodle":4,"van":3}[e.merchant]
		var label={"supply":"桐","tech":"青禾","noodle":"阿满","van":"救援队员"}[e.merchant]
		var sentence={"supply":"出勤前，记得把急救包装好。","tech":"买下芯片后，记得装进核心槽。","noodle":"来碗热汤吗？大家都有份。","van":"前面就是裂隙。能多带一点，就多带一点。"}[e.merchant]
		if e.selling:sentence="正在使用的装备不会出现在这里。"
		draw_circle(Vector2(308.,392.),212.,Color("283748"),true,-1.,true)
		portrait_orbit(Vector2(308.,392.),244.,GILT,.27)
		_citizen(id,318.,157.,607.,true)
		gradient(Rect2(0.,414.,642.,453.),Color("0b111b00"),Color("0c131ff9"))
		brush(Rect2(68.,582.,maxf(158.,dimension(label,heavy,32)+59.),56.),ACC,14.,3.)
		txt(label,96.,623.,32,RICE,356.,0,heavy)
		paragraph(sentence,79.,683.,512.,21,PAPER,11.)
		if e.book.has("discount"):txt("街坊折扣  9 折",79.,764.,19,GILT,284.,0,strong)
		glyph("bag",758.,166.,31.,GLACIER)
		txt("准备出售" if e.selling else "准备购买",789.,176.,26,RICE,319.,0,heavy)
	right("%02d    /    %02d"%[index+1 if list.size() else 0,list.size()],1181.,173.,293.,21,GILT,small)
	dash_line(Vector2(744.,210.),Vector2(1484.,210.),alpha(METAL,.62))
	var capacity=7
	var first=clampi(index-4,0,maxi(0,list.size()-capacity))
	if list.is_empty():
		glyph("bag",1119.,383.,67.,METAL)
		center("没有可出售的物品" if e.selling and shop else "背包是空的",751.,472.,735.,24,CHALK,strong)
		return
	for k in range(first,mini(list.size(),first+capacity)):
		var id=list[k]
		var is_slot=str(id).begins_with("@")
		var y=222.+(k-first)*51.
		var on=k==index
		var code=d.equipment[e.hero][k] if is_slot else id
		var entry=Data.ITEMS.get(code,["空",k+1,0,"",{}])
		var typ=entry[1]
		var icon=["item","chip","gear","gem","box"][typ]
		var name=(Data.SLOT[k]+"    " if is_slot else "")+entry[0]
		var label="× %d"%e.book.count(id)
		if shop:label="%d"%e.book.price(id,e.selling)
		elif is_slot:label="卸下" if code!="" else "—"
		_row(Rect2(737.,y,743.,45.),on,"f_row",k)
		var ink=RICE if on else (PAPER if code!="" else METAL)
		glyph(icon,775.,y+24.,23.,ink)
		txt(name,806.,y+31.,21,ink,346.,0,heavy if on else strong)
		if shop:
			right("× %d"%e.book.count(id),1168.,y+30.,117.,19,RICE if on else CHALK,small)
			glyph("cash",1355.,y+23.,20.,RICE if on else GILT)
		var poor=shop and not e.selling and d.credits<e.book.price(id,false)
		right(label,1368. if shop else 1183.,y+30.,82. if shop else 267.,19,RICE if on else (RED if poor else CHALK),strong)
	if list.size()>capacity:
		var span=348.*capacity/list.size()
		box(1502.,226.,2.,348.,alpha(METAL,.38))
		box(1502.,226.+(348.-span)*first/maxi(1,list.size()-capacity),3.,span,GLACIER)
	txt(itemdata[0],743.,628.,30,RICE,483.,0,heavy)
	right("%s   /   持有 %d"%[Data.TYPES[itemdata[1]],e.book.count(item)] if item!="" else "",1174.,625.,303.,18,GLACIER,strong)
	paragraph(itemdata[3],743.,670.,721.,20,CHALK,11.)
	var verb="卸下" if slot else ("使用" if itemdata[1]==0 else "装备")
	if shop:verb="出售" if e.selling else "购买"
	elif itemdata[1]==4:verb="物资"
	if itemdata[1] in [1,2,3] and not (shop and e.selling):
		var wearer=d.leader if shop else e.hero
		var change=e.book.equipment_delta(wearer,"",index) if slot else e.book.equipment_delta(wearer,item)
		txt(Rules.NAMES[wearer],744.,744.,18,GILT,80.,0,heavy)
		var at=826.
		var terms={"hp":"HP","sp":"SP","pow":"输出","def":"减伤","spd":"速度","bp":"BP","sync":"同步","regen":"回蓝"}
		if change.is_empty():txt("属性相同",at,744.,17,CHALK)
		for key in change:
			var part=terms[key]+("%+d"%change[key])+("%" if key in ["def","pow"] else "")
			var span=minf(102.,377./maxi(1,change.size()))
			txt(part,at,744.,16,MINT if change[key]>0 else RED,span-3.,0,strong)
			at+=span
	if item!="" and (shop or itemdata[1]!=4):primary(verb,Rect2(1231.,702.,248.,53.),"f_accept")

func _journal(e):
	var d=e.book.d
	var idx=e.row
	var selected=idx-1
	txt("行动记录",123,216,24,PAPER,338,0,strong)
	right("委托　%d / %d"%[e.cases.completed(),Cases.SIDE.size()],311,216,226,19,AMBER,strong)
	var diary_row=Cases.SIDE.size()+1
	for j in diary_row+1:
		var y=232+j*62
		var name=_case_name(e) if j==0 else ("巡逻笔记" if j==diary_row else Cases.SIDE[j-1])
		var status="主线" if j==0 else ("记录" if j==diary_row else ("已完成" if e.cases.done(j-1) else ("可接取" if d.tasks[j-1]==0 else "进行中")))
		var rect=Rect2(122,y,426,56)
		_row(rect,j==idx,"f_row",j)
		var col=RICE if j==idx else (GILT if j==0 else (GLACIER if j==diary_row or status=="进行中" else CHALK))
		if j-1==d.tracked:diamond(146,y+29,6,col)
		else:diamond(146,y+29,5,alpha(col,.6),false)
		txt(name,171,y+37,20,WHITE,240,0,strong)
		right(status,421,y+36,101,16,col,strong)
	ln(586,192,586,720,Color("2b465b"))
	if idx==diary_row:
		txt("巡逻笔记",632,219,27,WHITE,382,0,strong)
		right("最近 8 条",1199,218,249,16,SOFT)
		for j in mini(8,d.diary.size()):
			var y=267+j*57
			dash_line(Vector2(634.,y+24.),Vector2(1449.,y+24.),alpha(METAL,.29))
			num("%02d"%(j+1),644,y+4,18,AMBER)
			txt(d.diary[j],695,y+4,17,PAPER,748)
		return
	var target=e.cases.target(selected)
	var area=d.area if target.is_empty() else target[0]
	var heading=_case_name(e) if idx==0 else Cases.SIDE[selected]
	var hint=e.cases.main_hint() if idx==0 else e.cases.task_hint(selected)
	var color=AMBER if idx==0 else MINT
	var imagebox=Rect2(629,193,829,238)
	var tex=_plate(area)
	var height=tex.get_width()*imagebox.size.y/imagebox.size.x
	crop_tex(tex,imagebox,Rect2(0,tex.get_height()*.42-height*.50,tex.get_width(),height))
	gradient(imagebox,Color("0a172909"),Color("071524e8"))
	txt(heading,657,400,35,WHITE,718,0,strong,true)
	txt("行动目标" if idx==0 else Cases.GIVERS[selected],634,483,20,color,755,0,strong)
	paragraph(hint,634,529,799,23,PAPER,12)
	var reward="当前位置　"+Atlas.NAMES[d.area] if idx==0 else "委托报酬　"+Cases.LABELS[selected]+"   ·   "+str(Cases.PRIZES[selected][0])+" 信用点"
	txt(reward,634,629,18,SOFT,785)
	ln(632,652,1455,652,Color("345060"))
	if not target.is_empty():
		txt("目的地　"+Atlas.NAMES[area],634,706,21,AMBER,444,0,strong)
		primary("已追踪" if selected==d.tracked else "追踪任务",Rect2(1208,670,250,58),"f_accept")
	else:txt("已完成",633,709,23,MINT,435,0,strong)
func _map_page(e):
	var d=e.book.d
	var i=e.row
	var known=i in d.visited
	var heading=Atlas.NAMES[i]
	var t=e.cases.target(d.tracked)
	txt("区域转乘",126,216,25,WHITE,271,0,strong)
	right("%d / %d  已开通"%[d.visited.size(),Atlas.NAMES.size()],279,214,237,18,AMBER,strong)
	for j in Atlas.NAMES.size():
		var y=232+j*50
		var r=Rect2(122,y,407,45)
		_row(r,j==i,"f_row",j)
		var visited=j in d.visited
		if not t.is_empty() and t[0]==j:diamond(149,y+22,7.,AMBER)
		else:num("%02d"%(j+1),139,y+29,18,RICE if j==i else (SOFT if visited else DIM))
		txt(Atlas.NAMES[j],179,y+30,19,RICE if visited or j==i else DIM,193,0,strong)
		right("当前" if j==d.area else ("可转乘" if visited else "未到达"),384,y+29,117,16,RICE if j==i else (GLACIER if visited else DIM),strong)
	ln(564,193,564,729,Color("355160"))
	txt(heading,609,218,26,WHITE,415,0,strong)
	right(Atlas.DISTRICTS[i],1001,215,456,17,AMBER)
	var r=Rect2(606,239,852,370)
	var plate=_plate(i)
	var w=plate.get_width()
	var h=plate.get_height()
	var stretch=Vector2(1.,1.)
	if known:
		var s=minf(r.size.x/w,r.size.y/h)
		var dims=Vector2(w,h)*s
		draw_texture_rect(plate,r,false,Color("3b4b5b"))
		gradient(r,alpha(INK,.43),alpha(INK,.84),true)
		var dest=Rect2(r.get_center()-dims*.5,dims)
		draw_texture_rect(plate,dest,false)
		stroke(dest.position.x,dest.position.y,dims.x,dims.y,alpha(PAPER,.37))
		for obj in Atlas.OBJECTS[i]:
			var p=dest.position+Vector2(obj[2],obj[3])*s
			var role=obj[5]
			if role=="exit" and (obj[0]!="vault" or d.step==11):_pin_icon("exit",p,WHITE,.68)
			if role=="shop":_pin_icon("shop",p,AMBER,.77)
			if role=="rest":_pin_icon("rest",p,MINT,.79)
			if role=="chest" and not d.cases.has(obj[0]):diamond(p.x,p.y,4.5,GOLD)
		for enemy in Atlas.PACKS[i]:
			if enemy[0] in d.patrol or enemy[0] in d.defeated or (enemy[0]=="wyrm" and d.step<9) or (enemy[0]=="custodian" and not (e.book.has("spool_l") and e.book.has("spool_r"))):continue
			var p=dest.position+Vector2(enemy[6],enemy[7])*s
			draw_circle(p,6.,Color("340a12"));draw_circle(p,4.4,RED)
		if not t.is_empty() and t[0]==i:
			var p=dest.position+Atlas.locate(i,t[1])*s
			_pin_icon("main",p-Vector2(0,10),AMBER,.95)
		if i==d.area:
			e.map_rect=dest;e.map_scale=s
			clickable(dest,"f_map_point")
			if e.marker_set:
				var mark_pos=dest.position+e.waypoint*s
				diamond(mark_pos.x,mark_pos.y,9.,INK)
				diamond(mark_pos.x,mark_pos.y,7.,LILAC)
			var p=dest.position+d.pos*s
			draw_circle(p,7.7,INK);draw_circle(p,5.,MINT);draw_circle(p,2.1,WHITE)
			draw_arc(p,10.+2.*sin(time*4.),0,TAU,42,MINT,1.65,true)
		for j in 4:
			var pos=Vector2(622,298+j*46)
			diamond(pos.x,pos.y,5.,[MINT,AMBER,RED,WHITE][j])
			txt(["小队","目标","敌人","出口"][j],pos.x+13,pos.y+6,15,WHITE,79,0,strong)
	else:
		draw_texture_rect(plate,r,false,Color("455363"))
		gradient(r,Color("091a2ab5"),Color("041016d1"))
		center("区域尚未开通",r.position.x,409,r.size.x,28,WHITE,strong)
		var route=Atlas.route(d.area,i)
		if not route.is_empty():
			var via="从 "+Atlas.NAMES[d.area]+" 前往 "+Atlas.NAMES[route[0]]
			center(via,r.position.x,453,r.size.x,19,SOFT)
	txt(Atlas.CARDS[i],607,650,19,PAPER,842)
	var desc="安全区" if Atlas.RECOMMEND[i]==0 else "建议等级  Lv.%d"%Atlas.RECOMMEND[i]
	txt(desc,608,709,18,AMBER,256,0,strong)
	var trail=Atlas.route(d.area,i)
	var locations=[]
	for id in trail:locations.append(Atlas.NAMES[id])
	if trail.size()>0:txt(" → ".join(locations),814,709,16,SOFT,383)
	primary(("返回探索" if d.area==i else "前往这里") if known else "尚未开通",Rect2(1222,672,233,54),"f_accept",0,known)
func _save_page(e):
	var d=e.book.d
	var icons=["go","save","archive","settings","tip","exit","replay"]
	glyph("settings",125.,188.,35.,GLACIER)
	txt("系统",165.,201.,34,RICE,-1,0,heavy)
	for j in Frame.SYSTEM.size():
		var r=Rect2(100.,237.+j*71.,426.,56.)
		var on=e.row==j
		var over=clickable(r,"f_row",j)
		if over and not on:brush(r,DUSK,15.,3.)
		table_row(100.,r.position.y,426.,56.,on,icons[j],Frame.SYSTEM[j])
	glyph("save",713.,184.,35.,GLACIER)
	txt("巡逻存档",752.,196.,32,RICE,511.,0,heavy)
	for j in 2:
		var s=d if j==0 else e.manual
		var y=242.+j*196.
		if not s.is_empty():
			var dest=Rect2(689.,y,284.,153.)
			var plate=_plate(s.area)
			var h=plate.get_width()*dest.size.y/dest.size.x
			crop_tex(plate,dest,Rect2(0.,(plate.get_height()-h)*.5,plate.get_width(),h),Color.WHITE,20.)
			var tint=GILT if j==0 else GLACIER
			txt("当前进度" if j==0 else "手动存档",1004.,y+34.,20,tint,-1,0,heavy)
			txt(Atlas.NAMES[s.area]+"　/　"+Atlas.MAIN_TITLE[s.step],1004.,y+88.,25,RICE,511.,0,heavy)
			txt("Lv.%02d      %d 信用点      %d 分钟"%[s.lv,s.credits,int(s.minutes)],1004.,y+129.,18,CHALK,481.)
		else:
			dash_line(Vector2(694.,y+5.),Vector2(1488.,y+5.),alpha(METAL,.64))
			glyph("archive",747.,y+86.,46.,METAL)
			txt("尚未建立手动存档",801.,y+96.,23,CHALK,580.,0,strong)
	tab_key("F5",699.,698.,"手动保存")
	tab_key("F9",908.,698.,"读取存档")
	txt("过区、推进任务与战斗胜利后自动保存",699.,749.,18,CHALK,761.)
func _help_page(e):
	var pad=app.using_pad
	var guide=[
		["run","移动","左摇杆" if pad else "WASD","行走   /   "+("按住 X" if pad else "按住 Shift")+" 奔跑"],
		["talk","交互","A" if pad else "F","调查、交谈与确认"],
		["map","地图","BACK" if pad else "M","探索过的地区可以转乘"],
		["squad","队伍","Y" if pad else "TAB","调整装备与学习技能"],
		["flag","领队","L3" if pad else "1 – 4","切换领队"],
		["spark","特技","R3" if pad else "R","使用当前领队的现场能力"],
		["journal","任务","LB  RB" if pad else "J","切换到任务页" if pad else "查看并追踪目标"],
		["compass","指引","A" if pad else "G","在任务页追踪目标，注意避敌" if pad else "显示路线，不会自动避敌"],
		["claw","接敌","","领队触碰巡逻兽时开战"],
		["camp","休整","","恢复全员并刷新巡逻兽"],
		["settings","系统","START" if pad else "ESC","管理进度或更改设置"],
		["focus","取景","","键盘 F2 取景   /   F10 保存"] if pad else ["focus","取景","F2","空格定格   /   F10 保存"]]
	for j in guide.size():
		var x=86. if j<6 else 756.;var y=194.+(j%6)*93.
		var v=guide[j]
		glyph(v[0],x+12.,y,33.,GLACIER)
		txt(v[1],x+52.,y+9.,24,RICE,119.,0,heavy)
		if v[2]!="":tab_key(v[2],x+145.,y+9.)
		txt(v[3],x+254.,y+7.,20,CHALK,454.,0,strong)
	primary("返回探索",Rect2(1218.,776.,255.,57.),"f_close")
	tab_key("B" if pad else "ESC",84.,819.,"返回")
