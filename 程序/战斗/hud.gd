extends "res://程序/战斗/selection.gd"

const HELP=[
	["行动与选敌","左上显示接下来 8 次行动。行动值降至 0 即可出招。每次出招后等待 10000 ÷ 速度，开局等待减半。速度快的角色能多次行动。","每 150 行动值换回合，双箭头标出交界。先选指令再选目标，R 或 L3 切换武器，7 快选研习技。"],
	["弱点与破防","命中后揭开问号。武器与属性各削 1 盾，双弱点每击削 2 盾。原阵容重试时保留已探明的弱点。","破防后，敌人本回合和下回合无法行动，承伤变为 175%。下下回合护盾回满。"],
	["增幅与防御","用 Q / E 分配最多 3 点 BP。每点让普攻多打一次，或让专技的伤害、治疗提高 50%。","本轮没有消耗 BP，下轮获得 1 点，最多储存 5 点。普攻回 4 SP。防御减伤 65%，回 12 SP，下次等待减半。"],
	["同步与爆发","出招、受击与破防都能积累同步。达到 100 点即可选择金色的爆发技，立即换装并施放绝技。","爆发后两次行动的输出与治疗提高 35%。急救包不受增幅影响。绘茉可用生命回路或爆发救起队员。"],
	["进食与反扑","正在进食的巡游兽会汲取全队生命。一旦挨打，它就会改为对全队发动更猛烈的反扑。","趁它行动前击破护盾即可阻止反扑。来不及时，让律使用掩护阵列，或让濒危队员先防御。"]
]


func _draw():
	_reset_spells()
	if lunar_disc:lunar_disc.hide()
	if lunar_gate:lunar_gate.hide()
	if lunar_field:lunar_field.hide()
	if cinder_layer:cinder_layer.hide()
	if dial_layer:dial_layer.hide()
	if app==null:return
	time=app.global_time
	buttons.clear()
	if app.photo:
		if app.stage.quarry:_quarry_visuals(app.battle.units[4])
		# The support drone is part of the loadout, including in clean F2
		# pictures. Scale the same formation offset with the viewfinder.
		if app.mode=="fight" and app.battle.units[3].hp>0 and app.battle.units[3].style==0:
			call("_pilot")
		if app.writing_photo:return
		if app.photo_feedback_time>.01:
			brush(Rect2(386.,778.,828.,54.),alpha(CARBON,.91),16.,3.)
			glyph("check",430.,805.,27.,GLACIER)
			center(app.photo_feedback,455.,813.,716.,19,RICE,strong)
		elif app.photo_help>.01:
			gradient(Rect2(0.,659.,1600.,241.),Color("0b101a00"),Color("040810df"))
			var hints=[["WASD","平移"],["SPACE","定格"],["F10","保存"],["H","隐藏"],["F2","返回"]]
			var width=174.
			for j in hints.size():tab_key(hints[j][0],817.-width*hints.size()*.5+width*j,843.,hints[j][1])
		return

	match app.mode:
		"select":_selection()
		"result":
			if app.overlay=="":_result()
		"fight":
			if app.planner!=null:_plan_screen(app.planner)
			else:_fight()
	if app.overlay!="":
		buttons.clear()
		_overlay()
	if app.toast_time>0. and app.overlay=="":
		var w=clampf(font.get_string_size(app.toast,HORIZONTAL_ALIGNMENT_LEFT,-1,19).x+81,245,1100)
		var r=Rect2(800-w*.5,712. if app.mode=="select" else 127.,w,46)
		brush(r,Color("0b101af6"),14.,3.)
		ln(r.position.x+14.,r.end.y,r.position.x+86.,r.end.y-1.,ACC,3.4)
		center(app.toast,r.position.x,r.position.y+30.,w,19,RICE,strong)

	if app.intro>0.:
		box(0,0,1600,900,alpha(Color("020713"),minf(1.,app.intro*2.2)))


# Battle overlays use the same selection mark, weight and colours as commands.
func _legend(x,y,key,action):
	var w=dimension(key,small,18.)+10.
	txt(key,x,y,18.,BRASS,w,0,small,true)
	txt(action,x+w+4.,y,18.,MILK,-1,0,strong,true)

func _menu_row(x,y,w,title,icon,selected,index,op="menu"):
	var rect=Rect2(x-15.,y-28.,w+17.,55.)
	var over=clickable(rect,op,index)
	var tint=BRASS if selected else (FROST if over else MILK)
	if selected or over:Moon.strip(self,rect,selected)
	if selected:Moon.star(self,Vector2(x-26.,y),5.6,BRASS)
	glyph(icon,x+22.,y,23.,tint if selected else MIST,1.95)
	txt(title,x+55.,y+8.,22.,tint,w-58.,0,strong if selected else font)

func _overlay():
	var kind=app.overlay
	var idx=app.menu
	var confirm_dialog=kind in ["leave","retry"]
	var guide=kind=="guide"
	var log_open=kind=="log"
	var title={"audio":"声音设置","settings":"战斗设置","guide":"战斗指南","log":"战斗记录","leave":Journey.battle_exit() if app.story_fight else "重新选择","retry":"重新挑战","pause":"暂停"}[kind]
	var width=1328. if guide else (1084. if log_open else (895. if kind in ["settings","audio"] or confirm_dialog else 742.))
	var x=112.;var y=335. if confirm_dialog else (153. if kind!="pause" else 217.)
	Moon.curtain(self,width-166.)
	Moon.seal(self,Vector2(x+18.,y-13.),22.,BRASS)
	txt(title,x+64.,y,37.,FROST,405.,0,journal_face)
	gradient(Rect2(x+4.,y+32.,width*.58,1.2),Moon.LINE,alpha(BRASS,.0),true)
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
			var labels=["继续战斗","战斗指南","战斗设置","重新挑战",Journey.battle_exit() if app.story_fight else "重新选择"]
			for j in labels.size():
				_menu_row(x+12.,302.+j*63.,320.,labels[j],["go","tip","settings","replay","squad"][j],j==idx,j)
			glyph("pin",x+15.,665.,21.,WATER)
			txt(operation_place()+"  /  "+operation_title(),x+37.,672.,19.,MILK,478.,0,strong,true)
			_legend(x,820.,enter,"确认");_legend(x+158.,820.,esc,"返回")
		"settings","audio":
			var audio=kind=="audio"
			var names=["声音设置","战斗速度","减弱运镜","全屏","静止待机","完成"]
			var icons=["sound","skip","focus","screen","snow","back"]
			var shorts=["进入",str(app.speed)+"×","开" if app.reduce_motion else "关","开" if app.fullscreen else "关","开" if app.still_idle else "关",""]
			var tips=["分别调节音乐、音效和环境音","切换正常速度与二倍速","减少镜头震动和推进","切换窗口与全屏显示","停止待机浮动，保留出招和换位","保存并返回"]
			if audio:
				names=["声音总开关","音乐音量","音效音量","环境音量","返回"]
				icons=["sound","rhythm","sound","pin","back"]
				shorts=["关" if app.muted else "开","","","",""]
				tips=["关闭总开关会保留各项音量","探索和战斗配乐 · 确认恢复 50%","脚步、木门、菜单和战斗 · 确认恢复 70%","风声、水流等环境声 · 确认恢复 70%","返回战斗设置"]
				for i in 3:shorts[i+1]="%d%%"%(10*app.sound_levels[i])
			for j in names.size():
				var px=x+12.;var py=243.+63.*j
				_menu_row(px,py,466.,names[j],icons[j],j==idx,j)
				if j==names.size()-1:continue
				var col=BRASS if j==idx else FROST
				if audio and j>0:
					for k in 10:box(px+286.+k*9.,py+2.-k*1.2,6.,5.+k*1.2,WATER if k<app.sound_levels[j-1] else Color("42566a"))
					right(shorts[j],px+371.,py+7.,59.,20.,col,small)
				else:center(shorts[j],px+287.,py+7.,132.,21.,col,strong,true)
				if not audio and j==0:continue
				for d in [-1,1]:
					var cx=px+352.+d*99.
					var hot_arrow=clickable(Rect2(cx-21.,py-23.,43.,46.),"adjust_down" if d<0 else "adjust_up",j)
					glyph("prev" if d<0 else "next",cx,py,17.,BRASS if hot_arrow else col)
			txt(tips[idx],x+11.,717.,20.,MILK,575.,0,strong,true)
			_legend(x,820.,across,"调整");_legend(x+171.,820.,esc,"返回")
		"guide":
			var duel=app.mode=="fight" and app.battle.units[4].get("duel",false)
			var quarry=app.mode=="fight" and app.battle.units[4].get("quarry",false)
			var pages=HELP
			if duel:
				pages=pages.duplicate()
				pages[4]=["代码巨龙","每过一道刻度，巨龙就会换形并改变弱点。三种形态分别记录。换形不会解除破防。","看到雷阵或坠星，优先用多段弱点攻击破盾。来不及时，让律切到双刀页展开掩护阵列，或让目标防御。"]
			if quarry:
				pages=pages.duplicate()
				pages[4]=["白熊与炉心","盯住肩部的侵蚀。用不同武器与属性探明弱点，连续命中就能破盾。结冰时，白熊会汲取货橇上的炉火。","重压落下前用多段攻击破盾。来不及就防御，或让律使用掩护阵列。核心外露后，集中攻击核心。"]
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
					txt("破盾可打断雷阵与坠星" if duel else ("破盾可打断汲取与重压" if quarry else "反扑前可用多段攻击破盾"),tx+49.,ty,19.,BRASS,-1,0,strong,true)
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
			var prompts={"leave":"暂时撤退并"+Journey.battle_exit()+"？" if app.story_fight else "结束本场战斗，回到阵容选择？","retry":"从第一回合重来，保留本场已探明的弱点。"}
			txt(prompts[kind],x+6.,425.,23.,MILK,664.,0,strong,true)
			for j in 2:_menu_row(x+16.+j*205.,517.,173.,"取消" if j==0 else "确认","back" if j==0 else "check",idx==j,j)
			_legend(x,820.,across,"选择");_legend(x+166.,820.,enter,"确定")

const RoundRules=preload("res://程序/战斗/round_rules.gd")
const PLAN_BG=Color("091b2bf5")
const PLAN_GOLD=Color("f7d69c")
const PLAN_AQUA=Color("93e1dc")
const PLAN_RED=Color("ffab90")
func _plan_button(x,y,w,h,label,id,on=false,tint=PLAN_AQUA,sz=18):
	var r=Rect2(x,y,w,h)
	var over=clickable(r,"plan",id)
	var ink=PLAN_GOLD if over else tint
	cutbox(r,ink if on else (Color("244458") if over else Color("122c3e")),alpha(ink,.95 if on or over else .34),6.,1.4)
	center(label,x+2,y+h*.5+sz*.34,w-4,sz,Color("0d2333") if on else ink,strong)

func _plan_screen(p):
	var s=p.snapshot
	var act=not app.ev.is_empty()
	var u=app.ev.shown if act else app.battle.units
	var f=u[4]
	var editing=p.phase=="plan"
	var playing=p.phase=="play"
	var rr=p.preview if editing else p.result
	var cancels=rr.get("cancelled",{}) if editing else p.cancelled
	if app.stage.cinema!="":_dragon_cue(f)
	else:
		if u[3].hp>0 and (not act or app.ev.actor!=3) and (not act or not app.ev.burst):_pilot()
		if act:
			if app.ev.actor<4:_hero_action(app.ev)
			_effects(app.ev,app.progress)
		else:_beast_idle(u)
		if p.field>0 and not act:
			var ground=app.stage.at(2,.0)
			draw_set_transform(ground,0.,Vector2(1.,.32))
			for radius in [75.,87.]:draw_arc(Vector2.ZERO,radius,0.,TAU,64,Color("b49df5bb"),3.)
			for j in 8:
				var v=Vector2.from_angle(time*.32+TAU*j/8.)
				draw_line(v*68.,v*94.,Color("ddccffcd"),3.)
			draw_set_transform(Vector2.ZERO)
		if p.charge>0 and f.hp>0 and not act:
			var tip=app.stage.at(4,.73)+Vector2(94.,0.)
			for j in 3:
				draw_arc(tip,14.+j*6.+sin(time*4.)*2.,0.,TAU,32,alpha(PLAN_RED,.85-j*.22),2.)
			center("咽喉暴露",tip.x-64,tip.y-32,128,18,PLAN_RED,strong,true)
	if p.announce>0. and editing:
		_round_strip(p,u,cancels)
		return
	gradient(Rect2(0,0,1600,151),Color("07101dc1"),Color("08122000"))
	for i in 4:
		_party_card(u[i],editing and p.focus==i,false,false)
		if editing and u[i].hp>0:
			var at=app.stage.at(i)
			var h=app.stage.height_at(i)
			clickable(Rect2(at.x-58,at.y-h,116,h+12),"plan",i)
			if i==p.focus:
				_hand(at+Vector2(-62.,-h*.55),BRASS)
				draw_set_transform(at+Vector2(0,2),0.,Vector2(1.,.3))
				draw_arc(Vector2.ZERO,44.,0.,TAU,48,alpha(BRASS,.83),3.4)
				draw_set_transform(Vector2.ZERO)
	if not act and app.stage.cinema=="":
		_fade_strip(75,608,510,86,Color("091721bf"),.21)
		txt("代码巨龙",144,636,21,FROST,111,0,heavy,true)
		txt(app.Dragon.PHASES[f.phase-1],253,635,17,PLAN_AQUA,78,0,strong,true)
		right("%d / %d"%[f.hp,f.max_hp],321,636,145,19,FROST,small)
		box(145,645,320,4,MUTED_INK)
		box(145,645,320.*f.hp/f.max_hp,4,PLAN_AQUA)
		battle_shield(Vector2(162,671),f.shield,f.broken,false)
		txt("弱点   "+("、".join(f.known) if f.known else "？"),194,677,17,MILK,286,0,strong,true)
	if p.field>0:center("月光阵  ·  剩余 %d 轮"%p.field,640,48,320,18,PLAN_AQUA,strong,true)
	if editing:_plan_edit(p)
	elif playing:
		center(p.banner,90,773,1420,28,PLAN_GOLD,heavy)
		if p.wait>0. and p.cursor>0:
			var cue=p.result.events[p.cursor-1]
			var pos=app.stage.at(cue.actor,.52)
			var t=1.-p.wait/.79
			var tint=PLAN_RED if cue.actor==4 else TEAM_INK[cue.actor]
			draw_arc(pos,42.+t*61.,0.,TAU,48,alpha(tint,1.-t),3.)
			center(cue.label,pos.x-202.,pos.y-56.-t*42.,404.,22,tint,heavy,true)
		_plan_button(513,813,180,52,"继续" if p.paused else "暂停  Space",80)
		_plan_button(708,813,180,52,"%d × 速度"%app.speed,81)
		_plan_button(903,813,180,52,"跳过  S",82)
	else:
		_fade_strip(435,728,730,138,Color("071522df"),.24)
		center(p.banner,440,779,720,32,PLAN_GOLD,heavy,true)
		_plan_button(680,799,240,52,"返回选敌   Space",99,true,BRASS)
	_round_strip(p,u,cancels)
	if playing:_plan_button(1426,819,148,42,"返回选敌",99)

func _round_strip(p,u,cancels):
	var s=p.snapshot
	var editing=p.phase=="plan"
	var order=p.display_order if editing else p.result.order
	var opening=p.announce>0.
	var t=1.-smoothstep(0.,.60,p.announce) if not app.reduce_motion else float(not opening)
	var mid=Vector2(800,444)
	var first=Vector2(109,47)
	var spacing=65.
	var scale=lerpf(1.65,1.,t)
	var start=mid-Vector2((order.size()-1)*spacing*.825,0.)
	var origin=start.lerp(first,t)
	var title_at=Vector2(800,343).lerp(Vector2(44,43),t)
	if opening:
		box(0,0,1600,900,alpha(Color("040f1c"),.34*(1.-t)))
		_fade_strip(origin.x-148*scale,origin.y-88*scale,(296+(order.size()-1)*spacing)*scale,160*scale,alpha(Color("081526"),.83*(1.-t)),.21)
		_rime_line(origin.x-80*scale,origin.y+70*scale,(160+(order.size()-1)*spacing)*scale,alpha(BRASS,.64*(1.-t)))
	if t<.99:
		center("第 %d 回合"%s.round,title_at.x-180,title_at.y+10,360,lerpf(38.,22.,t),BRASS,heavy,true)
	else:
		center("回合",12,37,62,16,MIST,strong,true)
		center("%02d"%s.round,12,65,62,26,FROST,small,true)
		center("速度",12,100,62,15,MIST,strong,true)
	_rime_line(origin.x-33*scale,origin.y,(66+(order.size()-1)*spacing)*scale,Color("e7d7aa70"))
	var hovered=-1
	var anchor=Vector2.ZERO
	for i in order.size():
		var k=order[i]
		var id=s.slots[k].owner
		var offset=p.slot_x.get(k,float(i)) if editing else float(i)
		var loc=origin+Vector2(offset*spacing*scale,0)
		if editing and p.moving>0. and not opening:
			var distance=float(i)-p.slot_from.get(k,float(i))
			loc.y+=signf(distance)*22.*sin(PI*p.moving/.23)
		var bounds=Rect2(loc.x-31,loc.y-31,62,62 if p.moving>0. else 86)
		var over=not opening and bounds.has_point(p.pointer)
		if not opening:clickable(bounds,"portrait",k)
		if over:
			hovered=k
			anchor=loc
		var active=over or (not opening and editing and k==p.focus) or (not app.ev.is_empty() and app.ev.slot==k)
		var ink=BRASS if active else (WATER if k<4 else RUST)
		var r=(29. if active else 24.)*scale
		_pip(loc,r+4.,Color("101d2dcc"))
		_pip(loc,r+1.45,ink)
		_pip(loc,r,Color("172e43") if k<4 else Color("422633"))
		var side=r*1.48
		sprite("h"+str(id) if k<4 else u[id].kind,Rect2(loc-Vector2(side*.5,side*.54),Vector2.ONE*side))
		if k>=4:
			var mark=loc+Vector2(17,15)*scale
			_pip(mark,10*scale,Color("572530"))
			center("Ⅰ" if k==4 else "Ⅱ",mark.x-16,mark.y+5*scale,32,13*scale,PLAN_RED,strong,true)
		elif p.draft.has(k) and not opening:glyph("check",loc.x+18,loc.y+17,15,HERB)
		if cancels.has(k):
			if editing and p.preview.get("uncertain",false):center("？",loc.x-16,loc.y+8,32,24,BRASS,heavy,true)
			else:
				for dy in [-1,1]:ln(loc.x-16,loc.y-16*dy,loc.x+16,loc.y+16*dy,RUST,3.)
		if t<.99:
			center(u[id].name if k<4 else "巨龙",loc.x-52,loc.y+48*scale,104,18*scale*.78,ink,strong,true)
		else:
			if p.moving<=0.:center(str(s.slots[k].speed),loc.x-26,100,52,16,ink,small,true)
	if hovered>=0:_round_tip(p,hovered,anchor,cancels)

func _round_tip(p,k,loc,cancels):
	var s=p.snapshot
	var a=s.units[mini(k,4)]
	var heading=a.name
	var detail="尚未下令 · 点击头像选择角色"
	var extra=""
	if k>=4:
		var intent=s.slots[k].intent
		heading+="  "+("Ⅰ" if k==4 else "Ⅱ")+"    /    "+intent.label
		detail=intent.rule
		if intent.mode=="prepare":extra="下一轮释放赤噪吐息，咽喉暴露"
		else:
			var total=0
			for v in app.Dragon.MOVES[intent.mode][1]:total+=roundi(v*.95*RoundRules.POSITION_POWER*[1.,1.055,1.095][a.phase-1])
			extra="招式总威力 %d    /    "%total+{"talon":"截剑或破盾","prism":"破盾","breath":"瞄准咽喉或魔法对抗"}.get(intent.mode,"魔法对抗或破盾")
	elif p.draft.has(k):
		var c=p.draft[k]
		var m=RoundRules.skill(a,c)
		heading+="    /    "+m.label
		detail=m.desc
		var aim="巨龙"
		if m.scope=="allies":aim="全队"
		if m.scope=="self":aim="自身"
		if m.scope=="ally" or m.variant in ["预防护盾","生命维持"]:aim=s.units[c.target].name
		if c.bind>=4:aim=s.slots[c.bind].intent.label
		if m.variant in ["压制","抵消"]:heading+=" · "+m.name
		if m.variant=="警戒射击":aim=["开始蓄力","剩一盾",s.units[c.target].name+"受击前"][c.condition]
		if m.variant=="月光阵":aim="全场"
		if m.variant=="预置治疗":aim+=" · "+["50%","75%","30%"][c.condition]
		var fee=p.preview.reserve.get(k,[m.cost,m.bp+c.rush])
		extra="%s    /    %d SP   %d BP"%[aim,fee[0],fee[1]]
		if c.rush:extra+="   抢先 %d BP"%c.rush
		if c.boost:extra+="   增幅 %d BP"%c.boost
	if cancels.has(k):extra=("可能取消" if p.phase=="plan" and p.preview.get("uncertain",false) else "取消")+" · "+cancels[k]
	var x=maxf(18.,loc.x-153.)
	cutbox(Rect2(x,135,407,114),Color("091626f7"),alpha(BRASS,.62),8.,1.)
	_pip(Vector2(loc.x,136),5,BRASS)
	txt(heading,x+20,168,21,BRASS,370,0,heavy)
	txt(detail,x+20,200,17,FROST,368,0,font)
	txt(extra,x+20,230,16,WATER,368,0,strong)

func _plan_link(x,y,w,label,id,tint=MIST):
	var over=clickable(Rect2(x,y-25,w,37),"plan",id)
	center(label,x,y,w,17,BRASS if over else tint,strong,true)
	if over:_rime_line(x,y+8,w,BRASS)

func _plan_edit(p):
	var a=p.snapshot.units[p.focus]
	var c=p.draft.get(p.focus,RoundRules.command())
	var m=RoundRules.skill(a,c)
	var v=m.variant
	var x=799.
	var w=270.
	var step=42. if p.page=="skills" else 53.
	var entries=p.entries()
	var y=274. if p.page=="skills" else 310.
	var h=step*entries.size()
	var selected=p.draft.has(p.focus)
	var tab={"main":"指令","skills":"技能","items":"道具","exit":"离开战斗"}[p.page]
	_fade_strip(x-27,y-88,w+54,78,Color("091827dc"),.14)
	center(a.name+"   ·   "+tab,x,y-61,w,21,BRASS,heavy,true)
	_plan_link(x+3,y-24,111,"抢先  "+str(c.rush)+" BP",44,BRASS if c.rush else WATER)
	var after="延后" if c.after<0 else "跟随 "+(p.snapshot.slots[c.after].intent.label if c.after>=4 else p.snapshot.units[c.after].name)
	_plan_link(x+119,y-24,150,after,24,BRASS if c.after>=0 else WATER)
	gradient(Rect2(x-4,y-3,w+8,h+6),Color("081221ed"),Color("0d1c2adb"))
	for edge in [y-3.,y+h+3.]:_rime_line(x-20.,edge,w+40.,Color("c8dce588"))
	var hint=""
	for i in entries.size():
		var cy=y+step*(i+.5)
		var on=i==p.row
		var op=entries[i]
		var ink=BRASS if on else FROST
		clickable(Rect2(x-4,y+i*step,w+8,step),"row",op)
		if on:
			gradient(Rect2(x-12,cy-step*.47,w+22,step*.94),Color("2d5164f7"),Color("122638f4"),true)
			for dy in [-1,1]:ln(x-12,cy+dy*step*.47,x+w+10,cy+dy*step*.47,alpha(BRASS,.68),1.)
			_hand(Vector2(x-16,cy),BRASS)
		if p.page=="main":
			if i==2:symbol("防御",Vector2(x+22,cy),10.,WATER)
			else:glyph(["sword","flurry","","bag","prev"][i],x+22,cy,21.,WATER)
			txt(["攻击","技能","防御","道具","逃跑"][i],x+49,cy+7,21,ink,138,0,strong if on else font)
			if i in [1,3]:glyph("next",x+w-21,cy,15.,ink)
			if on:hint=[RoundRules.skill(a,RoundRules.command()).desc,"查看招式及职业用法","本轮减伤 65%，恢复 12 SP，下轮提前","使用急救包救起或治疗队友","返回自由对战选敌页"][i]
		elif p.page=="exit" or op==41:
			center(("继续战斗" if op==41 else "确认逃跑") if p.page=="exit" else "Esc  返回",x,cy+7,w,19,ink,strong,true)
		else:
			var skill=RoundRules.skill(a,RoundRules.command(op-10))
			var cost=("%d SP"%skill.cost if skill.cost else "")+("  %d BP"%skill.bp if skill.bp else "")
			if op==15:cost="× %d"%p.kit_count
			if skill.cost>a.sp or skill.bp+c.rush>mini(a.bp,3):ink=MIST
			if on:hint=skill.desc
			symbol("kit" if op==15 else ("burst" if op==14 else skill.element),Vector2(x+21,cy),10.,WATER)
			txt(skill.label,x+44,cy+7,19,ink,115,0,strong if on else font)
			right(cost,x+147,cy+6,112,16,WATER,strong)
		if selected and c.index==op-10:glyph("check",x+w+21,cy,18.,HERB)
	var base=y+h+10
	_fade_strip(x-38,base,w+76,39,Color("071522e3"),.12)
	center(hint,x-14,base+26,w+28,16,MILK,font,true)
	if selected:
		var fee=p.preview.reserve.get(p.focus,[0,0])
		_fade_strip(x-36,base+43,w+72,39,Color("091727ec"),.11)
		center("已选  "+m.label+"    %d SP · %d BP"%[fee[0],fee[1]],x-10,base+69,w+20,17,BRASS,strong,true)
		var opts=[]
		if c.index<6 and m.boostable:opts.append(["增幅 +%d"%c.boost,25])
		if v in ["预置治疗","预防护盾","生命维持","警戒射击"] or m.scope=="ally":
			opts.append(["目标 "+p.snapshot.units[c.target].name,26])
			if v=="":opts.append(["严格锁定" if c.strict else "自动转移",31])
		if v in ["截剑式","精准瞄准","压制射击","抵消","压制"]:opts.append([p.snapshot.slots[c.bind].intent.label if c.bind>=4 else "选择敌招",27])
		if v in ["抵消","压制"]:opts.append_array([[m.name+" "+str(m.strength),29],["转普通施法" if c.fallback else "落空退款",30]])
		if v in ["预置治疗","警戒射击"]:opts.append([(["低于 50%","低于 75%","低于 30%"] if v=="预置治疗" else ["开始蓄力","剩一盾","队友受击前"])[c.condition],28])
		for j in opts.size():
			var width=375./opts.size()
			_plan_button(x+w*.5-187.5+width*j,base+86,width-5,36,opts[j][0],opts[j][1],false,PLAN_AQUA,16)
	gradient(Rect2(0,752,1600,148),Color("05121e00"),Color("050e1bec"))
	_plan_link(22,809,115,"自动规划",72,WATER)
	_plan_link(137,809,115,"沿用上轮",76)
	_plan_link(252,809,93,"撤销",70)
	_plan_link(345,809,93,"清空",77)
	_plan_link(438,809,114,"低动态" if app.reduce_motion else "完整演出",78)
	if p.snapshot.practice and p.snapshot.round==2:
		for j in 3:_plan_link(1102+87*j,809,86,["破盾","精准","对抗"][j],73+j,BRASS)
	_plan_button(1372,788,200,62,"执行回合  Space",71,p.preview.errors.is_empty(),BRASS,19)
	txt(p.message,37,861,18,PLAN_RED if not p.preview.errors.is_empty() else PLAN_GOLD,820,0,strong,true)
	right("点击角色切换    /    Tab 切人    /    悬停头像查看招式",854,860,482,17,MIST,strong)
