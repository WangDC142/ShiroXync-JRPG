extends "res://程序/战斗/white_bear_fx.gd"

const Roster=preload("res://程序/战斗/roster.gd")
const HONEY=Moon.GOLD
const BLUE=Moon.LIGHT
const MENU_HAZE=Color("b9cbd1")
const MENU_INK=Color("0b1a26")
const TEAM_INK=[Color("96cded"),Color("79d4c9"),Color("c6b4ed"),Color("9ad9b3")]
const TEAM_LEFT=76.
const FOE_LEFT=789.
const GRID_Y=199.
const LINE_Y=745.
const HERO_W=306.
const HERO_H=253.
const FOE_W=(735.-10.*(Roster.COLUMNS-1))/Roster.COLUMNS
const FOE_H=165.

func _hot_slot(id):
	return (app.roster.keyboard and app.roster.focus==id) or hot("slot",id)

func _action_icon(id,p,icon,caption):
	var hit=clickable(Rect2(p.x-21.,p.y-22.,89.,45.),"slot",id)
	var ink=HONEY if hit else MENU_HAZE
	glyph(icon,p.x,p.y,23.,ink,2.1)
	txt(caption,p.x+19.,p.y+7.,18.,ink,56.,0,strong,true)

func _heading(x,width,icon,title,amount,limit,utility,op,tint):
	var y=162.
	glyph(icon,x+16.,y-2.,28.,tint,2.36)
	txt(title,x+43.,y+6.,25.,FROST,111.,0,heavy,true)
	var first=x+172.
	for i in limit:
		var p=Vector2(first+21.*i,y-2.)
		_pip(p,6.3,tint if i<amount else Color("71909e"))
		if i>=amount:_pip(p,4.6,MENU_INK)
	var over=clickable(Rect2(x+width-92.,y-23.,94.,44.),"slot",op)
	var ink=HONEY if over else MENU_HAZE
	right(utility,x+width-80.,y+4.,78.,18.,ink,strong)
	var a=first+21.*limit+4.
	gradient(Rect2(a,y-2.,x+width-a-88.,1.),alpha(tint,.44),alpha(tint,.06),true)

func _corner(p,dir,color):
	var v=Vector2(12.,0.)*dir
	var w=Vector2(0.,12.)*dir
	polyline([p+v,p,p+w],color,2.)

func _slot_ground(r,active,glint,tint,hero):
	var edge=HONEY if glint else tint
	var base=Color("121d31d2") if hero else Color("101a2dcd")
	draw_rect(r,base)
	if active or glint:
		gradient(r,alpha(edge,.14 if glint else .085),alpha(edge,0.))
		ln(r.position.x,r.end.y,r.end.x,r.end.y,alpha(edge,.78),1.8)
	if glint:draw_rect(r,HONEY,false,1.6,true)
	var token=Vector2(r.end.x-22.,r.position.y+22.)
	if active:
		draw_circle(token,10.,edge,true,-1.,true)
		glyph("check",token.x,token.y,14.,MENU_INK,2.6)
	elif glint:
		draw_arc(token,10.,0.,TAU,30,HONEY,1.3,true)
		glyph("plus",token.x,token.y,13.,HONEY)

func _sprite_at_feet(key,pos,lim,ink):
	var tex=app.stage.textures[key]
	var raw=tex.get_size()
	var scale_factor=minf(lim.x/raw.x,lim.y/raw.y)
	var size=(raw*scale_factor).round()
	var pt=Vector2(pos.x-size.x*.5,pos.y-size.y).round()
	draw_texture_rect(tex,Rect2(pt+Vector2(2.,3.),size),false,Color(.0,.03,.06,.34))
	draw_texture_rect(tex,Rect2(pt,size),false,ink)

func _speed_label(x,y,value,tint):
	txt("速度",x,y,15.,MENU_HAZE,34.,0,strong,true)
	txt(str(value),x+36.,y+1.,19.,tint,35.,0,small,true)

func _pick_hero(i):
	var r=Rect2(TEAM_LEFT+(i%2)*(HERO_W+14.),GRID_Y+floori(i/2.)*(HERO_H+11.),HERO_W,HERO_H)
	clickable(r,"slot",i)
	var selected=i in app.roster.heroes
	var glint=_hot_slot(i)
	var tint=TEAM_INK[i]
	_slot_ground(r,selected,glint,tint,true)
	var p=r.position
	var m=r.get_center()
	var feet=Vector2(m.x,p.y+173.)
	var hue=alpha(tint,.38 if selected else .18)
	var radius=73.
	_ellipse(feet,radius,.132,hue,1.22)
	_ellipse(feet,radius-10.,.132,alpha(hue,.18),1.)
	for side in [-1.,1.]:
		_pip(feet+Vector2(side*radius,0.),3.6,hue)
	# Each idle illustration shares the same grounded baseline.
	var code="h"+str(i)
	var ink=Color.WHITE if selected or glint else Color("c1cddbdb")
	_sprite_at_feet(code,feet-Vector2(0.,1.),Vector2(208.,153.),ink)
	var name=Rules.NAMES[i]
	center(name,p.x,p.y+207.,r.size.x,26.,tint if selected else MILK,heavy,true)
	center(Roster.WEAPONS[i],p.x,p.y+235.,r.size.x,17.,MENU_HAZE,strong,true)
	_speed_label(p.x+15.,p.y+90.,Rules.TEAM[i][2],tint)
	var sign_x=p.x+24.
	var sy=p.y+25.
	var tags=[["双刀","大剑"],["手枪","机枪"],["神秘","法杖"],["治疗","匕首"]][i]
	for j in 2:
		symbol(tags[j],Vector2(sign_x,sy+29.*j),10.,alpha(tint,.94 if selected else .49))

func _pick_foe(i):
	var kind=Roster.FOES[i]
	var boss=kind in Roster.BOSSES
	var r=Rect2(FOE_LEFT+i%Roster.COLUMNS*(FOE_W+10.),GRID_Y+floori(float(i)/Roster.COLUMNS)*(FOE_H+11.),FOE_W,FOE_H)
	clickable(r,"slot",i+4)
	var glint=_hot_slot(i+4)
	var selected=kind in app.roster.foes
	var tint=HONEY if boss else Color("e6b49a")
	_slot_ground(r,selected,glint,tint,false)
	var p=r.position
	var m=r.get_center()
	var pos=Vector2(m.x,p.y+119.)
	_ellipse(pos,49.,.128,alpha(tint,.36 if selected or glint else .19),1.1)
	var h=79. if boss else 85.
	var art=kind
	if kind in ["jelly","gargoyle"]:pos.y-=6.
	var ink=Color.WHITE if selected or glint else Color("e2e9ee")
	_sprite_at_feet(art,pos,Vector2(FOE_W-9.,h),ink)
	if boss:
		_pip(p+Vector2(21.,21.),12.,Color("573f2c"))
		star(p.x+21.,p.y+21.,9.,HONEY)
	var speed=Rules.Bear.SPEED if kind=="bear" else Rules.BESTIARY[kind][5]
	_speed_label(p.x+(33. if boss else 10.),p.y+26.,speed,tint)
	if selected and not boss:
		_pip(p+Vector2(r.size.x-22.,22.),13.,tint)
		center(str(app.roster.foes.count(kind)),r.end.x-35.,p.y+28.,26.,18.,MENU_INK,heavy)
	center(app.roster.foe_name(kind),p.x,p.y+149.,r.size.x,17.,HONEY if selected or boss else MILK,strong,true)

func _selection():
	var s=app.roster
	box(0.,0.,1600.,900.,Color("07152383"))
	gradient(Rect2(0.,0.,1600.,340.),Color("060f1ced"),Color("0c1b2a12"))
	gradient(Rect2(0.,495.,1600.,405.),Color("05142500"),Color("060f1af8"))
	gradient(Rect2(0.,0.,304.,900.),Color("0714217d"),Color("07142100"),true)
	gradient(Rect2(1296.,0.,304.,900.),Color("07142100"),Color("0714217d"),true)
	for j in 2:
		var b=Rect2(606.+j*296.,47.,277.,56.)
		var hovered=clickable(b,"slot",101+j)
		draw_rect(b,Color("33405b") if hovered else Color("1c2a40cf"))
		ln(b.position.x,b.end.y,b.end.x,b.end.y,HONEY if hovered else Moon.LINE,1.4)
		center(["回合规划 · 巨龙战   P","三种解法 · 练习   T"][j],b.position.x,83.,277.,20.,HONEY if hovered else BLUE,strong)
	var crest=Vector2(100.,74.)
	Moon.seal(self,crest,24.,HONEY)
	txt("自由对战",146.,88.,39.,RICE,241.,0,journal_face)
	ln(367.,60.,367.,92.,Color("a2b6bb90"),1.)
	spaced(Journey.NAMES.get(Journey.area,"风铃渡"),396.,84.,21.,BLUE,7.,strong)
	_action_icon(Roster.SOUND,Vector2(1242.,76.),"soundoff" if app.muted else "sound","开启" if app.muted else "静音")
	_action_icon(Roster.SCREEN,Vector2(1354.,76.),"screen","窗口" if app.fullscreen else "全屏")
	_action_icon(Roster.EXIT,Vector2(1467.,76.),"exit","返回" if app.from_valley else "退出")
	_heading(TEAM_LEFT,626.,"squad","出战队员",s.heroes.size(),4,"全选",Roster.ALL,BLUE)
	_heading(FOE_LEFT,735.,"claw","选择对手",s.foes.size(),1 if (s.foes.size()>0 and s.foes[0] in Roster.BOSSES) else 3,"清空",Roster.CLEAR,HONEY)
	for i in 4:_pick_hero(i)
	for i in Roster.FOES.size():_pick_foe(i)
	var undo=Rect2(FOE_LEFT+4*(FOE_W+10.),GRID_Y+2*(FOE_H+11.),2*FOE_W+10.,FOE_H)
	var over=clickable(undo,"slot",Roster.UNDO)
	var tint=HONEY if over else MENU_HAZE
	draw_rect(undo,Color("19273ecf"))
	if over:draw_rect(undo,HONEY,false,1.3,true)
	center("撤回一只",undo.position.x,undo.position.y+79.,undo.size.x,20.,tint,strong,true)
	center("B" if app.using_pad else "Backspace",undo.position.x,undo.position.y+109.,undo.size.x,16.,tint,small)
	var crest_x=746.
	for d in [-1.,1.]:
		gradient(Rect2(crest_x,455.+(46. if d>0 else -238.),1.,192.),Color("c8d6d800") if d<0 else Color("c8d6d87c"),Color("c8d6d87c") if d<0 else Color("c8d6d800"))
		_pip(Vector2(crest_x,455.+37.*d),3.7,Color("dfca9d"))
	center("VS",crest_x-40.,465.,80.,28.,HONEY,display,true)
	_rime_line(30.,LINE_Y,1540.,Color("aec7d475"))
	var label="普通对手可重复添加，最多三只。带星首领单独出战。" if s.foes.is_empty() else s.caption()
	if s.foes.size() in [1,2] and s.foes[0] not in Roster.BOSSES:
		label+="     /     首位对手首次行动速度 +%d"%int(Rules.OPENING_BONUS)
	glyph("sword",93.,794.,23.,HONEY)
	txt(label,121.,802.,23.,RICE,928.,0,strong,true)
	var tip="方向键  移动      A  添加      B  撤回      X  单选      START  开战" if app.using_pad else "左键 / Enter  添加敌人，可重复      右键 / Delete  移除一只      R  单选      退格  撤回"
	txt(tip,79.,851.,18.,MENU_HAZE,940.,0,font,true)
	var rect=Rect2(1175.,779.,348.,72.)
	clickable(rect,"slot",Roster.START)
	var hot_start=_hot_slot(Roster.START)
	var active=s.valid()
	var fill=Color("ffe4ac") if hot_start else Color("ebca91")
	if not active:fill=Color("344755e1")
	draw_rect(rect,fill)
	if hot_start:draw_rect(rect.grow(4.),HONEY,false,1.4,true)
	var ink=MENU_INK if active else Color("c1d0d6")
	glyph("go",1212.,816.,22.,ink,2.46)
	txt("开始战斗",1242.,826.,27.,ink,145.,0,heavy)
	ln(1405.,798.,1405.,834.,alpha(ink,.43),1.)
	center("START" if app.using_pad else "SPACE",1413.,823.,98.,22.,ink,small)
