extends RefCounted
## The field record owns all permanent progress. Tactical drills never operate on it.
const Combat=preload("res://scripts/combat.gd")
const Atlas=preload("res://scripts/field/atlas.gd")
const SLOT=["核心","防具","饰品"]
const MAX_LEVEL=15
const TYPES=["消耗品","核心","防具","饰品","物资"]
# 名称、类别、买价、效果说明、属性（% 或固定值）
const ITEMS={
	"kit":["急救包",0,65,"战斗中可按数字 6 救起一人。野外使用为全队恢复 170 HP。",{}],
	"soda":["青柚汽水",0,48,"探索中饮用，为全队恢复 20 SP。",{}],
	"meal":["热汤面",0,95,"全队恢复最大 HP 和 SP 的 45%。",{}],
	"gel":["医疗胶囊",0,120,"为全队恢复 55% 的最大 HP。",{}],
	"c1":["蓝弧芯片",1,145,"输出 +12%　适合持续作战。",{"pow":12}],
	"c2":["虹光矩阵",1,260,"输出 +21%　最大 SP +6",{"pow":21,"sp":6}],
	"c3":["赤潮超频核",1,420,"输出 +32%　速度 +7",{"pow":32,"spd":7}],
	"c4":["双轨谐振器",1,400,"输出 +18%　初始 BP +1",{"pow":18,"bp":1}],
	"a1":["巡查风衣",2,110,"最大 HP +65　受到伤害降低 5%",{"hp":65,"def":5}],
	"a2":["耐压外套",2,270,"最大 HP +110　受到伤害降低 10%",{"hp":110,"def":10}],
	"a3":["雨幕装甲",2,400,"最大 HP +160　受到伤害降低 16%",{"hp":160,"def":16}],
	"a4":["白昼轻甲",2,330,"最大 HP +90　速度 +14　最大 SP +8",{"hp":90,"spd":14,"sp":8}],
	"r1":["石英秒针",3,140,"速度 +16　初始同步 +5",{"spd":16,"sync":5}],
	"r2":["海萤耳坠",3,190,"最大 SP +18　每次行动后恢复 3 SP",{"sp":18,"regen":3}],
	"r3":["回声徽章",3,330,"初始同步 +22　受到伤害降低 6%",{"sync":22,"def":6}],
	"r4":["换乘纪念章",3,400,"初始 BP +1　最大 SP +12",{"bp":1,"sp":12}],
	"r5":["铃铛项圈",3,280,"输出 +10%　速度 +11　初始同步 +8",{"pow":10,"spd":11,"sync":8}],
	"r6":["暮光怀表",3,560,"初始同步 +18　初始 BP +1　速度 +8",{"bp":1,"sync":18,"spd":8}],
	"r7":["第八声铃",3,780,"初始同步 +25　行动后恢复 6 SP　最大 HP +75",{"sync":25,"regen":6,"hp":75}],
	"r8":["雨滴别针",3,365,"最大 SP +9　每次行动后恢复 4 SP　受到伤害降低 5%",{"sp":9,"regen":4,"def":5}],
	"fragment":["结晶残片",4,68,"故障兽留下的结晶。可在商铺出售。",{}]
}
const SHOPS={
	"supply":["kit","soda","gel","c1","a1","r1","r2"],
	"tech":["c1","c2","a1","a2","r1","r2","r3","c3","a3","a4"],
	"noodle":["meal","soda","kit"],
	"van":["kit","soda","gel","meal","c2","a2","a4","r3","c3","a3"]
}
const SHOP_NAMES={"supply":"外勤军需处","tech":"青禾修配铺","noodle":"末班面馆","van":"流动救援站"}
# Name, required level, JP, long description. Active moves replace one named slot.
const LESSONS=[
	[["回风刃",1,2,"主动技 · 替换交叉刃。对全体敌人发动两轮双刀攻击，每次命中弱点都能削盾。"],
	["不动如山",2,2,"被动技 · 最大 HP 提升 90，所有受到的伤害再降低 6%。"],
	["破晓三式",3,3,"主动技 · 替换交叉刃。双刀三连击，对失衡目标额外增伤 35%。"],
	["队长指令",5,4,"被动技 · 全队初始同步 +9。律自身初始 BP 另加 1。"],
	["燎原双刃",1,2,Combat.Gear.ARTS[0][0][6]],
	["霜落断岳",3,3,Combat.Gear.ARTS[0][1][6]]],
	[["磁暴连锁",1,2,"主动技 · 替换弧光连射。对敌方全体发动两轮手枪附电攻击。"],
	["飞驰",2,2,"被动技 · 速度 +17，最大 SP +10。"],
	["穿云五连",3,3,"主动技 · 替换弧光连射。手枪连续攻击五次，适合快速击破护盾。"],
	["零点超频",5,4,"被动技 · 初始 BP +1，所有伤害增加 15%。"],
	["焰尾弹",1,2,Combat.Gear.ARTS[1][0][6]],
	["雷光齐射",3,3,Combat.Gear.ARTS[1][1][6]]],
	[["坠星",1,2,"主动技 · 替换月相回旋。集中星术攻击一个目标三次。"],
	["浅眠",2,2,"被动技 · 每次行动结束后恢复 5 SP，最大 SP +8。"],
	["银海潮汐",3,3,"主动技 · 替换月相回旋。两次神秘冲击全体，第一击无视弱点削盾。"],
	["新月咏唱",5,4,"被动技 · 初始同步 +17，所有伤害增加 13%。"],
	["星轨叩击",1,2,Combat.Gear.ARTS[2][0][6]],
	["霜花杖",3,3,Combat.Gear.ARTS[2][1][6]]],
	[["双向接驳",1,2,"主动技 · 替换生命回路。救起或治疗单人，并为目标补充 12 SP。"],
	["备用电池",2,2,"被动技 · 最大 SP 提升 16，速度 +10。"],
	["返航信标",3,3,"主动技 · 替换生命回路。治疗或救起全队，消耗 24 SP。"],
	["晨间巡护",5,4,"被动技 · 治疗量与伤害提升 20%，每次行动恢复 4 SP。"],
	["光谱扫描",1,2,Combat.Gear.ARTS[3][0][6]],
	["薄冰回刃",3,3,Combat.Gear.ARTS[3][1][6]]]
]
const ABILITIES=Combat.Gear.VARIANTS
const PERKS=[
	[{"hp":90,"def":6},{"bp":1}],
	[{"spd":17,"sp":10},{"bp":1,"pow":15}],
	[{"regen":5,"sp":8},{"sync":17,"pow":13}],
	[{"sp":16,"spd":10},{"pow":20,"regen":4}]
]
var d={}
var last_loot={}
var last_message=""
func fresh():
	d={"ver":2,"area":0,"pos":Vector2(783,708),"face":3,"step":0,"credits":360,"lv":1,"xp":0,"leader":0,
		"bag":{"kit":3,"soda":2,"meal":1},"jp":[2,2,2,2],"research":{},"skills":[[],[],[],[]],"panel":[-1,-1,-1,-1],
		"equipment":[["","",""],["","",""],["","",""],["","",""]],
		"hp":[],"sp":[],"flags":{},"cases":{},"visited":[0],"defeated":[],"patrol":[],"tasks":[0,0,0,0,0,0],
		"field_cd":[0.,0.,0.],"first_aid":true,"switches":[],"kills":0,"minutes":0.0,"rev":0,"seen":[],"tracked":-1,"stepcount":0,"checks":0,"diary":[],"time":"黄昏"}
	for i in 4:
		var st=stats(i)
		d.hp.append(st.hp)
		d.sp.append(st.sp)
	last_loot={}
	note("第七小队到齐。去全息沙盘旁找雷欧科长。")

func valid(raw):
	if not raw is Dictionary or raw.get("ver",0)!=2:return false
	for key in ["hp","sp","jp","equipment","panel","skills"]:
		if not raw.get(key) is Array or raw[key].size()!=4:return false
	if not raw.get("pos") is Vector2 or not raw.pos.is_finite():return false
	if not raw.get("bag") is Dictionary or not raw.get("flags") is Dictionary:return false
	if not raw.get("tasks") is Array or raw.tasks.size() not in [5,6]:return false
	if raw.get("area",-1) not in range(Atlas.NAMES.size()) or raw.get("step",-1) not in range(12):return false
	for key in ["lv","xp","credits","leader","face","tracked","kills","rev","stepcount","checks"]:
		if raw.has(key) and not raw[key] is int:return false
	if raw.get("face",0) not in range(4) or raw.get("tracked",-1) not in range(-1,raw.tasks.size()):return false
	if raw.has("cases") and not raw.cases is Dictionary:return false
	for key in ["visited","defeated","patrol","seen","switches","diary"]:
		if raw.has(key) and not raw[key] is Array:return false
	if not raw.get("research",{}) is Dictionary:return false
	for key in raw.get("research",{}):
		if key not in Combat.BESTIARY and key not in ["dragon_1","dragon_2","dragon_3"]:return false
		var page=raw.research[key]
		if not page is Array or page.size()>Combat.ELEMENTS.size():return false
		for tag in page:
			if tag not in Combat.ELEMENTS or page.count(tag)!=1:return false
	for id in raw.get("visited",[]):
		if not id in range(Atlas.NAMES.size()):return false
	for j in raw.tasks.size():
		if not raw.tasks[j] is int or raw.tasks[j]<0 or raw.tasks[j]>[3,3,3,4,3,4][j]:return false
	for id in raw.bag:
		if id not in ITEMS or not raw.bag[id] is int or raw.bag[id]<0:return false
	if raw.has("field_cd"):
		if not raw.field_cd is Array or raw.field_cd.size()!=3:return false
		for n in raw.field_cd:
			if typeof(n) not in [TYPE_INT,TYPE_FLOAT] or not is_finite(n) or n<0:return false
	if raw.has("minutes") and (typeof(raw.minutes) not in [TYPE_INT,TYPE_FLOAT] or not is_finite(raw.minutes)):return false
	if raw.has("first_aid") and not raw.first_aid is bool:return false
	if raw.get("switches",[]).size()>3:return false
	for i in 4:
		if not raw.hp[i] is int or not raw.sp[i] is int or not raw.jp[i] is int or raw.jp[i]<0:return false
		if not raw.equipment[i] is Array or raw.equipment[i].size()!=3 or not raw.skills[i] is Array:return false
		for k in 3:
			var id=raw.equipment[i][k]
			if id!="" and (not id in ITEMS or ITEMS[id][1]!=k+1):return false
		for index in raw.skills[i]:
			if not index is int or not index in range(LESSONS[i].size()):return false
		if raw.panel[i] not in [-1,0,2]:return false
		if raw.panel[i]>=0 and not raw.panel[i] in raw.skills[i]:return false
	return true

func restore(raw):
	if not valid(raw):return false
	fresh()
	d.merge(raw.duplicate(true),true)
	while d.tasks.size()<6:d.tasks.append(0)
	d.lv=clampi(int(d.lv),1,MAX_LEVEL)
	d.leader=clampi(int(d.leader),0,3)
	d.credits=maxi(0,int(d.credits))
	for i in 4:
		var s=stats(i)
		d.hp[i]=clampi(d.hp[i],1,s.hp)
		d.sp[i]=clampi(d.sp[i],0,s.sp)
	return true

func note(s):
	d.diary.push_front(s)
	if d.diary.size()>30:d.diary.pop_back()

func has(tag):return d.flags.get(tag,false)
func mark(tag):d.flags[tag]=true
func count(id):return int(d.bag.get(id,0))
func add(id,amount=1):
	if id not in ITEMS:return
	d.bag[id]=maxi(0,count(id)+amount)
	if d.bag[id]==0:d.bag.erase(id)
func need(lv=-1):
	var level=d.lv if lv<0 else lv
	return 65+20*(level-1)
func stats(i):
	var base=Combat.TEAM[i]
	var n=d.lv-1
	var st={"hp":base[0]+n*[32,25,22,26][i],"sp":base[1]+n*3,"pow":n*5,"def":mini(9,n),"spd":base[2]+n,"sync":0,"bp":0,"regen":0,"move":[]}
	for id in d.equipment[i]:
		if id!="" and id in ITEMS:
			for key in ITEMS[id][4]:st[key]+=ITEMS[id][4][key]
	for j in [1,3]:
		if j in d.skills[i]:
			var perk=PERKS[i][0 if j==1 else 1]
			for key in perk:st[key]+=perk[key]
	if 3 in d.skills[0]:st.sync+=9
	if d.panel[i]>=0:st.move=ABILITIES[i][0 if d.panel[i]==0 else 1].duplicate(true)
	return st
func combat_config():
	var team=[]
	for i in 4:
		var s=stats(i)
		if has("well_fed"):s.sync+=15
		s.learned=d.skills[i].duplicate()
		s.current=d.hp[i]
		s.remaining=d.sp[i]
		team.append(s)
	return {"team":team,"kits":count("kit"),"research":d.research.duplicate(true)}
func grant(cash,xp,jp,loot={}):
	var old=d.lv
	d.credits+=cash
	d.xp+=xp
	while d.lv<MAX_LEVEL and d.xp>=need():
		d.xp-=need()
		d.lv+=1
	if d.lv==MAX_LEVEL:d.xp=0
	for i in 4:d.jp[i]+=jp
	if old!=d.lv:recover()
	for id in loot:add(id,loot[id])
	last_loot={"cash":cash,"xp":xp,"jp":jp,"loot":loot.duplicate(),"up":d.lv-old,"lv":d.lv}
	var text="%d 信用点   ·   %d EXP   ·   每人 %d JP"%[cash,xp,jp]
	if old!=d.lv:text+="   ·   升至 Lv.%d"%d.lv
	for id in loot:text+="   ·   "+ITEMS[id][0]+" ×"+str(loot[id])
	return text
func recover():
	for i in 4:
		var s=stats(i)
		d.hp[i]=s.hp
		d.sp[i]=s.sp
func rest():
	recover()
	d.first_aid=true
	d.field_cd=[0.,0.,0.]
	d.patrol.clear()
	d.time="清晨" if d.time=="黄昏" else "黄昏"
	note("小队完成休整，野外巡游的故障兽重新出现。")
func learn(i,j):
	last_message=""
	if i not in range(4) or j not in range(LESSONS[i].size()):return false
	if j in d.skills[i]:
		if j>=4:last_message="研习技已加入"+Combat.Gear.PAGES[i][j-4]+"页。";return false
		if j%2==1:last_message="此被动技已生效。";return false
		d.panel[i]=-1 if d.panel[i]==j else j
		last_message="已换回 "+Combat.MOVES[i][1][0] if d.panel[i]==-1 else "已装配 "+LESSONS[i][j][0]
		return true
	var l=LESSONS[i][j]
	if d.lv<l[1]:last_message="小队需要达到 Lv.%d。"%l[1];return false
	if d.jp[i]<l[2]:last_message="技能点不足。完成委托或战斗可获得 JP。";return false
	var before=stats(i)
	d.jp[i]-=l[2]
	d.skills[i].append(j)
	if j in [0,2]:d.panel[i]=j
	_adjust_max(i,before)
	last_message=Combat.NAMES[i]+" 学会了 "+l[0]+("，已加入"+Combat.Gear.PAGES[i][j-4]+"页" if j>=4 else ("，已装配" if j%2==0 else "，已生效"))
	note(last_message)
	return true
func _adjust_max(i,before):
	var s=stats(i)
	d.hp[i]=clampi(d.hp[i]+s.hp-before.hp,1,s.hp)
	d.sp[i]=clampi(d.sp[i]+s.sp-before.sp,0,s.sp)
# Preview additive gear changes without mutating the record or borrowing a copy.
func equipment_delta(i,id,slot=-1):
	if i<0 or i>3:return {}
	if id!="":
		if not id in ITEMS or ITEMS[id][1] not in [1,2,3]:return {}
		slot=ITEMS[id][1]-1
	if slot<0 or slot>2:return {}
	var old=d.equipment[i][slot]
	var old_stats=ITEMS[old][4] if old!="" else {}
	var new_stats=ITEMS[id][4] if id!="" else {}
	var diff={}
	for key in ["hp","sp","pow","def","spd","bp","sync","regen"]:
		var change=new_stats.get(key,0)-old_stats.get(key,0)
		if change!=0:diff[key]=change
	return diff

func equip(i,id,slot=-1):
	if id!="":
		if not id in ITEMS or count(id)<1:return false
		slot=ITEMS[id][1]-1
	if slot<0 or slot>2:return false
	var old=d.equipment[i][slot]
	if id==old:return false
	var before=stats(i)
	if old!="":add(old)
	if id!="":add(id,-1)
	d.equipment[i][slot]=id
	_adjust_max(i,before)
	last_message=Combat.NAMES[i]+(" 卸下了 "+ITEMS[old][0] if id=="" else " 装备了 "+ITEMS[id][0])
	return true
func shop_items(shop):
	var arr=[]
	for id in SHOPS[shop]:
		if id in ["a3","c3","a4"] and d.step<4:continue
		arr.append(id)
	return arr
func bag_list(only_equipment=false):
	var ret=[]
	for k in ITEMS:
		if count(k)>0 and (not only_equipment or ITEMS[k][1] in [1,2,3]):ret.append(k)
	return ret
func dinner_price():return 45 if has("discount") else 50
func price(id,sell=false):
	if sell:return int(ITEMS[id][2]*.5)
	return roundi(ITEMS[id][2]*(.9 if has("discount") else 1.))
func trade(shop,id,sell=false):
	if not id in ITEMS or shop not in SHOPS:return false
	var item=ITEMS[id]
	var cost=price(id,sell)
	if sell:
		if count(id)<=0:last_message="背包中没有这件物品。";return false
		add(id,-1)
		d.credits+=cost
		last_message="已售出 "+item[0]+"　+"+str(cost)+" 信用点"
	else:
		if not id in shop_items(shop):return false
		if d.credits<cost:last_message="信用点不足。";return false
		if count(id)>=99:last_message="已达到携带上限。";return false
		d.credits-=cost
		add(id)
		last_message="已购买 "+item[0]+("　·　前往装备页装配" if item[1]!=0 else "")
	return true
func consume(id):
	if count(id)<=0 or ITEMS[id][1]!=0:last_message="这件物品无法直接使用。";return false
	var done=false
	for i in 4:
		var s=stats(i)
		var h=d.hp[i]
		var p=d.sp[i]
		if id=="kit":h+=170
		if id=="soda":p+=20
		if id=="meal":h+=roundi(s.hp*.45);p+=roundi(s.sp*.45)
		if id=="gel":h+=roundi(s.hp*.55)
		h=mini(h,s.hp)
		p=mini(p,s.sp)
		if h!=d.hp[i] or p!=d.sp[i]:done=true
		d.hp[i]=h
		d.sp[i]=p
	if not done:last_message="全队状态已满，未消耗物品。";return false
	add(id,-1)
	last_message="全队使用了 "+ITEMS[id][0]
	return true
func finish_fight(battle,enc):
	if battle.result!="win":return
	d.research=battle.notebook.duplicate(true)
	for i in 4:
		var u=battle.units[i]
		# Unconscious members are stabilised, not silently reset to full HP.
		d.hp[i]=clampi(maxi(u.hp,roundi(u.max_hp*.18))+roundi(u.max_hp*.10),1,u.max_hp)
		d.sp[i]=mini(u.max_sp,u.sp+8)
	d.flags.erase("well_fed")
	d.kills+=1
	d.first_aid=true
	if battle.kits<count("kit"):add("kit",battle.kits-count("kit"))
	var id=enc.id
	if enc.boss:
		if not id in d.defeated:d.defeated.append(id)
		if id=="mimic":d.step=3
		if id=="lens":d.step=7
		if id=="wyrm":d.step=10
	else:
		if not id in d.patrol:d.patrol.append(id)
	for kind in enc.wave:
		if kind not in d.seen:d.seen.append(kind)
	var loot={"fragment":2 if enc.boss else 1}
	if id=="sentinel":loot["a3"]=1
	if enc.boss:loot["kit"]=1
	var r=grant(enc.reward[0],enc.reward[1],enc.reward[2],loot)
	note(enc.title+"　"+r)
	return r
