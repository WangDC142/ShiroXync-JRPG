extends "res://程序/战斗/battle_result.gd"
## Thin brass sights and ink-blue glass. One focus at a time. No portraits
## or command strip along the foot of the stage. All hit boxes are drawn
## off the same positions as their contents on the 1600 × 900 canvas.
const FROST=Moon.IVORY
const BRASS=Moon.GOLD
const MIST=Moon.FAINT
const MILK=Color("dbedfa")
const JET=Moon.INK
const WATER=Moon.LIGHT
const HERB=Color("a2d9b6")
const RUST=Color("f28e74")
const MUTED_INK=Color("0b1421ce")
const CONTROL_ICONS=["tip","book","auto","skip","pause"]
const CONTROL_OPS=["guide","log","auto","speed","pause"]
const CONTROL_KEYS=["F1","L","T","Tab","Esc"]
const CONTROL_LABELS=["指南","记录","自动","倍速","暂停"]
const CARD_X=1002.
const CARD_Y=439.
const CARD_W=223.
const ROW_H=36.
var order_actor=-1
var order_at=0.
var chosen_eased=-1
var snap_at=0.

func operation_title():
	return app.match_title
func operation_place():
	return Journey.NAMES.get(Journey.area,"望雁古道") if app.story_fight else "自由对战"

func _fade_strip(x,y,w,h,col,edge=.12):
	var span=w*edge
	gradient(Rect2(x,y,span,h),alpha(col,0.),col,true)
	box(x+span,y,w-2.*span,h,col)
	gradient(Rect2(x+w-span,y,span,h),col,alpha(col,.0),true)

func _rime_line(x,y,w,col):
	_fade_strip(x,y,w,1.,col,.32)

func _pip(p,r,col):
	var square=[p+Vector2(-r,0),p+Vector2(0,-r),p+Vector2(r,0),p+Vector2(0,r)]
	shape(square,col)

func _hand(p,c):
	Moon.star(self,p+Vector2(0,1),10.,Color("0b1123df"))
	Moon.star(self,p,8.3,c)

func _draw_order(units,lineup,round_no):
	if lineup.is_empty():return
	if order_actor!=lineup[0].id:
		order_actor=lineup[0].id;order_at=time;chosen_eased=-1
	var slide=0. if app.reduce_motion else (1.-smoothstep(.0,.212,time-order_at))*11.
	gradient(Rect2(0.,0.,641.,137.),Color("0c1425ef"),Color("0c142500"),true)
	gradient(Rect2(0.,0.,1600.,148.),Color("080f1fb6"),Color("080f1f00"))
	var y=43.
	center("回合",12.,34.,65.,16.,MIST,font,true)
	center("%02d"%round_no,12.,62.,65.,26.,FROST,small,true)
	center("行动值",12.,94.,65.,16.,BRASS,font,true)
	center("速度",12.,116.,65.,15.,MIST,font,true)
	for j in lineup.size():
		var slot=lineup[j]
		var id=slot.id
		var unit=units[id];var active=j==0
		var x=112.+j*59.+(5. if j>0 else 0.)
		if j>0 and slot.round>lineup[j-1].round:
			var q=Vector2(x-29.,y)
			for off in [-4.,1.]:polyline([q+Vector2(off,-5.),q+Vector2(off+4.,0.),q+Vector2(off,5.)],BRASS,1.65)
		var p=Vector2(x+slide*(1.-j*.09),y)
		var tint=BRASS if active else (WATER if id<4 else RUST)
		var radius=27. if active else 21.
		var opacity=.76 if slot.round>round_no else 1.
		draw_circle(p,radius,Color("192941f5") if id<4 else Color("362538f5"),true,-1.,true)
		draw_arc(p,radius,0.,TAU,42,alpha(tint,(.98 if active else .59)*opacity),1.8 if active else 1.2,true)
		if active:Moon.star(self,p+Vector2(0.,-radius),5.2,BRASS)
		var icon="h"+str(id+(4 if unit.burst>0 else 0)) if id<4 else unit.kind
		var side=radius*1.55
		sprite(icon,Rect2(p-Vector2(side*.5,side*.54),Vector2.ONE*side),alpha(Color.WHITE,opacity))
		if unit.name.right(1) in ["甲","乙","丙"]:
			var tag={"甲":"A","乙":"B","丙":"C"}[unit.name.right(1)]
			txt(tag,p.x+9.,p.y+17.,15.,FROST,-1,0,small,true)
		center(str(maxi(0,ceili(slot.av-Rules.TIME_EPS))),p.x-26.,94.,52.,21.,BRASS if active else FROST,small,true)
		center(str(unit.speed),p.x-26.,116.,52.,17.,WATER if id<4 else RUST,small,true)

func _party_card(u,current,can_select,chosen):
	var x=1315.;var y=27.+app.battle.roster.find(u.id)*57.
	var lit=current or chosen
	var tint=BRASS if lit else (C[u.id] if u.hp>0 else RUST)
	var alive=u.hp>0
	var c=FROST if alive else MIST
	gradient(Rect2(x-55.,y-10.,339.,55.),Color("10172b00"),Color("10172bed"),true)
	if lit:
		gradient(Rect2(x-19.,y-7.,267.,47.),Color("99784661"),Color("25334b00"),true)
		_pip(Vector2(x-13.,y+11.),5.4,tint)
	txt(u.name,x,y+13.,20,tint if lit else c,53.,0,strong,true)
	for j in 5:_pip(Vector2(x+4.+j*10.5,y+27.),3.45,BRASS if j<u.bp else Color("516477"))
	var low=u.hp<.25*maxi(1,u.max_hp)
	var bar=RUST if low else HERB
	for k in 2:
		var left=x+63.+k*88.
		var value=u.hp if k==0 else u.sp
		var ink=bar if k==0 else WATER
		var width=78. if k==0 else 60.
		var ratio=float(value)/maxi(1,u.max_hp if k==0 else u.max_sp)
		txt("HP" if k==0 else "SP",left,y+14.,15,ink,25.,0,small,true)
		txt(str(value),left+18.,y+15.,24,bar if low and k==0 else c,width-18.,HORIZONTAL_ALIGNMENT_RIGHT,small,true)
		box(left,y+24.,width,4.,Color("0a1423ef"))
		box(left,y+24.,roundf(width*ratio),3.,ink)
	var gem=Vector2(x+237.,y+12.)
	if app.planner!=null:
		var p=app.planner
		if not alive:glyph("cross",gem.x,gem.y,16.,RUST)
		elif p.draft.has(u.id):glyph("check",gem.x,gem.y,19.,HERB)
		else:_pip(gem,4.,MIST)
		if alive and p.phase=="plan":
			clickable(Rect2(x-24.,y-11.,281.,53.),"plan",u.id)
			if p.draft.has(u.id):
				var fee=p.preview.reserve.get(u.id,[0,0])
				var name=preload("res://程序/战斗/round_rules.gd").skill(u,p.draft[u.id]).label
				right("%s   %d SP · %d BP"%[name,fee[0],fee[1]],x-228.,y+15.,201.,16.,tint,strong)
				clickable(Rect2(x-228.,y-11.,204.,49.),"plan",u.id)
				if p.preview.has("end_state"):
					var delta=p.preview.end_state.units[u.id].hp-u.hp
					if delta!=0:right(("？" if p.preview.uncertain else "")+("%+d HP"%delta),x-173.,y+34.,146.,15.,HERB if delta>0 else RUST,strong)
		return
	draw_circle(gem,13.,MUTED_INK,true,-1.,true)
	draw_arc(gem,12.5,-PI*.5,PI*1.5,34,Color("536072"),1.75,true)
	if u.sync>0:draw_arc(gem,12.5,-PI*.5,TAU*minf(1.,u.sync/100.)-PI*.5,33,BRASS,2.24,true)
	if alive:
		star(gem.x,gem.y,9. if u.sync>=100 or u.burst else 4.7,BRASS if u.sync>=100 or u.burst else MIST)
	else:glyph("cross",gem.x,gem.y,16.,RUST)
	if can_select:clickable(Rect2(x-24.,y-11.,281.,53.),"target",u.id)

func _party_label(u,marked,can_select):
	var at=app.stage.at(u.id)
	var top=at.y-app.stage.height_at(u.id)
	if marked and can_select:
		_hand(Vector2(at.x-55.,top+50.),HERB)
	if (u.guard or u.cover or u.burst>0) and (app.ev.is_empty() or u.id!=app.ev.actor):
		var p=at+Vector2(-.0,7.)
		draw_circle(p,12.,MUTED_INK,true,-1.,true)
		glyph("guard" if u.burst==0 else "learn",p.x,p.y,17.,WATER if u.burst==0 else BRASS)
	if can_select:clickable(Rect2(at.x-64.,top-5.,128.,at.y-top+31.),"target",u.id)

func battle_shield(p,value,broken,highlight):
	var c=BRASS if broken or highlight else MILK
	var vs=[Vector2(-14.,-11.),Vector2(0.,-16.),Vector2(14.,-11.),Vector2(13.,5.),Vector2(8.,11.),Vector2(0.,17.),Vector2(-8.,11.),Vector2(-13.,5.)]
	var poly=[]
	for at in vs:poly.append(at+p)
	shape(poly,Color("10243bf5"))
	poly.append(poly[0]);polyline(poly,c,1.75)
	if broken:
		polyline([p+Vector2(4,-13.),p+Vector2(-4.,-1.),p+Vector2(3.,1.),p+Vector2(-3.,13.)],BRASS,2.252)
	else:center(str(value),p.x-13.,p.y+7.,26.,23,c,small)

func _enemy_label(u,marked,can_select,acting,third):
	var i=u.id;var st=app.stage;var at=st.at(i)
	var tex=st.textures[st.poses[i]]
	var height=st.height_at(i)
	var width=height*tex.get_width()/tex.get_height()
	var pick=app.picking and marked
	var can_read=not acting and (pick or (marked and app.selection().size()==1))
	var p=Vector2(at.x,st.pts[i].y+26.).round()
	if i==5 and third:p.x-=23.
	if u.kind in ["jelly","gargoyle"]:p.y-=9.
	if acting and app.ev.actor==i:return
	if can_select:
		clickable(Rect2(at.x-width*.46-6.,at.y-height-4.,width*.92+12.,height+13.),"target",i)
		clickable(Rect2(p.x-79.,p.y-22.,171.,61.),"target",i)
	if marked:
		var aim=Vector2(at.x-width*.43-11.,at.y-height*.57)
		_hand(aim+Vector2(0. if app.reduce_motion else 1.9*sin(time*4.4),0.),BRASS)
	var w=6.+25.5*u.weak.size()
	if u.broken:w=51.
	var left=roundf(p.x-(w+35.)*.5)
	var x=left+36.
	var y=p.y
	var focus=marked and not acting
	var fill=clampf(float(u.hp)/maxi(u.max_hp,1),.0,1.)
	var c=BRASS if focus else FROST
	_fade_strip(left-3.,y-14.,w+54.,28.,Color("071424a6"),.15)
	battle_shield(Vector2(left+15.,y),u.shield,u.broken,focus)
	if u.broken:
		txt("破防",x+2.,y+4.,17,BRASS,52.,0,strong,true)
	else:
		for n in u.weak.size():
			var el=Rules.Gear.silhouette(u,n)
			var here=Vector2(x+11.+n*25.5,y-3.)
			draw_circle(here,11.6,Color("0b1727ed"),true,-1.,true)
			var selected=focus and can_select and el in app.battle.skills()[app.active_skill].tags
			if selected:draw_arc(here,11.4,0.,TAU,24,BRASS,1.4,true)
			symbol(el,here,8.05,E[el])
	box(x-2.,y+10.,w+2.,4.5,JET)
	box(x-1.,y+11.,w*fill,2.4,RUST if fill<.26 else Color("dfac88"))
	if can_read and can_select:
		var report=app.predict().get(i,{})
		var loss=clampf(float(report.get("total",0))/maxi(u.max_hp,1),0.,fill)
		if loss>.0:box(x-1.+w*(fill-loss),y+11.,w*loss,2.4,FROST)
	if can_read or (not acting and (u.enraged or u.feeding)):
		var at_x=p.x
		var label=u.name
		if pick:label+="   "+str(u.hp)
		if i==5 and third:at_x-=14.
		var caption_y=y+39.
		if app.town_orders() and y>682.:
			at_x=maxf(130.,left-120.)
			caption_y=y-10.
		center(label,at_x-109.,caption_y,218.,18,c,strong,true)
		if pick or u.enraged or u.feeding:
			var intent=app.battle.intent_text(u).trim_prefix("破防  ·  ").replace("  ›  "," → ").replace("  ·  "," · ")
			center(intent,at_x-121.,caption_y+23.,242.,16,RUST if u.enraged else MILK,strong,true)

func _combat_controls():
	var hover_idx=-1
	for j in 5:
		var p=Vector2(1377.+j*46.,857.)
		var enabled=(j==2 and app.auto_play) or (j==3 and app.speed==2)
		var over=clickable(Rect2(p-Vector2(22.,21.),Vector2(44.,43.)),CONTROL_OPS[j])
		if over:hover_idx=j
		var ink=BRASS if over or enabled else Color("ccd6de")
		if over or enabled:draw_circle(p,17.,Color("19354cdd"),true,-1.,true)
		if j==3:center(str(app.speed)+"×",p.x-20.,p.y+7.,40.,21.,ink,small,true)
		else:
			glyph(CONTROL_ICONS[j],p.x,p.y+1.,20. if j!=4 else 15.,JET,3.6 if j!=4 else 5.6)
			glyph(CONTROL_ICONS[j],p.x,p.y,20. if j!=4 else 15.,ink,2.42 if j!=4 else 4.5)
	if hover_idx>=0:
		var key=["VIEW","R3","Y","X","START"][hover_idx] if app.using_pad else CONTROL_KEYS[hover_idx]
		var label=CONTROL_LABELS[hover_idx]+"  "+key
		if hover_idx==2 and app.auto_play:label="手动  "+key
		var x=minf(1506.,1377.+hover_idx*46.)
		_fade_strip(x-88.,791.,176.,35.,MUTED_INK,.21)
		center(label,x-72.,815.,144.,17,FROST,strong,true)

func _boost_small(hero,x,y):
	var a=app.battle.units[hero]
	var live=not app.category_only() and app.battle.skills()[app.active_skill].boostable
	var n=app.boost
	var color=BRASS if live else MIST
	_fade_strip(x-13.,y-16.,CARD_W+26.,32.,Color("111a2efa"),.12)
	for d in [-1,1]:
		var cx=x+CARD_W*.5+(CARD_W*.5-17.)*d
		var over=live and clickable(Rect2(cx-21.,y-18.,42.,36.),"boost",d)
		if over:_pip(Vector2(cx,y),15.,Color("416276"))
		var k=("LB" if d==-1 else "RB") if app.using_pad else ("Q" if d==-1 else "E")
		center(k,cx-16.,y+6.3,32.,17.,color,small)
	var value="增幅" if n==0 else ("× "+str(n+1) if app.active_skill==0 else "+%d%%"%(n*50))
	center(value,x+42.,y+6.,61.,17,color,strong)
	for j in 3:
		var p=Vector2(x+119.+j*20.,y)
		var c=BRASS if j<a.bp and live else Color("536478")
		_pip(p,6.,c)
		if j>=n:_pip(p,4.28,JET)
		else:_pip(p,2.25,FROST)

func _weapon_switch(u,x,y):
	var over=clickable(Rect2(x-6.,y-18.,42.,36.),"weapon",-1)
	_fade_strip(x-16.,y-16.,CARD_W+32.,32.,Color("183748f5") if over else Color("111a2efa"),.1)
	var names=Rules.Gear.PAGES[u.id]
	var key="L3" if app.using_pad else "R"
	center(key,x+1.,y+6.,33.,17.,BRASS,small)
	_rime_line(x+5.,y+10.,23.,BRASS)
	var w=(CARD_W-37.)*.5
	for i in 2:
		var left=x+36.+w*i
		var active=i==u.style
		var hovered=clickable(Rect2(left,y-18.,w+(7. if i==1 else 0.),36.),"weapon",i)
		if hovered and not active:
			gradient(Rect2(left,y-13.,w,26.),Color("2b5364aa"),Color("284a5e79"),true)
			_rime_line(left+3.,y+13.,w-6.,MIST)
		if active:
			gradient(Rect2(left,y-13.,w,26.),Color("896e484a"),Color("896e4807"),true)
			_rime_line(left+2.,y+13.,w-4.,BRASS)
		var name=names[i] if names[i]!="治疗无人机" else "无人机"
		var el=["神秘","法杖"][i] if u.id==2 else ("治疗" if u.id==3 and i==0 else name)
		var span=16.+name.length()*17.
		var start=left+(w-span)*.5
		symbol(el,Vector2(start+5.,y-.5),8.1,E[el] if active else MIST)
		txt(name,start+18.,y+6.,17.,BRASS if active else MILK,w-22.,0,strong if active else font)
func _order_bar(hero):
	var battle=app.battle
	var moves=battle.skills()
	var page=app.command_page
	var entries=app.command_list()
	var actor=battle.units[hero]
	if app.picking:
		_target_readout(hero,moves[app.active_skill])
		return
	var x=CARD_X
	var y=CARD_Y
	var h=ROW_H*6.
	var step=h/5.
	var main=page=="main"
	if main or page=="skills":
		_weapon_switch(actor,x,y-60.)
		_boost_small(hero,x,y-23.)
	else:
		_fade_strip(x-16,y-41,CARD_W+32,34,MUTED_INK)
		center("道具" if page=="items" else "确认返回风铃渡？",x,y-17,CARD_W,19,BRASS,strong,true)
	var height=step*(entries.size()+(0 if main else 1))
	gradient(Rect2(x-4,y-3,CARD_W+8,height+6),Color("141e33f7"),Color("0f1629ed"))
	for edge in [y-3.,y+height+3.]:_rime_line(x-20.,edge,CARD_W+40.,Color("c8dce55b"))
	for i in entries.size():
		var cy=y+step*(i+.5)
		var on=i==app.command_index
		var slot=entries[i]
		var ink=FROST
		clickable(Rect2(x-4,y+i*step,CARD_W+8,step),"order",i)
		if on:
			Moon.strip(self,Rect2(x-4,cy-step*.47,CARD_W+8,step*.94))
			_hand(Vector2(x-14,cy),BRASS)
		if main:
			if i==2:symbol("防御",Vector2(x+18,cy),10.,WATER)
			else:glyph(["sword","flurry","","bag","prev"][i],x+18,cy,21.,WATER)
			txt(["攻击","技能","防御","道具","逃跑"][i],x+44,cy+7,20,BRASS if on else ink,145,0,strong if on else font)
			if i in [1,3]:glyph("next",x+CARD_W-17,cy,14.,BRASS if on else MIST)
		elif page=="escape":
			center(["继续战斗","确认逃跑"][i],x,cy+7,CARD_W,20,BRASS if on else ink,strong,true)
		else:
			var m=moves[slot]
			if not m.enabled:ink=Color("a3acb6")
			var label=m.name
			var cost=str(m.cost)+" SP" if m.cost else ""
			if slot==4:
				cost=str(actor.sync)+"%" if not actor.burst else "强化中"
				if not m.enabled:label="爆发"
			elif slot==5:cost="× "+str(battle.kits)
			var tag="kit" if slot==5 else ("burst" if slot==4 else m.element)
			var tint=E.get(m.element,WATER) if m.enabled else ink
			if m.tags.size()>1 and slot!=4:
				symbol(tag,Vector2(x+10,cy),8.8,tint)
				symbol(m.tags[1],Vector2(x+28,cy),8.2,E.get(m.tags[1],tint))
			else:symbol(tag,Vector2(x+17,cy),10.,tint)
			txt(label,x+43,cy+7,19,ink,113,0,strong if on else font)
			right(cost,x+151,cy+6,64,17,BRASS if slot==4 else WATER,small)
	if not main:
		var back=clickable(Rect2(x-4,y+entries.size()*step,CARD_W+8,step),"cancel")
		center("B  返回" if app.using_pad else "Esc  返回",x,y+height-step*.5+6,CARD_W,17,BRASS if back else MIST,font,true)
	if app.category_only():
		if page!="escape":
			var hint={1:"选择招式或爆发",3:"查看战斗道具",4:"结束对战并返回风铃渡"}[app.command_index]
			_fade_strip(x-22,y+h+12,CARD_W+44,32,MUTED_INK)
			center(hint,x,y+h+34,CARD_W,17,MIST,font,true)
	else:_help_line(moves[app.active_skill],app.active_skill,y+height+12.)

func _command_row(hero):
	if app.town_orders():
		_order_bar(hero);return
	var b=app.battle
	var skills=b.skills();var k=app.active_skill;var move=skills[k];var u=b.units[hero]
	if k!=chosen_eased:chosen_eased=k;snap_at=time
	var ease=1. if app.reduce_motion else smoothstep(.0,.14,time-snap_at)
	var x=CARD_X;var y=CARD_Y
	if app.picking:
		_target_readout(hero,move)
		return
	_weapon_switch(u,x,y-60.)
	_boost_small(hero,x,y-23.)
	var h=ROW_H*6.
	gradient(Rect2(x-4.,y-3.,CARD_W+8.,h+6.),Color("141e33f7"),Color("0f1629ed"))
	var rail=Color("c8dce55b")
	_rime_line(x-20.,y-3.,CARD_W+40.,rail)
	_rime_line(x-20.,y+h+3.,CARD_W+40.,rail)
	var indices=b.command_indices()
	var step=h/indices.size()
	for line in indices.size():
		var j=indices[line]
		var scope=skills[j]
		var chosen=j==k
		var cy=y+step*(line+.5)
		var rect=Rect2(x-4.,cy-step*.5,CARD_W+8.,step)
		clickable(rect,"skill",j)
		var ink=FROST if scope.enabled else Color("91a1b0")
		var mark_color=E.get(scope.element,MIST) if scope.enabled else Color("738697")
		if j==4 and scope.enabled:ink=BRASS;mark_color=BRASS
		if chosen:
			var px=x-11.-ease*4.
			Moon.strip(self,Rect2(x-4.,cy-step*.473,CARD_W+8.,step*.946),scope.enabled)
			_hand(Vector2(px-3.,cy),BRASS)
			ink=FROST
		elif line!=indices.find(k)-1 and j<5:_rime_line(x+5.,cy+step*.5,CARD_W-10.,Color("c2dbe52c"))
		var tag=scope.element
		if j==4:tag="burst"
		elif j==5:tag="kit"
		if scope.tags.size()>1 and j!=4:
			symbol(tag,Vector2(x+10.,cy),8.82,mark_color)
			symbol(scope.tags[1],Vector2(x+28.,cy),8.18,E[scope.tags[1]] if scope.enabled else mark_color)
		else:symbol(tag,Vector2(x+17.,cy),10.24,mark_color)
		if j==6:
			if app.using_pad:_pip(Vector2(x+139.,cy),3.67,BRASS if scope.enabled else MIST)
			else:center("7",x+132.,cy+5.,15.,14.,BRASS if scope.enabled else MIST,small)
		var name=scope.name
		if j==4 and not scope.enabled:name="爆发" if u.burst==0 else "强化中"
		txt(name,x+43.,cy+7.,20. if chosen else 19.,ink,121.,0,strong if chosen else font)
		var cost=""
		if scope.cost:cost=str(scope.cost)+" SP"
		elif j==4:cost=str(u.sync)+"%" if not u.burst else str(u.burst)
		elif j==5:cost="× "+str(b.kits)
		if cost!="":right(cost,x+155.,cy+6.,56.,18.,BRASS if j==4 else (WATER if scope.enabled else MIST),small)
	_help_line(move,k)

func _help_line(move,k,top=667.):
	var label=move.reason
	var ink=MIST
	if move.enabled:
		var scope={"enemy":"单体","enemies":"全体","self":"自身","ally":"单人","allies":"全队"}.get(move.scope,"")
		label=scope+"  "+"＋".join(move.tags)
		ink=FROST
		var count=move.count+(app.boost if k==0 else 0)
		if count>1:label+=" × "+str(count)
		if move.element=="防御":
			label="全队减伤 40%" if k!=3 else "减伤 65%  ·  回复 12 SP  ·  下次等待减半"
		elif move.element=="治疗":
			label=scope+"回复"
			if move.revive:label+="  ·  可复苏"
			if move.name=="双向接驳":label+="  ·  +12 SP"
			elif k==4:label+="  ·  +16 SP"
			elif k==5:label="单人回复 162 HP  ·  可复苏"
		elif k==0:label+="  ·  回复 4 SP"
		elif k==4:label+="  ·  "+("全队掩护" if app.battle.actor==0 else "无视弱点削盾")
		elif move.name=="银海潮汐":label+="  ·  首击必削盾"
		elif move.name=="光谱扫描":label+="  ·  多揭示一项"
		elif move.name in ["破晓三式","雷云坠落","山崩斩"]:label+="  ·  破防增伤 "+("35%" if move.name=="破晓三式" else "30%")
		if move.tags.size()>0 and app.selected_id>=4:
			var target=app.battle.units[app.selected_id]
			if not target.broken and Rules.Gear.count_known(move.tags,target)==2:
				label+="  ·  双弱点"
			elif Rules.Gear.pending(move.tags,target) and k!=4 and move.name!="光谱扫描":label+="  ·  待探明"
	elif k==4:label="同步满 100% 后可用" if app.battle.units[app.battle.actor].burst==0 else move.reason
	elif move.cost:label="SP 不足"
	var x=CARD_X+CARD_W*.5
	var width=clampf(dimension(label,strong,17.)+66.,CARD_W+34.,466.)
	_fade_strip(x-width*.5,top,width,32.,Color("0c1426ed"))
	center(label,x-width*.5+13.,top+22.,width-26.,17,ink,strong,true)

func _target_readout(hero,move):
	var t=app.selected_id
	var report=app.predict().get(t,{})
	var who=app.battle.units[t]
	var detail=""
	if not report.is_empty():
		if move.element=="治疗":
			detail=("复苏   " if report.revive else "")+"+"+str(absi(report.total))+" HP"
		else:
			detail=(str(report.hits)+" 段   " if report.hits>1 else "")+str(report.total)+" 伤害"
			if report.get("pending",false):detail="待探明  ·  至少 "+str(report.total)+" 伤害"
			elif report.get("dual",false) and not who.broken:detail="双弱点  ·  "+str(report.total)+" 伤害"
			if report.down:detail+=("   解救" if who.get("quarry",false) else "   击倒")
			elif report["break"]:detail+="   破防"
			elif who.shield>report.shield:detail+="   盾 "+str(who.shield)+" → "+str(report.shield)
	var x=CARD_X+CARD_W*.5
	var can_cycle=app.battle.targets(app.active_skill).size()>1
	if move.boostable:_boost_small(hero,CARD_X,449.)
	_fade_strip(x-145.,468.,290.,75.,Color("071525df"))
	_rime_line(x-141.,469.,282.,alpha(BRASS,.66))
	var main=move.name
	if move.element=="治疗":main+="  ›  "+who.name
	center(main,x-93.,496.,186.,20,FROST,strong,true)
	center(detail,x-135.,528.,270.,18,HERB if move.element=="治疗" else BRASS,strong,true)
	if can_cycle:
		for d in [-1,1]:
			var px=x+d*102.
			var over=clickable(Rect2(px-23.,470.,46.,38.),"target_cycle",d)
			if over:draw_circle(Vector2(px,489.),16.,Color("345164d9"))
			glyph("prev" if d<0 else "next",px,489.,17.,BRASS if over else FROST)
	for j in 2:
		var px=x-61.+j*122.
		var over=clickable(Rect2(px-60.,545.,120.,42.),"cancel" if j==0 else "confirm")
		_fade_strip(px-63.,546.,126.,34.,Color("234665ed") if over else Color("081725b9"))
		var k=("B" if j==0 else "A") if app.using_pad else ("Esc" if j==0 else "Enter")
		center(k+("  返回" if j==0 else "  确认"),px-54.,570.,108.,17,BRASS if j==1 else FROST,strong,true)

func _action_ribbon(view,actor,event):
	if actor<0:return
	var hit=not event.is_empty()
	if not hit:return
	if event.element=="破防" or app.ev_time<app.cut:return
	var t=event.time
	var c=BRASS if actor<4 else Color("efac94")
	var a=smoothstep(0.,.083,t)*(1.-smoothstep(event.duration-.16,event.duration,t))
	var label=event.name
	if event.burst:
		a*=1.-smoothstep(1.047,1.341,t)
		if a<.013:return
		var tone=call("_hero_ink",event)
		var y0=81.-6.*(1.-a)
		_fade_strip(627.,y0-33.,346.,56.,alpha(JET,.762*a),.32)
		center(label,630.,y0,340.,27.,alpha(FROST,a),strong,true)
		for side in [-1.,1.]:
			var point=Vector2(800.+side*79.,y0-11.)
			_pip(point,4.8,alpha(tone,a))
			ln(point.x+side*9.,point.y,point.x+side*53.,point.y,alpha(tone,a*.74),2.)
		return
	if event.has("dragon_move"):
		# The sky is occupied by the dial, flight paths and lightning. Keep
		# all six incantations at a fixed baseline in the clear foreground.
		var y0=763.+(1.-a)*(0. if app.reduce_motion else 8.)
		var tint=Color("ffcb83") if event.dragon_move in ["midnight","thunder"] else Color("aadfd5")
		_fade_strip(611.,y0-42.,378.,73.,alpha(JET,.82*a),.36)
		for side in [-1.,1.]:
			var x=800.+side*93.
			_pip(Vector2(x,y0-11.),4.,alpha(tint,a))
			ln(x+side*10.,y0-11.,x+side*48.,y0-11.,alpha(tint,.84*a),2.)
		center(label,630.,y0+2.,340.,30.,alpha(JET,a),strong)
		center(label,630.,y0,340.,30.,alpha(FROST,a),strong)
		return
	var w=clampf(dimension(label,strong,24.)+97.,169.,434.)
	var y=130.-(1.-a)*(0. if app.reduce_motion else 5.)
	_fade_strip(800.-w*.5,y-29.,w,42.,alpha(JET,.87*a),.29)
	_rime_line(800.-w*.5,y+12.,w,alpha(c,.8*a))
	center(label,590.,y,420.,24.,alpha(FROST,a),strong)
	_pip(Vector2(800.,y+12.),3.,alpha(c,a))

func _fight():
	var b=app.battle;var act=not app.ev.is_empty()
	var view=app.ev.shown if act else b.units
	var actor=app.ev.actor if act else b.actor
	var quarry=view[4].get("quarry",false)
	if quarry:call("_quarry_visuals",view[4])
	if app.overlay!="":
		# Suspend the battle labels while reading the pause pages. Only the
		# actual frozen scene remains visible behind the menu.
		return
	if app.stage.cinema!="":
		if quarry:call("_quarry_cue",view[4])
		else:call("_dragon_cue",view[4])
		return
	var selected=app.selection()
	var can=app._can_order()
	var valid=b.targets(app.active_skill) if can and (not app.town_orders() or app.picking) else []
	if view[3].hp>0 and view[3].style==0 and (not act or actor!=3) and (not act or not app.ev.burst):call("_pilot")
	if not act:call("_beast_idle",view)
	elif actor<4 and app.ev_time>=app.cut:call("_hero_action",app.ev)
	if view[4].get("duel",false):call("_dragon_status",view[4],act,selected,valid)
	if quarry:call("_quarry_status",view[4],act,selected,valid)
	var vignette=act and app.ev.burst and app.ev_time>=app.cut
	if not vignette:
		# Keep the old timeline until the last impact, avoiding early kill,
		# revival or break spoilers during multi-hit actions.
		if act and app.ev.landed<app.ev.track.size()-1:
			_draw_order(app.ev.before,app.ev.was_timeline,app.ev.round)
		else:_draw_order(b.units,b.timeline,b.round_no)
	for i in range(4,7):
		if view[i].hp>0 and not view[i].get("duel",false) and not view[i].get("quarry",false):_enemy_label(view[i],i in selected,i in valid,act,view[6].hp>0)
	for i in b.roster:
		_party_label(view[i],i in selected,i in valid)
		if not vignette:_party_card(view[i],actor==i,i in valid,i in selected)
	if not act and actor>=0 and actor<4 and not app.auto_play:_command_row(actor)
	else:_action_ribbon(view,actor,app.ev)
	_combat_controls()
	if act:call("_effects",app.ev,app.progress)
