extends "res://game/explore_ui.gd"
## Full-screen field pages. The world remains at the edges, the selected
## character is framed at left, one item gets details at a time.
const MENU_ART=["go","map","squad","learn","gear","bag","journal","settings","train","exit"]
const MENU_KEYS=["","M","C","K","U","I","J"]
const SET_ART=["squad","focus","snow","sound","compass","screen","tip","back"]
const SHORT_LESSONS=[
	["双刀连斩全体两次，每次命中弱点都能削盾。","生命上限 +90，承受伤害减少 6%。","单体三连斩，对已破防目标增伤 35%。","全队初始同步 +9，自身初始 BP +1。"],
	["附电手枪攻击全体两次。","速度 +17，SP 上限 +10。","手枪单体五连射，连续击破弱点护盾。","初始 BP +1，所有伤害增加 15%。"],
	["集中星光，连续命中一个目标三次。","每次行动后恢复 5 SP，SP 上限 +8。","全体星光两次，第一击必定削盾。","初始同步 +17，所有伤害增加 13%。"],
	["救起或治疗一人，并为其恢复 12 SP。","SP 上限 +16，速度 +10。","为全队治疗，同时救起倒下的同伴。","治疗与伤害增加 20%，行动后恢复 4 SP。"]
]
const GEAR_ICONS=["item","chip","gear","gem","learn"]
const ST_NAMES={"hp":"HP","sp":"SP","pow":"输出","def":"减伤","spd":"速度","bp":"BP","sync":"同步","regen":"回能"}
const CITY=["律","悠","露娜","绘茉"]
func popup_t():
	return smoothstep(.0,.222,app.panel_age)
func broadside(art=false):
	draw_rect(DUMMY,Color("0d1421dc"))
	if art:
		shape([Vector2(0,0),Vector2(718,0),Vector2(515,900),Vector2(0,900)],Color("273946eb"))
		shape([Vector2(0,0),Vector2(172,0),Vector2(0,785)],Color("121c2b"))
		shape([Vector2(728,0),Vector2(1600,0),Vector2(1600,900),Vector2(527,900)],Color("0c111aee"))
		ln(729,0,527,900,GLACIER,2.)
		dots(Vector2(10,120),29,32,12.,Color("c6e4ee26"))
		dots(Vector2(1388,705),18,16,11.,Color("c6e4ee15"),false)
	else:
		gradient(DUMMY,Color("0b0e16c1"),Color("0d1b294c"),true)
		shape([Vector2(.0,.0),Vector2(719.,.0),Vector2(472.,900.),Vector2(.0,900.)],Color("0b101bdd"))
		ln(723.,0.,476.,900.,alpha(GLACIER,.373),1.6)
		dots(Vector2(503.,-25.),16,28,13.,Color("b0c6d520"))
		dots(Vector2(16.,698.),17,18,11.,Color("e9e6df20"),true)
func field_cover(i,slide,main=false):
	var dx=(1.-slide)*65.
	var scale_x=1072. if main else 847.
	var cx=(1112. if main else 343.)+dx
	var cy=41. if main else 126.
	var c=RICE if main else C[i]
	var halo_at=Vector2(cx+33.,403. if main else 404.)
	var radius=311. if main else 247.
	draw_circle(halo_at,radius+.237,Color("d64c43") if main else Color("263e4e"),true,-1.,true)
	draw_arc(halo_at,radius-15.,-.51,4.35,107,alpha(CARBON,.27),31.,true)
	portrait_orbit(halo_at,radius+27.,c,.11+time*.019)
	if main:
		dots(Vector2(1136.,125.),37,52,11.,Color("32161b36"),false)
		brush(Rect2(769.,520.,901.,182.),CARBON,43.,83.)
		brush(Rect2(685.,602.,920.,23.),alpha(RICE,.264),27.,29.)
		italic(Rules.EN[i],788.,665.,216.,alpha(RICE,.107),772.)
	else:
		dots(Vector2(37.,309.),22,36,10.,Color("effbff20"))
		brush(Rect2(-73.,541.,716.,107.),alpha(CARBON,.479),56.,33.)
	var portrait=Rect2(cx-scale_x*.5,cy,scale_x,scale_x*1.5)
	staff_print(i,portrait,ACC,0)
	if main:
		gradient(Rect2(520.,615.,1080.,285.),Color("0b101900"),Color("0b111bef"))
		var y=793.
		brush(Rect2(812.,y-46.,133.,53.),RICE,16.,6.)
		center("LEADER",817.,y-8.,120.,24,CARBON,display)
		txt(CITY[i],966.,y-3.,46,RICE,164.,0,heavy,true)
		num(Rules.EN[i],966.,y+31.,25,GLACIER)
		for j in 4:
			var x=1192.+j*77.4;var dest=Rect2(x,y-33.+(j-i)*-2.34,72.,64.)
			slant(dest.grow(3.2),RICE if i==j else CARBON,11.)
			slant(dest,ACC if i==j else DUSK,10.)
			avatar(j,dest,false,Color.WHITE if i==j else Color("b8c4d6"),10.)
			if i==j:ln(x,y+35.,x+60.,y+33.,ACC,4.)
			clickable(dest,"leader",j)
	else:
		gradient(Rect2(0.,466.,697.,452.),Color("0c131f00"),Color("0c131ff4"))
		brush(Rect2(50.,595.,214.,42.),ACC,13.,5.)
		txt(Rules.ROLES[i],75.,625.,21,RICE,176.,0,heavy)
		txt(CITY[i],52.,719.,77,RICE,338.,0,heavy,true)
		italic(Rules.EN[i],65.,767.,44,GLACIER)
		num("LV.",402.,716.,25,CHALK)
		italic("%02d"%app.book.d.lv,442.,720.,58.,RICE)
		if i==app.lead:
			glyph("flag",408.,757.,26.,GILT);txt("领队",432.,766.,20,GILT,-1,0,strong)
func main_page():
	var t=popup_t();var x0=-78.*(1.-t)
	broadside()
	field_cover(app.lead,t,true)
	# Cut diagonals and a single red entry, never a column of framed buttons.
	var base=Vector2(104.+x0,102.)
	flare_mark(base+Vector2(10.,-20.),35.,ACC)
	italic("SHIRO",base.x+65.,base.y+1.,67.,RICE)
	var end=base.x+65.+dimension("SHIRO",display,67)
	italic("SYNC",end+3.,base.y+1.,67.,GLACIER)
	txt(app.zone_title(),base.x+65.,142.,20,CHALK,281.,0,strong)
	glyph("cash",base.x+345.,134.,22.,GILT)
	num(str(app.book.d.credits),base.x+365.,141.,22.,RICE)
	for j in app.MENU.size():
		var active=app.menu_item==j
		var y=175.+j*59.5+(14. if j>=8 else 0.)
		var x=149.+x0-j*6.+(16. if active else 0.)
		var w=396. if j<8 else 374.
		if active:pick_stroke(x-17.,y,w+35.,55.,true)
		var shade=RICE if active else (Color("c4d1dc") if j<8 else Color("98afc2"))
		glyph(MENU_ART[j],x+21.,y+28.,30. if active else 26.,shade,2.11)
		txt(app.MENU[j],x+59.,y+38.,31 if active else 26,shade,w-127.,0,heavy if active else strong)
		if j in range(1,7):
			var k=MENU_KEYS[j]
			num(k,x+323.,y+34.,21,alpha(RICE,.947) if active else METAL)
		elif active:glyph("next",x+w-36.,y+28.,23.,RICE,2.55)
		clickable(Rect2(x-18.,y-1.,w+27.,58.),"menu",j)
		if j==7:dash_line(Vector2(x+4.,y+63.),Vector2(x+328.,y+63.),Color("7a93aa61"),1.29,4.,6.)
	tab_key("A" if app.pad else "ENTER",69.,851.,"确认")
	tab_key("B" if app.pad else "ESC",225.,851.,"返回")
	tab_key("Y" if app.pad else "F1",355.,851.,"操作")
	clickable(Rect2(346.,810.,112.,61.),"open_help")
	tab_key("L3" if app.pad else "F6",490.,851.,"演练")
	clickable(Rect2(478.,810.,137.,61.),"drills")
	corner_back("back",1515.,63.,app.pad)
func options_page():
	broadside()
	var vals=[CITY[app.lead],app.depth_label(),"开启" if app.snow else "关闭","关闭" if app.muted else "开启","开启" if app.guided else "关闭","开启" if DisplayServer.window_get_mode()==DisplayServer.WINDOW_MODE_FULLSCREEN else "关闭","",""]
	page_mark("settings","设置","SYSTEM")
	portrait_orbit(Vector2(1147.,416.),285.,alpha(GLACIER,.675),time*.048)
	var index=app.setting_row
	var style=SET_ART[index]
	if index==0:
		avatar(app.lead,Rect2(995.,218.,329.,326.),false,Color.WHITE,41.)
	else:
		glyph(style,1144.,393.,202.,alpha(GLACIER,.916),1.249)
	var desc=["更换队伍最前方的角色","控制远景和近景的虚化程度","切换飘雪与环境微尘","同步切换探索与战斗音频","显示小罗盘和任务方向","切换全屏与窗口显示","查看探索与相机操作","回到上一页"]
	center(desc[index],821.,612.,626.,22,CHALK,strong)
	for j in app.SETTINGS.size():
		var y=183.+j*73.7;var x=148.-j*7.41
		var active=j==index
		if active:pick_stroke(x-16.,y,468.,58.,true)
		var tint=RICE if active else CHALK
		glyph(SET_ART[j],x+20.,y+30.,27.,tint)
		txt(app.SETTINGS[j],x+59.,y+40.,25,tint,195.,0,heavy if active else strong)
		clickable(Rect2(x-14.,y,464.,61.),"setting",j)
		if j<6:
			center(vals[j],x+247.,y+38.,136.,23,tint,strong)
			for k in [-1,1]:
				var px=x+313.+k*97.
				glyph("next" if k>0 else "prev",px,y+30.,20.,tint)
				if k<0:clickable(Rect2(px-26.,y,52.,57.),"minus",j)
		else:glyph("arrow",x+390.,y+30.,22.,tint)
	tab_key("D-PAD" if app.pad else "A  D",82.,846.,"调整");tab_key("A" if app.pad else "ENTER",251.,846.,"确定")
	corner_back("back",1515.,63.,app.pad)

func tutorial_page():
	broadside()
	page_mark("tip","操作","FIELD NOTES")
	var columns=[
		["探索","run",[["WASD","移动"],["SHIFT","奔跑"],["E","交互"],["TAB","切换领队"],["1 – 4","指定领队"],["M","地图 · 选点寻路"],["J","行程与目标"]]],
		["小队","squad",[["C","成员状态"],["K","学习技能"],["U","更换装备"],["I","使用物品"],["G","追踪指引"],["ESC","暂停菜单"],["F11","全屏"]]],
		["取景","focus",[["F2","进入或离开取景"],["Q  E","左右环绕"],["R  T","镜头俯仰"],["P","定格"],["V","切换景深"],["H","隐藏界面"],["F12","无界面拍照"]]]
	]
	if app.pad:
		columns[0][2]=[["L","移动"],["RT","奔跑"],["A","互动"],["X","切换领队"],["Y","指引"],["VIEW","地图"],["START","暂停菜单"]]
		columns[1][2]=[["D-PAD","选择"],["LB  RB","换页"],["A","确认"],["B","返回"],["START","战斗暂停"],["X","战斗倍速"],["Y","自动战斗"]]
		columns[2][2]=[["RS","按下进入或退出取景"],["L","平移"],["R","环绕与俯仰"],["LB  RB","缩放"],["X","定格"],["A","拍照"],["LS","按下复位"]]
	for j in columns.size():
		var x=119.+j*486.
		var col=columns[j]
		glyph(col[1],x+14.,210.,41.,GLACIER,1.7)
		txt(col[0],x+58.,224.,34,RICE,-1,0,heavy)
		for k in col[2].size():
			var y=308.+k*59.;var pair=col[2][k]
			tab_key(pair[0],x,y)
			txt(pair[1],x+115.,y,22,PAPER,278.,0,strong)
		if j<2:dash_line(Vector2(x+386.,184.),Vector2(x+339.,709.),Color("9eb0cb4f"),1.42,4.,8.)
	brush(Rect2(92.,756.,1401.,61.),alpha(CARBON,.85),21.,6.)
	glyph("mask",143.,790.,29.,HOT)
	txt("碰到故障兽才会开战。篝火休整会让普通巡游兽重新出现。",178.,797.,20,RICE,851.,0,strong)
	tab_key("L3" if app.pad else "F6",1160.,797.,"停步后演练" if app.pad else "战斗演练")
	clickable(Rect2(1144.,757.,301.,59.),"drills")
	corner_back("back",1515.,63.,app.pad)
var practice_view:TextureRect
func practice_page():
	var row=app.practice_row
	var gold=Color("ffda90")
	var info=app.drill_info(row)
	var kind=info.wave[0]
	var b=Rules.BESTIARY[kind]
	var x=107.-(1.-popup_t())*28.
	var top=187.
	draw_rect(DUMMY,Color("051021b9"))
	gradient(DUMMY,Color("07111ff6"),Color("08132500"),true)
	gradient(Rect2(0.,576.,1600.,324.),Color("08132900"),Color("050d19f2"))
	glyph("sword",x+13.,105.,32.,gold)
	txt("战斗演练",x+51.,120.,37.,RICE,286.,0,heavy,true)
	for j in app.RIME_ROSTER.size():
		var data=app.drill_info(j)
		var active=j==row
		var dy=top+j*57.+(17. if j>=6 else 0.)
		if j==6:gradient(Rect2(x,dy-35.,347.,1.),alpha(CHALK,.534),alpha(CHALK,.0),true)
		var over=clickable(Rect2(x-16.,dy-28.,406.,55.),"practice",j)
		if active or over:
			gradient(Rect2(x-16.,dy-25.,414.,50.),Color("2b5369e9") if active else Color("20384ebc"),Color("10263800"),true)
		if active:
			diamond(x-14.,dy,5.,gold)
			gradient(Rect2(x-11.,dy+25.,374.,1.),alpha(gold,.8),alpha(gold,.0),true)
		var col=gold if active else (RICE if over else Color("c4d3da"))
		var icon=app.drill_tex(data.wave[0])
		var icon_size=icon.get_size()*minf(61./icon.get_width(),44./icon.get_height())
		draw_texture_rect(icon,Rect2((Vector2(x+30.,dy)-icon_size*.5).round(),icon_size.round()),false,Color.WHITE if active else Color("b4c0d0"))
		txt(data.title,x+82.,dy+8.,23.,col,228.,0,strong if active else font,true)
		if data.boss:glyph("mask",x+283.,dy-1.,24.,col)
	var key=kind
	if kind in app.BeastMotion.LOOPS and not app.fight_info.idle:
		key=kind+"_walk"+str(posmod(floori(app.panel_age*(6. if kind!="gargoyle" else 8.)),6))
	var art=app.drill_tex(key)
	var base=app.drill_tex(kind)
	var cx=991.
	var sw=roundf(clampf(291./base.get_height(),2.27,4.))
	var sz=(art.get_size()*sw).round()
	var y=505.
	if kind in app.BeastMotion.FLOATERS:y-=38.+(.0 if app.fight_info.idle else 7.*sin(time*2.4))
	var extent=Vector2(cx,y).round()
	draw_set_transform(Vector2(cx,516.),.0,Vector2(1.,.16))
	for j in 12:draw_circle(Vector2.ZERO,(.54-.033*j)*sz.x,Color("02091618"))
	draw_set_transform(Vector2.ZERO,.0,Vector2.ONE)
	if not practice_view:
		practice_view=TextureRect.new()
		practice_view.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
		practice_view.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
		practice_view.mouse_filter=Control.MOUSE_FILTER_IGNORE
		add_child(practice_view)
	practice_view.texture=art
	practice_view.position=(extent-sz*Vector2(.5,1.)).round()
	practice_view.size=sz
	practice_view.show()
	center(b[0],cx-277.,602.,554.,32.,RICE,strong,true)
	var list=""
	var party=info.wave.duplicate()
	party.erase(kind)
	var counts={}
	for species in party:counts[species]=counts.get(species,0)+1
	for species in counts:
		if list!="":list+="    /    "
		list+=Rules.BESTIARY[species][0]
		if counts[species]>1:list+=" × "+str(counts[species])
	if kind=="dragon":center("独战   ·   破盾可打断雷阵与坠星",cx-371.,651.,742.,19.,CHALK,strong,true)
	elif party.size()>0:center("同行   "+list,cx-371.,651.,742.,19.,CHALK,strong,true)
	var enter=clickable(Rect2(cx-127.,696.,254.,64.),"accept")
	gradient(Rect2(cx-128.,700.,256.,49.),Color("345771db") if enter else Color("1d3b51cd"),Color("091726cc"),true)
	glyph("go",cx-68.,725.,19.,gold)
	center("开始演练",cx-65.,733.,168.,22.,gold,strong,true)
	var trial=clickable(Rect2(x-6.,710.,397.,56.),"trial_arts")
	var c=gold if app.trial_arts or trial else CHALK
	tab_key("X" if app.pad else "TAB",x,744.)
	txt("研习技试用",x+83.,746.,21.,c,177.,0,strong,true)
	glyph("check" if app.trial_arts else "next",x+237.,739.,18.,c)
	txt("开启" if app.trial_arts else "关闭",x+262.,746.,20.,c,85.,0,strong,true)
	var hint="临时开放八招研习技。战斗中按 "+("L3" if app.pad else "R")+" 切换武器，不消耗行动。" if app.trial_arts else "沿用队伍装备和技能，满状态出战。演练不消耗物资，也不发放奖励。"
	txt(hint,x,822.,20.,CHALK,1018.,0,strong,true)
	tab_key("A" if app.pad else "ENTER",1186.,824.,"出战")
	tab_key("B" if app.pad else "ESC",1360.,824.,"返回")
	corner_back("back",1515.,63.,app.pad)
func short_choice():
	var camp=app.panel=="camp"
	var choices=app.TENTS if camp else ["继续探索","保存并退出"]
	var current=app.camp_action if camp else app.quit_action
	var icon="camp" if camp else "exit"
	var title="巡林营火" if camp else "结束旅程"
	var subtitle="恢复全队状态，巡游兽会重新出现。" if camp else "退出时会自动保存当前位置。"
	if camp and current==1:subtitle="返回钟楼下街东口，保留林道进度。"
	if camp and current==2:subtitle="继续探索林道。"
	gradient(DUMMY,Color("090e18ef"),Color("0a162111"),true)
	gradient(Rect2(0,606,1600,294),Color("0a0d1400"),Color("050b17be"))
	var off=-44.*(1.-popup_t())
	var x=101.+off
	glyph(icon,x+30.,278.,51.,ACC,1.83)
	txt(title,x+88.,297.,49,RICE,443.,0,heavy,true)
	txt(subtitle,x+18.,371.,22,CHALK,561.,0,strong,true)
	for j in choices.size():
		var px=x+13.-8.*j;var py=429.+j*78.
		action_pill(["heal","back","exit"][j] if camp else ["go","exit"][j],px,py,333.,choices[j],current==j,25)
		clickable(Rect2(px,py,346.,61.),"camp" if camp else "quit",j)
	tab_key("A" if app.pad else "ENTER",x,775.,"确认");tab_key("B" if app.pad else "ESC",x+156.,775.,"返回")
	corner_back("back",1515.,63.,app.pad)

func travel_page():
	broadside()
	page_mark("journal","行程","OBJECTIVES")
	var chosen=app.journal_index;var winter=chosen==1
	var names=["雪线上的回音","报平安的钟声"]
	var done=[app.book.has("summit"),app.story.returned]
	var x=110.
	for j in 2:
		var selected=j==chosen
		var q=Vector2(x-10.*j,212.+89.*j)
		if selected:pick_stroke(q.x-12.,q.y,436.,66.,true)
		glyph("bell" if j==1 else "mountain",q.x+28.,q.y+34.,34.,RICE if selected else GLACIER)
		txt(names[j],q.x+67.,q.y+45.,27,RICE if selected else CHALK,257.,0,heavy)
		if done[j]:glyph("check",q.x+366.,q.y+34.,28.,RICE if selected else GLACIER)
		elif j==app.guide_mode:glyph("flag",q.x+361.,q.y+34.,24.,GILT)
		clickable(Rect2(q,Vector2(430.,69.)),"task",j)
	portrait_orbit(Vector2(306.,584.),115.,Color("94d9ed79"),time*.021)
	glyph("bell" if winter else "mountain",306.,580.,112.,Color("8fe1edcc"),1.418)
	var px=768.
	num("0"+str(chosen+1)+"    /    "+("FROSTBELL" if winter else "WHISPERING PINES"),px,215.,24,GLACIER)
	txt(names[chosen],px,287.,48,RICE,664.,0,heavy)
	var steps=[["抵达雾松林道",3 in app.story.places],["接通西岸高地的信号铃",app.book.has("relay_w")],["接通东岸雪径的信号铃",app.book.has("relay_e")],["解除守库熊的警戒", "sentinel" in app.book.d.defeated],["登上北坡，重启中继塔",app.book.has("summit")]]
	if winter:steps=[["与雪阶广场的守阶人交谈",app.story.begun],["敲响下街西侧的铜铃",app.story.heard],["在教堂西侧小堂点灯",app.story.candle],["让祭台的蓝焰听见回声",app.story.returned]]
	for j in steps.size():
		var status=steps[j][1]
		var sy=365.+j*54.
		if j+1<steps.size():ln(px+13.,sy+8.,px+13.,sy+34.,alpha(METAL,.596),1.47)
		if status:glyph("check",px+13.,sy-6.,23.,GLACIER,2.8)
		else:diamond(px+13.,sy-6.,7.87,GILT,false)
		txt(steps[j][0],px+53.,sy+2.,23,CHALK if status else RICE,586.,0,strong)
	if not done[chosen]:
		var on=clickable(Rect2(px-6.,680.,263.,61.),"track")
		action_pill("flag",px,681.,252.,"追踪目标",true,23)
		if on:glyph("next",px+209.,704.,21.,RICE)
	else:glyph("check",px+8.,702.,31.,GLACIER);txt("已完成",px+45.,711.,25,GLACIER,-1,0,heavy)
	tab_key("D-PAD" if app.pad else "W  S",88.,839.,"切换")
	tab_key("A" if app.pad else "ENTER",261.,839.,"追踪")
	corner_back("back",1515.,63.,app.pad)

func ledger_header():
	var view=app.ledger_view
	var trading=view>=4
	var ids=[4,5] if trading else [0,1,2,3]
	for k in ids.size():
		var i=ids[k]
		var x=71.+k*158.;var y=54.
		var current=i==view
		var over=clickable(Rect2(x-11.,y-26.,145.,55.),"tab",i)
		if current:brush(Rect2(x-13.,y-26.,146.,55.),ACC,14.,4.)
		var col=RICE if current else (GLACIER if over else CHALK)
		glyph(app.VIEW_ICONS[i],x+17.,y+2.,27.,col)
		txt(app.PAGES[i],x+45.,y+11.,24,col,81.,0,heavy if current else strong)
	var book=app.book
	glyph("cash",1254.,57.,24.,GILT)
	num("%d"%book.d.credits,1278.,67.,28,RICE)
	corner_back("back",1515.,54.,app.pad)
	if trading:return
	if view==3:
		glyph("bag",851.,57.,26.,GLACIER);txt("持有",876.,64.,19,CHALK,-1,0,strong)
		num(str(app.ledger_items().size()),932.,66.,25.,RICE);return
	for i in 4:
		var dest=Rect2(797.+i*79.,26.-i*1.,69.,62.)
		var selected=i==app.ledger_member
		slant(dest.grow(2.3),RICE if selected else Color("3e4e62"),12.)
		slant(dest,ACC if selected else CARBON,11.)
		avatar(i,dest,false,Color.WHITE if selected else Color("a6b2c8"),11.)
		if selected:ln(dest.position.x+1.,dest.end.y+5.,dest.end.x-11.,dest.end.y+5.,ACC,3.)
		clickable(dest,"switch_hero",i)
func detail_heading(icon,title,tag,px=760.,py=173.):
	glyph(icon,px+10.,py-10.,32.,GLACIER)
	txt(title,px+44.,py,32,RICE,481.,0,heavy)
	if tag!="":right(tag,px+387.,py,334.,22,GILT,strong)
	dash_line(Vector2(px-3.,py+27.),Vector2(px+723.,py+27.),alpha(CHALK,.25),1.141,4.,6.)
func squad_page():
	var i=app.ledger_member
	var book=app.book;var d=book.d;var stat=book.stats(i)
	detail_heading("squad","队伍状态","领队" if i==app.lead else "同行")
	for j in 4:
		var k=book.stats(j);var sy=226.+j*94.;var x=748.-j*7.
		var selected=j==i
		if selected:pick_stroke(x-18.,sy-7.,745.,83.,true)
		var a=RICE if selected else CHALK
		if j==app.lead:glyph("flag",x+10.,sy+32.,26.,GILT if not selected else RICE)
		txt(CITY[j],x+42.,sy+43.,28,a,131.,0,heavy)
		for key in 2:
			var value=d.sp[j] if key==1 else d.hp[j]
			var maxval=k.sp if key==1 else k.hp
			var code="SP" if key==1 else "HP"
			var tx=x+176.+key*269.
			num(code,tx,sy+30.,19,a)
			right(str(value),tx+41.,sy+32.,78.,29,a,small)
			num("/ "+str(maxval),tx+125.,sy+30.,20,alpha(a,.802))
			meter(tx,sy+44.,206.,6.,float(value)/maxval,GLACIER if key else (RICE if selected else Color("95dcc4")),Color("253243"))
		clickable(Rect2(x-15.,sy-7.,744.,82.),"row",j)
	var x=708.;var y=657.
	var titles=["输出","减伤","速度","同步","技能点"]
	var values=["+"+str(stat.pow)+"%",str(stat.def)+"%",str(stat.spd),str(app.Rules.TEAM[i][3]+stat.sync),str(d.jp[i])]
	for j in titles.size():
		txt(titles[j],x+148.*j,y,18,CHALK,131.,0,strong)
		num(values[j],x+148.*j,y+43.,34,RICE)
	meter(x,y+88.,527.,7.,float(d.xp)/book.need(),GILT)
	num("EXP    %d / %d"%[d.xp,book.need()],x+557.,y+98.,23,CHALK)
func lessons_page():
	var i=app.ledger_member;var book=app.book;var d=book.d
	var row=app.ledger_row;var entries=app.Records.LESSONS[i]
	detail_heading("learn","学习技能",str(d.jp[i])+"   JP")
	for j in entries.size():
		var lesson=entries[j];var active=row==j
		var x=749.-4.*j;var y=207.+54.*j
		var learnt=j in d.skills[i]
		var status=""
		if j==d.panel[i]:status="装配中"
		elif learnt:status="已习得" if j>=4 else ("已生效" if j%2==1 else "已学习")
		elif lesson[1]>d.lv:status="Lv. "+str(lesson[1])
		else:status=str(lesson[2])+"  JP"
		var type="lock" if lesson[1]>d.lv else ("unit" if j in [1,3] else "learn")
		table_row(x,y,716.,49.,active,type,lesson[0],status,lesson[1]>d.lv)
		if j>=4:
			var gear=app.Rules.Gear.PAGES[i][j-4]
			txt(gear,x+343.,y+33.,19,GLACIER if active else CHALK,162.,0,strong)
		clickable(Rect2(x,y,716.,52.),"row",j)
	var px=722.
	var info="研习" if row>=4 else ("被动" if row%2 else "主动")
	var lesson=entries[row]
	brush(Rect2(px,554.,93.,35.),GLACIER,11.,2.)
	center(info,px,579.,93.,20,CARBON,heavy)
	if row not in [1,3]:
		var ability=app.Rules.Gear.ARTS[i][row-4] if row>=4 else app.Records.ABILITIES[i][0 if row==0 else 1]
		var xx=px+128.
		for tag in ([ability[1],ability[7]] if ability.size()>7 else [ability[1]]):
			symbol(tag,Vector2(xx,572.),12.,E.get(tag,RICE))
			txt(tag,xx+21.,579.,20,CHALK,86.,0,strong)
			xx+=96.
		txt(str(ability[3])+" SP",xx,579.,20,GLACIER,107.,0,strong)
	txt(lesson[0],px,643.,35,RICE,424.,0,heavy)
	txt(lesson[3] if row>=4 else SHORT_LESSONS[i][row],px,688.,22,CHALK,742.,0,strong)
	var extra="学习后自动生效" if row%2==1 else "装配后替换「"+app.Rules.MOVES[i][1][0]+"」"
	if row>=4:
		extra="加入"+app.Rules.Gear.PAGES[i][row-4]+"页，不替换原招。战斗中按 "+("L3" if app.pad else "R")+" 切换。"
	txt(extra,px,735.,19,GLACIER,722.,0,strong)
func detail_row(id,i):
	var book=app.book
	if id.begins_with("slot"):
		var slot=int(id.substr(4))
		var equipped=book.d.equipment[i][slot]
		var line=app.Records.SLOT[slot]+"    "+("空" if equipped=="" else app.Records.ITEMS[equipped][0])
		return [GEAR_ICONS[slot+1],line,"已装备" if equipped!="" else "—",equipped]
	var item=app.Records.ITEMS[id]
	var count="× "+str(book.count(id))
	if app.ledger_view>=4:
		count=("%d   CR"%book.price(id,app.ledger_view==5))
		if app.ledger_view==5:count="× %d      %s"%[book.count(id),count]
	return [GEAR_ICONS[item[1]],item[0],count,id]
func stock_page():
	var book=app.book;var i=app.ledger_member
	var v=app.ledger_view;var rows=app.ledger_items();var index=app.ledger_row
	var at_shop=v>=4;var gear=v==2
	var x=728.;var y=223.
	detail_heading(app.VIEW_ICONS[v],"装备管理" if gear else ("巡林商贩" if at_shop else "背包"),("%02d  /  %02d"%[index+1,rows.size()]) if rows.size()>0 else "")
	if rows.is_empty():
		txt("背包是空的",x+29.,355.,24,CHALK,-1,0,strong);return
	for j in range(app.ledger_scroll,mini(rows.size(),app.ledger_scroll+7)):
		var ix=j-app.ledger_scroll
		var q=detail_row(rows[j],i)
		var sy=y+ix*56.72
		var active=j==index
		var px=x-ix*4.
		if q[3]=="":
			table_row(px,sy,739.,49.6,active,q[0],q[1],q[2],true)
		else:
			if active:pick_stroke(px,sy,739.,49.6,true)
			draw_texture_rect(stock_art.texture(q[3]),Rect2(px+17.,sy+4.,42.,42.),false)
			txt(q[1],px+76.,sy+33.,24 if active else 22,RICE if active else PAPER,403.,0,heavy if active else strong)
			right(q[2],px+448.,sy+33.,250.,20,RICE if active else CHALK,strong)
		clickable(Rect2(px,sy,739.,51.7),"row",j)
		if gear and j==2:dash_line(Vector2(px+19.,sy+53.),Vector2(px+690.,sy+53.),alpha(METAL,.443),1.044,3.,6.)
	if rows.size()>7:
		ln(1498.,222.,1463.,609.,alpha(METAL,.441),2.)
		var p=Vector2(1498.,222.).lerp(Vector2(1463.,609.),float(index)/rows.size())
		draw_line(p,p+Vector2(-35.,387.)/rows.size(),GLACIER,3.9,true)
	var q=detail_row(rows[index],i)
	var id=q[3]
	if id=="":
		txt("在背包中选择一件装备",705.,701.,23,CHALK,-1,0,strong);return
	var info=app.Records.ITEMS[id]
	var px=704.
	txt(info[0],px,664.,29,RICE,417.,0,heavy)
	right(app.Records.TYPES[info[1]]+"     持有 "+str(book.count(id)),px+359.,661.,376.,18,GLACIER,strong)
	var line=info[3].replace("战斗中可选第六项救起一人。野外使用为全队恢复 170 HP。","战斗中救起同伴，探索时全队恢复 170 HP。")
	txt(line,px,703.,21,CHALK,744.,0,strong)
	if gear:
		var diff=book.equipment_delta(i,"",int(rows[index].substr(4))) if index<3 else book.equipment_delta(i,id)
		var start=px
		for key in diff:
			var number=diff[key]
			var text=ST_NAMES[key]+" "+("+" if number>0 else "")+str(number)+("%" if key in ["def","pow"] else "")
			txt(text,start,747.,19,GLACIER if number>0 else HOT,143.,0,heavy)
			start+=dimension(text,heavy,19)+27.
	elif at_shop:
		var cash=book.d.credits+book.price(id,true) if v==5 else book.d.credits-book.price(id)
		glyph("cash",px+12.,739.,21.,GILT)
		num("%d    >    %d"%[book.d.credits,cash],px+32.,746.,22,GLACIER if cash>=0 else HOT)
func inspection_print():
	var rows=app.ledger_items()
	if rows.is_empty():
		field_cover(app.ledger_member,1.,false)
		return
	var id=rows[app.ledger_row]
	var info=app.Records.ITEMS[id]
	var tint=[GLACIER,GLACIER,Color("acc3ee"),GILT,Color("e0a0d9")][info[1]]
	if id in ["kit","meal"]:tint=Color("ff9c79")
	if id=="soda":tint=AQUA
	var q=Vector2(321.,369.)
	var words=["SUPPLIES","CORE","ARMOR","ACCESSORY","MATERIAL"]
	var size=383.
	draw_circle(q,215.,Color("162530"),true,-1.,true)
	draw_arc(q,206.,-1.31,4.74,108,alpha(tint,.1),11.,true)
	portrait_orbit(q,230.,tint,.124+time*.015)
	dots(Vector2(17.,224.),19,28,10.,alpha(tint,.119))
	brush(Rect2(-81.,353.,654.,91.),Color("141d2acc"),68.,64.)
	var dest=Rect2(q-Vector2.ONE*size*.5,Vector2.ONE*size)
	var tex=stock_art.texture(id)
	draw_texture_rect(tex,Rect2(dest.position+Vector2(13.,20.),dest.size),false,Color("070c12a6"))
	draw_texture_rect(tex,dest,false)
	for pos in [Vector2(153.,254.),Vector2(442.,516.),Vector2(486.,299.)]:
		cutstar(pos,7.+sin(time+pos.x)*2.,tint)
	brush(Rect2(65.,611.,172.,39.),ACC,14.,3.)
	txt(app.Records.TYPES[info[1]],89.,638.,21,RICE,120.,0,heavy)
	txt(info[0],64.,716.,52,RICE,516.,0,heavy,true)
	italic(words[info[1]],70.,762.,39.,tint)
func ledger_page():
	var view=app.ledger_view;var i=app.ledger_member
	broadside(true)
	if view>=3:inspection_print()
	else:field_cover(i,smoothstep(.0,.216,minf(app.panel_age,app.page_in)),false)
	ledger_header()
	match view:
		0:squad_page()
		1:lessons_page()
		_:stock_page()
	var action=["任命领队","学习","装配","使用","购买","出售"][view]
	var rows=app.ledger_items()
	if view==1 and app.ledger_row in app.book.d.skills[i]:
		action="已习得" if app.ledger_row>=4 else "已生效" if app.ledger_row%2 else ("卸下" if app.book.d.panel[i]==app.ledger_row else "装配")
	elif view==2 and app.ledger_row<3:action="卸下"
	elif view==3 and rows.size()>0:
		var kind=app.Records.ITEMS[rows[app.ledger_row]][1]
		if kind in [1,2,3]:action="装备"
		if kind==4:action="查看"
	elif view==5 and app.sale_confirm!="":action="确认出售"
	var actionable=not rows.is_empty()
	if view==1 and app.ledger_row not in [0,2] and app.ledger_row in app.book.d.skills[i]:actionable=false
	if view==2 and app.ledger_row<3 and app.book.d.equipment[i][app.ledger_row]=="":actionable=false
	if view==3 and actionable and app.Records.ITEMS[rows[app.ledger_row]][1]==4:actionable=false
	if actionable:
		action_pill("check",1222.,801.,254.,action,true,22)
		clickable(Rect2(1213.,794.,275.,69.),"accept")
	if app.ledger_time>.0 and app.ledger_hint!="":
		txt(app.ledger_hint,668.,836.,19,GILT,509.,0,strong)
	else:
		if actionable:tab_key("A" if app.pad else "ENTER",692.,837.,action)
		tab_key("B" if app.pad else "ESC",906.,837.,"返回")
	tab_key("LB  RB" if app.pad else "Q  TAB",45.,843.,"换页")
	if view<=2:tab_key("D-PAD" if app.pad else "A  D",241.,843.,"换人")
	if view>=4:tab_key("D-PAD" if app.pad else "A  D",241.,843.,"买卖")
