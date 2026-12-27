extends RefCounted
## Three atlas leaves. Routes are derived from physical exits; a pin can only guide.
const POS={
	"snow":Vector2(883,188),"mist":Vector2(777,297),"col":Vector2(574,274),
	"port":Vector2(183,215),"levee":Vector2(361,294),"lake":Vector2(520,408),"chimes":Vector2(683,373),
	"fen":Vector2(305,490),"estuary":Vector2(480,490),"town":Vector2(545,570),"passage":Vector2(630,659),"hollow":Vector2(670,743),
	"root":Vector2(409,686),"crown":Vector2(209,717),"downs":Vector2(782,535),"gold":Vector2(932,669)}
const WESTLAND=preload("res://界面/地图图册/westland.png")
const SETTLED=["town","lake","chimes","snow","crown","gold","port"]
const CHART=Rect2(64,132,1008,662.4)
const FOLIO=Rect2(61,109,1478,682)
const Moon=preload("res://界面/moonlight.gd")
const GOLD=Moon.GOLD
const PALE=Color("dce3ee")
const PAPER=Moon.IVORY
const SEA=Moon.LIGHT
const BRASS=Color("8a96af")
const DIM=Moon.FAINT
var app
var mode=0
var base=0
var globe
var scale=1.
var offset=Vector2.ZERO
var drag=false
var stack=[]
var memo=""
var cached=[]
func _init(world):
	app=world
func open(first):
	stack.clear()
	drag=false
	base=first
	mode=first
	if mode==1 and Journey.waypoint!="":app.map_stage=Journey.waypoint
	if mode==2:reset()
func reset():
	offset=Vector2.ZERO
	scale=1.
func change(page):
	if page==mode:return
	if not stack.is_empty() and stack.back()==page:stack.pop_back()
	else:
		stack.append(mode)
		if stack.size()>3:stack.pop_front()
	mode=page
	drag=false
	if page==2:reset()
	app.music.effect("ui_page")
func back():
	drag=false
	if not stack.is_empty():
		mode=stack.pop_back()
		app.music.effect("ui_cancel")
		return true
	return false
func world():
	if not globe:globe=load("res://界面/地图图册/orbis.png")
	return globe
func paper_size():
	var s=world().get_size()
	return s*minf(FOLIO.size.x/s.x,FOLIO.size.y/s.y)*scale
func clamp_map():
	var lim=(paper_size()-FOLIO.size).max(Vector2.ZERO)*.5
	offset=offset.clamp(-lim,lim)
func zoom_at(signum,at):
	var before=scale
	scale=clampf(scale*pow(1.237,signum),1.,4.43)
	var pivot=at-FOLIO.get_center()
	offset=pivot-(pivot-offset)*scale/before
	clamp_map()
func pan_keys(axis,dt):
	if not drag and axis.length()>.05:
		offset-=axis*dt*583.
		clamp_map()
func pointer(ev):
	if mode!=2:return false
	if ev is InputEventMouseMotion and drag:
		offset+=ev.relative
		clamp_map()
		return true
	if not ev is InputEventMouseButton:return false
	if ev.button_index==MOUSE_BUTTON_LEFT:
		if not ev.pressed:
			drag=false
			return true
		if FOLIO.has_point(ev.position):
			if ev.double_click:reset()
			else:drag=true
			return true
	elif ev.pressed and ev.button_index in [MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN]:
		zoom_at(1. if ev.button_index==MOUSE_BUTTON_WHEEL_UP else -1.,ev.position)
		return true
	return false
func pin():
	var target=app.map_stage
	if Journey.itinerary(Journey.area,target).is_empty():
		stack.clear()
		app.state="warp"
		app.selection=Journey.ROADS.find(target)
		app.music.effect("ui_confirm")
		return
	if target==Journey.area or target==Journey.waypoint:Journey.waypoint=""
	else:Journey.waypoint=target
	Journey.save_now()
	app.show_marker=true
	stack.clear()
	app._resume()
	app.music.effect("ui_confirm" if Journey.waypoint!="" else "ui_cancel")
	app.toast("沿途指引    ·    "+Journey.NAMES[Journey.waypoint] if Journey.waypoint!="" else "已收起路线指引")
func use(id):
	if id in [14,15,16]:
		change(id-14)
		return true
	if id==17:pin();return true
	if id==18:app.map_stage=Journey.area;app.music.effect("ui_move");return true
	if id==19:reset();return true
	if id in [20,21]:zoom_at(1 if id==21 else -1,FOLIO.get_center());return true
	if id>=60 and id<60+app.hud.MAPKEY.size():
		var target=app.hud.MAPKEY[id-60]
		if target==app.map_stage:change(0)
		else:app.map_stage=target;app.music.effect("ui_move")
		return true
	return false
func key(code,ok):
	if code==KEY_G:
		change(1 if mode!=1 else 2)
		return true
	if code==KEY_M and mode!=0:change(0);return true
	if code==KEY_TAB and mode!=0:
		change(1 if mode==2 else 0);return true
	if code==KEY_T:
		change(2 if mode==1 else 1);return true
	if mode==2:
		if code in [KEY_Q,KEY_MINUS,KEY_KP_SUBTRACT]:zoom_at(-1,FOLIO.get_center())
		if code in [KEY_R,KEY_EQUAL,KEY_KP_ADD]:zoom_at(1,FOLIO.get_center())
		if code==KEY_0 or ok:reset()
		return true
	if code==KEY_0:app.map_stage=Journey.area;return true
	if mode==1:
		if ok:pin();return true
		if code in [KEY_W,KEY_UP,KEY_S,KEY_DOWN,KEY_A,KEY_LEFT,KEY_D,KEY_RIGHT]:
			var d=Vector2.UP if code in [KEY_W,KEY_UP] else (Vector2.DOWN if code in [KEY_S,KEY_DOWN] else (Vector2.LEFT if code in [KEY_A,KEY_LEFT] else Vector2.RIGHT))
			var best=INF
			var next=app.map_stage
			for dest in app.hud.MAPKEY:
				if not POS.has(dest):continue
				var v=POS[dest]-POS[app.map_stage]
				var f=v.dot(d)
				if f<=8.:continue
				var score=v.length()+absf(v.cross(d))*1.135+v.length()*(1.-f/v.length())*.612
				if score<best:next=dest;best=score
			if next!=app.map_stage:app.music.effect("ui_move")
			app.map_stage=next
			return true
	return false
func tab(h,r,id,label,active=false):
	h.touch(r,id)
	var focus=active or r.has_point(h.get_local_mouse_position())
	if id==17:
		h.draw_rect(r,GOLD if active else PALE)
		h._text(label,r.get_center().x,r.get_center().y+7,20,Moon.INK,h.strong,1)
		return
	if focus:
		Moon.wash(h,r,Color(GOLD,.035),Color(GOLD,.10),false)
		h._rule(r.position.x+7,r.end.y-1,r.end.x-7,r.end.y-1,GOLD,1.7)
	elif id not in [14,15,16] or r.position.y>400:
		h.draw_rect(r,Color("24324a9c"))
	h._text(label,r.get_center().x,r.get_center().y+7,19,GOLD if focus else PALE,h.strong if focus else h.font,1)

func tabs(h):
	for i in 3:
		var label=["区域地图","西陆路线","环海舆图"][i]
		tab(h,Rect2(1041+165*i,36,154,52),14+i,label,i==mode)
func globe_leaf(h):
	h._atlas_heading()
	h._frame(FOLIO.grow(9.),1.)
	var s=paper_size()
	var full=Rect2(FOLIO.get_center()+offset-s*.5,s)
	var r=full.intersection(FOLIO)
	var src=Rect2((r.position-full.position)/full.size*world().get_size(),r.size/full.size*world().get_size())
	h.draw_texture_rect_region(world(),r,src)
	h._text("左摇杆  移动     LB / RB  缩放     A  复位" if app.pad else "拖动或方向键移动      滚轮缩放      双击复位",64,855,18,PALE)
	tab(h,Rect2(869,820,62,50),20,"−")
	tab(h,Rect2(935,820,113,50),19,str(roundi(scale*100.))+" %")
	tab(h,Rect2(1052,820,62,50),21,"＋")
	tab(h,Rect2(1161,820,188,50),15,"Y   西陆路线" if app.pad else "G   西陆路线")
	tab(h,Rect2(1366,820,167,50),12,"B   返回" if app.pad else "Esc   返回")
func thread(h,a,b,on):
	var n=maxi(1,ceili(a.distance_to(b)/10.5))
	h.draw_line(a,b,Color("081c1dcd"),5.6,true)
	for k in n:
		h.draw_line(a.lerp(b,float(k)/n),a.lerp(b,(k+.68)/n),GOLD if on else Color("f8e6bcbc"),3.35 if on else 2.15,true)
func routes(h):
	var zone=app.map_stage
	var trail=Journey.itinerary(Journey.area,zone)
	h._atlas_heading()
	h._frame(CHART.grow(9),1.)
	h.draw_texture_rect(WESTLAND,CHART,false,Color("c1cdc7"))
	h.draw_rect(CHART,Color("081d2648"))
	h._grad(Rect2(64,132,1008,87),Color("0714169f"),4)
	h._grad(Rect2(64,672,1008,122),Color("0714169f"),5)
	for start in Journey.links:
		for to in Journey.links[start]:
			if not POS.has(start) or not POS.has(to):continue
			var one_way=not Journey.links[to].has(start)
			if not one_way and str(start)>=str(to):continue
			var used=trail.has(start) and trail.has(to) and absi(trail.find(start)-trail.find(to))==1
			thread(h,POS[start],POS[to],used)
			if one_way:h._pointer(POS[start].lerp(POS[to],.5),(POS[to]-POS[start]).normalized(),9.)
	for k in h.MAPKEY:
		if not POS.has(k):continue
		var here=k==Journey.area
		var active=k==zone
		var town=k in SETTLED
		var p=POS[k]
		var tone=GOLD if active else (SEA if here else (PAPER if Journey.discoveries.has(k) else Color("cac7b5")))
		var width=141 if not town else 156
		var rect=Rect2(p.x-width*.5,p.y-22,width,44)
		h.touch(rect.grow(4.),60+h.MAPKEY.find(k))
		var ink=Color("514435fc") if active else (Color("193a45fc") if here else Color("101b30f2"))
		var x=rect.position.x
		var v=rect.end.x
		var pts=[Vector2(x,p.y-20),Vector2(v,p.y-20),Vector2(v,p.y+20),Vector2(x,p.y+20)]
		h._poly(pts,ink);pts.append(pts[0]);h._path(pts,tone if active or here else Color("94a9c454"),1.7 if active else 1.04)
		if here:h._pointer(Vector2(x+20,p.y),Vector2(.47,-.74),8.1)
		elif town:
			h._path([Vector2(x+12,p.y-1),Vector2(x+20,p.y-9),Vector2(x+28,p.y-1)],tone,1.65)
			h.draw_rect(Rect2(x+15,p.y-1,10,8),tone,false,1.42,true)
		else:h._diamond(x+18,p.y,5.,tone,true)
		h._text(Journey.NAMES[k],p.x+9,p.y+6.3,20 if town else 18,tone,h.strong if town or active else h.font,1)
		if Journey.waypoint==k:h._beacon(Vector2(v+1,p.y),8.5,GOLD)
	var x=1137.
	h._text(Journey.NAMES[zone],x,169,34,PAPER,h.title)
	h._text("所在地" if zone==Journey.area else ("已到访" if Journey.discoveries.has(zone) else "未到访"),1516,166,17,SEA if zone==Journey.area else DIM,h.font,2)
	h._text(h.plans[zone].subtitle,x,211,18,PALE)
	h._rule(x,238,1516,238,Moon.LINE)
	h._text("需快捷传送" if trail.is_empty() else ("途经地点" if trail.size()>1 else "相邻地点"),x,282,21,GOLD,h.strong)
	var legs=trail if trail.size()>1 else Journey.links[zone].keys()
	if trail.is_empty():
		legs=[]
		h._text("当前地点没有通往此处的步行路线。",x,335,18,PALE)
	if trail.size()>1:h._text(str(trail.size()-1)+" 段路程",1513,280,16,DIM,h.font,2)
	var gap=minf(47.,324./maxf(1.,legs.size()-1))
	for i in legs.size():
		var p=Vector2(x+11.,319.+gap*i)
		var current=legs[i]==Journey.area
		if i<legs.size()-1 and trail.size()>1:h._rule(p.x,p.y+9,p.x,p.y+gap-9,BRASS)
		if current:h._pointer(p,Vector2(.6,-.8),8.185)
		elif legs[i]==zone:h._beacon(p,7.4,GOLD)
		else:h._diamond(p.x,p.y,4.8,BRASS,true)
		h._text(Journey.NAMES[legs[i]],x+41,p.y+6,18,SEA if current else (GOLD if legs[i]==zone else PAPER))
		h._text("副本" if legs[i]=="hollow" else ("城镇" if legs[i] in SETTLED else "野外"),1512,p.y+6,16,DIM,h.font,2)
		h.touch(Rect2(x,p.y-gap*.46,381,gap*.93),60+h.MAPKEY.find(legs[i]))
	h._rule(x,679,1516,679,Moon.LINE)
	var label="设为目的地" if zone!=Journey.area and zone!=Journey.waypoint else ("收起指引" if Journey.waypoint!="" else "返回旅行")
	if trail.is_empty():label="快捷传送"
	tab(h,Rect2(1129,706,391,61),17,("A    " if app.pad else "E    ")+label,true)
	h._text("方向键选地点    ·    LB / RB 切换    ·    Y 查看舆图" if app.pad else "方向键选地点     Q / R 切换     M 查看区域     G 查看舆图",64,849,18,PALE)
	h._text("到访  "+str(Journey.discoveries.size())+" / "+str(h.MAPKEY.size()),1067,849,17,DIM,h.font,2)
	tab(h,Rect2(1130,809,211,51),18,"定位到当前区域")
	tab(h,Rect2(1356,809,168,51),12,"B    返回" if app.pad else "Esc    返回")
