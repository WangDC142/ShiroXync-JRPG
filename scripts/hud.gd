extends "res://scripts/field_ui.gd"

func _draw():
	_reset_spells()
	if cinder_layer:cinder_layer.hide()
	if dial_layer:dial_layer.hide()
	if app==null:return
	time=app.global_time
	buttons.clear()
	if app.photo:
		if app.mode=="field":_air(app.field)
		else:_atmosphere()
		if app.writing_photo:return
		if app.photo_feedback_time>.01:
			brush(Rect2(386.,778.,828.,54.),alpha(CARBON,.91),16.,3.)
			glyph("check",430.,805.,27.,GLACIER)
			center(app.photo_feedback,455.,813.,716.,19,RICE,strong)
		elif app.photo_help>.01:
			gradient(Rect2(0.,659.,1600.,241.),Color("0b101a00"),Color("040810df"))
			var archive=app.mode=="archive"
			if archive:
				brush(Rect2(43.,49.,475.,56.),alpha(CARBON,.85),16.,4.)
				glyph("focus",86.,81.,27.,GLACIER)
				txt(app.collection_caption,116.,90.,24,RICE,371.,0,heavy)
			var hints=[["WASD","平移"],["SPACE","定格"],["F10","保存"],["H","隐藏"],["F2","返回"]]
			if archive:
				hints.push_front(["R","姿势"])
				if not app.left_tab or KINDS[app.choice]=="dragon":hints.push_front(["TAB","形态"])
				hints.push_front(["Q E","切换"])
			var width=174.
			for j in hints.size():tab_key(hints[j][0],817.-width*hints.size()*.5+width*j,843.,hints[j][1])
		return

	if app.mode!="field":_atmosphere()
	match app.mode:
		"field":_exploration()
		"title":_title()
		"chapters":_chapters()
		"dialogue":_dialogue()
		"archive":_archive()
		"result":
			if app.overlay=="":_result()
		"ending":_ending()
		"fight":_fight()
	if app.overlay!="":
		buttons.clear()
		_overlay()
	if app.toast_time>0. and app.overlay=="":
		var w=clampf(font.get_string_size(app.toast,HORIZONTAL_ALIGNMENT_LEFT,-1,19).x+81,245,1100)
		var r=Rect2(800-w*.5,127,w,46)
		brush(r,Color("0b101af6"),14.,3.)
		ln(r.position.x+14.,r.end.y,r.position.x+86.,r.end.y-1.,ACC,3.4)
		center(app.toast,r.position.x,157,w,19,RICE,strong)

	if app.intro>0.:
		box(0,0,1600,900,alpha(Color("020713"),minf(1.,app.intro*2.2)))



# Battle overlays use the same selection mark, weight and colours as commands.
func _legend(x,y,key,action):
	var w=dimension(key,small,18.)+10.
	txt(key,x,y,18.,BRASS,w,0,small,true)
	txt(action,x+w+4.,y,18.,MILK,-1,0,strong,true)

func _menu_row(x,y,w,title,icon,selected,index,op="menu"):
	var over=clickable(Rect2(x-15.,y-28.,w+17.,55.),op,index)
	var tint=BRASS if selected else (FROST if over else MILK)
	if selected or over:
		gradient(Rect2(x-11.,y-26.,w+24.,52.),Color("2d5164dc") if selected else Color("223a4fb9"),Color("172d4200"),true)
	if selected:
		_hand(Vector2(x-15.,y),BRASS)
		gradient(Rect2(x-8.,y+25.,w,1.),alpha(BRASS,.8),alpha(BRASS,.0),true)
	glyph(icon,x+22.,y,23.,tint,2.12)
	txt(title,x+55.,y+8.,23.,tint,w-58.,0,strong if selected else font,true)

func _overlay():
	var kind=app.overlay
	var idx=app.menu
	var trail=app.trail_owner!=null
	var confirm_dialog=kind in ["leave","retry","quit"]
	var guide=kind=="guide"
	var log_open=kind=="log"
	var title={"settings":"战斗设置","guide":"战斗指南","log":"战斗记录","leave":"退出演练" if app.in_drill() else ("撤回营地" if trail else "返回标题"),"retry":"重新挑战","quit":"退出游戏","pause":"暂停"}[kind]
	var icon={"settings":"settings","guide":"tip","log":"book","leave":"camp" if trail else "exit","retry":"replay","quit":"exit","pause":"pause"}[kind]
	var width=1328. if guide else (1084. if log_open else (895. if kind=="settings" or confirm_dialog else 742.))
	var x=112.;var y=335. if confirm_dialog else (153. if kind!="pause" else 217.)
	draw_rect(DUMMY_SIZE,Color("04091675") if guide or log_open or app.mode!="fight" else Color("04091633"))
	gradient(Rect2(0,0,width,900.),Color("071220f7"),Color("08132209"),true)
	gradient(Rect2(0,0,width*.92,900.),Color("061120df"),Color("09142500"),true)
	if log_open or guide:gradient(Rect2(0,0,width,900.),Color("0712228f"),Color("08142700"),true)
	glyph(icon,x+17.,y-12.,31.,BRASS,2.53)
	txt(title,x+52.,y,36.,FROST,344.,0,heavy,true)
	_pip(Vector2(x+3.,y+32.),3.3,BRASS)
	gradient(Rect2(x+4.,y+32.,width*.58,1.2),alpha(BRASS,.79),alpha(BRASS,.0),true)
	var back=clickable(Rect2(1442.,30.,124.,51.),"resume")
	var back_ink=BRASS if back else FROST
	_fade_strip(1443.,34.,123.,41.,Color("071426b2"),.24)
	glyph("back",1478.,55.,19.,back_ink)
	txt("B" if app.using_pad else "ESC",1500.,61.,18.,back_ink,53.,0,small,true)
	var enter="A" if app.using_pad else "Enter"
	var esc="B" if app.using_pad else "Esc"
	var across="D-PAD" if app.using_pad else "A  D"
	var vertical="D-PAD" if app.using_pad else "W  S"
	match kind:
		"pause":
			var labels=["继续战斗","战斗指南","战斗设置","重新挑战","退出演练" if app.in_drill() else ("撤回营地" if trail else "返回标题")]
			for j in labels.size():
				_menu_row(x+12.,302.+j*63.,320.,labels[j],["go","tip","settings","replay","camp" if trail else "exit"][j],j==idx,j)
			glyph("pin",x+15.,665.,21.,WATER)
			txt(operation_place()+"  /  "+operation_title(),x+37.,672.,19.,MILK,478.,0,strong,true)
			_legend(x,820.,enter,"确认");_legend(x+158.,820.,esc,"返回")
		"settings":
			var names=["背景音乐","音效","战斗速度","减弱运镜","全屏","静止待机","完成"]
			var icons=["rhythm","sound","skip","focus","screen","snow","back"]
			var shorts=["%d%%"%(10*app.sound_levels[0]),"%d%%"%(10*app.sound_levels[1]),str(app.speed)+"×","开" if app.reduce_motion else "关","开" if app.fullscreen else "关","开" if app.still_idle else "关",""]
			for j in 7:
				var px=x+12.;var py=243.+63.*j
				_menu_row(px,py,466.,names[j],icons[j],j==idx,j)
				if j==6:continue
				var col=BRASS if j==idx else FROST
				if j<2:
					for k in 10:box(px+286.+k*9.,py+2.-k*1.2,6.,5.+k*1.2,WATER if k<app.sound_levels[j] else Color("42566a"))
					right(shorts[j],px+371.,py+7.,59.,20.,col,small)
				else:center(shorts[j],px+287.,py+7.,132.,21.,col,strong,true)
				for d in [-1,1]:
					var cx=px+352.+d*99.
					var hot_arrow=clickable(Rect2(cx-21.,py-23.,43.,46.),"adjust_down" if d<0 else "adjust_up",j)
					glyph("prev" if d<0 else "next",cx,py,17.,BRASS if hot_arrow else col)
			var tips=["调整背景音乐音量","调整打击、破盾和菜单音量","切换正常速度与二倍速","减少镜头震动和推进","切换窗口与全屏显示","停止待机浮动，保留出招和换位","保存并返回"]
			txt(tips[idx],x+11.,717.,20.,MILK,575.,0,strong,true)
			_legend(x,820.,across,"调整");_legend(x+171.,820.,esc,"返回")
		"guide":
			var duel=app.mode=="fight" and app.battle.units[4].get("duel",false)
			var pages=Story.HELP
			if duel:
				pages=pages.duplicate()
				pages[4]=["代码巨龙","每过一道刻度，巨龙就会换形并改变弱点。三种形态分别记录。换形不会解除破防。","看到雷阵或坠星，优先用多段弱点攻击破盾。来不及时，让律切到双刀页展开掩护阵列，或让目标防御。"]
			var topic=pages[idx]
			var ids=["sword","guard","level","learn","mask"]
			for j in 5:
				_menu_row(x+10.,270.+j*67.,257.,pages[j][0],ids[j],idx==j,j,"set_menu")
			var tx=458.
			var col=alpha(FROST,.98)
			_fade_strip(tx-85.,213.,814.,443.,Color("0817299a"),.12)
			txt("%02d   /   05"%(idx+1),tx,263.,18.,BRASS,140.,0,small,true)
			txt(topic[0],tx,307.,30.,FROST,477.,0,strong,true)
			var last=paragraph(topic[1],tx,362.,621.,21.,col,10.,strong)
			paragraph(topic[2],tx,last+43.,621.,20.,MILK,10.,strong)
			var ty=584.
			match idx:
				0:
					_legend(tx,ty,vertical,"指令")
					_legend(tx+154.,ty,across,"目标")
					_legend(tx+312.,ty,enter,"确认")
				1:
					for j in Rules.ELEMENTS.size():
						var el=Rules.ELEMENTS[j]
						var xx=tx+14.+(j if j<6 else j-6)*103.
						var yy=ty+(-24. if j<6 else 25.)
						symbol(el,Vector2(xx,yy-6.),12.,E[el])
						txt(el,xx+20.,yy,18.,E[el],70.,0,strong,true)
				2:
					for k in 5:_pip(Vector2(tx+9.+k*24.,ty-8.),8.,BRASS if k<3 else METAL)
					txt("每次最多使用 3 BP",tx+157.,ty,19.,BRASS,-1,0,strong,true)
				3:
					for j in 4:sprite("h"+str(j+4),Rect2(tx+7.+j*118.,527.,87.,95.))
				4:
					glyph("mask",tx+19.,ty-6.,27.,RUST)
					txt("破盾可打断雷阵与坠星" if duel else "反扑前可用多段攻击破盾",tx+49.,ty,19.,BRASS,-1,0,strong,true)
			var next=clickable(Rect2(895.,666.,199.,54.),"confirm")
			var ink=FROST if next else BRASS
			txt("下一页" if idx<4 else "关闭",940.,702.,21.,ink,105.,0,strong,true)
			glyph("next" if idx<4 else "check",1049.,695.,19.,ink)
			_legend(x,820.,vertical,"切换");_legend(x+175.,820.,enter,"翻页");_legend(x+345.,820.,esc,"返回")
		"log":
			var events=app.battle_log()
			var bottom=mini(events.size(),idx+9)
			if events.is_empty():txt("还没有行动记录",x+13.,262.,22.,MIST,-1,0,strong,true)
			for j in range(idx,bottom):
				var py=245.+(j-idx)*56.
				if j==0:_pip(Vector2(x+5.,py-7.),4.6,BRASS)
				txt(events[j],x+26.,py,20.,BRASS if j==0 else MILK,773.,0,strong,true)
				gradient(Rect2(x+24.,py+18.,753.,1.),Color("adceeb38"),Color("adceeb00"),true)
			if events.size()>9:
				txt("%d – %d  /  %d"%[idx+1,bottom,events.size()],x+562.,146.,19.,MIST,179.,0,small)
				for d in [-1,1]:
					var px=x+713.+d*30.
					var browse=clickable(Rect2(px-25.,759.,51.,52.),"browse",d)
					glyph("prev" if d<0 else "next",px,785.,19.,BRASS if browse else FROST)
				_legend(x,820.,vertical,"翻阅")
			_legend(x+(167. if events.size()>9 else 0.),820.,esc,"返回")
		_:
			var prompts={"quit":"探索进度会自动保存。确定退出游戏吗？","leave":"回到对手列表，保留物资和探索进度。" if app.in_drill() else ("保留战前状态和物资，返回林道营地。" if trail else "将放弃本次战斗进度。"),"retry":"从第一回合重来，保留本场已探明的弱点。"}
			txt(prompts[kind],x+6.,425.,23.,MILK,664.,0,strong,true)
			for j in 2:_menu_row(x+16.+j*205.,517.,173.,"取消" if j==0 else "确认","back" if j==0 else "check",idx==j,j)
			_legend(x,820.,across,"选择");_legend(x+166.,820.,enter,"确定")
