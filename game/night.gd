extends RefCounted
## This snow town is a surviving winter district on the old immersion network.
## The bell and the candle can be discovered in either order.
var heard=false
var candle=false
var returned=false
var begun=false
var bread=false
var letter=false
var places=[]
var people=[]
var visits=[]
var receipts=[]
func snapshot():
	return [begun,heard,candle,returned,bread,letter,places.duplicate(),people.duplicate(),visits.duplicate(),receipts.duplicate()]
func valid(d):
	if not d is Array or d.size()!=10:return false
	for i in range(6):
		if not d[i] is bool:return false
	for i in range(6,10):
		if not d[i] is Array:return false
		for item in d[i]:
			if i==6:
				if not item is int or item not in [0,1,2,3]:return false
			elif not item is String:return false
	return true
func restore(d):
	if not valid(d):return
	begun=d[0];heard=d[1];candle=d[2];returned=d[3];bread=d[4];letter=d[5]
	places=d[6].duplicate();people=d[7].duplicate();visits=d[8].duplicate();receipts=d[9].duplicate()
func goal():
	if returned:return ""
	if not begun:return "guide"
	if not heard:return "westclock"
	if not candle:return "votive"
	return "blue_flame"
func goal_room():
	return {"guide":1,"westclock":0,"votive":2,"blue_flame":2,"":1}[goal()]
func beacon(room):
	if returned:return ""
	if room==goal_room():return goal()
	if room==0:return "to_hill"
	if room==2:return "outside"
	return "to_lane" if goal_room()==0 else "enter_church"
func reminder():
	match goal():
		"guide":return "和两段石阶之间的守阶人谈谈。"
		"westclock":return "到钟楼下街，沿西边的楼梯上高台，敲响铜铃。"
		"votive":return "进入大教堂，从长椅后方向左走，在西侧小堂点一盏灯。"
		"blue_flame":return "绕过红桌，登上祭台，让蓝焰听见铜铃的回声。"
		_:return "报平安的钟声已传到山下。雪还要再下一会儿。"
func talk(row,room):
	var id=row[0]
	var lines=[]
	var title=row[2]
	var body=""
	var extra=""
	var combined=str(room)+"/"+id
	if combined not in visits:visits.append(combined)
	if row[3]=="talk" and combined not in people:people.append(combined)
	match id:
		"guide":
			if returned:
				body="今夜的最后一声钟，我在阶下也听见了。谢谢你。"
			elif begun:
				body=reminder()
			else:
				body="你们从山下来的？往年这个时候，山下和教堂会一前一后地响铃。"
				extra="今年只响了上面那声。替我到下街西边的高台去，试一试那只铜铃吧。"
				begun=true
		"snowgirl":
			body="我小时候，山谷里密密麻麻全是灯。现在得等雪停，才能数清还剩几盏。"
			if returned:body="那扇窗亮了！瞧，就在两棵杉树中间。"
		"reader":
			body="这本册子上，写的全是新纽带市的老街名。好几条连我都没听说过。"
		"messenger":
			if "letter" in receipts:body="信已经送到了。收信人摸着信封上的雪花，笑了好久。"
			elif letter:
				body="捎来的那封信，收件地址只写了「有钟声的地方」。我想我知道该交给谁了。"
				receipts.append("letter")
			else:body="下街的见习生又碰上了认不得的门牌吧。碰见她的话，帮我带封信上来。"
		"nun":
			body="大门一直开着。穿过门厅，第一排长椅后边往左走，有一间小祷室。"
			if heard and not candle:body="听到回声的人，去左边的小堂点盏灯吧。别忘了把手捂暖。"
		"lantern":
			body="灯座上刻了一排小字。\n「这场雪落在每一个还记得冬天的人身上。」"
		"hawker":
			body="油灯一盏换两张饼。灯芯今天白送，这么大的雪，谁都不该摸黑走。"
			if "lamp" in receipts:body="灯油快烧干之前记得回来，我替你添满。"
			elif bread:
				body="是安妮家的饼！……瞧，油灯给你。这块最焦的边，给我就好。"
				receipts.append("lamp")
		"lookout":
			body="再往北两步，右手边就是铜铃。别怕吵醒我，我等那声响等了整个冬天。"
			if heard:body="好久没听见它响了。刚才山腰上，有人亮了一下灯。"
		"patron":
			body="教堂里那架风琴，只要拉开最左边的栓，听起来就像下雪时的风。"
		"child":body="热饼要藏在围巾下面，才不会一出门就冻硬。"
		"post":
			if "letter" in receipts:body="谢谢你！原来没有门牌的信，也能寄到。"
			elif not letter:
				body="这封信连街名都没有。能帮我交给教堂门前的邮差吗？"
				extra="信封上沾着一小片融不掉的雪。"
				letter=true
			else:body="邮差戴着一顶绿帽子，就站在教堂门口的右边。"
		"gatekeeper":body="这里往北是教堂，西边的台阶能走到高地。想避风的话，东边有家旅店。"
		"traveller":body="不知怎么回事，我每次回到镇子，怀表上都是十二月的同一天。"
		"baker0":
			body="出炉了，慢些拿。手心里这点热，够你从这扇门走到教堂了。"
			if room==1:body="以前，每盏灯都是照着一扇窗放的。现在窗子少了，灯还是一盏都不敢少。"
			elif not bread:extra="接过一只烤得微焦的圆饼。";bread=true
			else:body="炉火还旺着。坐一会儿，等风小些再走吧。"
		"baker1":body="床已经铺好了。早上要是听到铃声，就拉开窗帘，整座山谷都是金色的。"
		"overlook":
			body="风把雪往山下吹。很远的地方，有几扇窗户依次亮起，又依次熄灭。"
			if returned:body="窗灯连成了一条线，顺着旧街的走向，一直延伸到看不见的地方。"
		"westclock":
			title="雪下的铜铃"
			if not heard:
				body="轻轻拨开积雪，铜铃响了。第二声却从远处传来，像有人在山下应门。"
				extra="内壁刻着一行字。\n「等你听到回声，去教堂西边的小堂，替我点一支蜡烛。」"
				begun=true;heard=true
				if candle:extra="响声化成一缕蓝光，指向大教堂深处。"
			elif returned:body="山上山下，两声清亮的叮咚隔着雪幕重叠了。"
			else:body="铃音在掌心震了一下。"+reminder()
		"acolyte":body="沿着地毯一直走，就能看见蓝火。想点蜡烛的话，从我身后向左拐。"
		"organist":body="风琴里有一根音管，接到了教堂外头。听，风穿过它的时候会唱歌。"
		"priest":
			body="许多年前，山下的人搬到这里过冬。他们把回家的路写进了歌里。"
			if candle and heard:body="去吧。把铃声带到后面的蓝火旁。"
		"traveller_nave":body="等雪停了，我想去看看真正的山。你见过吗？"
		"caretaker":body="晚上，玻璃上的星星会一颗一颗亮起来。我守在这儿，是怕自己错过第一颗。"
		"ledger":
			body="「旧版全感接入 · 冬季街区」\n最后一次维护记录，停在许多年前的平安夜。"
			extra="页边有一行手写的小字。\n「若有人回来，听到两声铃响，就算报过平安。」"
		"choir":body="以前合唱团有十二个人。只要我还记得领唱的那句，后面的和声就会自己接上来。"
		"votive":
			title="西侧小堂"
			if not candle:
				body="火苗斜了一下，稳稳地立住了。窗上的积霜从中间化开，露出一小片蓝。"
				candle=true;begun=true
				extra="从门外传来低低的和声。"+reminder()
			else:body="点过的蜡烛还亮着。"+reminder()
		"blue_flame":
			title="回声圣坛"
			if returned:body="蓝火平静地烧着。风里，有人小声说了句「到家了」。"
			elif heard and candle:
				body="蓝焰弯向你的手心。铜铃的余音穿过长椅，翻过积雪，落进山谷。"
				extra="一声。又一声。\n这一次，山下有人答了。"
				returned=true
			else:
				begun=true
				body="火里映出两处空白。一处是下街高台的铜铃，一处是教堂西侧的烛台。"
				extra=reminder()
		_:body="窗外的雪还在下。"
	if body!="":lines.append([title,body])
	if extra!="":lines.append([title,extra])
	return lines
