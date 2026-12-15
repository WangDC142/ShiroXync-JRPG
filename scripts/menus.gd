extends "res://scripts/ui_base.gd"

func _title():
	var labels=["继续探索" if app.field.has_save else "开始探索","战术演练","行动档案","系统设置","返回雪钟镇","退出游戏"]
	var ids=["compass","sword","archive","settings","mountain","exit"]
	gradient(DUMMY_SIZE,Color("080c17ed"),Color("07111d00"),true)
	gradient(Rect2(0,606,1600,294),Color("08101b00"),Color("050b17db"))
	shape([Vector2(0,0),Vector2(622,0),Vector2(393,900),Vector2(0,900)],Color("0c111bd1"))
	dots(Vector2(22.,169.),33,38,13.,Color("e1f1f412"))
	flare_mark(Vector2(115.,116.),37.,ACC)
	num("NEO-SYNAPSE     /     07",176.,123.,25.,GLACIER)
	italic("SHIRO",79.,260.,137.,RICE)
	italic("SYNC",83.+dimension("SHIRO",display,137.),260.,137.,GLACIER)
	spaced("失响站台",101.,328.,37.,RICE,12.,heavy)
	ln(315.,316.,362.,316.,alpha(GLACIER,.884),2.13)
	num("THE SILENT PLATFORM",387.,325.,21.,CHALK)
	for j in 6:
		var on=app.choice==j
		var x=126.-6.31*j+(11. if on else .0);var y=377.+j*61.342
		action_pill(ids[j],x,y,353.,labels[j],on,24.)
		if on:glyph("next",x+308.,y+24.,23.,RICE,2.67)
		clickable(Rect2(x-17.,y-3.,383.,58.),"option",j)
	if app.field.has_save:
		var d=app.field.book.d
		glyph("pin",94.,784.,24.,GILT)
		txt(app.field.Atlas.NAMES[d.area],118.,791.,19,CHALK,279.,0,strong)
		num("LV. %02d"%d.lv,329.,791.,21,GLACIER)
	for j in 2:
		var x=1462.+j*79.
		var h=clickable(Rect2(x-29.,26.,58.,70.),"guide" if j==0 else "mute")
		if h:kite(Vector2(x,55.),32.,ACC)
		else:draw_circle(Vector2(x,55.),23.,Color("070c17bc"),true,-1.,true)
		glyph("tip" if j==0 else ("soundoff" if app.muted else "sound"),x,55.,25.,RICE)
		center("F1" if j==0 else "M",x-22.,99.,44.,16.,RICE,small,true)
	tab_key("W  S",77.,853.,"选择");tab_key("ENTER",221.,853.,"确认");tab_key("F2",386.,853.,"取景")
	num("NPB   /   07",1283.,845.,20.,PAPER)
	txt("新纽带市治安局",1406.,845.,17.,RICE,171.,0,strong)
const DUMMY_SIZE=Rect2(0,0,1600,900)

func _chapters():
	var i=app.choice
	var tex=art[Story.ENVS[i]]
	draw_texture_rect(tex,DUMMY_SIZE,false)
	gradient(DUMMY_SIZE,Color("050a15f0"),Color("080e195f"),true)
	gradient(Rect2(0,509,1600,391),Color("04131d00"),Color("081221eb"))
	shape([Vector2(0,0),Vector2(626,0),Vector2(402,900),Vector2(0,900)],Color("0e1320dc"))
	dots(Vector2(0,3),34,22,10.,Color("7b9fbd12"))
	page_mark("sword","战术演练","DRILLS")
	corner_back("cancel")
	for j in 3:
		var x=112.-j*13.;var y=262.+j*117.
		var on=j==i
		if on:pick_stroke(x-10.,y,422.,83.,true)
		var c=RICE if on else CHALK
		italic("0"+str(j+1),x+19.,y+57.,47.,c)
		txt(Story.TITLES[j],x+103.,y+52.,29,c,218.,0,heavy)
		if app.best[j]!="—":italic(app.best[j],x+346.,y+55.,42.,GILT)
		elif on:glyph("next",x+354.,y+41.,29.,RICE)
		clickable(Rect2(x-15.,y-3.,443.,90.),"option",j)
	var key=Rules.WAVES[i][0]
	portrait_orbit(Vector2(1148.,391.),251.,alpha(GILT,.634),time*.043)
	sprite(key,Rect2(802.,209.,686.,417.))
	num("0"+str(i+1)+"     /     "+Story.ROMAN[i],691.,656.,25.,GLACIER)
	txt(Rules.BESTIARY[key][0],687.,725.,46.,RICE,657.,0,heavy,true)
	txt(Story.BRIEFS[i],690.,776.,21.,PAPER,798.,0,strong,true)
	var h=app.hard
	if clickable(Rect2(72.,675.,348.,69.),"switch"):brush(Rect2(66.,675.,336.,62.),ACC,12.,4.)
	tab_key("TAB",89.,715.,"难度")
	txt("高压" if h else "标准",254.,716.,24,HOT if h else GLACIER,113.,0,heavy)
	txt("演练不影响主线进度",77.,825.,18.,CHALK,-1,0,strong)
	action_pill("go",1236.,805.,271.,"进入演练",true,23)
	clickable(Rect2(1225.,800.,292.,69.),"confirm")

func _dialogue():
	var row=app.line_now()
	var i=row[1];var bg=row[0]
	gradient(Rect2(0,0,1600,173),Color("050b16bc"),Color("050b1600"))
	glyph("pin",81.,67.,26.,GLACIER)
	txt("治安局简报室" if bg<0 else Story.PLACES[bg],111.,76.,23.,RICE,-1,0,heavy,true)
	tab_key("TAB",1407.,71.,"跳过")
	clickable(Rect2(1385.,30.,168.,71.),"skip")
	var xx=795.+maxf(0.,1.-app.dialogue_time*4.1)*57.
	portrait_orbit(Vector2(1201.,429.),316.,alpha(C[i],.65),.37)
	staff_print(i,Rect2(xx,32.,845.,1267.5),ACC,row[2])
	gradient(Rect2(0.,461.,1600.,439.),Color("060c1700"),Color("050917fb"))
	brush(Rect2(101.,624.,217.,57.),RICE,17.,4.)
	brush(Rect2(107.,619.,226.,57.),ACC,16.,5.)
	txt(Rules.NAMES[i],132.,662.,31,RICE,117.,0,heavy)
	num(Rules.EN[i],223.,655.,22,RICE)
	var chars=mini(int(app.dialogue_time*34),row[3].length())
	paragraph(row[3].left(chars),131.,745.,1258.,27,RICE,12.,strong)
	if app.dialogue_no>0:
		glyph("prev",95.,845.,23.,CHALK);clickable(Rect2(55.,811.,100.,68.),"prev")
	if chars>=row[3].length():
		cutstar(Vector2(1407.,794.+sin(time*3.)*3.),12.,GILT);tab_key("ENTER",1437.,801.)
	num("%02d / %02d"%[app.dialogue_no+1,Story.SCRIPT[app.scene_no].size()],132.,851.,20,CHALK)
	clickable(Rect2(88.,614.,1428.,217.),"confirm")

func _archive():
	var i=app.choice;var beast=app.left_tab
	var pad=app.using_pad
	var point=GILT if beast else C[i]
	draw_rect(DUMMY_SIZE,Color("0a101bf1"))
	shape([Vector2(0.,0.),Vector2(758.,0.),Vector2(581.,900.),Vector2(0.,900.)],Color("14212f"))
	dots(Vector2(8.,133.),39,47,12.,Color("cbe7ff15"))
	ln(764.,0.,587.,900.,alpha(GLACIER,.42),1.7)
	var mid=Vector2(352.,428.)
	draw_circle(mid,246.,Color("253948"),true,-1.,true)
	portrait_orbit(mid,266.,point,.16+time*.017)
	var x=789.
	if beast:
		var spec=Rules.BESTIARY[KINDS[i]]
		sprite(KINDS[i],Rect2(55.,207.,604.,428.))
		num("BESTIARY     /     %02d"%(i+1),x,201.,25.,point)
		txt(spec[0],x,297.,59,RICE,557.,0,heavy)
		italic(spec[1],1386.,297.,93.,point)
		dash_line(Vector2(x,334.),Vector2(1483.,334.),alpha(METAL,.63))
		paragraph(spec[6],x,387.,682.,23,PAPER,13.)
		for j in 3:
			var y=531.+j*69.
			glyph(["target","guard","pin"][j],x+16.,y-8.,27.,point)
			txt((["初始弱点","初始护盾","栖息地"] if KINDS[i]=="dragon" else ["弱点","护盾","栖息地"])[j],x+49.,y,20,CHALK,-1,0,strong)
		for j in spec[4].size():
			var ele=spec[4][j]
			var species="dragon_1" if KINDS[i]=="dragon" else KINDS[i]
			var journal=app.field.book.d.get("research",{})
			if ele not in journal.get(species,[]):ele="未知"
			var px=x+194.+j*102.
			symbol(ele,Vector2(px,522.),15.,E[ele])
			txt(ele,px+25.,530.,21,E[ele],98.,0,strong)
		for j in spec[3]:kite(Vector2(x+194.+j*29.,591.),8.,point)
		if KINDS[i]=="dragon":num(str(spec[3]),x+196.+spec[3]*29.,599.,24.,point)
		txt(["旧环线 07 站","旧环线 07 站 · 雾松林道","沉降街口","潮痕渠桥 · 雾松林道","沉降街口 · 雾松林道","回声井","潮痕渠桥 · 雾松林道","沉降街口 · 雾松林道","零度档案库 · 雾松林道"][i],x+172.,670.,22,RICE,542.,0,strong)
	else:
		var info=Story.BIOS[i]
		if app.transformed:
			var cut_height=equipped.get_height()/4.
			crop_tex(equipped,Rect2(39.,187.,668.,216.),Rect2(184.,i*cut_height+1.,1024.,cut_height-3.),Color.WHITE,31.)
			sprite("h"+str(i+4),Rect2(151.,407.,413.,307.))
		else:
			staff_print(i,Rect2(-37.,124.,773.,1159.5),ACC)
			gradient(Rect2(.0,552.,643.,348.),Color("0d142000"),Color("0b111bf6"))
			sprite("h"+str(i),Rect2(496.,559.,144.,147.))
		num("OFFICER    /    0%d      %s"%[i+1,info[1]],x,190.,25.,point)
		txt(info[0],x,278.,57,RICE,179.,0,heavy)
		txt(info[2],x+185.,272.,24,CHALK)
		dash_line(Vector2(x,320.),Vector2(1483.,320.),alpha(METAL,.63))
		txt("「 "+info[3]+" 」",x,375.,25,point,685.,0,heavy)
		paragraph(info[4],x,430.,685.,21,PAPER,12.)
		symbol("burst",Vector2(x+18.,541.),16.,GILT)
		txt(info[5],x+54.,548.,25,GILT,369.,0,heavy)
		paragraph(info[6],x,593.,666.,21,CHALK,11.)
		badge("切换"+("常态" if app.transformed else "爆发形态")+("    A" if pad else "    ENTER"),Rect2(784.,665.,256.,49.),"variant",true)
	for j in 2:
		var x2=61.+j*211.
		var active=int(beast)==j
		var op="none" if active else "switch"
		action_pill("mask" if j==1 else "squad",x2,36.,198.,["小队档案","故障兽图鉴"][j],active,22)
		clickable(Rect2(x2,31.,198.,61.),op)
	corner_back("cancel",1508.,61.,pad)
	tab_key("TAB",981.,72.,"切换档案")
	tab_key("F2",1186.,72.,"实景预览",clickable(Rect2(1170.,34.,196.,58.),"showcase"))
	gradient(Rect2(.0,704.,1600.,196.),Color("0a0f1700"),Color("060a12ef"))
	var total=KINDS.size() if beast else 4
	var width=166. if beast else 198.
	for j in total:
		var r=Rect2(800.-total*width*.5+j*width+4.,773.,width-8.,69.)
		var pick=j==i;var over=clickable(r,"choose",j)
		if pick:pick_stroke(r.position.x,r.position.y,r.size.x,r.size.y,true)
		elif over:brush(r,Color("243647"),14.,4.)
		var key=KINDS[j] if beast else "h"+str(j)
		sprite(key,Rect2(r.position+Vector2(10.,7.),Vector2(49.,54.)))
		txt(Rules.BESTIARY[key][0] if beast else Rules.NAMES[j],r.position.x+62.,815.,16 if beast else 22,RICE if pick else CHALK,width-76.,0,heavy if pick else strong)

func _result():
	var win=app.battle.result=="win"
	var actual=app.field_battle
	var trail=app.trail_owner!=null
	var stats=app.battle.stats
	var easing=1. if app.reduce_motion else smoothstep(.0,.27,app.start_clock)
	var x=107.-(1.-easing)*26.
	var accent=Color("f4d59a") if win else Color("ff9e90")
	gradient(Rect2(0.,0.,900.,900.),Color("070f1bf8"),Color("08122300"),true)
	gradient(Rect2(0.,0.,752.,900.),Color("0b1529cc"),Color("0c192c00"),true)
	gradient(Rect2(0.,651.,1600.,249.),Color("0f1b2600"),Color("040a13c6"))
	var title="雾松林道" if trail else (app.field.Atlas.NAMES[app.field.book.d.area] if actual else Story.PLACES[app.stage_id])
	var sub=app.field.encounter.title if actual else Story.TITLES[app.stage_id]
	if app.in_drill():title="战斗演练"
	glyph("mountain" if trail else "pin",x+13.,211.,23.,accent)
	txt(title+"    /    "+sub,x+39.,218.,18.,PAPER,581.,0,strong,true)
	txt("战斗胜利" if win else "小队失联",x-4.,307.,58,WHITE,374.,0,strong,true)
	if win:
		var coin=Vector2(x+311.,283.)
		var rank=app.battle.rank_letter()
		draw_arc(coin,32.,-2.98,-.177,34,accent,1.26,true)
		draw_arc(coin,32.,.18,2.98,34,accent,1.26,true)
		for side in [-1.,1.]:diamond(coin.x+side*32.,coin.y,3.,accent)
		center(rank,coin.x-31.,coin.y+15.,62.,44.,accent,display,true)
	var marker=Color("d2b88897")
	gradient(Rect2(x,344.,601.,1.),marker,alpha(marker,0.),true)
	star(x+1.,344.,5.,accent)
	for j in 3:
		var ox=x+j*186.
		glyph(["clock","flurry","guard"][j],ox+11.,383.,21.,Color("a8c5d9"))
		txt(["回合","伤害","破盾"][j],ox+34.,390.,17,METAL,50.,0,strong,true)
		txt(str([app.battle.round_no,stats.damage,stats.breaks][j]),ox+86.,392.,27,WHITE,90.,0,small,true)
	if app.in_drill():
		txt("演练结束  ·  物资与进度不变",x,463.,21.,PAPER,591.,0,strong,true)
	elif actual and win:
		var reward=app.field.book.last_loot
		for j in 3:
			var ox=x+j*186.
			var value=[reward.cash,reward.xp,reward.jp][j]
			var wording=["信用点","经验","技能点"][j]
			txt(wording,ox,456.,18,PAPER,77.,0,strong,true)
			txt("+%d"%value,ox+77.,458.,30,accent,96.,0,small,true)
		var loot=""
		for id in reward.loot:loot+=app.field.Records.ITEMS[id][0]+" ×"+str(reward.loot[id])+"     "
		if loot!="":
			glyph("bag",x+11.,511.,21.,PAPER)
			txt(loot,x+39.,519.,19.,PAPER,618.,0,strong,true)
		if reward.up>0:
			glyph("level",x+11.,561.,23.,accent)
			txt("小队升级    Lv. %02d"%reward.lv,x+39.,569.,22.,accent,435.,0,strong,true)
	elif win:
		txt("爆发 "+str(stats.bursts)+" 次       最高伤害 "+str(stats.peak),x,463.,23.,PAPER,591.,0,strong,true)
	else:
		txt("重试或撤退会保留战前的物资。" if actual else "击破护盾后，增幅攻击能造成更高伤害。",x,464.,21.,PAPER,574.,0,strong,true)
	var choices=[("返回演练" if app.drill else ("下一站" if app.stage_id<2 else "查看尾声")) if win else "重新挑战","再次挑战" if win else "战术演练","返回基地"]
	if actual:choices=["返回探索","学习技能","返回标题"] if win else ["重新挑战","撤回入口","返回标题"]
	if trail:choices=["继续探索","学习技能","返回营地"] if win else ["重新挑战","撤回营地"]
	var icons=["go" if win else "replay","learn" if actual and win else ("camp" if actual else "replay"),"camp" if trail else "exit"]
	if app.in_drill():choices=["切换对手","再战一次","返回探索"];icons=["mask","replay","back"]
	for j in choices.size():
		var left=x+j*188.
		var active=j==app.choice
		var y=656.
		if active:
			gradient(Rect2(left-14.,y-29.,182.,55.),Color("407291ab"),Color("19304b00"),true)
			gradient(Rect2(left-14.,y+26.,178.,1.5),accent,alpha(accent,0.),true)
			star(left-14.,y+26.,4.1,accent)
		glyph(icons[j],left+12.,y,22.,accent if active else CHALK)
		txt(choices[j],left+36.,y+8.,22.,accent if active else PAPER,131.,0,strong,true)
		clickable(Rect2(left-14.,y-29.,180.,57.),"option",j)
	txt("←  →     选择         A     确认" if app.using_pad else "A  D     选择         Enter     确认",x,752.,16.,SOFT,591.,0,strong,true)

func _ending():
	gradient(Rect2(0,0,1110,900),Color("030e1de8"),Color("06132900"),true)
	num("INCIDENT  CLOSED     /     07",102,198,24,CYAN)
	spaced("末班车已到站",100,301,52,WHITE,4,strong)
	txt("七名乘客全部获救。",105,375,28,GOLD)
	paragraph("旧环线重新通车。\n在治安局的录音里，留着第八声下车铃。",105,453,670,24,PAPER,17)
	ln(106,560,626,560,Color("608394"))
	num("SHIROSYNC    /    END OF THE LINE",107,610,21,SOFT)
	primary("继续巡逻" if app.realtime else "返回基地",Rect2(105,700,268,63),"confirm")
