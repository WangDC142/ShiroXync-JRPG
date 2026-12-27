extends RefCounted
## Presentation only. The journal reads the live journey and the battle catalogue.
const Rules=preload("res://程序/战斗/combat.gd")
const Gear=preload("res://程序/战斗/arsenal.gd")
const Paths=preload("res://程序/系统/资源路径.gd")
const Moon=preload("res://界面/moonlight.gd")
const TABS=["角色信息","武器","道具","技能","任务"]
const HEROES=[2,0,1,3]
const INK=Color("422b20")
const SOFT=Color("77583d")
const RED=Color("934629")
const TEAL=Color("39615c")
const GOLD=Color("d9b474")
const PAPER=Color("f2dfb7")
const RULE=Color("98633366")
const COVER=Color("502b20")
const HINT=Color("f7e8ca")
const BIO=[
	"同行的剑士。擅长在前线掩护队友，也能以连续斩击撕开对手的防线。",
	"擅长机械的同行者。灵活切换射击方式，借助浮游炮集中火力。",
	"在风铃渡长大的魔法学徒。她信奉月之女神，喜欢在学舍的课桌上打盹。",
	"住在雪钟镇的笔友。擅长照料伤员，也能在危急时刻救起倒下的同伴。"
]
var section=0
var leaf=0
const OPEN_TIME=.42
const OPEN_SOUND=preload("res://声音/界面音效/旅行笔记/openA.wav")
const CLOSE_SOUND=preload("res://声音/界面音效/旅行笔记/closeC.wav")
# Each pair is the same take, panned in the direction of the moving page.
const TURN_SOUNDS=[
	[preload("res://声音/界面音效/旅行笔记/turnA1_next.wav"),preload("res://声音/界面音效/旅行笔记/turnA1_prev.wav")],
	[preload("res://声音/界面音效/旅行笔记/turnA2_next.wav"),preload("res://声音/界面音效/旅行笔记/turnA2_prev.wav")],
	[preload("res://声音/界面音效/旅行笔记/turnA3_next.wav"),preload("res://声音/界面音效/旅行笔记/turnA3_prev.wav")],
]
var next_take=0
const COVER_FADE=.10
var close_at=-1.
var opened_at=-10.
var turned_at=-10.
var direction=1
var portraits={}
var left_fibers=PackedVector2Array()
var right_fibers=PackedVector2Array()
var title_items=["继续旅行","重新启程","退出游戏"]

func _init():
	var rng=RandomNumberGenerator.new()
	rng.seed=7021
	for i in 840:
		var p=Vector2(rng.randf_range(207.,1392.),rng.randf_range(159.,764.))
		var end=p+Vector2(rng.randf_range(.38,2.7),rng.randf_range(-.5,.5))
		if p.x<800.:
			left_fibers.append(p);left_fibers.append(end)
		else:
			right_fibers.append(p);right_fibers.append(end)

func open(w,idx=0):
	section=idx
	leaf=0
	opened_at=w.clock
	close_at=-1.
	turned_at=-10.
	w.state="bag"
	w.velocity=Vector2.ZERO
	w.selection=0
	w.music.journal_effect(OPEN_SOUND)

func closing():
	return close_at>=0.

func close(w):
	if closing():return
	# Reverse from the current hinge angle, even halfway through opening.
	var remaining=clampf(w.clock-opened_at,0.,OPEN_TIME)
	close_at=w.clock+remaining
	turned_at=-10.
	w.hud.buttons.clear()
	# Keep the impact at cover contact, including an interrupted opening.
	w.music.journal_effect(CLOSE_SOUND,OPEN_TIME-remaining)

func finish_close(w):
	if not closing() or w.clock<close_at+COVER_FADE:return
	close_at=-1.
	w.hud.self_modulate.a=1.
	w._resume()

func count():
	match section:
		0,3:return HEROES.size()
		2:return maxi(1,ceili(Journey.carried.size()/8.))
	return 1

func switch(w,idx,step=0):
	if idx==section and step==0:return
	if step!=0 and count()==1:return
	direction=signi(step if step!=0 else idx-section)
	if step!=0:leaf=posmod(leaf+step,count())
	else:section=idx;leaf=0
	turned_at=w.clock if w.clock-opened_at>=OPEN_TIME else -10.
	w.music.journal_effect(TURN_SOUNDS[next_take][0 if direction>0 else 1])
	next_take=(next_take+1)%TURN_SOUNDS.size()

func choose(w,id):
	if id>=100 and id<105:switch(w,id-100)
	elif id==110:switch(w,section,-1)
	elif id==111:switch(w,section,1)
	elif id>=120 and id<124:switch(w,section,id-120-leaf)
	elif id==130:w._back()

func key(w,code):
	match code:
		KEY_TAB,KEY_I,KEY_E,KEY_ENTER,KEY_SPACE,KEY_Z:w._back()
		KEY_LEFT,KEY_A:switch(w,posmod(section-1,TABS.size()))
		KEY_RIGHT,KEY_D:switch(w,posmod(section+1,TABS.size()))
		KEY_UP,KEY_W,KEY_Q:switch(w,section,-1)
		KEY_DOWN,KEY_S,KEY_R:switch(w,section,1)
		KEY_1,KEY_2,KEY_3,KEY_4,KEY_5:switch(w,code-KEY_1)

func wheel(w,step):
	if count()>1:switch(w,section,step)
	else:switch(w,posmod(section+step,TABS.size()))

func _panel(h,r,col,radius=8.,edge=Color.TRANSPARENT,width=1):
	var box=StyleBoxFlat.new()
	box.bg_color=col
	box.set_corner_radius_all(int(radius))
	box.border_color=edge
	if edge.a>0.:box.set_border_width_all(width)
	box.anti_aliasing=true
	h.draw_style_box(box,r)

func _paper(h,side,offset,col):
	var ps=PackedVector2Array()
	for j in 31:
		var t=j/30.
		ps.append(Vector2(800.+side*608.*t,147.-19.*sin(PI*t)-3.*t+offset))
	for j in range(30,-1,-1):
		var t=j/30.
		ps.append(Vector2(800.+side*608.*t,779.-15.*sin(PI*t)-7.*t+offset))
	h.draw_colored_polygon(ps,col)
	ps.append(ps[0])
	h.draw_polyline(ps,Color("9160398d"),1.,true)

func _leather(h,r):
	_panel(h,Rect2(r.position+Vector2(0,13),r.size),Color("130e128c"),19.)
	_panel(h,r,Color("361d18"),18.,Color("261714"),3)
	_panel(h,r.grow(-5),Color("663a28"),15.,Color("985f3d"),2)
	_panel(h,r.grow(-12),Color("522c20"),10.,Color("c08d54"),1)
	_panel(h,r.grow(-17),Color("522d20"),9.,Color("8d5837"),1)
	for dx in [1.,-1.]:
		for dy in [1.,-1.]:
			var p=Vector2(r.position.x+11 if dx>0 else r.end.x-11,r.position.y+11 if dy>0 else r.end.y-11)
			h._poly([p,p+Vector2(dx*49,0),p+Vector2(dx*18,dy*18),p+Vector2(0,dy*49)],Color("b27b43"))
			Moon.star(h,p+Vector2(8*dx,8*dy),5.5,Color("f6db8c"))

# The right leaf stays in place. Only the front cover and its inside page
# rotate about the spine, so the final pose is the same as the reading pose.
func _hinge(h,span):
	h.draw_set_transform(Vector2(800.*(1.-span),0.),0.,Vector2(span,1.))

func _open_cover(h,span):
	_hinge(h,span)
	_leather(h,Rect2(800,109,642,703))
	var mid=Vector2(1121,439)
	for radius in [117.,122.,151.]:h._ring(mid,radius,Color(GOLD,.42),1.2)
	for i in 12:
		var v=Vector2.from_angle(i*PI/6.)
		Moon.star(h,mid+v*135.,7. if i%3==0 else 3.,GOLD)
	Moon.seal(h,mid,76.,GOLD)
	h._text("旅 行 笔 记",mid.x,mid.y+218,32,GOLD,h.title,1)
	h.draw_set_transform(Vector2.ZERO)

func _binding(h,left):
	_leather(h,Rect2(800.-642.*left,109,642.*(1.+left),703))
	for side in [-1.,1.]:
		if side<0.:
			if left<=0.:continue
			_hinge(h,left)
		for j in range(4,0,-1):_paper(h,side,j*4.,Color("bd945e") if j%2==0 else Color("d9ba84"))
		_paper(h,side,0.,PAPER)
		var x=192. if side<0 else 800.
		Moon.wash(h,Rect2(x,150,608,615),Color("b27d3615") if side<0 else Color("fffcde1f"),Color("fffcde1f") if side<0 else Color("b27d3615"))
		var origin=Vector2(800.+side*573.,176.)
		for y in [174.,736.]:
			var p=Vector2(origin.x,y)
			var d=1. if y<500 else -1.
			h._path([p-Vector2(side*39.,0),p,p+Vector2(0,34.*d)],RULE,1.15)
			Moon.star(h,p+Vector2(-side*7.,7.*d),4.5,Color("ac824e"))
		h.draw_multiline(left_fibers if side<0. else right_fibers,Color("86502727"),1.)
		for j in 2:
			var span=53. if j==0 else 16.
			var shade=Color("65361338") if j==0 else Color("4a271943")
			if side<0.:Moon.wash(h,Rect2(800-span,147,span,630),Color(shade,0.),shade)
			else:Moon.wash(h,Rect2(800,147,span,630),shade,Color(shade,0.))
		h.draw_set_transform(Vector2.ZERO)
	h._rule(800,148,800,780,Color("6b432ea3"),1.2)
	for y in [212.,358.,537.,701.]:
		h._path([Vector2(800.-8.*left,y-5),Vector2(800,y+1),Vector2(809,y-5)],Color("704832"),2.1)
		h._path([Vector2(800.-8.*left,y-3),Vector2(800,y+3),Vector2(809,y-3)],Color("e3bd83"),1.15)
	h._poly([Vector2(823,760),Vector2(856,759),Vector2(866,835),Vector2(847,822),Vector2(831,840)],Color("793126"))
	h._rule(829,772,835,825,Color("cb9163"))
	h._rule(850,772,858,822,Color("cb9163"))

func draw(h):
	var w=h.app
	var elapsed=close_at-w.clock if closing() else w.clock-opened_at
	if closing() and elapsed<=0.:
		# Fade only the closed cover. Never show the bright paper through it.
		h.self_modulate.a=1.-smoothstep(0.,COVER_FADE,-elapsed)
		_open_cover(h,1.)
		return
	var t=clampf(elapsed/OPEN_TIME,0.,1.)
	var projection=cos(t*PI)
	# Cull the edge-on surface below one pixel; never pass a singular transform.
	var left=-projection if projection<-.0015 else 0.
	h.draw_rect(Rect2(0,0,1600,900),Color(.045,.037,.065,.71*smoothstep(.0,.55,t)))
	_binding(h,left)
	match section:
		0:_people(h,left)
		1:pass
		2:_items(h,left)
		3:_skills(h,left)
		4:_quests(h,left)
	_footer(h,left)
	if projection>.0015:_open_cover(h,projection)
	# Extend the tabs from the top edge only after the spine has turned.
	var reveal=smoothstep(.64,1.,t)
	if reveal>.001:
		h.draw_set_transform(Vector2(0.,130.*(1.-reveal)),0.,Vector2(1.,reveal))
		_tabs(h)
		h.draw_set_transform(Vector2.ZERO)
	if t>=1.:
		var flip=clampf((w.clock-turned_at)/.225,0.,1.)
		if flip<1.:
			var span=sin(flip*PI)*206.
			if span>1.:
				var x=800.-span if direction>0 else 800.
				var shade=Color("8b5b3049")
				Moon.wash(h,Rect2(x,149,span,626),Color(shade,0.) if direction>0 else shade,shade if direction>0 else Color(shade,0.))
				var edge=800.+direction*cos(flip*PI)*span
				h._poly([Vector2(800,149),Vector2(edge,140),Vector2(edge,760),Vector2(800,776)],Color("ffecc493"))
	h.draw_set_transform(Vector2.ZERO)
	var pad=w.pad
	h._controls(178,862,[["左右" if pad else "← →","切换栏目"],["LB / RB" if pad else "Q / R","翻页"]],reveal)
	h._controls(1220,862,[["B" if pad else "Tab / Esc","合上"]],reveal)
	if t<1. or closing():h.buttons.clear()
	if not closing() and t>=.46:h.touch(Rect2(1206,837,237,50),130)

func _tabs(h):
	for i in TABS.size():
		var r=Rect2(277+i*217,63,196,67)
		var active=i==section
		var over=r.has_point(h.get_local_mouse_position())
		h.touch(r,100+i)
		var color=Color("874932") if active else (Color("724b34") if over else Color("4c3026"))
		_panel(h,r,color,8.,Color("cf9f67") if active else Color("94704e"),1)
		var x=r.get_center().x
		h._text(TABS[i],x,105,23,HINT if active else Color("e7cba2"),h.strong if active else h.font,1)
		if active:
			Moon.star(h,Vector2(x-68.,97.),6.,GOLD)
			Moon.star(h,Vector2(x+68.,97.),6.,GOLD)
			h._rule(r.position.x+14,121,r.end.x-14,121,GOLD,2.)

func _footer(h,left):
	var page_no=1
	for i in section:
		page_no+=[4,1,maxi(1,ceili(Journey.carried.size()/8.)),4,1][i]
	page_no+=leaf
	for side in [-1.,1.]:
		if side<0.:
			if left<=0.:continue
			_hinge(h,left)
		var cx=800.+side*300.
		h._rule(cx-100,729,cx-35,729,RULE)
		h._rule(cx+35,729,cx+100,729,RULE)
		h._text(str(2*page_no-(1 if side<0 else 0)),cx,735,18,SOFT,h.title,1)
		if count()>1:
			var x=800.+side*531.
			var r=Rect2(x-31.,691,62,62)
			h.touch(r,110 if side<0. else 111)
			var ink=RED if r.has_point(h.get_local_mouse_position()) else SOFT
			h._path([Vector2(x-side*4,715),Vector2(x+side*4,723),Vector2(x-side*4,731)],ink,2.2)
		h.draw_set_transform(Vector2.ZERO)

func _head(h,x,label,icon):
	Moon.icon(h,icon,Vector2(x+14,212),15.5,RED)
	h._text(label,x+46,222,28,INK,h.title)
	h._rule(x,247,x+474,247,RULE)
	Moon.star(h,Vector2(x+474,247),4.,RED)

func _fit(h,s,x,y,w,size,col,face=null,align=0):
	var f=h.font if face==null else face
	var px=mini(size,floori(size*w/maxf(1.,f.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x)))
	h._text(s,x,y,px,col,f,align)

func _paragraph(h,s,x,y,wide,sz=21):
	var line=""
	for ch in s:
		if h.font.get_string_size(line+ch,HORIZONTAL_ALIGNMENT_LEFT,-1,sz).x>wide and ch not in "，。？！、」）":
			h._text(line,x,y,sz,INK)
			line="";y+=sz+14.
		line+=ch
	if line!="":h._text(line,x,y,sz,INK)
	return y

func _portrait(h,id,p):
	if not portraits.has(id):
		var name=Paths.hero(id)+"战斗/h"+str(id)+".png"
		if ResourceLoader.exists(name):portraits[id]=load(name)
	for i in [93.,103.]:h._ring(p,i,Color("a373394e"),1.3)
	for i in 12:
		var v=Vector2.from_angle(i*PI/6.)
		Moon.star(h,p+v*103.,6. if i%3==0 else 3.,Color("aa783e"))
	Moon.moon(h,p+Vector2(63.,-76.),19.,Color("af7e3d"))
	if portraits.has(id):
		var tex=portraits[id]
		var size=tex.get_size()
		size=(size*minf(176./size.x,166./size.y)).round()
		h.draw_texture_rect(tex,Rect2((p-size*.5).round(),size),false)

func _people(h,left):
	var id=HEROES[leaf]
	if left>0.:
		_hinge(h,left)
		_head(h,265,"旅行笔记","feather")
		_portrait(h,id,Vector2(500,395))
		h._text(Rules.NAMES[id],500,561,40,INK,h.title,1)
		h._text(Rules.ROLES[id],500,604,21,RED,h.strong,1)
		_heroes(h,265,663)
		h.draw_set_transform(Vector2.ZERO)
	_head(h,861,"角色信息","book")
	h._text("人物小记",861,310,23,RED,h.strong)
	_paragraph(h,BIO[id],861,359,465.,21)
	h._rule(861,460,1335,460,RULE)
	h._text("战斗基础值",861,513,23,RED,h.strong)
	for i in 3:
		var x=928.+i*168.
		h._text(["生命 HP","技力 SP","速度"][i],x,569,18,SOFT,h.font,1)
		h._text(str(Rules.TEAM[id][i]),x,622,34,TEAL,h.title,1)
		if i<2:h._rule(x+85,553,x+85,624,RULE)
	h._text("爆发技",861,675,19,SOFT)
	h._text(Rules.UT[id],1335,675,22,INK,h.strong,2)

func _heroes(h,x,y):
	for i in HEROES.size():
		var mid=x+57.+i*119.
		var r=Rect2(mid-54.,y-29.,108.,45.)
		h.touch(r,120+i)
		var on=i==leaf
		if on:
			h._rule(mid-33,y+14,mid+33,y+14,RED,1.6)
			Moon.star(h,Vector2(mid,y+14),4.1,RED)
		h._text(Rules.NAMES[HEROES[i]],mid,y,20,RED if on or r.has_point(h.get_local_mouse_position()) else SOFT,h.strong if on else h.font,1)

func _items(h,left):
	if left>0.:
		_hinge(h,left)
		_head(h,265,"随身道具","bag")
		for i in 3:
			var y=308.+i*112.
			Moon.icon(h,["coin","herb","rest"][i],Vector2(281,y-8),15.,RED)
			h._text(["银币","药囊","旅店休息"][i],313,y,22,INK,h.strong)
			h._text([str(Journey.silver),"%d / 3"%Journey.herbs,"精力充沛" if Journey.rested else "尚未休息"][i],738,y,22,TEAL,h.strong,2)
			if i==1:h._text("每只药囊为野外战斗增加一份急救包。",313,y+41,18,SOFT)
			if i==2:h._text("休息后，下一场野外战斗同步值 +15。",313,y+41,18,SOFT)
		h._rule(265,612,739,612,RULE)
		h._text("已开启宝箱",265,668,19,SOFT)
		h._text("%d / %d"%[Journey.opened.size(),Journey.SPOILS.size()],739,668,21,INK,h.strong,2)
		h.draw_set_transform(Vector2.ZERO)
	_head(h,861,"随身物品与纪念","feather")
	var items=Journey.carried.keys().slice(leaf*8,leaf*8+8)
	for i in items.size():
		var y=299.+i*49.
		var item=str(items[i])
		var symbol="feather"
		if "匙" in item:symbol="key"
		elif "票" in item or "信" in item:symbol="letter"
		elif "页" in item or "书" in item or "记" in item:symbol="book"
		elif "石" in item or "符" in item or "片" in item:symbol="crystal"
		elif "铃" in item:symbol="bell"
		Moon.icon(h,symbol,Vector2(877,y-7),12.5,SOFT)
		_fit(h,item,910,y,409.,21,INK)
		h._rule(910,y+16.,1332,y+16.,Color("ae825733"))
	if count()>1:h._text("%d / %d"%[leaf+1,count()],1332,221,18,SOFT,h.font,2)

func _skills(h,left):
	var id=HEROES[leaf]
	if left>0.:
		_hinge(h,left)
		_head(h,265,Rules.NAMES[id]+"的技能","rest")
		_heroes(h,265,679)
	for i in range(0 if left>0. else 4,8):
		if i==4:
			h.draw_set_transform(Vector2.ZERO)
			_head(h,861,"招式与爆发","sword")
		var a=Gear.PRIMARY[id] if i<4 else Gear.SECONDARY[id]
		var move=a[i%4] if i!=7 else Gear.DEFEND
		var x=265. if i<4 else 861.
		var y=299.+(i%4)*97.
		h._text(move[0],x,y,22,RED if i==3 else INK,h.strong)
		var cost="爆发" if i==3 else ("%d SP"%move[3] if move[3]>0 else "无消耗")
		h._text(cost,x+474.,y,18,TEAL,h.font,2)
		_paragraph(h,move[6],x,y+33.,469.,17)
	h._text("同步达到 100 后可使用爆发技。",861,679,18,SOFT)

func _quests(h,left):
	if left>0.:
		_hinge(h,left)
		_head(h,265,"委托记录","bell")
		var s=clampi(Journey.story,0,4)
		h._text("第三声钟",265,317,33,INK,h.title)
		h._text(["未接取","进行中","进行中","进行中","已完成"][s],738,314,19,TEAL,h.strong,2)
		var progress=["在风铃渡集市的石阶旁找琳恩交谈。","出东门，过吊桥，沿石阶登上雁归门。","调查雁归门石拱下的旧铃绳。","回到风铃渡，把小铜铃交给钟楼前的守钟人。","钟声已归，继续在河谷中旅行。"]
		for i in range(s+1):
			var y=382.+i*65.
			if i<s:h._rule(279,y+6,279,y+47,RULE,1.4)
			Moon.star(h,Vector2(279,y-7),8. if i==s else 5.,RED if i==s else SOFT)
			_fit(h,progress[i],302,y,435.,20,INK if i==s else SOFT,h.strong if i==s else h.font)
		h.draw_set_transform(Vector2.ZERO)
	_head(h,861,"旅途见闻","map")
	h._text(Journey.NAMES[Journey.area],861,314,29,INK,h.title)
	_paragraph(h,Journey.quest_text(),861,367,458.,20)
	if Journey.waypoint!="":
		h._text("目的地",861,457,20,SOFT)
		h._text(Journey.NAMES.get(Journey.waypoint,""),1335,457,22,TEAL,h.strong,2)
		_paragraph(h,Journey.roadside(),861,502,465.,20)
	h._rule(861,545,1335,545,RULE)
	for i in 2:
		var y=604.+i*57.
		h._text(["已到访地区","已平息的野外遭遇"][i],861,y,20,SOFT)
		var values=[Journey.discoveries.size(),Journey.ROADS.size()] if i==0 else [Journey.beaten.size(),Journey.PRIZES.size()]
		h._text("%d / %d"%values,1335,y,22,INK,h.strong,2)

func title_screen(h):
	h.draw_rect(Rect2(0,0,1600,900),Color("080d19a1"))
	Moon.curtain(h,530.)
	Moon.seal(h,Vector2(266,165),43.,GOLD)
	h._text("风 铃 渡",267,305,67,HINT,h.title,1)
	h._text("西   陆   行   记",268,366,22,GOLD,h.title,1)
	for i in title_items.size():
		h._row(Rect2(111.,461.+i*72.,315.,59.),title_items[i],i,24)
	h._controls(136,787,[["A" if h.app.pad else "E","确认"],["B" if h.app.pad else "Esc","返回"]])

