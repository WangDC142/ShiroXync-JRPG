extends Control
## Designed on the same logical 1600 x 900 canvas as battle.tscn.
## The atlas and the navigable terrain share coordinates. Icons are added live.
const Dialog=preload("res://程序/世界/voices.gd")
const Moon=preload("res://界面/moonlight.gd")
var book=preload("res://界面/travel_book.gd").new()
const PAPER=Moon.IVORY
const GOLD=Moon.GOLD
const PALE=Color("dce3ee")
const DIM=Moon.FAINT
const INK=Moon.INK
const SEA=Moon.LIGHT
const RED=Color("f29279")
const BRASS=Color("a4a0a0")
const SANS=["Noto Sans SC","Microsoft YaHei UI","Microsoft YaHei","Noto Sans CJK SC","PingFang SC","SimHei"]
const ORIGINS={"town":Vector2(-6.65,.55),"passage":Vector2(42.,36.)}
const DEST={"town":{"clock":Vector2(0,-31),"inn":Vector2(-13,-27),"quay":Vector2(49,24),"mill":Vector2(3,-27),"mart":Vector2(-37,40),"training":Vector2(-27,-43),"east":Vector2(-27,53)},"passage":{"falls":Vector2(0,-34),"arch":Vector2(-3,-34),"ford":Vector2(8,43),"west":Vector2(6,43),"bear":Vector2(12,40),"poet":Vector2(-7,32)}}
const CHART=Rect2(64,132,1008,662.4)
const HOUR=["关闭","柔和","标准","浓郁"]
var MAPKEY=[]
var app
var radar_rect=Rect2(1379,31,181,181)
var buttons=[]
var font:Font
var strong:Font
var title:Font
var numerals:Font
var plans={}
var charts={}
var grads={}
var last_line=""
var last_layout=[]
var last_font=0
var selection_time=.0
var last_state=""
var last_selection=-1
var player_dir=Vector2.DOWN

func _ready():
	mouse_filter=Control.MOUSE_FILTER_IGNORE
	size=Vector2(1600,900)
	texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	font=SystemFont.new()
	font.font_names=PackedStringArray(SANS)
	font.font_weight=450
	strong=SystemFont.new()
	strong.font_names=PackedStringArray(SANS)
	strong.font_weight=650
	title=Moon.heading_font()
	numerals=load("res://界面/字体/Display.ttf")
	plans=Journey.surveys
	for zone in Journey.ROADS:
		if plans.has(zone):MAPKEY.append(zone)
	_load_chart(Journey.area)
	queue_redraw()

func _load_chart(zone):
	if charts.has(zone):return charts[zone]
	var path="res://界面/地图图册/"+("snowbell" if zone=="snow" else zone)+".svg"
	if ResourceLoader.exists(path):charts[zone]=load(path)
	else:charts[zone]=load("res://界面/地图图册/town.svg")
	return charts[zone]

# In the ravine the overhead spans become dashed outlines. Cross-fade on
# the approaches so the moving map never flips layers at a bridge edge.
func _valley_mix(zone):
	if zone!="hollow" or Journey.area!="hollow":return 0.
	return 1.-smoothstep(.9,3.64,Journey.hollow_y)

func _origin(zone):
	var chart=plans[zone].get("chart",[0.,0.])
	return ORIGINS.get(zone,Vector2(chart[0],chart[1]))
func _extent(zone):
	var c=plans[zone].get("chart",[0.,0.,56.,36.8])
	return Vector2(c[2],c[3])

func hit(p):
	for i in range(buttons.size()-1,-1,-1):
		if buttons[i][0].has_point(p) and buttons[i][2]==app.state:return buttons[i][1]
	return -1

func touch(r,i):
	buttons.append([r,i,app.state])
	return i==app.selection

func _draw():
	buttons.clear()
	if app==null or app.photo_hidden:return
	if last_state!=app.state or last_selection!=app.selection:
		selection_time=app.clock;last_state=app.state;last_selection=app.selection
	match app.state:
		"door":
			if app.town.phase in ["opening","arrive"]:
				if app.fade>0.:draw_rect(Rect2(0,0,1600,900),Color(0,0,0,app.fade))
				return
		"window":
			_text("山脚驿道       ·       "+("B" if app.pad else "Esc")+"  回到课桌旁",800,848,22,PAPER,strong,1,5)
		"walk":
			if app.town and app.town.interior:
				_room()
				if app.notice_t>0.:_toast()
				if app.fade>0.:draw_rect(Rect2(0,0,1600,900),Color(.025,.039,.052,app.fade))
				return
			if app.lake_blend>.19:
				if app.lake_hint>.0:_text("移动返回湖心岛     ·     T  切换昼夜",800,861,18,_op(PAPER,smoothstep(.0,.54,app.lake_hint)),font,1,4)
				if app.fade>0.:draw_rect(Rect2(0,0,1600,900),Color(.025,.039,.047,app.fade))
				return
			_radar()
			_location()
			if app.show_marker:_markers()
			if not app.near.is_empty():_prompt(app.near)
			if app.tips>0.:_help()
			if app.show_marker:_quest()
		"talk":_dialogue()
		"pause":_pause()
		"title":book.title_screen(self)
		"settings","audio":_settings()
		"warp":_warp()
		"map":
			if app.desk.mode==2:app.desk.globe_leaf(self)
			elif app.desk.mode==1:app.desk.routes(self)
			else:_atlas()
		"bag":_bag()
		"ending":_ending()
		"photo":_photo()
	if app.notice_t>0. and app.state in ["walk","photo","talk"]:_toast()
	if app.fade>0.:draw_rect(Rect2(0,0,1600,900),Color(.025,.039,.052,app.fade))

func _op(c:Color,v:float):return Color(c,c.a*clampf(v,.0,1.))
func _text(s,x,y,sz=20,c=PAPER,f=null,align=0,outline=0):
	var face=font if f==null else f
	var p=Vector2(x,y)
	var t=str(s)
	if align!=0:p.x-=face.get_string_size(t,HORIZONTAL_ALIGNMENT_LEFT,-1,sz).x*(.5 if align==1 else 1.)
	p=p.round()
	if outline>0:draw_string_outline(face,p,t,HORIZONTAL_ALIGNMENT_LEFT,-1,sz,outline,Color(.023,.039,.047,c.a*.76))
	draw_string(face,p,t,HORIZONTAL_ALIGNMENT_LEFT,-1,sz,c)

func _rule(x,y,x2,y2,col=BRASS,w=1.):
	draw_line(Vector2(x,y),Vector2(x2,y2),col,w,true)
func _path(ps,col,w=1.5):
	draw_polyline(PackedVector2Array(ps),col,w,true)
func _poly(ps,col):
	draw_colored_polygon(PackedVector2Array(ps),col)
func _diamond(x,y,w,c,border=false):
	var ps=[Vector2(x-w,y),Vector2(x,y-w),Vector2(x+w,y),Vector2(x,y+w)]
	if border:
		ps.append(ps[0]);_path(ps,c,1.55)
	else:_poly(ps,c)
func _ring(p,r,c,w=1.):
	draw_arc(p,r,.0,TAU,68,c,w,true)
func _drops(x,y,w,c):
	_rule(x-w,y,x-9,y,c,1.)
	_rule(x+9,y,x+w,y,c,1.)
	_diamond(x,y,4.5,c)
	_diamond(x-w-4,y,2.2,c)
	_diamond(x+w+4,y,2.2,c)
func _grad(rect,col,mode=0):
	if not grads.has(mode):
		var texture=GradientTexture2D.new()
		texture.width=256;texture.height=4
		texture.gradient=Gradient.new()
		var g=texture.gradient
		var full=Color.WHITE
		var empty=Color(1.,1.,1.,0.)
		if mode in [1,3]:
			g.offsets=PackedFloat32Array([.0,.17,.51,.83,1.])
			g.colors=PackedColorArray([empty,full,full,full,empty])
		elif mode in [4,5]:
			g.offsets=PackedFloat32Array([.0,.4,1.])
			g.colors=PackedColorArray([full,Color(1.,1.,1.,.76),empty])
		else:
			g.offsets=PackedFloat32Array([.0,.49,.81,1.])
			g.colors=PackedColorArray([full,Color(1.,1.,1.,.91),Color(1.,1.,1.,.37),empty])
		if mode in [2,3,4,5]:
			texture.width=4;texture.height=256
			texture.fill_from=Vector2(.0,1. if mode in [2,5] else .0)
			texture.fill_to=Vector2(.0,.0 if mode in [2,5] else 1.)
		grads[mode]=texture
	draw_texture_rect(grads[mode],rect,false,col)

func _frame(r,opacity=.94):
	draw_rect(Rect2(r.position+Vector2(0,6),r.size),Color(INK,.19*opacity))
	draw_rect(r,Color(INK,opacity))
	Moon.wash(self,Rect2(r.position,Vector2(r.size.x,minf(r.size.y,180.))),Color("39496a4a"),Color("39496a00"),false)
	draw_rect(r,Color("9aaac633"),false,1.,true)
	_rule(r.position.x,r.position.y,r.end.x,r.position.y,_op(GOLD,.61))

func _key(label,x,y,alpha=1.):
	return Moon.key(self,strong,label,Vector2(x,y-6),alpha)

func _bell(p,s,col):
	var arr=[]
	for q in [Vector2(-8.,5.),Vector2(-6.,2.),Vector2(-5.,-5.),Vector2(-3.,-8.),Vector2(0.,-9.),Vector2(3.,-8.),Vector2(5.,-5.),Vector2(6.,2.),Vector2(8.,5.),Vector2(-8.,5.)]:
		arr.append(p+q*s)
	_path(arr,col,1.64*s)
	draw_circle(p+Vector2(0.,7.75)*s,1.96*s,col)
	_ring(p-Vector2(0.,10.65)*s,1.63*s,col,1.24*s)
func _sun(p,night,scale=1.,opacity=1.):
	var v=SEA if night else GOLD
	v=_op(v,opacity)
	if night:
		draw_circle(p,9.9*scale,v)
		draw_circle(p+Vector2(4.7,-3.1)*scale,8.95*scale,_op(INK,opacity))
		_diamond(p.x+5.9*scale,p.y-3.1*scale,2.9*scale,v)
	else:
		for i in 8:
			var vec=Vector2.RIGHT.rotated(i*PI*.25)*scale
			draw_line(p+vec*8.2,p+vec*12.94,v,1.5*scale,true)
		_ring(p,5.8*scale,v,1.8*scale)
		draw_circle(p,3.24*scale,v)

func _pointer(p,v,s):
	var q=v.normalized();var n=q.orthogonal()
	var shape=[p+q*s*1.28,p+n*s*.76-q*s*.9,p-q*s*.47,p-n*s*.76-q*s*.9]
	_poly(shape,Color("e8ffff"))
	shape.append(shape[0]);_path(shape,Color("122c33"),1.65)
	_poly([p+q*s*.91,p-q*s*.43,p+n*s*.51-q*s*.64],SEA)
func _beacon(pos,s,col):
	_diamond(pos.x,pos.y,s*1.31,Color("182422"))
	_diamond(pos.x,pos.y,s,col,true)
	_diamond(pos.x,pos.y,s*.51,col)
func _foe(pos,s):
	_diamond(pos.x,pos.y,s*1.16,Color("371e21"))
	_diamond(pos.x,pos.y,s,RED,true)
	_rule(pos.x-s*.3,pos.y-s*.31,pos.x+s*.3,pos.y+s*.31,RED,1.9)
	_rule(pos.x+s*.3,pos.y-s*.31,pos.x-s*.3,pos.y+s*.31,RED,1.9)
func _chest(p,s,open):
	var col=Color("8e9a86") if open else GOLD
	var r=Rect2(p-Vector2(s,s*.73),Vector2(s*2.,s*1.46))
	draw_rect(r,Color("2c2a20"))
	draw_rect(r,col,false,1.49,true)
	_rule(p.x-s,p.y-s*.12,p.x+s,p.y-s*.12,col,1.2)
	if not open:_diamond(p.x,p.y,2.7,col)

func _radar():
	var origin=_origin(Journey.area)
	var extent=_extent(Journey.area)
	var cen=radar_rect.get_center()
	var rr=74.
	var uvs=PackedVector2Array()
	var vs=PackedVector2Array()
	var tex=charts[Journey.area]
	var scale=5.17 if extent.x<60. else 4.55
	var edge=extent*.5-Vector2.ONE*(rr/scale)
	var mid=Journey.foot
	# Keep the marker in the centre near peninsulas. Uncharted paper stays dark.
	draw_circle(cen,rr+8.,Color("10152aea"),true,-1.,true)
	for j in 84:
		var v=Vector2.RIGHT.rotated(TAU*j/84.)*rr
		vs.append(cen+v)
		uvs.append((mid-origin+v/scale)/extent+Vector2(.5,.5))
	draw_circle(cen,rr,Color("152d2f"))
	# Clip the textured disc, so the rim never stretches the last pixel of a chart.
	var polygon=vs
	var top=cen+(origin-extent*.5-mid)*scale
	var rect_end=top+extent*scale
	var bounds=PackedVector2Array([top,Vector2(rect_end.x,top.y),rect_end,Vector2(top.x,rect_end.y)])
	if (Journey.foot-origin).abs().x>edge.x or (Journey.foot-origin).abs().y>edge.y:
		var shapes=Geometry2D.intersect_polygons(vs,bounds)
		if not shapes.is_empty():
			polygon=shapes[0]
			uvs.clear()
			for q in polygon:uvs.append((q-top)/(extent*scale))
	if polygon.size()>2:
		var below=_valley_mix(Journey.area)
		var tint=Color("dce5fa") if Journey.area=="hollow" else Color("dce5faed")
		if below<1.:draw_polygon(polygon,PackedColorArray([tint]),uvs,tex)
		if below>0.:
			tint.a*=below
			draw_polygon(polygon,PackedColorArray([tint]),uvs,_load_chart("hollow_lower"))
	_ring(cen,rr-1.,Color("0c1328d6"),3.)
	_ring(cen,rr+1.2,GOLD,1.55)
	_ring(cen,rr+5.5,Color("adc4df8c"),.91)
	for j in 8:
		var v=Vector2.UP.rotated(TAU*j/8.)
		var main=j%2==0
		draw_line(cen+v*(rr+.5),cen+v*(rr+(8. if main else 3.7)),GOLD if main else BRASS,2. if main else .95,true)
	_diamond(cen.x,cen.y-rr-6,5.8,GOLD)
	_text("N",cen.x,cen.y-rr-11,15,PAPER,numerals,1,4)
	var goal=Dialog.goal_id()
	for e in app.points:
		var pos=Vector2(e.p.x,e.p.z)
		var v=(pos-mid)*scale
		if e.id==goal:continue
		if v.length()>rr-6:continue
		var at=cen+v
		if e.kind=="foe":_foe(at,6.5)
		elif e.kind=="npc":
			draw_circle(at,2.95,Color("153336"))
			draw_circle(at,1.96,Color("c8e9d6"))
		elif e.kind=="chest" and not Journey.opened.has(e.id):_chest(at,3.9,false)
		elif e.kind=="exit":_diamond(at.x,at.y,5.,PAPER,true)
		elif e.kind=="quay":_beacon(at,5.75,SEA)
	if goal!="" and app.show_marker:
		var poi=app.by_id(goal)
		if not poi.is_empty():
			var v=(Vector2(poi.p.x,poi.p.z)-mid)*scale
			var q=cen+v.limit_length(rr-7)
			_beacon(q,7.3+sin(app.clock*3.)*.68,GOLD)
	var p=cen+(Journey.foot-mid)*scale
	if Journey.sailing:player_dir=Vector2(-sin(Journey.heading),-cos(Journey.heading))
	elif app.velocity.length()>.1:player_dir=app.velocity.normalized()
	else:player_dir=[Vector2.DOWN,Vector2.LEFT,Vector2.RIGHT,Vector2.UP][app.player.face]
	if (p-cen).length()>rr-5.:p=cen+(p-cen).limit_length(rr-5.)
	_pointer(p,player_dir,8.17)
	var badge=cen+Vector2(-56.,55.)
	draw_circle(badge,18.4,INK,true,-1.,true)
	_ring(badge,17.5,BRASS,1.6)
	_sun(badge,Journey.dusk,.93)
	if Journey.area!="town":
		var location=Journey.NAMES[Journey.area]
		if Journey.area=="hollow":
			var level=app.terrain.crossing_label(Journey.foot)
			if level!="":location+=" · "+level
		_text(location,cen.x,cen.y+106,18,PAPER,strong,1,5)

func _location():
	if app.location_t<=.0:return
	var a=smoothstep(.0,.74,app.location_t)
	_place_title(Journey.NAMES[Journey.area],app.plan.subtitle,a)
	if Journey.area in ["lake","chimes"] and app.lake_blend<.19:
		_text("按下右摇杆  远眺湖心岛" if app.pad else "V  远眺湖心岛",60,164,17,_op(PAPER,a),font,0,3)

func _quest():
	var pinned=Journey.waypoint!=""
	if not pinned and (Journey.story>=4 or Journey.area not in ["town","passage"]):return
	var msg=Journey.roadside() if pinned else Journey.quest_text()
	_quest_note(Journey.NAMES.get(Journey.waypoint,"第三声钟"),msg,pinned,1.)

func _markers():
	var target=Dialog.goal_id()
	for item in app.points:
		var goal=item.id==target
		if not goal and item.kind!="foe":continue
		if app.near.get("id","")==item.id:continue
		var world_p=item.p+Vector3.UP*(item.h+.42)
		if app.cam.is_position_behind(world_p):continue
		var p=app.weather.screen_point(world_p)
		if p.x<40 or p.x>1560 or p.y<37 or p.y>832 or radar_rect.grow(4).has_point(p):continue
		p.y-=4.1*sin(app.clock*3.)
		if goal:
			_beacon(p,12.2,GOLD);_diamond(p.x,p.y+20.,2.63,GOLD)
		else:_foe(p,11.2)

func _room():
	var house=app.town
	var shade=Color(.045,.022,.018,.69)
	var clear=Color(.045,.022,.018,0.)
	draw_polygon(PackedVector2Array([Vector2.ZERO,Vector2(435,0),Vector2(435,178),Vector2(0,178)]),PackedColorArray([shade,clear,clear,clear]))
	draw_polygon(PackedVector2Array([Vector2(1600,0),Vector2(1315,0),Vector2(1315,146),Vector2(1600,146)]),PackedColorArray([shade,clear,clear,clear]))
	_text("风铃渡",64,56,17,GOLD,strong,0,4)
	_text(("露娜家 · 二楼" if house.upstairs else "露娜家 · 一楼") if house.room_id=="home" else house.SITES[house.room_id][0],63,101,34,PAPER,title,0,4)
	_rule(65,117,283 if house.room_id=="home" else 233,117,BRASS)
	_text("银币  "+str(Journey.silver),1532,67,21,GOLD,strong,2,4)
	if not house.current.is_empty():
		var line=("A" if app.pad else "E")+"    "+house.current.title
		var w=strong.get_string_size(line,HORIZONTAL_ALIGNMENT_LEFT,-1,21).x+57
		_frame_hint(Rect2(800-w*.5,807,w,52),GOLD)
		_text(line,800,840,21,PAPER,strong,1)
	elif house.upstairs or (house.local_foot.y>3.05 and absf(house.local_foot.x)>2.05):
		_frame_hint(Rect2(687,801,226,39),BRASS)
		_text("右侧楼梯  ·  下楼" if house.upstairs else "▼   走到门口自动出屋",800,827,18,GOLD,font,1)

func _prompt(item):
	var p=app.weather.screen_point(item.p+Vector3.UP*(item.h+.42))
	var k=item.get("caption",Dialog.label(item.id,item.kind))
	var name=Dialog.name_of(item.id)
	if item.kind in ["npc","foe"]:k=name+"   ·   "+k
	var color=RED if item.kind=="foe" else GOLD
	var w=strong.get_string_size(k,HORIZONTAL_ALIGNMENT_LEFT,-1,18).x+72.
	p.x=clampf(p.x,w*.55+20.,1580.-w*.55)
	p.y=clampf(p.y,77.,702.)-2.1*sin(app.clock*3.)
	var r=Rect2(p.x-w*.5,p.y-43,w,44)
	_frame_hint(r,color)
	var x=r.position.x+12.
	_key("A" if app.pad else "E",x,p.y-14)
	_text(k,x+42.,p.y-14,18,PAPER,strong)
	_poly([p+Vector2(-6.,1.),p+Vector2(0.,8.),p+Vector2(6.,1.)],color)

func _frame_hint(r,col):
	draw_rect(r,Color(INK,.93))
	_rule(r.position.x,r.end.y,r.end.x,r.end.y,Color(col,.7),1.3)

func _help():
	var a=smoothstep(.0,.42,app.tips)
	var labels=[["WASD","移动"],["Shift","疾跑"],["E","交互"],["T","昼夜"],["M","区域"],["Tab","笔记"],["G","路线"],["F2","取景"],["F9","排练"],["Esc","菜单"]]
	if app.pad:labels=[["左摇杆","移动"],["X","疾跑"],["A","交互"],["Y","昼夜"],["Back","地图"],["L3","笔记"],["Start","菜单"]]
	var width=0.
	for item in labels:
		width+=maxf(30.,strong.get_string_size(item[0],HORIZONTAL_ALIGNMENT_LEFT,-1,16).x+16.)+font.get_string_size(item[1],HORIZONTAL_ALIGNMENT_LEFT,-1,18).x+46.
	var x=1560.-width
	_grad(Rect2(x-100,801,width+168.,67),_op(Color("0b1425ec"),a),1)
	_controls(x,835,labels,a)

func _toast():
	var a=smoothstep(.0,.39,app.notice_t)
	var msg=app.notice
	var w=strong.get_string_size(msg,HORIZONTAL_ALIGNMENT_LEFT,-1,20).x+66.
	var y=91.-(1.-a)*10.
	_grad(Rect2(800.-w*.5-66.,y-29,w+132.,51),_op(Color("0b1425ee"),a),1)
	Moon.star(self,Vector2(800.-w*.5+14.,y-6),6.,_op(GOLD,a))
	_text(msg,800,y,20,_op(PAPER,a),strong,1,2)

func _typeset(t,sz,max_width):
	if last_line==t and last_font==sz:return last_layout
	var rows=[]
	var text=""
	var start=0
	for i in t.length():
		var ch=t.substr(i,1)
		var force=ch=="\n"
		var too_long=font.get_string_size(text+ch,HORIZONTAL_ALIGNMENT_LEFT,-1,sz).x>max_width
		if force or (too_long and not ch in "，。？！；：」』）”"):
			rows.append([start,text])
			start=i+1 if force else i
			text=""
			if force:continue
		text+=ch
	rows.append([start,text])
	last_line=t;last_font=sz;last_layout=rows
	return rows

func _dialogue():
	var d=app.dialogue
	var rows=_typeset(app.line(),25,1100.)
	var y=746.-maxi(0,rows.size()-1)*39.
	var top=y-93.
	_grad(Rect2(0,top-119.,1600,1019.-top),Color("070c1cdb"),5)
	Moon.wash(self,Rect2(0,top-18,1600,918-top),Color("10182bd1"),Color("0a1120f7"),false)
	Moon.star(self,Vector2(192,y-59),8.,GOLD)
	_text(d.title,217,y-50.,26,GOLD,title)
	var end_x=240.+title.get_string_size(d.title,HORIZONTAL_ALIGNMENT_LEFT,-1,26).x
	Moon.wash(self,Rect2(end_x,y-59.,maxf(1.,1385-end_x),1.),Color(GOLD,.55),Color(GOLD,.03))
	for i in rows.size():
		var row=rows[i]
		var end=clampi(int(app.letters)-row[0],0,row[1].length())
		if end>0:_text(row[1].substr(0,end),217,y+6.+39.*i,25,PAPER)
	if d.lines.size()>1:
		for i in d.lines.size():
			var x=220.+i*18.
			if i==app.page:Moon.star(self,Vector2(x,828.),6.,GOLD)
			else:draw_circle(Vector2(x,828),2.35,_op(DIM,.65),true,-1.,true)
	if app.choice_mode:
		var count=d.options.size()
		var h=minf(54.,(top-83.)/maxi(1,count))
		var width=346.
		for opt in d.options:width=maxf(width,strong.get_string_size(opt[0],HORIZONTAL_ALIGNMENT_LEFT,-1,21).x+98.)
		width=minf(width,875.)
		var box=Rect2(1460.-width,top-63.-count*h,width,count*h+24.)
		_frame(box,.97)
		for i in count:_row(Rect2(box.position.x+23.,box.position.y+12.+i*h,width-38.,h-2.),d.options[i][0],i,21)
		_controls(1152,829,[["A" if app.pad else "E","确认"],["B" if app.pad else "Esc","返回"]])
	elif app.letters>=app.line().length():
		_controls(1275,829,[["A" if app.pad else "E","继续"]])
		var p=Vector2(1394.,828.+sin(app.clock*4.)*2.)
		_path([p+Vector2(-6,-3),p+Vector2(0,3),p+Vector2(6,-3)],GOLD,2.)

func _row(r,caption,i,sz,value=""):
	var active=touch(r,i)
	var x=r.position.x
	var y=r.get_center().y
	var X=r.end.x
	var pause_menu=app.state=="pause"
	if active:
		Moon.strip(self,r)
		Moon.star(self,Vector2(x-11.,y),5.6,GOLD)
	var left=x+23.
	if pause_menu:
		var names=["walk","map","sword","settings","book","restart","exit"]
		Moon.icon(self,names[i],Vector2(x+32,y),14.5,GOLD if active else DIM)
		left=x+65.
		if active:_text("›",X-27,y+7,24,GOLD,font,2)
	if app.state=="talk":left=x+25.
	var face=strong if active else font
	var room=X-left-16.-(strong.get_string_size(value,HORIZONTAL_ALIGNMENT_LEFT,-1,sz).x+59. if value!="" else 0.)
	var size_px=mini(sz,floori(sz*room/maxf(1.,face.get_string_size(caption,HORIZONTAL_ALIGNMENT_LEFT,-1,sz).x)))
	_text(caption,left,y+size_px*.342,size_px,GOLD if active else PAPER,face)
	if value!="":
		_text(value,X-32.,y+.34*sz,sz-2,GOLD if active else SEA,strong,2)
		if active and app.state in ["settings","audio"]:_text("›",X-13.,y+7.,25,GOLD,font,1)

func _time():
	var seconds=int(Journey.seconds)
	return "%02d:%02d:%02d"%[seconds/3600,(seconds/60)%60,seconds%60]
func _pause():
	Moon.curtain(self,421.)
	_heading("旅程",83.,157.)
	_rule(82,202,392,202,Moon.LINE)
	for i in app.MENU.size():
		_row(Rect2(65.,235.+i*65.+(17. if i>=3 else 0.),349,55),app.MENU[i],i,23)
	_rule(82,731,392,731,Moon.LINE)
	_controls(84,786,[["A" if app.pad else "E","确认"],["B" if app.pad else "Esc","返回"]])

func setting_row(i):
	if app.state=="audio":return Rect2(74.,211.+i*90.,484.,72.)
	return Rect2(74.,191.+i*73.,484.,64.)

func _settings():
	var audio=app.state=="audio"
	Moon.curtain(self,580.)
	_heading("声音设置" if audio else "设置",83,100)
	_text("旅程   /   设置" if audio else "旅程",85,154,18,DIM)
	_rule(84,173,542,173,Moon.LINE)
	var idx=[0.,.64,1.,1.22].find(Journey.lens)
	var mode=DisplayServer.window_get_mode()
	var options=app.AUDIO_OPTIONS if audio else app.OPTIONS
	var states=["关闭" if Journey.lite else "开启",HOUR[idx if idx>=0 else 2],"进入","全屏" if mode in [DisplayServer.WINDOW_MODE_FULLSCREEN,DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN] else "窗口","",str(Journey.WARP_STOPS.size())+" 个地点",""]
	if audio:states=["关闭" if Journey.quiet else "开启","","","",""]
	for i in options.size():
		var row=setting_row(i)
		_row(row,options[i],i,22,states[i])
		if app.is_slider(i):
			var y=row.get_center().y
			var value=app.music.levels[i-1] if audio else Journey.pitch_step
			var limit=20 if i==4 else 10
			var label="%.1f°" % app.walk_pitch() if i==4 else "%d%%" % (value*10)
			var tint=GOLD if app.selection==i else SEA
			_text("‹",344,y+4,28,DIM if value==0 else tint,font,1)
			_text(label,430,y+4,20,PAPER,strong,1)
			_text("›",516,y+4,28,DIM if value==limit else tint,font,1)
			_rule(344,y+18,516,y+18,Color("46526b"),3.)
			var x=344.+172.*value/limit
			if value>0:_rule(344,y+18,x,y+18,tint,3.)
			draw_circle(Vector2(x,y+18),5.,tint,true,-1.,true)
	_rule(84,719,542,719,Moon.LINE)
	var caption=["关闭实时倒影可减轻显卡负担。","调整镜头焦点前后的虚化程度。","分别调节音乐、音效和环境音。","也可以按 F11 切换显示模式。","%d° 至 %.1f°    ·    确认恢复默认俯角" % [app.plan.get("min_pitch",12),app.plan.camera[1]],"可传送至所有地区，包括未到访的地点。","返回旅程菜单。"]
	if audio:
		caption=["关闭总开关会保留各项音量。","探索和战斗配乐    ·    确认恢复 50%","脚步、木门、菜单和战斗    ·    确认恢复 70%","风声、水流等环境声    ·    确认恢复 70%","返回设置。"]
		_text("总开关已关闭" if Journey.quiet else "探索与战斗共用音量设置",85,687,18,GOLD if Journey.quiet else DIM)
	_text(caption[clampi(app.selection,0,caption.size()-1)],85,767,18,PALE)
	_controls(85,841,[["左右" if app.pad else "← →","调整"],["A" if app.pad else "E","确认"],["B" if app.pad else "Esc","返回"]])

func _warp():
	draw_rect(Rect2(0,0,1600,900),Color("080d1c9f"))
	_frame(Rect2(313,64,974,772),.975)
	Moon.sky(self,Rect2(323,68,950,140))
	_heading("快捷传送",373,145)
	_text("传送会自动保存。独立游览保留出发位置，剧情和行囊保持不变。",375,196,19,PALE)
	_rule(373,219,1227,219,Moon.LINE)
	_rule(800,248,800,648,Moon.LINE)
	var rows=ceili(Journey.WARP_STOPS.size()*.5)
	var height=minf(52.,416./rows)
	for i in Journey.WARP_STOPS.size():
		var key=Journey.WARP_STOPS[i]
		var label="双溪镇" if key==Journey.VISIT_ID else Journey.NAMES[key]
		if key=="lake":label="镜湖乡 · 南半岛"
		if key=="chimes":label="镜湖乡 · 北半岛"
		_row(Rect2(361+461*floori(float(i)/rows),241+height*(i%rows),417,height-4.),label,i,22,"当前" if key==app.get_meta("warp_zone",Journey.area) else ("独立游览" if key==Journey.VISIT_ID else ""))
	_rule(373,675,1227,675,Moon.LINE)
	_row(Rect2(360,699,274,52),"返回设置",Journey.WARP_STOPS.size(),21)
	_controls(843,726,[["方向键","选择"],["A" if app.pad else "E","传送"],["B" if app.pad else "Esc","返回"]])
	if app.selection>=0 and app.selection<Journey.WARP_STOPS.size():
		var target=Journey.WARP_STOPS[app.selection]
		var note="双溪镇  ·  独立游览，保留原地的旅程进度" if target==Journey.VISIT_ID else Journey.surveys[target].get("subtitle","")
		_text(note,380,790,19,SEA)

func _chart_at(x,z,zone):
	var centered=Vector2(x,z)-_origin(zone)
	return CHART.get_center()+centered*CHART.size/_extent(zone)
func _map_label(caption,p):
	var w=strong.get_string_size(caption,HORIZONTAL_ALIGNMENT_LEFT,-1,18).x
	var x=clampf(p.x,CHART.position.x+w*.5+12.,CHART.end.x-w*.5-12.)
	var y=clampf(p.y,CHART.position.y+17,CHART.end.y-17)
	draw_rect(Rect2(x-w*.5-9.,y-15.,w+18.,30.),Color("0b1524d6"))
	_text(caption,x,y+6,18,PAPER,strong,1)

func _objective(zone):
	if zone==Journey.area:return Dialog.goal_id()
	if Journey.story==4 or zone not in ["town","passage"]:return ""
	if zone=="passage":return "pilgrim" if Journey.story==2 else ("west" if Journey.story==3 else "wolf")
	return "nico" if Journey.story==3 else ("linn" if Journey.story==0 else "east")
func _atlas():
	var zone=app.map_stage
	var plan=plans[zone]
	_atlas_heading()
	_frame(CHART.grow(9),1.)
	var below=_valley_mix(zone)
	if below<1.:draw_texture_rect(_load_chart(zone),CHART,false)
	if below>0.:draw_texture_rect(_load_chart("hollow_lower"),CHART,false,Color(1.,1.,1.,below))
	_grad(Rect2(64.,132.,1008.,61.),Color("07121665"),4)
	_grad(Rect2(64.,734.,1008.,60.),Color("0712167e"),5)
	var compass=Vector2(105.,177.)
	draw_circle(compass,25,Color("102226bc"),true,-1.,true)
	_ring(compass,22,BRASS,1.25)
	_pointer(compass,Vector2.UP,12.4)
	_text("N",compass.x,compass.y-24,15,PAPER,numerals,1,3)
	var at=Vector2.INF
	var goal=_objective(zone)
	for item in plan.marks:
		var p=_chart_at(item[2],item[3],zone)
		if item[0]==goal:at=p
		if item[0] not in ["bear","training"]:
			_diamond(p.x,p.y,6.,Color("1c2a29"))
			_diamond(p.x,p.y,4.5,PAPER,true)
		if item[0] in DEST.get(zone,{}):
			var off=DEST[zone][item[0]]
			_map_label(item[1],p+off)
		elif item[0] in plan.get("offsets",{}):
			var n=plan.offsets[item[0]]
			_map_label(item[1],p+Vector2(n[0],n[1]))
	for e in plan.events:
		var p=_chart_at(e[2],e[4],zone)
		if e[0]==goal:at=p
		if e[1]=="chest":_chest(p,8.,Journey.opened.has(e[0]))
		elif e[1]=="exit":_beacon(p,10.,PAPER)
		elif e[1]=="quay":_beacon(p,8.,SEA)
	for row in plan.npcs:
		var p=_chart_at(row[2],row[3],zone)
		if row[0]==goal:at=p
		if row[0]!=goal:
			draw_circle(p,5.1,Color("112e30"))
			draw_circle(p,3.48,Color("cdf5dc"))
	for row in plan.get("foes",[]):
		if Journey.beaten.has(row[0]):continue
		var p=_chart_at(row[2],row[4],zone)
		if row[0]==goal:at=p
		_foe(p,11.)
	if at!=Vector2.INF:
		_ring(at,17.+sin(app.clock*3.5)*2.,_op(GOLD,.7),1.55)
		_beacon(at,11.8,GOLD)
	if zone==Journey.area:
		var p=_chart_at(Journey.foot.x,Journey.foot.y,zone)
		_ring(p,15.,Color("a9f9eba8"),1.19)
		_pointer(p,player_dir,10.24)
	var x=1134.
	for i in 2:
		var r=Rect2(x+i*196.,126.,191.,54.)
		var dest=MAPKEY[posmod(MAPKEY.find(zone)+(1 if i else -1),MAPKEY.size())]
		touch(r,10+i)
		draw_rect(r,Color("263651") if r.has_point(get_local_mouse_position()) else Color("202e44"))
		var title_text=("‹  "+Journey.NAMES[dest]) if not i else (Journey.NAMES[dest]+"  ›")
		_text(title_text,r.get_center().x,160,19,PALE if dest!=Journey.area else GOLD,strong,1)
	_text(Journey.NAMES[zone],x+7,252,34,PAPER,title)
	_text("当前区域" if zone==Journey.area else ("已到访" if Journey.discoveries.has(zone) else "未到访"),1512,249,16,DIM,font,2)
	_rule(x+9,277,1515,277,Moon.LINE)
	_bell(Vector2(x+21,326),1.14,GOLD)
	_text(plan.subtitle,x+49,335,21,GOLD,strong)
	var msg=Journey.NOTES.get(zone,"从东门到古道，渡船可去芦湾" if zone=="town" else "桥下通往幽邃地窟，山口通往风犁丘陵")
	_text(msg,x+9,381,18,PAPER)
	var gathered=0;var total=0
	for e in plan.events:
		if e[1]=="chest":
			total+=1
			if Journey.opened.has(e[0]):gathered+=1
	if zone=="hollow":
		_text("南侧出口",x+9,440,18,DIM)
		_text("望雁古道 · 桥下",1510,440,19,PAPER,strong,2)
	else:
		_text("已开启的宝箱",x+9,440,18,DIM)
		_text(str(gathered)+"  /  "+str(total),1510,442,24,PAPER,numerals,2)
	_rule(x+9,475,1515,475,_op(BRASS,.71))
	var labels=["你所在的位置","路线指引" if Journey.waypoint!="" else "委托目的地","当地居民","宝箱","野外遭遇","区域出口"]
	for i in 6:
		if zone=="hollow" and i not in [0,5]:continue
		var p=Vector2(x+22.+i%2*211.,530.+floori(i*.5)*67.)
		if zone=="hollow":p.y=530.
		match i:
			0:_pointer(p,Vector2(.46,-.78),9.8)
			1:_beacon(p,9.4,GOLD)
			2:draw_circle(p,4.3,Color("cdf5dc"))
			3:_chest(p,8.,false)
			4:_foe(p,10.)
			5:_beacon(p,9.,PAPER)
		_text(labels[i],p.x+23,p.y+7,18,PALE)
	if zone=="hollow":
		_diamond(x+22,597,5.,PAPER,true)
		_text("洞内地标",x+45,604,18,PALE)
		if below>.5:
			for y in [594.,600.]:draw_dashed_line(Vector2(x+221,y),Vector2(x+245,y),GOLD,1.7,4.)
		else:
			_rule(x+221,597,x+245,597,Color("f3d495"),10.)
			_rule(x+221,594,x+245,594,Color("8f693e"),1.4)
			_rule(x+221,600,x+245,600,Color("8f693e"),1.4)
		_text("上层岩桥",x+256,604,18,PALE)
		var level=app.terrain.crossing_label(Journey.foot) if Journey.area=="hollow" else ""
		if level!="":
			_text("当前在"+level+"，交叉处不能直接换层。",x+9,673,18,GOLD)
		elif below>.5:
			_text("沿青灰色谷道走，金色虚线标出上方岩桥。",x+9,673,18,DIM)
		else:
			_text("浅金色为高处，青灰色为谷底。",x+9,673,18,DIM)
	_rule(x+9,711,1515,711,Moon.LINE)
	var exit_btn=Rect2(1360,742,163,57)
	touch(exit_btn,12)
	_text("B  返回" if app.pad else "Esc  返回",1513,775,19,GOLD,strong,2)
	_text("左右  切换区域       Y  西陆路线" if app.pad else "← →  切换区域       G  西陆路线       0  当前区域",69,852,18,PALE)
	if zone=="port":
		_beacon(Vector2(x+22,748),8.5,SEA)
		_text("蓝旗码头",x+45,755,18,SEA)
	_text("区域 "+str(MAPKEY.find(zone)+1)+"  /  "+str(MAPKEY.size()),1075,853,17,DIM,font,2)

func _bag():
	book.draw(self)

func _photo():
	if app.photo_instructions<=.0:return
	var a=smoothstep(.0,.6,app.photo_instructions)
	_grad(Rect2(0,755,1600,145),_op(Color("07121ada"),a),5)
	_text("WASD  平移      Q / E  环绕      滚轮  推拉      PgUp / PgDn  俯仰      R  复位",800,823,18,_op(PAPER,a),font,1,3)
	_text("空格  保存画面       H  隐藏提示       F2  返回",800,860,18,_op(GOLD,a),strong,1,3)
func _ending():
	var a=smoothstep(.0,1.,app.story_t)*(1.-smoothstep(5.67,6.75,app.story_t))
	draw_rect(Rect2(0,0,1600,68.*a),Color("080e11"))
	draw_rect(Rect2(0,900.-68.*a,1600,68.*a),Color("080e11"))
	_grad(Rect2(0,628,1600,208),_op(Color("050c10c3"),a),5)
	_text("第 三 声 钟",800,734,41,_op(GOLD,a),title,1,4)
	_text("最后一声回响，越过了白榆河谷。",800,790,21,_op(PAPER,a),font,1,3)

func _heading(label,x,y):
	Moon.seal(self,Vector2(x+21.,y-13.),23.,GOLD)
	_text(label,x+64,y,38,PAPER,title)

func _controls(x,y,items,a=1.):
	for item in items:
		var w=Moon.key(self,strong,item[0],Vector2(x,y),a)
		_text(item[1],x+w+11,y+6,18,_op(PALE,a))
		x+=w+font.get_string_size(item[1],HORIZONTAL_ALIGNMENT_LEFT,-1,18).x+46.

func _place_title(label,subtitle,a):
	var w=title.get_string_size(label,HORIZONTAL_ALIGNMENT_LEFT,-1,36).x
	_grad(Rect2(0,26,w+262,125),_op(Color("0a1225c1"),a))
	Moon.seal(self,Vector2(75,85),20.,_op(GOLD,a))
	_text(label,115,87,36,_op(PAPER,a),title,0,3)
	if subtitle!="":_text(subtitle,117,122,17,_op(PALE,a),font,0,3)

func _quest_note(heading,msg,pinned,a):
	var width=font.get_string_size(msg,HORIZONTAL_ALIGNMENT_LEFT,-1,20).x
	_grad(Rect2(0,770,width+217.,112),_op(Color("0b1325dd"),a))
	Moon.icon(self,"pin" if pinned else "bell",Vector2(64,808),13.5,_op(GOLD,a))
	_text(heading,90,815,21,_op(GOLD,a),strong,0,2)
	_text(msg,52,854,20,_op(PAPER,a),font,0,2)

func _atlas_heading():
	draw_rect(Rect2(0,0,1600,900),Color("0d1425fc"))
	Moon.wash(self,Rect2(0,0,1600,360),Color("21304bc7"),Color("21304b00"),false)
	Moon.sky(self,Rect2(60,4,928,98))
	_heading("西陆行记",64,78)
	app.desk.tabs(self)

