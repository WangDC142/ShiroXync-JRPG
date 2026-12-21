extends "res://scripts/ui_base.gd"

const DUMMY_SIZE=Rect2(0,0,1600,900)

func _result():
	var win=app.battle.result=="win"
	var stats=app.battle.stats
	var easing=1. if app.reduce_motion else smoothstep(.0,.27,app.start_clock)
	var x=107.-(1.-easing)*26.
	var accent=Color("f4d59a") if win else Color("ff9e90")
	gradient(Rect2(0.,0.,900.,900.),Color("070f1bf8"),Color("08122300"),true)
	gradient(Rect2(0.,0.,752.,900.),Color("0b1529cc"),Color("0c192c00"),true)
	gradient(Rect2(0.,651.,1600.,249.),Color("0f1b2600"),Color("040a13c6"))
	var quarry=app.battle.units[4].get("quarry",false)
	var title=call("operation_place")
	var sub="侵蚀核心" if quarry and win else app.match_title
	glyph("mountain",x+13.,211.,23.,accent)
	txt(title+"    /    "+sub,x+39.,218.,18.,PAPER,581.,0,strong,true)
	txt(("白熊获救" if quarry else "战斗胜利") if win else ("暂时撤退" if quarry else "战斗失利"),x-4.,307.,58,WHITE,374.,0,strong,true)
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
	for j in 3:
		var ox=x+j*186.
		glyph(["spark","heal","level"][j],ox+11.,455.,21.,Color("a8c5d9"))
		txt(["爆发","治疗","最高"][j],ox+34.,462.,17,METAL,50.,0,strong,true)
		txt(str([stats.bursts,stats.healed,stats.peak][j]),ox+86.,464.,27,WHITE,90.,0,small,true)
	if win and app.story_fight and app.earned_silver>0:
		gradient(Rect2(x,500.,500.,1.),marker,alpha(marker,0.),true)
		star(x+2.,500.,4.4,accent)
		txt("获得银币",x+11.,545.,20,accent,116.,0,strong,true)
		txt("+ "+str(app.earned_silver),x+143.,548.,31,WHITE,124.,0,small,true)
		if Journey.pending.get("key","")=="wolf":
			txt("雁归门下的铃绳露了出来。",x+11.,589.,19,PAPER,415.,0,font,true)
	var choices=[Journey.battle_exit() if app.story_fight else "重新选择","再战一次"]
	var icons=["squad","replay"]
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
