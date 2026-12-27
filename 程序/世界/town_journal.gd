extends "res://程序/世界/travel_ui.gd"
## Windbell Crossing only. Keep the street visible behind captions and menus.
## Only the town-specific timing and room prompts live here.
var target_copy=""
var reveal=0.
var arrival=0.
var room_key=""
var room_age=0.
var was_guided=false
var help_requested=false
var haze:GradientTexture2D

func _ready():
	super()
	radar_rect=Rect2(1440,27,132,132)
	haze=GradientTexture2D.new()
	haze.width=256;haze.height=64
	haze.fill=GradientTexture2D.FILL_RADIAL
	haze.fill_from=Vector2(.5,.5);haze.fill_to=Vector2(1.,.5)
	haze.gradient=Gradient.new()
	haze.gradient.colors=PackedColorArray([Color("0c1425ed"),Color("0c142500")])

func _mist(x,y,w,h,a):
	draw_texture_rect(haze,Rect2(x-w*.5,y-h*.5,w,h),false,Color(1,1,1,a))

func _process(dt):
	if app==null or app.state!="walk":return
	if app.town and app.town.interior:
		var key=str(app.town.room_id)+str(app.town.upstairs)
		if room_key!=key:room_age=0.;room_key=key
		room_age+=dt
		return
	room_key=""
	if app.location_t<=.25 and app.notice_t<=0. and not help_requested and app.show_marker:
		reveal+=dt

func _room():
	var house=app.town
	var a=smoothstep(.0,.65,room_age)*smoothstep(.0,.85,3.6-room_age)
	if a>0.:
		var room=("露娜家 · 二楼" if house.upstairs else "露娜家 · 一楼") if house.room_id=="home" else house.SITES[house.room_id][0]
		_place_title(room,"风铃渡",a)
	var line=""
	if not house.current.is_empty():line=("A" if app.pad else "E")+"    "+house.current.title
	elif house.upstairs:line="右侧楼梯  ·  下楼"
	elif house.local_foot.y>3.05 and absf(house.local_foot.x)>2.05:line="走到门口自动出屋"
	if line!="":
		var w=font.get_string_size(line,HORIZONTAL_ALIGNMENT_LEFT,-1,20).x+56.
		_frame_hint(Rect2(800.-w*.5,802,w,49),GOLD)
		_text(line,800,833,20,PAPER,font,1)

func _draw():
	if app and app.state=="walk":
		if not app.show_marker:was_guided=false
		if app.tips<=0.:help_requested=false
	super()

func _radar():
	draw_set_transform(radar_rect.get_center()*.28,0.,Vector2(.72,.72))
	super()
	draw_set_transform(Vector2.ZERO)

func _location():
	if app.location_t<=0. or app.notice_t>0.:return
	if arrival==0.:arrival=app.location_t
	var age=arrival-app.location_t
	var a=smoothstep(.12,.94,age)*smoothstep(0.,.9,minf(3.35,arrival)-age)
	if a<=0.:return
	_place_title(Journey.NAMES[Journey.area],app.plan.subtitle,a)

func _quest():
	var pinned=Journey.waypoint!=""
	if not pinned and Journey.story>=4:return
	var msg=Journey.roadside() if pinned else Journey.quest_text()
	if not pinned and Journey.story==2:msg="从东门返回古道，调查石拱门"
	var heading=Journey.NAMES.get(Journey.waypoint,"第三声钟")
	if not was_guided or target_copy!=heading+msg:
		target_copy=heading+msg;reveal=0.;was_guided=true
	if app.location_t>.25 or app.notice_t>0. or help_requested:return
	if reveal>5.6:return
	var a=smoothstep(.0,.7,reveal)*smoothstep(.0,1.1,5.6-reveal)
	if a<=0.:return
	_quest_note(heading,msg,pinned,a)

func _help():
	if help_requested:super()
	elif app.tips<3.8 and app.tips>0.:
		var a=smoothstep(0.,.7,app.tips)*smoothstep(0.,.7,3.8-app.tips)
		_mist(1440,824,365,86,a*.8)
		_text("Start  旅程" if app.pad else "H  操作提示",1535,831,17,_op(PAPER,a),font,2,2)
