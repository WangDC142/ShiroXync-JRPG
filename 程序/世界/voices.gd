extends RefCounted
## Dialogue is data. Only the short action keys below can change the journey.
const GOODS={
	"linn":"琳恩","aya":"小杏","moss":"磨坊主","turin":"图林","greta":"织娘","otto":"船夫",
	"nico":"守钟人","ward":"巡路人","crop":"果农","hugh":"木匠","poet":"行吟诗人","sentry":"路哨",
	"board":"桥头路牌","way":"东门告示","inn":"琥珀旅店","bell":"渡口钟楼","well":"石井",
	"passmap":"古道木牌","fork":"山口路牌","river":"林间路标","falls":"瀑边石刻","reed":"河滩",
	"pilgrim":"雁归门","wolf":"银鬃机械狼","bear":"受侵蚀的白熊","lantern":"芦苇滩",
	"west":"风铃渡","east":"望雁古道"}
const ENEMY={"wolf":"银鬃机械狼与断翼石像鬼","bear":"受侵蚀的白熊","lantern":"浮光水母与电路螳螂"}
const GOODBYE=["再想想","close"]

static func lines(id):
	var page=Journey.surveys.get(Journey.area,{})
	if page.get("hunt",{}).has(id):
		var e=page.hunt[id]
		return {"title":e[0],"lines":[e[1]],"options":[["迎战","fight_"+id],["先退开","close"]],"after":""}
	if page.get("texts",{}).has(id):
		var e=page.texts[id]
		var actions=[]
		var response=e[2]
		if response=="pass":actions=[["前往"+e[0],"route_"+page.transits[id].to],["暂留此地","close"]]
		if response=="peal":actions=[["拉开风门","peal"],["静静听一会儿","close"]]
		if response=="ring":actions=[["轻触露珠" if id=="crown_dawn" else "拉响钟绳","ring"],["静静听一会儿","close"]]
		if response=="shelter":actions=[["歇息　12 银币","rest"],["继续旅行","close"]]
		if response=="trade":actions=[["添置药囊　24 银币","buy"],["不用了","close"]] if Journey.herbs<3 else []
		return {"title":e[0],"lines":e[1],"options":actions,"after":response if actions.is_empty() else ""}
	var q=Journey.story
	var dark=Journey.dusk
	var rich=Journey.silver
	var p=[]
	var options=[]
	var after=""
	var who=GOODS.get(id,"风铃渡")
	match id:
		"linn":
			if q==0:
				p=["往年雁群飞到渡口，钟楼总要响三声。头两声唤船，第三声，是给还在山里的人指路。","今早只响了两声。守钟人的小铜铃落在了雁归门，那儿又来了一头银鬃狼。","你愿意去找找吗？从东门上古道，过吊桥，再沿石阶往山上走。"]
				options=[["我去找铜铃","accept"],["先在镇上转转","close"]]
			elif q==1:p=["顺着石桥一直往东。出了镇子，见到木阶就往上走。吊桥对面是通往雁归门的石阶。"]
			elif q==2:p=["野兽走了？那就好。它守着的石拱门上，有一截褪色的蓝铃绳。"]
			elif q==3:p=["是这只铃！把它交给上面钟楼前的老人吧。他一大早就站在那儿。"]
			else:p=["听，水车又比钟声慢了半拍。渡口终于像从前一样了。"]
		"nico":
			if q==3:
				p=["你把那只小家伙带回来了。铜上那条歪歪扭扭的雁，是琳恩小时候刻的。","大钟的声音过不了山坳，只有这只小铃能把第三声送出去。来，一起拉绳。"]
				options=[["拉响归雁铃","finish"],["稍等片刻","close"]]
			elif q==4:p=["回声过了河，还得绕两道山。不妨等一等，听它回来。"]
			elif q==0:p=["这钟啊，还缺一个音。集市台阶下的琳恩知道缘由。"]
			elif q==1:p=["我在雁归门歇脚时，把铃挂在了拱门底下。那头狼一来，便来不及取了。"]
			else:p=["石门下系着一截蓝绳。把小铜铃从绳结里解下来，就能听到它的声音了。"]
		"turin":
			p=["山路上总有磕碰。我的药囊能让你们每次在野外开战时，多带一份急救包。"]
			if Journey.herbs<3:options=[["添置药囊　24 银币","buy"],["不用了","close"]]
			else:p=["三只药囊都备齐了。过桥时可记得把搭扣扣紧。"]
		"aya":
			p=["我数到了七盏倒过来的灯！水车一转，它们就全碎啦。"] if dark else ["水车从来不歇脚。你猜它转一圈，小船能走多远？"]
		"moss":
			p=["这磨轮是用北岸老柏做的。秋水大，转一夜就够全镇吃三天。","上面那座窄木桥也能过河。想去钟楼，顺着东边石阶绕上去就行。"]
		"greta":
			p=["铃绳是我用蓝靛染的。淋过雨，颜色只会越洗越亮。"] if q<4 else ["今晚再织一条新铃绳。这回得多绕两道结。"]
		"ward":
			p=["路上遇敌时，我不会替你挑对手。想先试试招，我可以陪你演练一场。"]
			options=[["进入自由对战","practice"],["问问古道的路","hint"],["告辞","close"]]
		"otto":
			p=["看见河滩旁的那条小船了吗？沿码头往左，蓝旗下有船去芦湾。等第三声钟一响，我就收最后一趟网。"] if q<4 else ["船该开了。你把第三声钟带回来，这一程算我的。"]
			if q==4 and not Journey.known.has("ticket"):options=[["收下船夫的谢礼","ticket"],["不必客气","close"]]
		"crop":p=["红的是早熟苹果，黄的是山梨。荒了的果园就在西边台地上，听说篱笆后还有只老箱子。"]
		"hugh":p=["这桥下的梁换了三回，只有最里边一块是当年留下的。走到桥心，能听见它吱呀一声。"]
		"poet":p=["雨来前，瀑布声像满山的马蹄。雨停后，又只剩一根长长的琴弦。","过桥往东南走，是座旧采石场。有头白熊在那里徘徊，似乎受了伤。"]
		"sentry":p=["沿着高路走就能上吊桥。桥头下坡通往芦苇滩。那一带的浮光，千万别伸手去接。"]
		"inn":
			p=["阁楼的窗正对着水车。歇到"+("清晨" if dark else "入夜")+"，下一场野外战斗全员初始同步值增加 15 点。"]
			options=[["住一晚　12 银币" if dark else "歇到入夜　12 银币","rest"],["离开","close"]]
		"well":p=["井水倒映着半片云。井沿上有人刻了一行小字。","「沿河走，莫追水中月。认准三声钟，就能回家。」"]
		"bell":
			p=["青铜大钟下空出了一小截蓝绳。守钟人正等在门前。"] if q<4 else ["风从钟腔里穿过，小铃轻轻碰了一下。"]
			if q==4:after="ring"
		"board":p=["西　果市、琥珀旅店、药草铺、魔法学舍　　北　面包房、露娜家\n东　磨坊、东阶武器铺、望雁古道　　南　渡船码头"]
		"way":p=["向东穿过镇门，前往望雁古道。\n天黑后，请认准桥头的灯火。"]
		"passmap":p=["西　风铃渡　　东　石帘瀑布\n东　沿高路过吊桥，桥东分岔。"]
		"river":p=["北　古道渡口、石帘瀑布\n西南　芦苇滩，水边谨防野兽。"]
		"fork":p=["北　雁归门，循石阶而上。\n上层过栈桥通往风犁丘陵。东南下谷，穿过桥下山洞可到幽邃地窟。"]
		"falls":p=["石上只剩两句刻字。","「水落千尺散作雾，雁过一门便是家。」"]
		"reed":p=["水草间藏着几片泛蓝的羽毛。水面一荡，羽毛又飘向下游。"]
		"pilgrim":
			if q<2:p=["一只铜铃系在石拱门下。银鬃狼盯着你的手，拦住了去路。"];options=[["迎战守门的狼","fight_wolf"],["退开","close"]]
			elif q==2:p=["蓝绳已经褪了色。解开最后一道绳结，一只刻着归雁的小铜铃落进你的手心。"];after="retrieve"
			elif q==3:p=["回到风铃渡，把铜铃交给钟楼前的守钟人。"];options=[["沿原路返回镇口","home"],["继续探访古道","close"]]
			else:p=["山谷深处，隐约传来第三声钟。"];options=[["返回风铃渡","home"],["留下听风","close"]]
		"wolf","bear","lantern":
			p=[{"wolf":"银鬃狼守在铃绳前。头顶传来碎石滚动的声响，一只石像鬼也睁开了眼。","bear":"白熊的足迹绕成了一个圈。它不时抬起前爪，像在扯开什么看不见的东西。","lantern":"几团蓝光浮出草丛，水母的伞盖下响起了细碎的金属碰撞声。"}[id]]
			options=[["迎战"+("　·　强敌" if id=="bear" else ""),"fight_"+id],["先退开","close"]]
		"east","west":
			p=["前往"+who+"？"];options=[["出发","travel"],["暂留此地","close"]]
		_:
			if Journey.SPOILS.has(id):
				if Journey.opened.has(id):p=["箱子已经空了。"]
				else:p=["解开铜扣，打开了旧木箱。"];after="chest"
				who="旧木箱"
			else:p=["风吹过河谷。"]
	return {"title":who,"lines":p,"options":options,"after":after}

static func name_of(id):
	var page=Journey.surveys.get(Journey.area,{})
	if page.get("texts",{}).has(id):return page.texts[id][0]
	if page.get("hunt",{}).has(id):return page.hunt[id][0]
	return GOODS.get(id,"")

static func label(id,kind):
	match kind:
		"npc":return "交谈"
		"foe":return "迎战"
		"exit":return "前往"+name_of(id)
		"quay":return ("上岸 · " if Journey.sailing else "乘船 · ")+name_of(id)
		"stone":return name_of(id)
		"post":return "读路牌"
		"chest":return "已开启" if Journey.opened.has(id) else "开箱"
		"inn":return "投宿"
		"bell":return "聆听"
		"shrine":return "取下铜铃" if Journey.story==2 and id=="pilgrim" else "调查"
	return "查看"

static func goal_id():
	if Journey.bearing()!="":return Journey.bearing()
	if Journey.area not in ["town","passage"]:return ""
	match Journey.story:
		0:return "linn" if Journey.area=="town" else "wolf"
		1:return "east" if Journey.area=="town" else "wolf"
		2:return "east" if Journey.area=="town" else "pilgrim"
		3:return "nico" if Journey.area=="town" else "west"
	return ""
