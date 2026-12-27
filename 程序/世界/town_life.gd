extends "res://程序/世界/house_art.gd"
const DeepRoom=preload("res://程序/世界/deep_room.gd")
const Workshop=preload("res://程序/世界/workshop_room.gd")
const CUTAWAYS=["bakery","school"]
const MODULAR=["home","school","herbal","bakery","smith","mill","inn"]
const Academy=preload("res://程序/世界/academy_room.gd")
const LunaHouse=preload("res://程序/世界/luna_house.gd")
var cutaway
var upstairs=false
var pending_art=[]
var stair_origin=Vector3.ZERO
var stair_stride=Vector2.ZERO
const FloorPlan=preload("res://程序/世界/footpaths.gd")
const Figure=preload("res://程序/世界/walker.gd")
# Exterior anchors are building centres from town.py, including the westernmost house.
# name, x,z, ground, half depth, yaw, livery, map label offset
const SITES={
	"home":["露娜家",-23.48,-10.86,1.69,2.18,-.05292,"386b78",20,-23],
	"school":["魔法学舍",-30.55,-.81,0.,2.505,0.,"334f81",-7,-25],
	"herbal":["药草铺",-20.85,-.415,0.,2.11,0.,"317050",2,-27],
	"smith":["武器修理铺",18.68,-11.71,1.69,2.565,-.133,"954130",0,-27],
	"bakery":["面包房",-13.327,-11.148,1.69,2.25,deg_to_rad(2.8),"a85928",-16,-21],
	"mill":["水磨坊",10.66,-2.981,0.,2.56,-.153,"74613a",0,-27],
	"inn":["琥珀旅店",-10.02,-2.477,0.,2.73,.117,"8c4234",0,-26]
}
const OPEN_ANGLE=PI/4.0
const SHELLS={"home":"FarRoof_00","school":"Watercourse","herbal":"Orchard","smith":"Menders","bakery":"Bakery","mill":"Millhouse","inn":"AmberInn"}
const SHOP={
	"herbal":["药师","ceramist","配一只随身药囊，出门遇敌时就多一份急救包。和果市图林那儿合计最多带三只。","药囊",24,"buy"],
	"inn":["旅店掌柜","keeper","楼上的铺盖刚晒过。歇到%s，下一场野外战斗全队初始同步值增加 15。","歇息",12,"rest"],
	"smith":["修械匠","guard","这柄短剑用的是旧猎叉的好钢。装上后，野外战斗中全队的武力增加 2。","雁纹短剑",28,"blade"],
	"bakery":["面包师","weaver","刚出炉的麦饼，面粉是水车那边送来的。带在路上，下一场野外战斗多一份急救包。","温麦饼",6,"bread"],
	"fruit":["秋果摊","trader","红苹果刚从西坡运来。路上吃一颗，下一场野外战斗全队初始同步值增加 5。","秋苹果",4,"apple"]
}
var app
var doors={}
var interior
var room_id=""
var floorplan
var floor_surface="wood"
var spots=[]
var local_foot=Vector2.ZERO
var current={}
var phase=""
var elapsed=0.
var selected=""
var window_leaf
var window_open=false
var street_actors=[]
var last_night=-1.
var return_point=Vector2.ZERO
var street_objects={}
var passer
var window_time=0.
var granny

func setup(world):
	app=world
	app.music.sounds["oak_open"]=preload("res://声音/交互音效/木门/open.res")
	app.music.sounds["oak_exit"]=preload("res://声音/交互音效/木门/exit.res")
	ink_font=app.hud.strong
	for item in app.points.duplicate():
		if item.id=="inn":app.points.erase(item)
	for id in SITES:
		var row=SITES[id]
		var door=frame(row[1],row[3],row[2],row[5])
		door.name=id+"_front"
		base=door
		var front=frame(0,0,row[4]+.213)
		base=front
		var threshold=front.to_global(Vector3(0,0,.46))
		doors[id]={"open":false,"entry":threshold,"pivot":front,"leaf":bind_leaf(id,row[5])}
		app.points.append({"id":id,"kind":"door","p":threshold,"radius":1.36,"h":5.95 if id=="school" else 3.54,"caption":"进屋  ·  "+row[0]})
		frontage(id,row[6])
		base=self
	street()
	tone(1. if Journey.dusk else 0.)
	# 先绑定室外材质，避免从室内存档恢复时把家具纳入试点。
	if not (Journey.no_disk and "--bake-town-palette" in OS.get_cmdline_user_args()):
		app.town_palette=preload("res://程序/世界/town_palette.gd").new()
		app.town_palette.mount(app)
	if SITES.has(Journey.town_room) or Journey.town_room=="loft":
		selected="home" if Journey.town_room=="loft" else Journey.town_room
		enter(true)

# The original painted arch, ironwork and timber share one surface. Only this
# instance of the cottage door receives the inward swing, never the stone jamb.
func bind_leaf(id,yaw):
	var house=app.scenery.get_node("Houses/Houses_"+SHELLS[id])
	for i in house.mesh.get_surface_count():
		var original=house.mesh.surface_get_material(i)
		if original.resource_name!="door" and not original.resource_path.ends_with("/door.tres"):continue
		var leaf=house.get_active_material(i).duplicate()
		leaf.set_shader_parameter("door_axis",Vector2(cos(yaw),-sin(yaw)))
		leaf.set_shader_parameter("leaf_angle",0.)
		house.set_surface_override_material(i,leaf)
		return leaf
	push_error("Missing oak door on "+id)
	return null

# Outdoor fittings share the same travel projection as their parent buildings.
func material(c,tex="",glow=0.):
	var key=str([c,tex,glow])
	if cache.has(key):return cache[key]
	var m=ShaderMaterial.new()
	m.shader=preload("res://特效/环境特效/street_prop.gdshader") if tex!="maple" else preload("res://特效/环境特效/street_leaf.gdshader")
	m.set_shader_parameter("tint",Color(c))
	if tex!="":m.set_shader_parameter("surface",load(preload("res://程序/系统/资源路径.gd").surface(tex+".png")))
	if tex in ["wall","lime","oak","barnwood","woven","sackcloth"]:
		m.set_shader_parameter("tile_scale",{"lime":.47,"wall":.47,"woven":3.4,"sackcloth":1.41}.get(tex,.72))
	if glow>0.:m.set_shader_parameter("glow",glow)
	else:fittings.append(m)
	cache[key]=m
	return m

# Rasterize the fixed inscription once so its quad also uses the street projection.
func label3(s,x,y,z,size,color):
	var panel=SubViewport.new()
	panel.size=Vector2i(ceili(ink_font.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,52).x)+20,96)
	panel.transparent_bg=true
	panel.disable_3d=true
	panel.render_target_update_mode=SubViewport.UPDATE_ONCE
	add_child(panel)
	var text=Label.new()
	text.text=s
	text.add_theme_font_override("font",ink_font)
	text.add_theme_font_size_override("font_size",52)
	text.add_theme_color_override("font_color",Color(color))
	text.add_theme_color_override("font_outline_color",Color("251816"))
	text.add_theme_constant_override("outline_size",5)
	text.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	text.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
	text.size=Vector2(panel.size)
	panel.add_child(text)
	var sign=MeshInstance3D.new()
	sign.mesh=QuadMesh.new()
	sign.mesh.size=Vector2(panel.size)*size/52.
	sign.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	sign.material_override=ShaderMaterial.new()
	sign.material_override.shader=preload("res://特效/交互特效/street_lettering.gdshader")
	sign.material_override.set_shader_parameter("lettering",panel.get_texture())
	sign.position=Vector3(x,y,z)
	base.add_child(sign)
	return sign

func frontage(id,c):
	wall_lamp(.988,2.057,.271)
	lamps.append(light(.874,1.867,.876,"ffb55f",.026,2.78))
	box(.991,2.611,.131,.12,.11,.592,"865537","oak")
	if id=="home":
		broom(-1.267,.09,.211,.751)
		broom(-1.62,.043,.199,1.427)
		box(-1.44,.562,.115,.684,.058,.084,GOLD)
		box(1.918,1.19,.251,1.462,.132,.557,"cb9665","oak")
		for i in 3:
			var x=1.51+i*.41
			drum(x,1.386,.286,.147,.259,"b35e34",1.13)
			for k in 5:
				var u=x+(k-2)*.042
				rod(Vector3(u,1.51,.31),Vector3(u+(k-2)*.051,1.79+rng.randf()*.253,.305),.036,["7da743","446c33"][k%2])
		hoop(0,2.811,.216,.318,.066,"547443").rotation.x=PI*.5
		for i in 8:
			var a=i*TAU/8.
			orb(.29*cos(a),2.811+.29*sin(a),.261,.101,.1,.085,"df9c4a")
		return
	var width=2.47 if id in ["smith","school"] else 2.12
	var head=base
	var projection={"bakery":.785,"herbal":.785,"smith":.53,"inn":.53}.get(id,0.)
	base=frame(0,.437 if id=="smith" else 0.,projection)
	box(0,2.766,.267,width+.135,.65,.157,"633c26","oak")
	box(0,2.766,.365,width,.551,.084,c)
	for s in [-1,1]:box(0,2.766+s*.243,.416,width,.034,.036,GOLD)
	label3(SITES[id][0],0,2.761,.439,.35,"ffe4ab")
	base=head
	if id in ["bakery","herbal"]:
		for i in 11:
			var u=(i-5)*.271
			var color=c if i%2==0 else "ffe7b0"
			box(u,3.283,.476,.273,.078,1.082,color).rotation.x=.287
			box(u,3.027,.989,.27,.208,.051,color)
			orb(u,2.93,.992,.27,.188,.055,color)
	match id:
		"school":
			for s in [-1,1]:
				box(s*1.937,2.832,.341,.632,1.856,.065,c)
				box(s*1.937,2.012,.388,.635,.104,.068,GOLD)
				sigil(s*1.937,2.957,.401,.24,GOLD)
		"mill":
			for i in 3:sack(-1.52-i*.449,0,.293,.267)
			hoop(1.866,.84,.24,.57,.074,"7b512e").rotation.x=PI*.5
			sigil(1.866,.84,.271,.467,"8bd3c2")
		"smith":
			for s in [-1,1]:
				box(s*1.957,2.041,.249,.919,1.957,.132,c,"woven")
				sword(s*1.957,2.087,.375,1.54,s*.31)
			# Cover the old tankard inlay with a forged hammer on the original bracket.
			box(-3.016,2.79,.938,1.047,.597,.07,"553d32","oak")
			rod(Vector3(-3.219,2.568,.997),Vector3(-2.907,2.967,.997),.078,GOLD,"",.24)
			box(-2.901,2.941,.999,.398,.17,.07,"ffc765","",.32).rotation.z=-.643
			box(-1.881,.53,.316,1.277,.755,.531,"a77146","oak")
			box(-1.883,.943,.346,1.393,.174,.674,"60686a")
			rod(Vector3(-2.38,1.069,.359),Vector3(-1.652,1.104,.359),.103,WOOD)
			box(-2.339,1.139,.359,.282,.259,.376,"899490")
		"herbal":
			for s in [-1,1]:
				box(s*1.47,1.08,.252,1.016,.123,.489,WOOD,"oak")
				for i in 3:
					bottle(s*(1.169+i*.301),1.146,.274,["48886d","527798","aa5628"][i],.81)
					rod(Vector3(s*(1.18+i*.282),2.85,.4),Vector3(s*(1.18+i*.282),2.395,.4),.033,GOLD)
					orb(s*(1.18+i*.282),2.27,.418,.237,.485,.275,"799342")
				pot(s*1.524,.032,.323,.319)
		"bakery":
			for s in [-1,1]:
				box(s*1.923,.61,.314,1.527,.971,.472,"c7925e","oak")
				box(s*1.923,1.12,.332,1.63,.123,.665,GOLD,"oak")
				for k in 3:loaf(s*(1.398+k*.519),1.193,.414,.247)
		"inn":
			for i in 2:
				box(1.461,.248+i*.4,.225,.77,.394,.49,"a76737","oak")
				for s in [-1,1]:box(1.461+s*.23,.248+i*.4,.225,.064,.415,.504,GOLD)

func fixed(x,z,w,d,angle=0.):
	app.terrain._index_block(x,z,w*.5,d*.5,cos(angle),sin(angle))

func point(id,x,y,z,caption,r=1.45,h=1.43):
	app.points.append({"id":id,"kind":"town_prop","p":Vector3(x,y,z),"radius":r,"h":h,"caption":caption})

func street():
	# The low neighbour window faces the lane, beside the new home, away from the chest.
	base=frame(-20.48,1.69,-8.776)
	box(0,.454,0,1.736,.893,.381,"d5bf9d","wall")
	box(0,1.273,0,1.717,1.433,.243,"edc790","lime")
	box(0,1.374,.152,1.316,1.025,.095,"80553a","",.36)
	for s in [-1,1]:
		box(s*.723,1.269,.145,.143,1.592,.218,DARK,"oak")
		box(s*.284,1.397,.246,.061,1.032,.081,DARK)
	box(0,.853,.279,1.794,.135,.487,WOOD,"oak")
	box(0,2.09,0,2.017,.213,1.036,"b48064","tile").rotation.x=.18
	granny=Figure.new()
	base.add_child(granny)
	granny.build("neighbour","weaver","邻居婆婆",1.426)
	granny.position=Vector3(.245,.397,.44)
	granny.pose(Vector2.ZERO,0.,0.)
	granny.visible=false
	box(0,.49,.502,1.66,.856,.135,"cdba9a","wall")
	box(0,.925,.484,1.784,.137,.392,"d5a46c","oak")
	window_leaf=frame(-.663,1.393,.301)
	base=window_leaf
	box(.651,0,0,1.313,.981,.083,"96ae93","barnwood")
	for y in [-.323,.323]:box(.648,y,.069,1.301,.092,.087,WOOD)
	base=self
	fixed(-20.48,-8.576,1.79,.954)
	point("granny",-20.637,1.69,-8.015,"敲窗  ·  邻居婆婆",1.31)
	point("fruit",-7.726,0,2.494,"挑选秋果",1.31)
	for i in 3:
		apples(-7.767-i*.677,-.974,11.715,.331)
	fixed(-8.424,11.715,1.973,.653)
	# Flour delivery parks on the side of the square and leaves the arch open.
	cart("flour",-1.09,0,6.852,.115)
	cart("harvest",21.782,0,6.724,.08)
	cart("flat",12.772,0,1.737,.05)
	point("delivery",-1.37,0,6.034,"查看面粉车",1.289,1.054)
	point("seal",12.762,0,1.806,"查看车帮阵纹",1.421,1.126)
	base=frame(17.182,0,6.79)
	for s in [-1,1]:
		box(s*1.091,1.193,0,.129,2.413,.148,"c28459","oak")
		apples(s*.846,0,.106,.326)
	box(0,2.286,0,2.507,.157,.209,"b58955","oak")
	for i in 9:box((i-4)*.305,2.504,0,.308,.076,1.672,"ab4b29" if i%2==0 else IVORY).rotation.x=.145
	box(0,.302,.27,.817,.607,.628,"d4a976","basket")
	base=self
	fixed(17.182,6.926,2.38,.72)
	point("lookout",17.081,0,6.078,"登上果棚眺望",1.253)
	for i in 4:
		apples(22.951,0+i*.479,1.921,.463)
	fixed(22.951,1.921,.837,.852)
	# Beyond the transition line, the last rise disappears behind the return wall.
	for i in 9:
		box(25.12+i*.59,-.132+i*.118,3.854,.602,.31,3.54,"d6c4a5","wall")
		for s in [-1,1]:
			box(25.12+i*.59,.129+i*.118,3.854+s*1.774,.608,.424,.294,"a19377","wall")
	box(30.47,.459,4.83,1.89,1.032,5.34,"c2aa83","setts")
	box(30.41,1.056,2.926,.677,2.052,2.491,"9d997f","wall")
	box(30.41,2.13,2.926,.813,.183,2.597,"b89877","wall")
	for i in 4:
		box(30.218,.98+i*.079,5.598+i*.458,2.594,.17,.468,"bf9369","oak")
	for i in 6:
		var z=4.247+i*.687
		box(31.322,1.593,z,.131,1.592,.157,"845d37","oak")
		if i<5:box(31.322,2.095,z+.343,.139,.114,.693,"a57344","oak")
	for k in 3:
		var x=28.85+k*1.667
		var z=1.391-k*.307
		drum(x,1.856,z,.269,4.123,"99633d",.6,"bark")
		for i in 8:
			var a=TAU*i/8.
			var leaf=MeshInstance3D.new()
			leaf.mesh=QuadMesh.new()
			leaf.mesh.size=Vector2(2.679,2.497)
			leaf.position=Vector3(x+cos(a)*.937,3.377+sin(a*3.)*.67,z+sin(a)*.942)
			leaf.rotation.y=-1.337+.331*cos(a)
			var foliage=material(["c76e36","dda147","bd5232"][i%3],"maple")
			leaf.material_override=foliage
			add_child(leaf)
	passer=Figure.new()
	add_child(passer)
	passer.build("passer","burgher","山民",1.59,2)
	passer.rotation.y=-1.427
	passer.visible=false
	# Empty postbag hook under the eaves at the bend.
	box(20.91,2.071,1.338,.873,.412,.116,"aa6f45","oak")
	label3("驿 信",20.91,2.076,1.41,.216,IVORY)
	hoop(20.911,1.681,1.408,.135,.031,GOLD).rotation.x=PI*.5
	point("postbag",20.934,0,1.571,"查看邮袋钩",1.202)
	fixed(20.91,1.332,.826,.127)

func cart(id,x,y,z,ang):
	base=frame(x,y,z,ang)
	street_objects[id]=base
	box(0,.722,0,1.977,.157,1.017,"cc945d","oak")
	for s in [-1,1]:
		box(0,.922,s*.5,2.042,.313,.094,"c6905d","oak")
		box(1.141,.662,s*.364,1.677,.094,.091,"9e6a3d","oak")
		hoop(-.211,.444,s*.631,.419,.062,"764124").rotation.x=PI*.5
		for i in 4:box(-.211,.444,s*.621,.066,.801,.076,"ba8047").rotation.z=PI*i/4.
		drum(-.211,.444,s*.66,.106,.18,GOLD).rotation.x=PI*.5
		box(.716,.361,s*.386,.085,.721,.101,DARK)
	if id=="flat":
		sigil(.439,.959,.569,.131,"8dd2c2")
		for i in [-1,1]:box(i*.654,.665,.03,.099,.419,1.144,"503931")
	else:
		for i in 3:
			if id=="flour":sack(-.631+i*.63,.799,0,.314)
			else:apples(-.617+i*.6,.809,0,.326)
	base=self
	fixed(x,z,2.028,1.289,ang)
	fixed(x+1.453*cos(ang),z-1.453*sin(ang),1.011,.831,ang)

func tone(n):
	if is_equal_approx(n,last_night):return
	last_night=n
	for lamp in lamps:lamp.light_energy=lerpf(.042,1.71,n)
	for m in fittings:m.set_shader_parameter("glow",lerpf(.245,.084,n))

func outside_step(dt):
	tone(app.weather.night)
	granny.visible=window_leaf.rotation.y< -1.14
	window_leaf.rotation.y=move_toward(window_leaf.rotation.y,-1.94 if window_open else 0.,dt*3.94)
	if window_open and Journey.foot.distance_to(Vector2(-20.637,-8.015))>2.:window_open=false


func handle(id):
	if doors.has(id):
		selected=id
		start("opening")
		return true
	match id:
		"granny":
			window_open=true
			app._show_text("邻居婆婆","葱我替你浇。把脚搁在墙头，让我瞧瞧新纳的毡底……还有根线没揪干净呢。")
		"delivery":app._show_text("桥头的面粉车","车辕上搭着块干净的布，底下藏着两张刚烤好的麦饼。纸包上写着「给放学跑得最快的那个」。")
		"seal":app._show_text("磨坊前的平板车","指尖顺着车帮上的粉笔线绕了一周。防潮阵在最后一道扣带旁合拢，车底的皮带也收紧了。")
		"lookout":start("overlook")
		"postbag":app._show_text("山脚驿站","挂邮袋的铜钩还空着。从这里能看见最后几级石阶，再往上，枫树就遮住了来路。")
		"fruit":trade(id)
		_:return false
	if id!="lookout":app.music.effect("ui_confirm")
	app.velocity=Vector2.ZERO
	return true

func trade(id):
	var row=SHOP[id]
	var text=row[2]
	if id=="inn":text=text%("清晨" if Journey.dusk else "入夜")
	if id=="herbal" and Journey.herbs>=3:
		app._show_text(row[0],"药囊已经备齐了，出门前再检查一下搭扣吧。")
		return
	if Journey.carried.has(row[3]):
		app._show_text(row[0],"你已经带上了"+row[3]+"。"+text)
		return
	app._show_text(row[0],text+"　现有 "+str(Journey.silver)+" 银币。",[[row[3]+"　"+str(row[4])+" 银币",row[5]],["再看看","close"]])

func payment(op):
	for id in ["smith","bakery","fruit"]:
		var row=SHOP[id]
		if op!=row[5]:continue
		if Journey.carried.has(row[3]):
			app._end_talk()
			return true
		if Journey.silver<row[4]:
			app._show_text(row[0],"还差 "+str(row[4]-Journey.silver)+" 枚银币，下回再来吧。")
			return true
		Journey.silver-=row[4]
		Journey.carried[row[3]]=true
		app._end_talk()
		app.music.effect("loot")
		app.toast("已带上"+row[3])
		return true
	return false

func start(mode):
	if mode=="opening":pending_art=[]
	elif mode=="stairs":
		pending_art=[]
		stair_origin=interior.hero.position
		var landing=Vector2(5.25,-4.32) if upstairs else Vector2(5.25,.74)
		stair_stride=(landing-local_foot).limit_length(.68)
	phase=mode
	elapsed=0.
	app.state="door"
	app.velocity=Vector2.ZERO
	app.near={}
	app.tips=0.
	app.location_t=0.
	app.notice_t=0.
	if mode=="overlook":app.music.effect("ui_confirm")
	elif mode=="leaving":
		app.music.effect("oak_exit")
		if cutaway:
			Journey.foot=return_point
			app.player.position=app.terrain.location(return_point)
			app._camera(0.,true)
			cutaway.street_pose=app.cam.global_transform
			cutaway.street_zoom=app.weather.magnification
			app.player.position=doors[selected].entry+Vector3.UP*.19
			app.player.face=0
			app.player.pose(Vector2.ZERO,0.,0.)
			cutaway.compose(app,interior,1.,0.)
	elif mode=="opening":
		if not doors[selected].open:app.music.effect("oak_open")
		app.player.figure.visible=true
	app.player.pose(Vector2.ZERO,0.,0.)

func animate(dt):
	elapsed+=dt
	var t=elapsed
	if phase=="overlook":
		var blend=smoothstep(0.,.88,t)*(1.-smoothstep(3.36,4.335,t))
		app._camera(0.,true)
		var before=app.cam.global_transform
		app.cam.look_at_from_position(Vector3(23.61,14.91,11.83),Vector3(11.24,1.52,-3.65))
		app.weather.lens.set_shader_parameter("focus",lerpf(25.8,23.78,blend))
		app.cam.global_transform=before.interpolate_with(app.cam.global_transform,blend)
		app.weather.lens.set_shader_parameter("lane_depth",-1.)
		if t>=4.335:
			phase="";app.state="walk";app.input_lock=.12
		return
	var door=doors[selected]
	if phase=="opening":
		if door.open:t+=.535
		if door.leaf:door.leaf.set_shader_parameter("leaf_angle",OPEN_ANGLE*smoothstep(.04,.535,t))
		if selected not in CUTAWAYS:app.fade=smoothstep(.55,.85,t)
		if t>=(.535 if selected in CUTAWAYS else .89):
			enter(false)
			phase="arrive";elapsed=0.
	elif phase=="arrive":
		if cutaway:
			if t>=.78:
				interior.hero.position=floorplan.location(local_foot)
				interior.hero.pose(Vector2.ZERO,0.,0.)
				finish()
		else:
			app.fade=1.-smoothstep(.05,.47,t)
			if t>=.47:finish()
	elif phase=="stairs":
		var travel=smoothstep(0.,.34,t)
		var prev=smoothstep(0.,.34,t-dt)
		var rise=(-.14 if upstairs else .18)*smoothstep(.25,.95,travel)
		interior.hero.position=stair_origin+Vector3(stair_stride.x*travel,rise,stair_stride.y*travel)
		interior.hero.pose(stair_stride.normalized(),(travel-prev)*stair_stride.length(),dt)
		if prev<.36 and travel>=.36:app.music.step("wood",local_foot)
		app.fade=smoothstep(.045,.325,t)
		if t>=.35:
			interior.visible=false
			interior.queue_free()
			spots.clear()
			street_actors.clear()
			enter(false,not upstairs,true)
			phase="arrive";elapsed=0.
	elif phase=="leaving":
		if not cutaway:app.fade=smoothstep(0.,.345,t)
		if t>=(.68 if cutaway else .35):
			door.open=true
			if door.leaf:door.leaf.set_shader_parameter("leaf_angle",OPEN_ANGLE)
			leave()
			if selected in CUTAWAYS:app.player.position=door.entry+Vector3.UP*(.193 if selected=="bakery" else .19)
			phase="emerging";elapsed=0.
	elif phase=="emerging":
		var u=smoothstep(.0,.49,t)
		var origin=doors[selected].entry+Vector3.UP*(.193 if selected=="bakery" else .19)
		var dest=app.terrain.location(Journey.foot)
		app.player.position=origin.lerp(dest,u)
		app.player.pose(Vector2.DOWN,origin.distance_to(dest)*(u-smoothstep(.0,.49,t-dt))*.54,dt)
		if selected not in CUTAWAYS:app.fade=1.-smoothstep(0.,.37,t)
		if t>=(.65 if selected in CUTAWAYS else .76):finish()
	# Keep both views live while input is locked.
	if interior:
		interior.tick(dt,app)
		if cutaway:
			var progress=1.
			if phase=="arrive":progress=smoothstep(0.,.78,elapsed)
			elif phase=="leaving":progress=1.-smoothstep(0.,.68,elapsed)
			cutaway.compose(app,interior,progress,dt)
	else:
		var center=app.player.position+Vector3.UP*.835
		app.weather.step(dt,center,app.cam.position.distance_to(center))

func finish():
	app.state="walk"
	app.fade=0.
	phase=""
	app.input_lock=.196
	app.velocity=Vector2.ZERO
	Journey.save_now()

func spot(id,title,x,z,desc="",radius=1.36):
	spots.append({"id":id,"title":title,"pos":Vector2(x,z),"desc":desc,"radius":radius})

func person(id,style,title,x,z,h=1.62):
	var n=Figure.new()
	interior.add_child(n)
	n.build(id,style,title,h)
	n.position=Vector3(x,.024,z)
	n.pose(Vector2.ZERO,0.,0.)
	interior.solid(x,z,.46,.427)
	street_actors.append(n)

func enter(resume,loft=false,from_stairs=false):
	upstairs=selected=="home" and (loft or (resume and Journey.town_room=="loft"))
	room_id=selected
	var entry=doors[selected].pivot.to_global(Vector3(0,0,1.921))
	return_point=app.terrain.closest_safe(Vector2(entry.x,entry.z))
	match selected:
		"school":interior=Academy.new()
		"mill","inn":interior=DeepRoom.new()
		"home":interior=LunaHouse.new()
		_:interior=Workshop.new()
	if selected in CUTAWAYS:
		cutaway=preload("res://程序/世界/doorway.gd").new()
		add_child(cutaway)
		cutaway.mount(app,doors[selected],app.scenery.get_node("Houses/Houses_"+SHELLS[selected]))
		cutaway.viewport.add_child(interior)
	else:
		add_child(interior)
		interior.position=Vector3(260.,0,0)
	interior.name="Interior_"+selected
	if selected=="school":interior.furnish()
	elif selected=="home":interior.build_floor(upstairs)
	else:interior.build_shop(selected)
	interior.relight(app.weather.night)
	app.weather.sun.visible=room_id in MODULAR
	app.player.visible=false
	interior.hero=Figure.new()
	interior.add_child(interior.hero)
	interior.hero.build("player","luna","露娜",1.755,(1 if upstairs else 0) if from_stairs else 3)
	interior.bind_hero()
	var w=interior.room_w-.76
	var d=interior.room_d-.19
	var back=interior.rear_depth-.19 if selected in MODULAR else d
	if SHOP.has(selected):
		var row=SHOP[selected]
		var host=Vector2(2.35,-2.4) if cutaway else interior.host
		person("host_"+selected,row[1],row[0],host.x,host.y,1.79)
		spot("service",row[0]+"  ·  交谈",interior.service.x,interior.service.y,"",1.88)
	match interior.room_key:
		"home":
			spot("chime","轻拨窗前风铃",-.603,-5.087,"",1.29)
			spot("stairs","沿楼梯上二楼",5.25,1.56,"",1.56)
			spot("letter","读雪花旧信",2.259,-4.731,"信封上有一朵手画的雪花。绘茉在末尾画了只纸雁，尾巴折了好几道。")
			spot("boots","查看冬靴",3.967,3.018,"旧靴底下新纳了一层厚毡，针脚细细密密。鞋匠送来的边角料还剩一小块。")
			spot("pack","整理书包",5.568,3.018,"围巾、零钱袋、替换的衣服。露娜把旧信夹进课本，试着背起书包走了两步。")
			spot("tea","查看餐桌",-3.916,.688,"茶壶还温着。果酱碟下压着一张字条，提醒露娜出门前带上围巾。")
		"loft":
			spot("down","下楼回客厅",5.25,-5.195,"",1.86)
			spot("journal","翻阅星象笔记",0.,-4.397,"月相图旁写着一行小字。「明晚把风铃挂高一点，也许能听见河对岸的回声。」")
			spot("chair","翻开扶手椅上的书",-3.702,2.659,"露娜用一片红枫叶标出了上次读到的地方。叶脉间还留着一点金色的星尘。")
			spot("bed","整理月纹被",-4.195,-.988,"枕边的星星是用剩下的金线一针针绣上去的。")
		"school":
			person("teacher","scholar","老师",-1.41,-3.72,1.734)
			person("pupil","page","同门",-5.59,-.58,1.414)
			spot("class","老师  ·  水脉阵",-.74,-3.14,"风铃渡一入秋，溪水便跟着落叶改道。画阵时多留一重缓冲，水车才不会忽快忽慢。",1.73)
			spot("paper","查看靠窗课桌",3.62,2.59,"粉笔在太阳插画上留下一道白印。两支笔抄到同一行，半折的纸雁下，压着画了雪花的旧信。",1.64)
			spot("friend","同门  ·  交谈",-5.59,-.26,"你还真能让两支笔一块儿抄啊？快看，山脚石阶上又走过一拨人。")
			spot("view","从学舍长窗望出去",4.12,-4.11,"",1.52)
		"mill":
			spot("gear","查看水车传动轴",-4.45,-1.886,"木齿轮咬合时发出一声轻响。新补过的水脉阵把溪流的力道分给两座磨盘。",1.58)
			spot("flour","查看待运面粉",4.46,2.887,"袋口缝了两道线，盖着金穗原的戳记。明早要装在后车，送去北边的巡路站。")
		"inn":
			spot("dining","看看今日茶点",4.376,3.117,"一壶热果茶，配上两块刚出炉的莓果派。杯口还沾着一粒没化开的糖。")
			spot("guest","查看客房",3.442,-4.203,"床边挂着一把黄铜钥匙。隔着窗子，能听见水车不紧不慢地转。")
		"smith":spot("anvil","检查修理台",-4.23,2.61,"一截新削的叉杆靠在铁砧上。木刺已经刮净，只差缠上最后一圈皮绳。")
		"bakery":spot("pie","闻闻苹果派",-4.42,3.28,"派皮烤出了浅金色。窗缝里钻进一阵风，把苹果和肉桂的甜味送去了学舍。")
		"herbal":
			spot("cat","轻轻摸摸橘猫",-4.05,-3.04,"橘猫把下巴往爪子里埋了埋，喉咙里响起一阵细小的呼噜声。")
			spot("herb","辨认药草",-4.32,2.48,"窗下晾的是新摘的薄荷。药师把茎叶倒挂，等晨露散尽才包进药囊。")
	floor_surface="stone" if room_id=="smith" else "wood"
	if cutaway:cutaway.fit_collision(interior)
	floorplan=FloorPlan.new({"key":"inside","spawn":[0,d-.96],"bounds":[-w,-back,w,d],"floors":[[-w,-back,w,d,0.,0.,"x",floor_surface,{}]],"blocks":interior.blocks})
	local_foot=Vector2(0,d-1.13)
	if from_stairs or upstairs:local_foot=Vector2(5.25,-5.356) if upstairs else Vector2(5.25,1.72)
	if resume and floorplan.safe(Journey.room_foot,0.):local_foot=Journey.room_foot
	Journey.town_room="loft" if upstairs else room_id
	Journey.room_foot=local_foot
	interior.hero.position=floorplan.location(local_foot)
	interior.hero.pose(Vector2.ZERO,0.,0.)
	interior.lens.current=true
	interior.tick(0.,app)
	if cutaway:
		cutaway.prepare(interior)
		if resume:cutaway.compose(app,interior,1.,0.)
	else:RenderingServer.global_shader_parameter_set("trip_focus",29.)
	current=nearest_in()

func nearest_in():
	var best={}
	var score=INF
	for item in spots:
		var dist=local_foot.distance_to(item.pos)
		if interior.displays.has(item.id):
			var rect=interior.displays[item.id]
			var nearest=local_foot.clamp(rect.position,rect.end)
			dist=local_foot.distance_to(nearest)+.49
		if dist<=item.radius and dist<score:
			best=item
			score=dist
	return best

func use_in():
	if current.is_empty():return
	match current.id:
		"chime":
			if interior.chime.age<.76:return
			interior.chime.age=0.
			app.music.effect("bell")
			return
		"stairs","down":start("stairs")
		"service":trade(room_id)
		"view":
			app.state="window"
			app.cam.current=true
			app.weather.sun.visible=true
			cutaway.visible=false
			app.cam.look_at_from_position(Vector3(15.42,3.69,4.93),Vector3(24.47,1.46,3.98))
			app.weather.lens.set_shader_parameter("lane_depth",-1.)
			app.weather.set_magnification(app.CAMERA_MAX)
			window_time=0.
			passer.position=Vector3(24.71,.025,3.77)
			passer.pose(Vector2.UP,0.,0.)
			passer.visible=true
			app.weather.lens.set_shader_parameter("focus",10.65)
			app.input_lock=.18
		"paper":app._show_text(current.title,current.desc,[["回想午后的课堂","stage_lesson"],["合上课本","close"]])
		"class":app._show_text(current.title,current.desc,[["试一试讲台上的铜灯","stage_moon"],["向老师道别","close"]])
		"letter":app._show_text(current.title,current.desc,[["展开纸雁的尾巴","stage_letter"],["收好旧信","close"]])
		_:app._show_text(current.title,current.desc)
	app.music.effect("ui_confirm")

func close_view():
	passer.visible=false
	cutaway.visible=true
	app.weather.sun.visible=room_id in MODULAR
	app.weather.set_magnification(app.CAMERA_MAX)
	interior.lens.current=true
	cutaway.compose(app,interior,1.,0.)
	app.state="walk"
	app.input_lock=.184

func at_exit(p):
	return not upstairs and absf(p.x)<=.89 and p.y>=interior.room_d-.36

func move_in(axis,fast,dt):
	var old=local_foot
	local_foot=floorplan.walk(old,axis*(4.84 if fast else 3.02)*dt,true)
	var delta=local_foot-old
	interior.hero.position=floorplan.location(local_foot)
	var before=interior.hero.walk_time
	interior.hero.pose(axis,delta.length(),dt,fast)
	if floori((before+1.000001)*.5)<floori((interior.hero.walk_time+1.000001)*.5):app.music.step(floor_surface,local_foot,fast)
	Journey.room_foot=local_foot
	current=nearest_in()
	if app.state=="walk" and axis.y>0. and at_exit(local_foot):
		start("leaving")

func step(dt):
	# Interior and street share one clock so opening the school window never changes the hour.
	if (not cutaway or app.state=="window") and not is_equal_approx(app.weather.night,app.weather.night_goal):
		app.weather.night=move_toward(app.weather.night,app.weather.night_goal,dt*.684)
		app.weather._lighting()
		tone(app.weather.night)
		interior.relight(app.weather.night)
	if app.state=="window":
		window_time+=dt
		var t=fmod(window_time,9.4)
		passer.visible=t<6.81
		var turn=maxf(0.,t-3.75)
		passer.position=Vector3(24.71+minf(t,3.75)*1.291,.025+minf(8.,floorf(t*2.15))*.117+turn*.109,3.771+turn*1.323)
		passer.pose(Vector2.RIGHT if turn>0. else Vector2.UP,dt*.64,dt)
		return
	if app.state=="walk":
		var fast=Input.is_key_pressed(KEY_SHIFT) or Input.is_joy_button_pressed(0,JOY_BUTTON_X)
		move_in(app._keys(),fast,dt)
	if app.state=="talk":
		app.letters=minf(float(app.line().length()),app.letters+dt*38.)
		if app.letters>=app.line().length():app.choice_mode=not app.dialogue.options.is_empty() and app.page==app.dialogue.lines.size()-1
	for a in street_actors:
		var focus={"teacher":"class","pupil":"friend"}.get(a.npc_id,"service")
		a.civil(dt,interior.hero.position,current.get("id","")==focus)
	interior.tick(dt,app)
	if cutaway:
		cutaway.compose(app,interior,1.,dt)
		tone(app.weather.night)

func leave():
	Journey.town_room=""
	room_id=""
	app.cam.current=true
	if cutaway:
		cutaway.restore()
		cutaway=null
	else:
		interior.visible=false
		interior.queue_free()
	interior=null
	street_actors.clear()
	spots.clear()
	current={}
	floorplan=null
	app.weather.sun.visible=true
	app.player.visible=true
	Journey.foot=app.terrain.closest_safe(return_point)
	Journey.facing=0
	app.player.face=0
	app.player.position=app.terrain.location(Journey.foot)
	app.player.pose(Vector2.ZERO,0.,0.)
	app.weather.night=app.weather.night_goal
	app.weather._lighting()
	app.aim=app.player.position
	app._camera(0.,true)
	app.near={}
