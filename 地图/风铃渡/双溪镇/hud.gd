extends Control
## Minimal on-foot compass and an interactive register, projected from the same scene.
var world
var body=SystemFont.new()
var title=SystemFont.new()
var digits=preload("res://界面/字体/DisplayBold.ttf")
const PAPER=Color("f8f4e7")
const GOLD=Color("edcf95")
const MINT=Color("bad5d0")
const DARK=Color("1d3036")
const TRANS=Color(.067,.114,.132,.89)
const ROW_HEIGHT=42
var rows:Rect2
var directory_panel:Rect2

func _ready():
	var row_span=ROW_HEIGHT*world.directory.size()
	rows=Rect2(1288,135,264,row_span)
	directory_panel=Rect2(1275,35,290,152+row_span)
	mouse_filter=Control.MOUSE_FILTER_IGNORE
	body.font_names=PackedStringArray(["Microsoft YaHei UI","Microsoft YaHei","Noto Sans CJK SC"])
	title.font_names=PackedStringArray(["STZhongsong","SimSun","Microsoft YaHei"])
	title.font_weight=640

func ink(s,x,y,pt,c=PAPER,font=null,span=-1.,align=HORIZONTAL_ALIGNMENT_LEFT):
	draw_string(font if font else body,Vector2(x,y),s,align,span,pt,c)

func panel(r,col=TRANS):
	var style=StyleBoxFlat.new()
	style.bg_color=col
	style.set_corner_radius_all(5)
	style.shadow_color=Color(.025,.047,.057,.16)
	style.shadow_size=6
	style.shadow_offset=Vector2(0,3)
	draw_style_box(style,r)

func diamond(c,r,col):
	draw_colored_polygon(PackedVector2Array([c+Vector2.UP*r,c+Vector2.RIGHT*r,c+Vector2.DOWN*r,c+Vector2.LEFT*r]),col)

func pin(i):
	var index=world.directory[i].building
	if index<0:
		var c=world.nav.plan.plaza.center
		return world.lens.unproject_position(Vector3(c[0],c[1]+(5.1 if world.layer_view==0 else .35),c[2]))
	var l=world.nav.lots[index]
	var at=l.origin3+Vector3.UP*(l.height+1.32)
	if world.layer_view!=0:at=world.nav.gate(index,0,1.34)
	return world.lens.unproject_position(at)
func hit(where):
	if not world.overview:return -1
	if rows.has_point(where):
		return int((where.y-rows.position.y)/ROW_HEIGHT)
	# When panning, pins can pass behind the directory or the controls.
	if directory_panel.has_point(where) or Rect2(35,size.y-74,760,41).has_point(where):return -1
	var nearest=-1
	var distance=20.
	for i in world.directory.size():
		var d=where.distance_to(pin(i))
		if d<=distance:
			distance=d
			nearest=i
	return nearest

func _draw():
	if not world or not world.nav:return
	if world.overview:
		_map()
		return
	var place=world.district()
	var width=maxf(217.,title.get_string_size(place,HORIZONTAL_ALIGNMENT_LEFT,-1,28).x+104.)
	panel(Rect2(36,32,width,81))
	draw_rect(Rect2(36,32,3,81),GOLD)
	var emblem=Vector2(77,73)
	draw_arc(emblem,19.,0,TAU,48,GOLD,1.4,true)
	diamond(emblem,13.,GOLD)
	diamond(emblem,8.,DARK)
	diamond(emblem,3.5,MINT)
	ink("风 铃 渡",111,59,15,GOLD)
	ink(place,109,94,28,PAPER,title)
	var nav=world.nav
	var hint=""
	if nav.moving_stairs:hint="E   途中折返"
	elif nav.stair_near():hint="E   下楼" if nav.floor_index else "E   上楼"
	elif world.gate_walk.is_empty():
		var gate=nav.nearest_gate(2.25)
		if not gate.is_empty():hint="E   出门" if nav.inside>=0 else ("E   进入  "+nav.lots[gate[0]].title)
	if hint!="":
		var w=body.get_string_size(hint,HORIZONTAL_ALIGNMENT_LEFT,-1,22).x+56
		panel(Rect2((size.x-w)*.5,size.y-157,w,50))
		ink(hint,(size.x-w)*.5,size.y-124,22,GOLD,body,w,HORIZONTAL_ALIGNMENT_CENTER)
	var help="WASD  行走     Shift  快走     Tab  全镇      滚轮  缩放     P  设置与传送     F1  隐藏"
	if nav.inside>=0:help="WASD  行走     E  门口 / 楼梯     Esc  回街上     P  设置与传送     F1  隐藏"
	var h=body.get_string_size(help,HORIZONTAL_ALIGNMENT_LEFT,-1,17).x+40.
	panel(Rect2(size.x-h-36.,size.y-73.,h,40),Color(.065,.119,.137,.80))
	ink(help,size.x-h-16.,size.y-46.,17)

func _map():
	for i in world.directory.size():
		var center=pin(i)
		var on=i==world.hovered
		draw_line(center+Vector2(0,13),center+Vector2(0,25),GOLD,2)
		draw_circle(center+Vector2(0,25),3,GOLD)
		draw_circle(center,17 if on else 15,GOLD,true,-1,true)
		draw_circle(center,14 if on else 13,DARK if not on else PAPER,true,-1,true)
		ink("%02d" % world.directory[i].number,center.x-15,center.y+5,16,GOLD if not on else DARK,digits,30,HORIZONTAL_ALIGNMENT_CENTER)
	var dot=world.lens.unproject_position(world.nav.p+Vector3.UP*.48)
	draw_circle(dot,12,DARK)
	diamond(dot,10,Color("f69a58"))
	diamond(dot,4,PAPER)
	panel(directory_panel,Color(.068,.122,.14,.95))
	ink("双溪镇",1305,87,34,PAPER,title)
	ink("%d   /   街区导览" % world.directory.size(),1441,86,16,GOLD)
	ink("点选编号，前往该处",1305,119,17,MINT)
	for i in world.directory.size():
		var y=rows.position.y+ROW_HEIGHT*i
		if world.hovered==i:draw_rect(Rect2(rows.position.x,y,rows.size.x,ROW_HEIGHT),Color(.45,.55,.56,.33))
		ink("%02d"%world.directory[i].number,1306,y+28,19,GOLD,digits)
		ink(world.directory[i].title,1346,y+28,20,PAPER)
		if world.directory[i].upstairs:ink("二层",1501,y+28,15,MINT)
		elif world.directory[i].building<0:ink("广场",1501,y+28,15,GOLD)
	draw_line(Vector2(1305,rows.end.y+3),Vector2(1535,rows.end.y+3),Color(.77,.8,.75,.4),1.)
	ink("Tab   收起地图",1305,rows.end.y+34,17,GOLD)
	panel(Rect2(35,size.y-74,760,41))
	ink("WASD  平移     Q / E  旋转     滚轮  缩放      1 – 8  地标",54,size.y-46,17)
	ink("H   切换图层    ·    "+["完整街区","首层布局","地形桥梁"][world.layer_view],555,size.y-46,17,GOLD)
