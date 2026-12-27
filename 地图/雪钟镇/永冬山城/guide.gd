extends Control
var world
var font=SystemFont.new()
var title=SystemFont.new()
var numerals=preload("res://界面/字体/DisplayBold.ttf")
const WHITE=Color("f7f5e9")
const FOG=Color("b8d0d8")
const GOLD=Color("f1cb89")
const DEEP=Color("182e3b")
const PANEL=Color(.051,.12,.168,.925)
const MUTED=Color("8faebc")
var spots=[]
func _ready():
	mouse_filter=Control.MOUSE_FILTER_IGNORE
	font.font_names=PackedStringArray(["Microsoft YaHei UI","Microsoft YaHei","Noto Sans CJK SC"])
	title.font_names=PackedStringArray(["STZhongsong","SimSun","Microsoft YaHei"])
	title.font_weight=590
func ink(s,x,y,pt,c=WHITE,f=null,w=-1.,align=HORIZONTAL_ALIGNMENT_LEFT):
	draw_string(f if f else font,Vector2(x,y),s,align,w,pt,c)
func panel(r,c=PANEL,radius=5):
	var b=StyleBoxFlat.new()
	b.bg_color=c
	b.set_corner_radius_all(radius)
	b.shadow_color=Color(.03,.06,.09,.12)
	b.shadow_size=6
	b.shadow_offset=Vector2(1,3)
	draw_style_box(b,r)
func star(at,rad,c):
	for j in 6:
		var v=Vector2.UP.rotated(TAU*j/6)
		draw_line(at,at+v*rad,c,1.85,true)
		for sign in [-1,1]:draw_line(at+v*rad*.54,at+v*rad*.54+v.rotated(sign*.87)*rad*.31,c,1.39,true)
	draw_circle(at,rad*.143,c)
func hit(p):
	for s in spots:
		if s[0].has_point(p):return s[1]
	return -1
func _draw():
	if not world or not world.nav:return
	spots.clear()
	if world.panorama:
		panel(Rect2(36,775,439,87))
		star(Vector2(79,819),22,GOLD)
		ink("雪 钟 镇",120,813,27,WHITE,title)
		ink("北境山谷    /    C  返回步行     T  昼夜",120,843,17,FOG)
	elif world.overview:draw_map()
	else:walk_hud()
func walk_hud():
	var name=world.district()
	var nw=font.get_string_size(name,HORIZONTAL_ALIGNMENT_LEFT,-1,21).x
	var room=world.nav.inside>=0
	var w=maxf(nw+122.,257.)
	panel(Rect2(31,30,w,79))
	star(Vector2(70,69),20,GOLD)
	draw_line(Vector2(106,46),Vector2(106,92),Color(.6,.78,.87,.43),1.)
	ink("雪 钟 镇     /     "+("入夜" if world.art.night else "永冬"),124,60,15,FOG)
	ink(name,122,91,21,WHITE,title)
	var hint=world.action_label()
	if world.timeout>0. and world.msg!="":
		var span=font.get_string_size(world.msg,HORIZONTAL_ALIGNMENT_LEFT,-1,21).x+70
		panel(Rect2((1600.-span)/2.,721,span,61))
		ink(world.msg,0,760,21,WHITE,null,1600,HORIZONTAL_ALIGNMENT_CENTER)
	elif not hint.is_empty():
		var w2=font.get_string_size(hint,HORIZONTAL_ALIGNMENT_LEFT,-1,20).x+105.
		panel(Rect2((1600.-w2)*.5,737,w2,54))
		ink("E",821.-w2*.5,772,21,GOLD,numerals)
		ink(hint,859.-w2*.5,772,20)
	panel(Rect2(31,825,710,47),Color(.042,.099,.141,.83))
	ink("WASD  移动      Shift  快走      Tab  地图      C  远眺      T  昼夜      F1  隐藏界面",51,855,17,WHITE)
	panel(Rect2(1350,825,220,47),Color(.042,.099,.141,.83))
	ink("室内剖视" if room else "俯角  %.1f°"%world.pitch,1367,855,17,FOG)
	ink("%+.2f m"%world.nav.p.y,1467,855,17,WHITE,numerals)
func draw_map():
	var head=["街区全景","首层剖面","地形与桥阶"][world.layer]
	panel(Rect2(30,27,367,90))
	star(Vector2(75,72),23,GOLD)
	ink("北境山谷    /    SNOWBELL",118,57,16,FOG)
	ink("雪钟镇",117,96,31,WHITE,title)
	ink(head,264,93,21,GOLD)
	panel(Rect2(1262,27,309,845))
	ink("街坊名录",1290,85,29,WHITE,title)
	ink("14",1502,85,26,GOLD,numerals)
	ink("点门牌或名称到达门前",1290,120,17,MUTED)
	var nav=world.nav
	for j in nav.lots.size():
		var l=nav.lots[j]
		var y=143.+j*40.1
		var r=Rect2(1278,y,277,38)
		spots.append([r,j])
		if j==world.hover:draw_rect(r,Color(.32,.49,.57,.72))
		elif j%2==0:draw_rect(r,Color(1,1,1,.041))
		ink("%02d"%(j+1),1292,y+26,17,GOLD,numerals)
		ink(l.title,1336,y+26,18)
		if not l.stair.is_empty():ink("2F",1514,y+26,15,FOG)
		var pt=world.lens.unproject_position(nav.gate(j,.73)+Vector3.UP*(.34 if world.layer>0 else 1.2))
		if pt.x>1234 or pt.x<22 or pt.y>811 or pt.y<31:continue
		if pt.x<392 and pt.y<130:continue
		draw_line(pt,pt-Vector2(0,12),DEEP,2.25,true)
		pt.y-=23
		draw_circle(pt,18.,GOLD if j==world.hover else WHITE,true,-1.,true)
		draw_circle(pt,15.7,DEEP,true,-1.,true)
		ink("%02d"%(j+1),pt.x-17,pt.y+5.8,15,GOLD if j==world.hover else WHITE,numerals,34,HORIZONTAL_ALIGNMENT_CENTER)
		spots.append([Rect2(pt-Vector2(18,18),Vector2(36,36)),j])
	draw_line(Vector2(1288,722),Vector2(1548,722),Color(.72,.84,.86,.34))
	for row in [[-2,"H    切换剖面",745],[-3,"Tab    返回原地",798]]:
		var r=Rect2(1282,row[2],269,45)
		draw_rect(r,Color(.3,.47,.55,.63) if world.hover==row[0] else Color(.8,.92,1,.09))
		ink(row[1],1300,row[2]+30,19,WHITE)
		spots.append([r,row[0]])
	var p=world.lens.unproject_position(nav.p+Vector3.UP*.2)
	if p.x<1240 and p.y<811 and p.y>10:
		draw_circle(p,12.,DEEP)
		draw_circle(p,9.,Color("d48453"))
		draw_circle(p,4.,WHITE)
	panel(Rect2(30,825,889,47))
	ink("滚轮  缩放      WASD  平移      Q / E  旋转      1–9  街区定位      0  教堂      橙点  当前所在",49,855,17,WHITE)
