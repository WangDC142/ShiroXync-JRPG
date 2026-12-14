extends RefCounted
## Story and quest journal. The ambient details hint at the city's economy
## without revealing the upper district's secret to a new recruit.
const Atlas=preload("res://scripts/field/atlas.gd")
const Story=preload("res://scripts/story.gd")
const SIDE=["一碗不烂的面","反面的字","停电之前","找猫的机器","屋顶上的风","借给下一站"]
const GIVERS=["阿满　·　霓虹夜市","穿雨衣的客人　·　霓虹夜市","青禾　·　霓虹夜市","投递机　·　霓虹夜市","折枝　·　潮痕渠桥","借伞架　·　阿满面馆"]
const TASKS=[
	["在夜市的红灯笼下和阿满说说话。","把热汤面送到旧环线西南角，交给巡线员冯叔。","带着空饭盒回夜市，告诉阿满哥哥今晚会回家。","面没有坨。军需处和街坊都给小队留了九折价。"],
	["夜市的雨棚下，有位一直等不到车的客人。","在旧环线的花坛长椅边找一张半截车票。","把票根交给夜市穿雨衣的客人。","车票背后写着一条回家的路。"],
	["问问夜市的青禾，修配铺还接不接急单。","穿过站台左侧的检修车，按值班记录的顺序合上三处断路器。","机房恢复供电。回夜市向青禾报平安。","招牌亮了，关了好多年的报时钟也重新走动。"],
	["夜市护栏旁，投递机正在寻找一位特殊收件人。","在夜市找到黑猫芝麻。","去沉降街口的南环路，找遗落的投递机。","带回旧芯片，交给夜市的投递机。","两台机器记得同一只猫。"],
	["到渠桥西北的旧茶摊，听听拾荒人的故事。","击败沉降街口北侧环路的断翼哨兵。","带着拾音器回到渠桥西北的茶摊。","折枝终于听见了风。"],
	["进夜市东面的面馆，看看门帘右边的借伞架。","清理拟态售货机并调查右侧车门后，再进末班车厢，检查左边那把黄伞的借用牌。","问问在霓虹夜市南边来回走动的撑伞女孩。","回阿满面馆，把新的借伞地点登记在门边的架子上。","下场雨来的时候，乘客可以在七号车取到一把伞。"]]
const DONE=[3,3,3,4,3,4]
const TARGETS=[
	[[1,"cook"],[2,"porter"],[1,"cook"]],
	[[1,"raincoat"],[2,"ticket"],[1,"raincoat"]],
	[[1,"tech"],[6,"log6"],[1,"tech"]],
	[[1,"postman"],[1,"cat"],[4,"tag"],[1,"postman"]],
	[[3,"hermit"],[4,"sentinel"],[3,"hermit"]],
	[[9,"umbrellas"],[8,"yellow"],[1,"umbrella"],[9,"umbrellas"]]]
const PRIZES=[
	[135,34,1,{"meal":2}],[145,40,1,{"r4":1}],[210,70,2,{"c4":1}],[160,68,2,{"r5":1}],[280,86,2,{"r6":1}],[175,52,2,{"r8":1}]]
const LABELS=["供货九折 · 热汤面 ×2","换乘纪念章","双轨谐振器","铃铛项圈","暮光怀表","雨滴别针"]
const FUSES=["fuse_r","fuse_l","fuse_m"]
const SOURCES={
	"newspaper":["晚报第七版","读者来信：新线号称只要闭眼就能到站。可我在这条线上坐了二十一年，就是为了看那五分钟日落。"],
	"latch":["乘务员室","门缝里卡着一截旧车票。上面有一行手写的小字：请把睡着的人叫醒后再下班。"],
	"window":["面馆的玻璃窗","最后一班快车从大厦间穿过。坐在窗口数到七，列车的灯影才从汤碗里消失。"],
	"notice":["交班公告","七街以南的旧线暂停运营。没有陪同人员的沉浸终端不得通过下行闸机。请各队员以人工点名为准。"],
	"log0":["医务室备忘","今天有三人主动要求延长沉浸时长。第三位的伴随无人机把他的哭声识别成了笑声。"],
	"ad":["街区广播","「新纽带市祝您晚安。陪伴模式已升级，您可以永久跳过不愉快的记忆。」"],
	"outlook":["玻璃护栏","护栏下的车流像一条发光的河。远处楼里，有一整排窗户同时亮起，又同时熄灭。"],
	"log2":["列车时刻簿","末班车 18:42 到站。乘客七人。检票程序却把同一个孩子的下车请求计了八次。"],
	"log3":["水道测流仪","水向东流，仪表上的小箭头却指向西方。被冲走的信号正在逆流，像在寻找来路。"],
	"tram":["旧电车","车窗上全是小孩用指尖画的路。最后一条线越过水闸，消失在蓝色的裂缝里。"],
	"log4":["稽查记录","下层第 412 天。补给车回来了两次，司机一次也没下车。他的终端还在替他打卡。"],
	"log5":["越界记录","最后一次连接只持续了一秒钟。发信人一栏写着「留在站台的人」。"],
	"log7":["保管员第 908 次值班","交接须知：西库查收件人，东库听录音。听完给它留五分钟。极昼一直等着有人和它道晚安。"],
	"log6":["检修员的便笺","先照亮日出的方向，再送电去日落的方向，最后合上北侧主闸。用人话说，东、西、北。"]}
var book
var field
func bind(owner,record):
	field=owner
	book=record
func update_flags():
	if "sentinel" in book.d.defeated and book.d.tasks[4]==1:book.d.tasks[4]=2
	if book.has("repaired") and book.d.tasks[2]==1:book.d.tasks[2]=2
	if book.d.tracked>=0 and done(book.d.tracked):book.d.tracked=-1
func done(i):
	return book.d.tasks[i]>=DONE[i]
func completed():
	var n=0
	for i in SIDE.size():n+=int(done(i))
	return n
func main_hint():
	var step=book.d.step
	if step==11 and not book.has("bell_read"):
		if not 7 in book.d.visited:return "结案后的调查 · 从治安局沙盘西北侧搭冷存电梯，到零度档案库查找多出的一声铃。"
		if not book.has("spool_l"):return "第八声铃 · 调查零度档案库西北侧的送达回执。"
		if not book.has("spool_r"):return "第八声铃 · 去档案库东北侧，取回原始音轨。"
		if "custodian" not in book.d.defeated:return "第八声铃 · 接触中央通道的守库熊。先在左右两翼整理装备。"
		return "第八声铃 · 登上中央阶梯，把两份录音放在一起听。"
	if step==5:
		if book.has("post_a"):return "已接通北岸。沿电车右方的弯道，去东北水闸接通另一座信号桩。"
		if book.has("post_b"):return "已接通水闸。沿渠桥中段的阶梯上行，接通北岸信号桩。"
	if step==8 and book.has("gate_w"):return "西侧星盘已亮。穿过中央圆台，校准东侧星盘。"
	return Atlas.MAIN_HINT[step]
func target(i=-1):
	var d=book.d
	if i==-1:
		if d.step==5 and book.has("post_a"):return [3,"post_b"]
		if d.step==8 and book.has("gate_w"):return [5,"gate_e"]
		if d.step==11:
			if book.has("bell_read"):return []
			if not book.has("spool_l"):return [7,"spool_l"]
			if not book.has("spool_r"):return [7,"spool_r"]
			if "custodian" not in d.defeated:return [7,"custodian"]
			return [7,"last_bell"]
		return Atlas.MAIN_DEST[d.step]
	if done(i):return []
	if i==5 and d.tasks[5]==1 and d.step<4:return Atlas.MAIN_DEST[d.step]
	if i==2 and d.tasks[2]==1 and book.has("log6"):return [6,FUSES[mini(d.switches.size(),2)]]
	return TARGETS[i][d.tasks[i]]
func local_goal():
	var t=target(book.d.tracked)
	if t.is_empty():return ""
	if t[0]==book.d.area:return t[1]
	var route=Atlas.route(book.d.area,t[0])
	if route.is_empty():return ""
	return field.atlas.destination(route[0])
func next_mark(id):
	if id==local_goal():return "main"
	for i in SIDE.size():
		var t=target(i)
		if not t.is_empty() and t[0]==book.d.area and t[1]==id:return "side"
	return ""
func task_hint(i):
	if i==5 and book.d.tasks[5]==1 and book.d.step<4:return "车厢暂时封闭。"+main_hint()+"  确认乘客情况后，从右侧车门上车。"
	return TASKS[i][book.d.tasks[i]]
func _talk(name,lines,end=""):
	field.talk(name,lines,end)
func _ask(title,body,key,accept="接受",decline="稍后"):
	field.ask(title,body,key,accept,decline)
func _reward(i,speaker,text):
	if done(i):return
	book.d.tasks[i]=DONE[i]
	if i==0:book.mark("discount")
	var a=PRIZES[i]
	var r=book.grant(a[0],a[1],a[2],a[3])
	book.note("委托完成　"+SIDE[i])
	update_flags()
	field.app.sound.play("victory",.65)
	_talk(speaker,[text,["委托完成　·　"+SIDE[i],r+("　·　商铺九折" if i==0 else "")]])
func begin(i):
	if book.d.tasks[i]!=0:return
	book.d.tasks[i]=1
	book.note("接取委托　"+SIDE[i])
	book.d.tracked=i
	update_flags()
	field.app.say("已追踪「"+SIDE[i]+"」　J 可切换任务")
	match i:
		0:_talk("阿满",["麻烦你。汤和面我装在两层里，他说这样泡三个小时都不会烂。"])
		1:_talk("雨衣客",["我坐的那张长椅靠着一丛小花。票根背面有铅笔字，别让它淋湿了。"])
		2:_talk("青禾",["站台西边那节检修车还通着机房。进门先看值班记录，每次合闸得按顺序。"])
		3:_talk("投递机 04",["检索条件已更新。收件人名叫芝麻，有四只脚，从来不接电话。"])
		4:_talk("折枝",["那只石像鬼还在沉降街口北面盘旋。里面有我的拾音器。带回来就好，别管它破成什么样子。"])
		5:_talk("阿满",["你们往七号车左边找。最后借它的姑娘一听到雨就往这边跑，这次却没回来。",["律","我们先查借用牌，问清楚再说。"]])
func _story(area,first,last):
	var result=[]
	for k in range(first,last):
		var line=Story.SCRIPT[area][k]
		result.append([field.app.battle.NAMES[line[1]],line[3]])
	return result
func encounter_intro(id):
	match id:
		"mimic":return _story(0,4,6)
		"lens":return _story(1,2,4)
		"wyrm":return _story(2,1,4)
		"custodian":return [["悠","它刚才盯的不是我们。你们听，喇叭里有人说话。"],["露娜","它把自己的接收器借给了那个孩子。可每次重播，守卫指令都会把连接切断。"],["律","让它停下来。绘茉，你留意一下那段录音。"]]
	return []
func investigate(o):
	var d=book.d
	var id=o.id
	if id in Atlas.PORTS and not (id=="train_door" and d.step<4):
		var gate=Atlas.PORTS[id]
		if d.step<gate[2]:
			_talk(o.label,[{"vault":"冷存层正在封库。失响站台结案后，凭雷欧的批文即可进入。","lift":"先向沙盘前的雷欧科长报到。","metro":"闸机还没开。程站长就在阶梯左边。","service":"检修车厢暂时封闭。","tunnel":"先确认站台上七名乘客的情况。","east":"东侧线路还未接通，先检查渠桥上的信号桩。","rift":"入口被重重噪声挡住了，先找到信号中继器。"}.get(id,"这条通道暂未开放。")])
		else:field.travel(gate[0],gate[1])
		return
	if id in Atlas.CHESTS:
		if id in d.cases:field.app.say("这个箱子已经开过了。");return
		var r=Atlas.CHESTS[id]
		d.cases[id]=true
		var prize=book.grant(r[0],r[1],r[2],r[3])
		book.note("发现物资　"+prize)
		field.app.sound.play("find")
		_talk("发现物资　·　%02d / %02d"%[d.cases.size(),Atlas.CHESTS.size()],[prize])
		return
	if id in SOURCES:
		var line=SOURCES[id]
		if not book.has(id):book.mark(id);book.note(line[0]+"　"+line[1]);d.checks+=1
		_talk(line[0],[line[1]])
		return
	match id:
		"spool_l","spool_r":
			if book.has(id):
				_talk(o.label,["接收端 08　·　收件人：存档守卫「极昼」。" if id=="spool_l" else "音轨末尾保留了一声轻轻的「晚安」。"])
				return
			book.mark(id)
			field.app.sound.play("chime",.73)
			if id=="spool_l":
				book.note("西库　孩子的下车请求，送达了第八个接收端。")
				_talk("露娜",["七个乘客，八个接收端。最后一个地址……就在这道门后面。",["律","保管员说的极昼，是头装甲熊。它怎么会有乘客编号？"]])
			else:
				book.note("东库　末班车下车铃的尾音里藏着一句晚安。")
				_talk("音频修复",["一个小男孩把嘴贴得很近，小声说了句「晚安」。",["绘茉","车上太吵了。得去北边的控制台，把两条轨道叠到一起听。"]])
			if book.has("spool_l") and book.has("spool_r"):field.app.say("封锁解除　·　守卫出现在中央通道")
		"last_bell":
			if book.has("bell_read"):_talk("归档录音",["当。很快，另一声铃轻轻响了一下。"]);return
			if not "custodian" in d.defeated:_talk("休眠的终端",[main_hint()]);return
			book.mark("bell_read")
			var gift=book.grant(350,120,3,{"r7":1})
			book.note("档案归位　守卫替孩子按响了第八声铃。")
			field.app.sound.play("chime")
			_talk("录音回放",["「我够不到。你替我按一下，可以吗？」",["绘茉","原来是它替他按的。车上最后一个醒着的，是这头熊。"],["悠","难怪它在这儿等了这么久。"],["律","晚安，极昼。我们到站了。"],["档案归位",gift]])
		"leo":
			if d.step==0:
				d.step=1
				book.note("雷欧派发紧急任务。先去霓虹夜市找站长。")
				var lines=["先别下班。老程刚从七街打来电话，说他那趟空车，车里有七个人。",["悠","空车里有七个人？科长，你杯里到底装的什么？"],"按系统记录，这辆车在十八点四十二分就已经清空了。可老程数了两回，还是七个。"]
				lines.append_array(_story(0,0,4))
				lines.append(["雷欧","你们坐东边的电梯去夜市，老程在车站台阶边等。打开终端可以学新招，军需处还有一批新货。"])
				_talk("雷欧",lines)
			elif d.step==10:
				d.step=11
				d.tracked=-1
				book.grant(520,145,3,{"r6":1})
				book.note("结案　七名乘客全部获救。录音里多出一声下车铃。")
				var lines=["老程刚才打来电话。他把最后一个孩子亲手交给了家属。你们带回来的录音，我也听了一遍。"]
				lines.append_array(_story(3,0,5))
				lines.append(["雷欧","结案奖金已经到了。怀表留给你们。沙盘西北侧的冷存电梯也开了。想再听听那一声铃，就去那儿。"])
				_talk("雷欧",lines,"ending")
			elif d.step==11:_talk("雷欧",["小队准假。要是实在闲不住，去看看街坊留下的委托。还有，悠的维修账单我替她报了。"])
			else:_talk("雷欧",["七个人都要带回来。需要补给就找桐，医务室随时可以休整。",["行动目标",main_hint()]])
		"supply":
			if not book.has("starter"):
				book.mark("starter");book.add("kit",2);book.add("soda")
				_talk("军需官 · 桐",["先拿走这两份急救包，还有一瓶青柚汽水。挑好装备记得装上，放在背包里可不管用。"],"shop:supply")
			else:field.shop(id)
		"clinic","camp":_ask("休整至换班","全队恢复全部 HP 和 SP。野外巡逻的故障兽会重新出现，已经击败的首领不会复活。","rest","免费休整","暂不休整")
		"officer":_talk("外勤警员",["巡逻时按住 Shift 可以跑。地图上看见故障兽，绕开就能避战。",["绘茉","被追上也别急，试试用它的弱点打碎护盾。"]])
		"master":
			if d.step==1:
				d.step=2
				book.note("站长打开了旧线的闸机。碰触拟态售货机，阻止它进食。")
				_talk("程站长",["闸门开了。我不让别人进，免得再搭进去几个。",["律","最后靠近列车的东西，你还记得吗？"],"一台本该钉在地上的售货机。别笑，我看着它走过去的。",["悠","明白。站台东头，看得见才碰得着。咱们能绕开小的，先逮那台大的。"]])
			else:_talk("程站长",["你们回来以后，车站的钟又开始走了。" if d.step>=10 else "看好月台边。那团亮晶晶的东西看着像广告牌，其实会咬人。"])
		"train_door":
			if d.step==3:
				d.step=4
				book.note("六名乘客苏醒。一名孩子的信号指向下层水道。")
				var lines=_story(1,0,2)
				lines.append(["律","从站台东南角的隧道下去。水道那头有我们的抢修员，先确认路线。"])
				lines.append(["程站长","七号车现在安全了。还要查什么，随时可以从这扇门进去。"])
				_talk("绘茉",lines)
			else:_talk("末班车厢",["有人在车里按铃。售货机伸出的细线还连在座椅上。" if d.step<3 else "车门上的感应器已经恢复了。有人把一张小小的感谢卡贴在窗上。"])
		"repair":
			if d.step==4:
				d.step=5
				_talk("抢修员 · 苇",["有个孩子一直在旧频道里问，哪一站下车。信号太弱，我答不了他。",["绘茉","能把水道两边的旧桩子借给我吗？"],"北岸一座，东北水闸一座。两座全接上，就能定位东边那条断街了。"])
			else:_talk("抢修员 · 苇",["沿河找台阶。还有，主桥下面藏着条绳桥，走慢点。"])
		"post_a","post_b":
			if d.step==4:_talk(o.label,["验收未完成。联系西侧入口的抢修员。"]);return
			if book.has(id):field.app.say("信号稳定。");return
			book.mark(id)
			field.app.sound.play("boost")
			if book.has("post_a") and book.has("post_b"):
				d.step=6
				book.note("双桩接通。沿渠桥东侧进入沉降街口。")
				_talk("绘茉",["接通了。孩子的信号每隔四秒就会闪一下。",["律","沿渠桥一直往东。看见那台旧摄像机就停下，它在盯着我们。"]])
			else:_talk("绘茉",["第一座恢复供电。另一头还有一座。",["当前目标",main_hint()]])
		"relay":
			if d.step==7:
				book.mark(id);d.step=8
				var lines=_story(2,0,1)
				lines.append(["露娜","裂隙另一头有两座星盘。日落先于日出，先西边，再东边。"])
				_talk("悠",lines)
			else:_talk(o.label,["窥镜蛛还截着这片区域的信号。" if d.step<7 else "信号指向东北方的裂隙。"])
		"gate_w","gate_e":
			if book.has(id):field.app.say("星盘已校准。");return
			if id=="gate_e" and not book.has("gate_w"):_talk("露娜",["顺序不对。这里的时间在倒流，先去西边找日落。"]);return
			book.mark(id)
			field.app.sound.play("boost")
			if id=="gate_w":_talk("露娜",["第一束光亮了。星门对面的那座还在等我们。"])
			else:
				d.step=9
				_talk("露娜",["两束光交汇了。现在能看清了，阶梯前的影子一直在等我们。"])
		"fuse_l","fuse_m","fuse_r":
			if book.has("repaired"):field.app.say("供电正常。");return
			if id in d.switches:field.app.say("这处断路器已接通。");return
			if id!=FUSES[d.switches.size()]:
				d.switches.clear()
				for flag in FUSES:d.flags.erase(flag)
				field.app.sound.play("cancel")
				_talk("安全继电器",["相序错误，三处开关已复位。入口西侧的值班记录里写着接线次序。"])
			else:
				book.mark(id);d.switches.append(id);field.app.sound.play("boost")
				if d.switches.size()==3:
					book.mark("repaired");update_flags()
					_talk("悠",["亮了！夜市那边应该也能听见钟声了。等会儿去跟青禾说一声。"])
				else:field.app.say("相序正确　·　已接通 %d / 3"%d.switches.size())
		"yellow","seat7","crane","cab_audio","supper","jukebox","table","umbrellas","counter","round_table":interiors(id)
		_:side_dialogue(id)


func side_dialogue(id):
	var tasks=book.d.tasks
	match id:
		"unit07":
			if book.has("bell_read"):_talk("伴随终端 07",["第八段音轨已设为下班提示音。是否立即播放？",["律","播吧。今天就到这儿。"]])
			elif book.d.step>=9:_talk("伴随终端 07",["出勤时长已超限。医疗记录尚缺队长一人的签名。",["绘茉","别盯着我。是它自己发现的。"]])
			else:_talk("伴随终端 07",["在线人数，四。短波信号，良好。请使用 R 调用领队的现场能力。",["律","找补给交给我。赶路让悠来。要是前面有巡逻怪，就听露娜的。"],["绘茉","还有我。战斗之后，随时可以让我帮大家检查伤口。"]])
		"traveller":
			if book.d.step>=10:_talk("赶车的上班族",["闸机真的开了。我想坐一站，看看窗外。",["悠","把眼镜摘下来吧。到站了我叫你。"]])
			else:_talk("赶车的上班族",["我都走到这儿了，眼镜里还显示我在开会。",["悠","你刚才经过这家摊子三次了。"],"……那我给自己请个假。"])
		"umbrella":
			if tasks[5]==2:
				tasks[5]=3
				_talk("撑伞的女孩",["黄伞是我留下的。七号车的终点站连个雨棚都没有。",["绘茉","所以你把伞留给下车的人了？"],"嗯。系统却一直说我逾期不还。下次我借伞，还能赊给我吗？",["律","我们去把那节车厢登记成借伞点。"]])
			elif book.has("repaired"):_talk("撑伞的女孩",["你们也听到了吧？书店屋顶的钟又响了。小时候，妈妈教我数到七就回家。"])
			else:_talk("撑伞的女孩",["雨声是从伞外面来的。为了听清楚，我把陪伴模式关了。",["露娜","试试看走到护栏那边。还能听见下面的水声。"]])
		"cook":
			if tasks[0]==0:_ask("委托　·　一碗不烂的面","阿满想请你顺路给旧环线西南角的巡线员送一碗面。他是她哥哥，已经两天没有回家了。","quest:0")
			elif tasks[0]==1:_talk("阿满",["别急，汤和面是分开的。哥哥在站台西南边，穿件黄雨衣。"])
			elif tasks[0]==2:_reward(0,"阿满","饭盒洗过了。他说今晚回来？那我给他留门。从今天起，你们在街坊这里买东西都打九折。")
			else:_talk("阿满",["面又煮开了。旁边那台机器可以点单，替我看着它，可别让它长出脚来。"],"shop:noodle")
		"porter":
			if tasks[0]==1:
				tasks[0]=2
				_talk("巡线员冯叔",["她还记得我不吃葱。等我把饭盒冲一冲……",["绘茉","你回家跟她说，她会更开心。"],"对。你替我带句话，今晚回家。"])
			else:_talk("巡线员冯叔",["左边这节车连着机房，右边那节才载客。以前孩子们都知道。"])
		"raincoat":
			if tasks[1]==0:_ask("委托　·　反面的字","「我想找回一张旧车票。我先生忘事以后，总在背面给自己写东西。上次我们坐在站台的花坛旁。」","quest:1")
			elif tasks[1]==1:_talk("雨衣客",["票面已经褪得发白了，背后有一行很小的字。"])
			elif tasks[1]==2:_reward(1,"雨衣客","「我太太在楼梯下等我。穿粉色那件。」他出门之前还笑我总穿这件。谢谢你。")
			else:_talk("雨衣客",["我把下次见面的时间也写在背面了。"])
		"ticket":
			if tasks[1]==1:
				tasks[1]=2
				_talk("捡到半截车票",["车票被一枚硬币压在长椅的缝隙里。背面的字涂了又改，只有最后一行能看清。"])
			else:_talk("旧长椅",["两抹很浅的凹陷并排留在座板上。"])
		"tech":
			if tasks[2]==0:_ask("青禾修配铺","夜市的报时钟断电了。愿意去站台的检修车里替我查一查吗？修好了，送你一枚双轨谐振器。","quest:2","接取委托","先看商品")
			elif tasks[2]==2:_reward(2,"青禾","我听到响声就知道是你们。两路电现在都稳了。这是我拆下来的旧芯，给你们用刚好。")
			else:field.shop("tech")
		"postman":
			if tasks[3]==0:_ask("委托　·　找猫的机器","「包裹投递失败 107 次。收件人芝麻没有登记住址。请求协助确认收件人仍在本街区。」","quest:3")
			elif tasks[3]==3:_reward(3,"投递机 04","已接收前任投递员的记忆。确认包裹内容，猫粮一袋。上次投递后，它长大了很多。")
			else:_talk("投递机 04",["投递成功。好评来自四只脚印。" if done(3) else task_hint(3)])
		"cat":
			if tasks[3]==1:
				tasks[3]=2
				if book.has("chip"):tasks[3]=3
				_talk("芝麻",["喵。",["悠","它项圈上有个编号。上一台投递机最后出现的位置，在沉降街口南面的环路。"],["绘茉","难怪它每天都蹲在护栏边。"]])
			else:_talk("芝麻",["黑猫打了个哈欠，把脑袋凑近了你的手。",["露娜","我申请跟它换班。"]])
		"tag":
			if not book.has("chip"):
				book.mark("chip")
				if tasks[3]==2:tasks[3]=3
				_talk("投递机 03",["屏幕上最后一条记录，是一只黑猫踩在秤上，体重 1.9 公斤。芯片还可以读取。"])
			else:field.app.say("记忆芯片已回收。")
		"hermit":
			if tasks[4]==0:_ask("委托　·　屋顶上的风","「我以前录下风穿过屋顶天线的声音。石像鬼把拾音器带走了。你们去沉降街口时，能替我找回来吗？」","quest:4")
			elif tasks[4]==2:_reward(4,"折枝","几年前平台关掉了所有环境音。我再也没听见过这样的风。拿去吧，这只表比我的记性好。")
			else:_talk("折枝",["嘘……你听。它还在响。" if done(4) else "石像鬼在沉降街口北边那条窄路上。你从楼梯上去就能看到。"])
		"sleep":
			if not book.has("helped"):
				_ask("街边的住民","她还戴着上一代的沉浸镜。只剩一格电，指尖冷得像冰。要消耗 1 个急救包，让绘茉为她处理吗？","help","使用急救包","暂时离开")
			else:_talk("街边的住民",["有辆红色的车要来接我。不是屏幕里的那种，对吧？"])
		_:field.app.say("这里暂时没有更多线索。")


const DINNER_TALKS=[
	[["律","四副碗筷。总算赶上一次了。"],["悠","你每次都说马上来，面都凉了还在写报告。"],["律","上次留在我桌上的保温杯，是谁的？"],["绘茉","你打开看看。底下有三个人的名字。"]],
	[["悠","赌一杯汽水。我从这里跑到治安局，能赶上第二首歌。"],["露娜","那台电梯坏了，楼梯一千零六十三级。"],["悠","……你怎么知道？"],["露娜","上次跟你赌输了，走过。"]],
	[["露娜","玻璃上有两个月亮。"],["绘茉","左边那个是厨房的灯。"],["露娜","我知道。上次停电，阿满点了四盏灯。那晚的月亮更多。"],["律","那就把靠窗这一桌留下。下次停电，我们也来。"]],
	[["绘茉","问你们一个问题。今天谁给医疗箱里的创可贴画了猫耳朵？"],["悠","有效果吗？"],["绘茉","小朋友没哭。还把贴歪的那只撕下来，给我重新贴了一遍。"],["悠","……那我再画一盒。"]]]
const DIAL=["supper","night","canal","base","rail","well"]
const SONGS=["四人桌","夜航七街","桥下的风","黄昏交班","停下的时针","星门以外"]
func interiors(id):
	var d=book.d
	match id:
		"umbrellas":
			match d.tasks[5]:
				0:_ask("委托　·　借给下一站","架上缺了一把黄伞，最后定位在七号车。阿满想知道一向准时还伞的那位姑娘是不是遇到了麻烦。","quest:5")
				3:
					_reward(5,"阿满","我这边已经收到登记了。下雨天，走到哪儿都能还伞才方便。这个小别针是她留给你们的。")
				4:_talk("借伞登记簿",["七号车　·　出借 1 次，按时归还 1 次。备注：下车的人说谢谢。"])
				_:_talk("借伞登记簿",[task_hint(5)])
		"yellow":
			if d.tasks[5]==1:
				d.tasks[5]=2
				book.note("借伞牌　用完请放回七号车左边第一张长椅。")
				_talk("绘茉",["伞没坏，也没有落灰。伞柄上还系着一块小木片。",["借伞牌","「用完请放回左边第一张长椅。给下一个忘带伞的人。」"],["悠","字是夜市那个女孩写的。我见过她在伞面上写名字。"]])
			else:_talk("借伞牌",["伞尖下面垫着一张折了三折的报纸。伞柄上刻着阿满面馆的店名。"])
		"seat7","crane":
			var first=not book.has(id)
			book.mark(id)
			if first:d.checks+=1
			if id=="seat7":_talk("露娜",["座位底下绕着一段旧耳机线。一头连着这只小小的接收器，另一头塞进了窗框。",["悠","电池还有电。右端的留声机应该能读。"]])
			else:_talk("绘茉",["纸鹤的翅膀上写着一串数字。",["悠","是个本地频率。东头的留声机正缺这个。"]])
		"cab_audio":
			if book.has("tape_played"):
				field.app.sound.play("chime",.61)
				_talk("留声机　·　18:41",["「我回家时，能把你的座位也留着吗？」"])
			elif book.has("seat7") and book.has("crane"):
				book.mark("tape_played")
				book.note("末班车的留声机　有人在录音里为一位看不见的朋友留座。")
				field.app.sound.play("chime")
				var prize=book.grant(90,32,1,{"soda":2})
				_talk("留声机　·　18:41",["「我回家时，能把你的座位也留着吗？」",["绘茉","这段录音的另一头……有人轻轻碰了下铃。"],["车厢调查完成",prize]])
			else:
				var clue="车厢中间的第七个座位下，似乎藏着一只接收器。" if not book.has("seat7") else "右侧座椅上的纸鹤，写着接收器的频率。"
				_talk("留声机　·　无信号",["缺少接收器和频道记录。"+clue])
		"table":
			var key="table_"+str(d.leader)
			book.mark(key)
			var seq=DINNER_TALKS[d.leader].duplicate(true)
			var count=0
			for j in 4:count+=int(book.has("table_"+str(j)))
			if count==4 and not book.has("family_table"):
				book.mark("family_table");book.add("meal",4)
				book.note("四人桌　阿满替每个人打包了一份热汤面。")
				seq.append(["阿满","你们四个好不容易能一块儿坐下来。给，一人一份，留着下回加班吃。"])
				seq.append(["窗边四人桌　·　4 / 4","获得热汤面 ×4。所有桌边对话都可以随时重听。"])
				field.app.sound.play("find")
			elif count<4:seq.append(["窗边四人桌　·　%d / 4"%count,"按 1 至 4 更换领队，还能听到其他人的故事。"])
			_talk("小队闲话",seq)
		"jukebox":
			var channel=posmod(DIAL.find(field.app.sound.current)+1,DIAL.size())
			field.app.sound.music(DIAL[channel],"rain_city")
			field.app.sound.play("turn",.41)
			field.app.say("夜班电台   %02d / %02d　·　%s"%[channel+1,DIAL.size(),SONGS[channel]])
		"supper":
			if book.has("well_fed"):_talk("阿满",["不急着再点一轮。下一场战斗的初始同步已经增加了 15。"]);return
			_ask("夜班套餐　·　四人份","花费 %d 信用点恢复全队 HP 与 SP。下场野外战斗全队初始同步 +15。野外已清理的巡逻怪不会刷新。"%book.dinner_price(),"supper","一起吃饭","暂不点餐")
		"counter":field.shop("noodle")
		"round_table":
			if d.step>=10:_talk("拼桌的常客",["看见站台的灯又亮了，我就在这儿多等了一班。今天用不着再叫车了。"])
			else:_talk("拼桌的常客",["我本来想找个没人的地方开会。坐下才发现，他们都在同一张虚拟餐桌前。",["露娜","尝得到汤吗？"],"闻不到。于是我把眼镜摘了。"])