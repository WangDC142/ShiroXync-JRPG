extends RefCounted
## Deterministic, presentation-independent turn resolver. IDs 0–3 are the squad.
## start() resets the clock. Only a valid act() spends initiative in play.
const Bear=preload("res://程序/战斗/white_bear.gd")
const Dragon=preload("res://程序/战斗/dragon.gd")
const NAMES = ["律","悠","露娜","绘茉"]
const EN = ["RITSU","HARUKA","ASTRA","EMA"]
const ROLES = ["前卫队长","高速突击","星术解析","医疗支援"]
const Gear=preload("res://程序/战斗/arsenal.gd")
const ELEMENTS=Gear.ELEMENTS
const UT = ["苍蓝守界","霓虹乱流","月陨天幕","晨星复苏"]
const FIELD_MOVES={
	"bristle":[["穿丛冲撞","rush",70],["竖鬃挑击","toss",96]],
	"pine":[["伏身扑咬","fang",67],["追猎连咬","rend",49],["界碑长嗥","howl",38,true]],
	"ridge":[["断牙上挑","gore",155],["磨牙蓄势","grind",0],["裂地践踏","trample",81,true]],
	"maple":[["试探扑","pounce",44],["甩尾","sweep",72]],
	"reed":[["抖穗","plume",31,true],["撞膝","bump",62]],
	"frog":[["点水","drip",47],["回纹浪","wave",70,true]],
	"crab":[["夹足","pinch",68],["合钳","scissor",58]],
}
const BESTIARY = {
	"bristle":["棘鬃兽","B",1210,3,["大剑","火焰","手枪"],51,"石桥边的灰背兽，长吻低伏，竖起的硬鬃像一丛会走路的枯草。"],
	"pine":["松狼","A",1380,3,["匕首","双刀","冰霜"],72,"北坡界碑旁出现的狼群。连咬之后，长嗥会波及全队。"],
	"ridge":["大棘背","S",6500,6,["大剑","法杖","火焰","机枪"],56,"北坡的棘鬃兽首领。左牙折在运果车上，肩胛还留着细小的咬痕。磨牙后破防可削弱践踏。"],
	"maple":["枫尾鼬","C",540,2,["法杖","双刀","冰霜"],57,"压低身子扑近，随后转身甩尾。"],
	"reed":["芦穗团","C",610,2,["神秘","火焰","手枪"],48,"抖落芦穗袭扰全队，随后撞向一人。"],
	"frog":["水纹蛙","B",860,3,["闪电","匕首","神秘"],53,"喉囊鼓起时，水浪将席卷全队。"],
	"crab":["苇甲蟹","B",1280,4,["法杖","闪电","大剑"],46,"苇甲下藏着一对能连续夹击的钳子。"],
	"vendor":["拟态售货机","B",2470,4,["双刀","法杖","闪电"],43,"一张撕开货架的嘴。它伏在路灯下，等积雪盖住脚印才挪动脚。"],
	"jelly":["浮光水母","C",510,2,["手枪","火焰","神秘"],54,"伞盖上滚动着过期的广告。它吸附在滞留的信号上，靠电流浮起。"],
	"spider":["窥镜蛛","A",3180,5,["机枪","匕首","闪电","神秘"],52,"废弃的镜头成了它的眼睛。脚下的光纤感受到震动，就会收紧。"],
	"mantis":["电路螳螂","B",810,3,["双刀","手枪","冰霜"],67,"翅脉中通着微弱的电。两片前肢全亮时，下一击就要落下了。"],
	"gargoyle":["断翼石像鬼","A",1160,3,["大剑","法杖","神秘"],46,"从旧楼顶坠落的守卫。城市广播响起时，胸前的裂隙会发出金光。"],
	"tortoise":["散热盾龟","B",1490,4,["大剑","机枪","冰霜","闪电"],29,"它原本替抽水机分流废热。背甲上的风扇一齐停下时，下一口冷气会覆盖整队。"],
	"wolf":["银鬃机械狼","A",1080,3,["双刀","匕首","火焰"],75,"搜救队留下的伴随终端。听见别人的脚步，它就沿着一条早已拆除的路线往回跑。"],
	"bear":["极昼守库熊","S",7800,7,["大剑","手枪","法杖","火焰","神秘"],50,"在入库清单里，最后一只保存舱存着饲养员的声音。它停在门口，守着一声晚安。"],
	"dragon":["代码巨龙","S",Dragon.HP,Dragon.ARMOR,Dragon.WEAK[0],88,"井底的旧钟每响一声，它就蜕下一层鳞。冰晶长满翼骨，最后从裂缝里亮起炉火。"]
}
const WAVES = [["vendor","jelly","jelly"],["spider","mantis","mantis"],["dragon"]]
const TEAM = [
	[552,45,86,85], [422,51,79,65], [398,58,62,60], [450,62,58,70]
]
const MOVES=Gear.PRIMARY
# Slots stay keyed by hero ID so weapon, animation and target IDs always agree.
# A reserve slot cannot act, receive an effect or be revived.
var roster=[0,1,2,3]
var notebook={}
func plate_count(value):
	return maxi(1,roundi(float(value)*[.42,.63,.82,1.][roster.size()-1]))
var stage = 0
var hard = false
var units: Array = []
# Action value is virtual time until readiness. Resolving an action advances
# this clock exactly once. Neither animation speed nor time in menus affects it.
const ACTION_DISTANCE = 10000.0
const OPENING_BONUS = 42.0
const ROUND_LENGTH = 150.0
const TIME_EPS = 0.000001
const PREVIEW_SIZE = 8
var action_clock = 0.0
var timeline: Array = []
var actor = -1
var round_no = 1
var result = ""
var kits = 2
var stats = {}
var history: Array = []
var last_event = {}
var picked = -1

func _unit(i,n,k,h,s,speed):
	return {"id":i,"name":n,"kind":k,"hp":h,"max_hp":h,"sp":s,"max_sp":s,"speed":speed,
		"bp":1,"burst":0,"sync":0,"guard":false,"cover":false,"distance_left":ACTION_DISTANCE*.5,"spent":false,
		"style":0,"learned":[],"known":[],"tried":[],
		"shield":0,"max_shield":0,"weak":[],"broken":false,"recover_round":0,
		"intent":"","mode":"","mark":-1,"feeding":false,"enraged":false,"age":0,"phase":1}

# A retry is a second attempt at this same encounter. Preserve the player's
# observations, but no damage, costs, inventory changes or temporary buffs.
# Resolution runs before animation, so drop any unlanded first contact.
func retry_notes(pending={}):
	var notes=notebook.duplicate(true)
	if not pending.is_empty() and pending.actor<4 and pending.get("landed",-1)<0:
		for foe in pending.before:
			if foe.id<4 or foe.hp<=0:continue
			var key=Gear.channel_key(foe)
			if foe.tried.is_empty():notes.erase(key)
			else:notes[key]=foe.tried.duplicate()
	return notes

func start(which: int, advanced = false, party = {}, encounter = {}, observations = {}):
	stage = clampi(which,0,2)
	hard = advanced
	roster=encounter.get("roster",[0,1,2,3]).duplicate()
	if roster.is_empty():roster=[0,1,2,3]
	roster.sort()
	notebook=party.get("research",{}).duplicate(true)
	notebook.merge(observations.duplicate(true),true)
	units = []
	stats = {"damage":0,"healed":0,"breaks":0,"bursts":0,"downs":0,"actions":0,"peak":0}
	kits = 1 if hard else 2
	history = []
	result = ""
	round_no = 1
	action_clock = 0.0
	last_event = {}
	for i in 4:
		var a = TEAM[i]
		var u = _unit(i,NAMES[i],EN[i].to_lower(),a[0],a[1],a[2])
		u.sync = a[3] if not hard else a[3]-25
		u.bp = 1 if stage == 0 else 2
		if not party.is_empty():
			var cfg=party.team[i]
			u.max_hp=cfg.hp
			u.hp=clampi(cfg.current,1,u.max_hp)
			u.max_sp=cfg.sp
			u.sp=clampi(cfg.remaining,0,u.max_sp)
			u.speed=maxi(1,int(cfg.spd))
			u.sync=clampi(u.sync+cfg.sync,0,100)
			u.bp=mini(5,u.bp+cfg.bp)
			u.factor=1.+cfg.pow*.01
			u.armor=clampf(1.-cfg.def*.01,.5,1.)
			u.regen=cfg.regen
			u.custom=cfg.move.duplicate(true)
			u.learned=cfg.get("learned",[]).duplicate()
			kits=party.kits
		if i not in roster:
			u.hp=0
			u.sync=0
		units.append(u)
	var line=encounter.get("wave",WAVES[stage])
	var used={}
	for j in 3:
		var key = line[j] if j<line.size() else "jelly"
		var a = BESTIARY[key]
		var suffix = ""
		if j<line.size() and line.count(key)>1:
			suffix = "·"+["甲","乙","丙"][used.get(key,0)]
			used[key]=used.get(key,0)+1
		var scale_hp=encounter.get("life",1.)
		var u = _unit(j+4,a[0]+suffix,key,roundi(a[2]*scale_hp*(1.34 if hard else 1.0)*(1.85 if stage==2 and key=="jelly" else 1.0)),0,a[5])
		if j>=line.size():u.hp=0
		u.zone_power=encounter.get("power",1.)
		if encounter.get("preempt",false):
			u.distance_left=ACTION_DISTANCE
		elif j==0 and encounter.get("opening_rush",false) and stage!=2 and line.size()<=2:
			# Preserve the small formation's old opening advantage only on
			# its first move. Subsequent waits use the displayed base speed.
			u.distance_left*=float(u.speed)/(u.speed+OPENING_BONUS)
		u.shield = a[3] + int(hard) + int(hard and j==0)
		u.max_shield = u.shield
		u.weak = a[4].duplicate()
		if j==0 and key=="bear" and line.size()==1 and encounter.get("id","")==Bear.ID and not encounter.get("practice",false):
			Bear.setup(u,self)
		if stage==2 and key=="dragon" and line.size()==1:
			Dragon.setup(u)
		if j<line.size() and roster.size()<4:
			u.shield=plate_count(u.shield)
			u.max_shield=u.shield
		_recall(u)
		units.append(u)
	for i in range(4,7):
		if units[i].hp>0:_plan(units[i])
	_advance()

# Preserve distance when speed changes (e.g. a dragon changes form).
# A broken unit can become ready but cannot bank extra actions while stunned.
func _wait(u):
	var delay=maxf(0.,u.distance_left)/maxf(1.,u.speed)
	if u.broken:
		delay=maxf(delay,(u.recover_round-1)*ROUND_LENGTH-action_clock)
	return delay

# Merge each living unit's future actions. Both the HUD and the actual next
# actor use this projection. Equal times resolve by speed, then stable slot ID.
func _project():
	var waits={}
	for u in units:
		if u.hp>0:waits[u.id]=_wait(u)
	var slots=[]
	if waits.is_empty():return slots
	for j in PREVIEW_SIZE:
		var first=-1
		var delay=INF
		for i in waits:
			var due=waits[i]
			var tied=absf(due-delay)<=TIME_EPS
			if first<0 or due<delay-TIME_EPS or (tied and (units[i].speed>units[first].speed or (units[i].speed==units[first].speed and i<first))):
				first=i
				delay=due
		var r=1+floori((action_clock+delay+TIME_EPS)/ROUND_LENGTH)
		slots.append({"id":first,"av":delay,"round":r})
		waits[first]+=ACTION_DISTANCE/maxf(1.,units[first].speed)
	return slots

func living(heroes:bool):
	var ids = []
	for i in (range(0,4) if heroes else range(4,7)):
		if units[i].hp > 0: ids.append(i)
	return ids

# Round boundaries control BP and break recovery only. They never reset
# initiative or limit how often a fast unit can act.
func _new_round():
	round_no+=1
	for u in units:
		if u.id<4:
			if u.hp>0 and not u.spent:u.bp=mini(5,u.bp+1)
			u.spent=false
		elif u.hp>0 and u.broken and round_no>=u.recover_round:
			u.broken=false
			u.recover_round=0
			if u.get("duel",false):u.max_shield=plate_count(Dragon.PLATES[u.phase-1]+2*int(hard))
			u.shield=u.max_shield
			_plan(u)

func _advance():
	if living(true).is_empty():result="lose"
	elif living(false).is_empty():result="win"
	if result!="":
		actor=-1
		timeline=[]
		return
	timeline=_project()
	actor=timeline[0].id
	var elapsed=timeline[0].av
	action_clock+=elapsed
	for u in units:
		if u.hp>0:u.distance_left=maxf(0.,u.distance_left-elapsed*maxf(1.,u.speed))
	for slot in timeline:
		slot.av=maxf(0.,slot.av-elapsed)
	while round_no<timeline[0].round:_new_round()
	var a=units[actor]
	a.distance_left=0.
	if actor<4:
		a.guard=false
		a.cover=false
	for j in living(false):
		var f=units[j]
		if not f.broken and ((f.mark>=0 and units[f.mark].hp<=0) or (f.get("second",-1)>=0 and units[f.second].hp<=0)): _plan(f)

func stance(page=-1):
	if actor<0 or actor>=4:return false
	var a=units[actor]
	if page==-1:page=1-a.style
	if page not in [0,1] or a.style==page:return false
	a.style=page
	return true

func skills(page=-1):
	if actor<0 or actor>=4:return []
	var a=units[actor]
	if page not in [0,1]:page=a.style
	var out=[]
	var list=Gear.rows(a,page)
	for i in list.size():
		var d=list[i]
		var why=""
		if a.sp<d[3]:why="SP 不足，可用普攻或防御恢复。"
		if i==4:
			if a.burst>0:why="爆发强化中，还剩 %d 次行动。"%a.burst
			elif a.sync<100:why="同步值达到 100 后可用。当前 %d / 100。"%a.sync
		if i==5 and kits<1:why="急救包已用完。"
		out.append(Gear.describe(a,i,page,d,why))
	return out

func command_indices():
	if actor<0 or actor>=4:return []
	var a=units[actor]
	return [0,1,2,6,3,4,5] if 4+a.style in a.learned else [0,1,2,3,4,5]

func targets(index):
	if index not in command_indices():return []
	var m=skills()[index]
	if m.scope=="self":return [actor]
	if m.scope.begins_with("enem"):return living(false)
	if m.revive:return roster.duplicate()
	return living(true)

func _recall(u):
	u.tried=notebook.get(Gear.channel_key(u),[]).duplicate()
	u.known=u.weak.filter(func(tag):return tag in u.tried)

func _probe(u,m):
	var key=Gear.channel_key(u)
	var found=[]
	var matches=[]
	for tag in m.tags:
		if tag in u.weak:
			matches.append(tag)
			if tag not in u.known:found.append(tag)
		if tag not in u.tried:u.tried.append(tag)
	if m.name=="光谱扫描":
		for tag in u.weak:
			if tag not in u.tried:
				found.append(tag)
				u.tried.append(tag)
				break
	notebook[key]=u.tried.duplicate()
	# Public information is pooled across identical creatures, never forms.
	for ally in units:
		if ally.id>=4 and Gear.channel_key(ally)==key:_recall(ally)
	return {"found":found,"matches":matches,"dual":matches.size()==2}

func _plan(f):
	f.mark=-1
	f.enraged=false
	f.feeding=false
	if f.broken:
		f.mode = "stun"
		f.intent = "失衡"
		return
	var count=f.age
	var team=living(true)
	if team.is_empty():return
	if f.get("quarry",false):
		Bear.plan(f,team,units)
		return
	if f.get("duel",false):
		Dragon.plan(f,team,units)
		return
	if FIELD_MOVES.has(f.kind):
		var cycle=FIELD_MOVES[f.kind]
		var move=cycle[count%cycle.size()]
		f.intent=move[0]
		f.mode="sweep" if move.size()>3 else "direct"
		if move[1]=="grind":f.mode="charge"
		if move[1]=="trample" and f.get("charged",false):f.intent="蓄势·裂地践踏"
		f.mark=-1 if f.mode=="sweep" or move[2]==0 else team[(count+f.id)%team.size()]
		return
	var pt=team[(count*3+f.id+stage)%team.size()]
	f.mark=pt
	f.mode="direct"
	match f.kind:
		"vendor","dragon","spider":
			if count%3==0:
				f.mode="feed"
				f.feeding=true
				f.intent="进食"
				f.mark=-1
			elif count%3==1:
				f.mode="sweep"
				f.intent={"vendor":"罐装风暴","spider":"光纤罗网","dragon":"赤噪吐息"}[f.kind]
				f.mark=-1
			else:
				f.intent={"vendor":"咬合","spider":"锁定穿刺","dragon":"龙爪"}[f.kind]
		"jelly":
			f.intent="放电"
		"mantis":
			f.intent="双镰"
		"tortoise":
			f.intent="撞击"
			if count%2==1:f.mode="sweep";f.intent="冷凝风";f.mark=-1
		"wolf":
			f.intent="追踪扑咬"
			var weakest=1.1
			for i in team:
				var percent=float(units[i].hp)/units[i].max_hp
				if percent<weakest:weakest=percent;f.mark=i
		"bear":
			if count%3==0:f.intent="守门重击"
			elif count%3==1:f.mode="sweep";f.intent="霜环";f.mark=-1
			else:f.mode="feed";f.intent="低温封存";f.mark=-1;f.feeding=true
		"gargoyle":
			if count%2==1:
				f.mode="sweep"
				f.intent="震地"
				f.mark=-1
			else:f.intent="重击"

func intent_text(u):
	if u.broken:return "破防  ·  第 %d 回合恢复"%u.recover_round
	if u.get("quarry",false):
		if u.mode=="draw":return "汲取炉火  ·  准备重击"
		if u.mode=="resist":return "白熊正在抵抗"
	if u.get("duel",false) and u.second>=0:return u.intent+"  ›  "+NAMES[u.mark]+"、"+NAMES[u.second]
	if u.enraged:return "激怒  ·  将反扑全队"
	if u.kind=="ridge" and u.mode=="charge":return "磨牙蓄势  ·  强化下次践踏"
	if u.feeding:return "进食  ·  汲取生命"
	if u.mark<0:return u.intent+"  ·  全体"
	return u.intent+"  ›  "+NAMES[u.mark]

func _hit(e,u,dmg,w=false,b=false,msg=""):
	var before=u.hp
	u.hp=clampi(u.hp-dmg,0,u.max_hp)
	var net=before-u.hp
	var revive=before==0 and u.hp>0
	var down=before>0 and u.hp==0
	if u.id<4:
		if net>0:u.sync=mini(100,u.sync+12)
		if net<0:stats.healed-=net
		if down:
			stats.downs+=1
			u.burst=0
			u.guard=false
			u.cover=false
			u.distance_left=ACTION_DISTANCE
	else:
		stats.damage+=maxi(0,net)
		if u.kind=="dragon" and not u.get("duel",false) and u.phase==1 and u.hp>0 and u.hp<=u.max_hp*0.5:
			u.phase=2
			u.speed+=14
			e.notes.append("代码巨龙展开双翼，进入高速阶段")
	e.hits.append({"id":u.id,"damage":net,"weak":w,"broken":b,"dead":down,"revived":revive,"text":msg,
		"beat":e.frames.size(),"hp":u.hp,"shield":u.shield})
	return net

func _resolve_ally(e,a,m,si,t,boost):
	var all_ids=targets(si) if m.scope in ["allies","enemies"] else [t]
	a.bp-=boost
	a.sp-=m.cost
	a.spent=a.spent or boost>0
	var over=a.burst>0
	if si==4:
		a.sync=0
		a.burst=2
		stats.bursts+=1
		e.burst=true
		e.notes.append("爆发后强化 2 次行动")
	if si==0:a.sp=mini(a.max_sp,a.sp+4)
	if si==5:kits-=1
	if m.name in ["掩护阵列","苍蓝守界"]:a.cover=true
	var multi=(1.35 if over and si!=5 else 1.0)*(1.0 if si==0 else 1.0+0.5*boost)
	if si!=5:multi*=a.get("factor",1.)
	var broke=false
	var weakness=false
	if si==3:
		a.guard=true
		a.sp=mini(a.max_sp,a.sp+12)
		_hit(e,a,0,false,false,"防御")
	elif m.element=="防御":
		for j in all_ids:_hit(e,units[j],0,false,false,"掩护")
	elif m.element=="治疗":
		for j in all_ids:
			var u=units[j]
			if si==4:u.sp=mini(u.max_sp,u.sp+16)
			if m.name=="双向接驳":u.sp=mini(u.max_sp,u.sp+12)
			_hit(e,u,-roundi(m.power*multi),false,false,"复苏" if u.hp==0 else "治疗")
	else:
		var count=m.count+(boost if si==0 else 0)
		for k in count:
			var first_hit=e.hits.size()
			for j in all_ids:
				var u=units[j]
				if u.hp<=0:continue
				var probe=_probe(u,m)
				var matched=probe.matches.size()
				var weak=matched>0
				var guaranteed=m.name in ["霓虹乱流","月陨天幕"] or (m.name=="银海潮汐" and k==0)
				var layers=maxi(matched,int(guaranteed))
				var br=false
				var factor=Gear.multiplier(m.name,u.broken,matched)
				probe.stripped=mini(u.shield,layers) if not u.broken else 0
				if not probe.found.is_empty():
					e.notes.append("探明 "+"、".join(probe.found))
				if probe.stripped>0:
					u.shield-=probe.stripped
					weakness=true
					if u.shield==0:
						if u.get("duel",false):Dragon.on_break(u,e)
						if u.get("quarry",false):Bear.on_break(u,e)

						u.broken=true
						if u.kind=="ridge":u.charged=false
						u.recover_round=round_no+2
						u.enraged=false
						u.feeding=false
						u.mark=-1
						u.intent="破防"
						u.mode="stun"
						br=true
						broke=true
						stats.breaks+=1
				var dmg=roundi(m.power*multi*factor)
				_hit(e,u,dmg,weak,br)
				e.hits[-1].merge(probe)
				if u.feeding and u.hp>0 and not u.broken:
					u.feeding=false
					u.enraged=true
					u.mode="rage"
					u.intent="激怒反扑"
					e.notes.append("进食中断，破防可阻止反扑")
			if first_hit==e.hits.size():break
			# Preserve each simultaneous wave, including shield breaks, kills and intent changes.
			e.frames.append(units.duplicate(true))
	if si!=4:
		if over:a.burst-=1
		a.sync=mini(100,a.sync+21+int(weakness)*9+int(broke)*16)
	if broke:
		for j in living(true):
			if a.id!=j:units[j].sync=mini(100,units[j].sync+10)
		e.notes.append("破防，承伤 175%% · 第 %d 回合恢复"%(round_no+2))
	a.sp=mini(a.max_sp,a.sp+a.get("regen",0))
	if units[4].get("duel",false):
		Dragon.check_phase(units[4],e,living(true),units)
		if e.has("phase_shift"):_recall(units[4])
	if units[4].get("quarry",false):Bear.after_command(self,units[4],e)
	stats.actions+=1

func _resolve_enemy(e,f):
	# Disabled units never become actors, even for an empty animation.
	assert(not f.broken)
	if f.get("quarry",false):
		Bear.resolve(self,e,f)
		return
	if f.get("duel",false):
		Dragon.resolve(self,e,f)
		return
	e.name=f.intent
	if FIELD_MOVES.has(f.kind):
		var cycle=FIELD_MOVES[f.kind]
		var move=cycle[f.age%cycle.size()]
		e.field_move=move[1]
		e.element="物理"
		var victims=living(true)
		if f.mode=="direct" and move[2]>0:
			victims=[f.mark if f.mark in victims else victims[0]]
		var power=move[2]*f.zone_power*(1.35 if hard else 1.)
		if e.field_move=="grind":f.charged=true
		if e.field_move=="trample":
			if f.get("charged",false):power*=2.
			f.charged=false
		for beat in (2 if e.field_move in ["scissor","rend"] else 1):
			if power>0:
				for id in victims:
					var target=units[id]
					if target.hp<=0:continue
					var guard=(.35 if target.guard else 1.)*(.6 if units[0].cover else 1.)
					_hit(e,target,roundi(power*guard*target.get("armor",1.)),false,false,"抵御" if guard<1. else "")
			e.frames.append(units.duplicate(true))
		f.age+=1
		_plan(f)
		return
	e.element="侵蚀"
	var scale_factor=(1.35 if hard else 1.0)*(1.22 if f.phase==2 else 1.0)*f.get("zone_power",1.)
	var targets_to_hit=living(true)
	var dmg=[86,119,155][stage]
	if f.mode=="direct":
		if f.mark not in targets_to_hit:f.mark=targets_to_hit[0]
		targets_to_hit=[f.mark]
		if f.kind=="jelly":dmg=[52,65,78][stage]
		if f.kind=="mantis":dmg=88
		if f.kind=="gargoyle":dmg=116
		if f.kind=="tortoise":dmg=97
		if f.kind=="wolf":dmg=101
		if f.kind=="bear":dmg=229
	elif f.mode=="feed":
		dmg=[27,40,51][stage]
		e.name="汲取反幻素"
	elif f.mode=="rage":
		dmg=[88,116,148][stage]
	elif f.mode=="sweep":
		dmg=[60,77,105][stage] if f.kind!="gargoyle" else 57
		if f.kind=="tortoise":dmg=50
		if f.kind=="bear":dmg=128
	var drained=0
	for j in targets_to_hit:
		var u=units[j]
		var factor=scale_factor*(0.35 if u.guard else 1.0)*(0.6 if units[0].cover else 1.0)
		var actual=roundi(dmg*factor*u.get("armor",1.))
		drained+=_hit(e,u,actual,false,false,"抵御" if factor<scale_factor else "")
	if f.mode=="feed":_hit(e,f,-drained,false,false,"汲取")
	f.age+=1
	_plan(f)

func act(skill_index=0,target_id=-1,boost=0):
	if actor<0 or result!="":return {}
	var a=units[actor]
	var e={"actor":actor,"skill":skill_index,"name":"","element":"","boost":boost,"burst":false,
		"hits":[],"frames":[],"notes":[],"round":round_no,"before":units.duplicate(true),"was_timeline":timeline.duplicate(true),"action_time":action_clock}
	if actor<4:
		if skill_index not in command_indices():return {}
		var m=skills()[skill_index]
		if not m.enabled or boost<0 or boost>mini(a.bp,3) or (boost>0 and not m.boostable):return {}
		var valid=targets(skill_index)
		if valid.is_empty():return {}
		if target_id==-1:target_id=valid[0]
		if target_id not in valid:return {}
		e.name=m.name
		e.element=m.element
		e.tags=m.tags.duplicate()
		e.sheet=m.sheet
		e.weapon=m.weapon
		e.affinity=m.affinity
		_resolve_ally(e,a,m,skill_index,target_id,boost)
	else:
		_resolve_enemy(e,a)
	# Timeline snapshots precede initiative rollover and next-round regeneration.
	if e.frames.is_empty():e.frames.append(units.duplicate(true))
	else:e.frames[-1]=units.duplicate(true)
	var total=0
	for h in e.hits:total+=abs(h.damage)
	e.total=total
	if actor<4 and e.element!="治疗":stats.peak=maxi(stats.peak,total)
	var entry="%02d    %s   ›   %s"%[round_no,a.name,e.name]
	if total:
		entry+="   "+("+" if e.element=="治疗" else "")+str(total)
	var first=[]
	for h in e.hits:
		for tag in h.get("found",[]):
			if tag not in first:first.append(tag)
	if e.hits.any(func(h):return h.get("dual",false)):entry+="   双弱点"
	if not first.is_empty():entry+="   探明 "+"、".join(first)
	if e.has("interrupted"):
		entry+="    打断"+e.interrupted+"  ·  第 %d 回合恢复"%(e.round+2)
	elif not e.notes.is_empty() and not str(e.notes[-1]).begins_with("探明"):entry+="    "+str(e.notes[-1])
	history.push_front(entry)
	if history.size()>60:history.pop_back()
	# Guard only advances this recovery, without permanently changing speed.
	a.distance_left=ACTION_DISTANCE*(.5 if a.id<4 and skill_index==3 else 1.)
	_advance()
	e.after=units.duplicate(true)
	last_event=e
	return e


## Used by the optional squad auto-command, observation mode, and regression checks.
func recommend(change_page=false):
	if actor<0 or actor>=4:return [0,-1,0]
	var a=units[actor]
	var choices=skills(0 if change_page and actor==3 else a.style)
	var victim=roster[0]
	var hurt=0
	for j in roster:
		var u=units[j]
		if float(u.hp)/u.max_hp<float(units[victim].hp)/units[victim].max_hp:victim=j
		if u.hp<u.max_hp*0.57:hurt+=1
	var v=units[victim]
	if actor==3 and (change_page or a.style==0):
		if change_page and (v.hp==0 or hurt>=2 or v.hp<v.max_hp*.46):stance(0)
		if choices[4].enabled and (hurt>=1 or (round_no>=3 and roster.size()>1)):return [4,victim,0]
		if (v.hp==0 or (choices[1].scope=="allies" and hurt>=2)) and choices[1].enabled:return [1,victim,mini(a.bp,1)]
		if hurt>=2 and choices[2].enabled:return [2,actor,mini(a.bp,2)]
		if v.hp<v.max_hp*0.46 and choices[1].enabled and (roster.size()>1 or round_no%2==0):return [1,victim,mini(a.bp,1)]
	if (v.hp==0 or (v.hp<v.max_hp*0.22 and actor!=3)) and kits>0:return [5,victim,0]
	var foes=living(false)
	var boss=units[foes[0]]
	var incoming=(boss.get("duel",false) and Dragon.heavy(boss.mode)) or (boss.get("quarry",false) and boss.mode=="crush")
	if actor==0 and change_page and incoming and not boss.broken:
		var ahead=_wait(boss)<ACTION_DISTANCE/maxf(1.,a.speed)-TIME_EPS
		var sure=Gear.count_known(choices[4].tags,boss)*3 if choices[4].enabled else 0
		# While preparing the meteor, protect allies before their next turn.
		# One decisive attack or an imminent break is still preferable.
		var likely=0
		for page in 2:
			var set=skills(page)
			for idx in [0,1,2,6]:
				if idx>=set.size() or not set[idx].enabled:continue
				var skill=set[idx]
				var steps=skill.count+(mini(a.bp,3) if idx==0 else 0)
				likely=maxi(likely,Gear.count_known(skill.tags,boss)*steps)
		if ahead and boss.shield>maxi(likely,sure):
			if choices[4].enabled:return [4,boss.id,0]
			if a.sp>=10:
				stance(0)
				return [2,0,0]
	if choices[4].enabled and actor!=3:return [4,foes[0],0]
	var best=-INF
	var plan=[0,foes[0],0]
	var chosen=a.style
	for page in ([a.style,1-a.style] if change_page else [a.style]):
		choices=skills(page)
		for idx in choices.size():
			var s=choices[idx]
			if not s.enabled or idx not in [0,1,2,6] or s.tags.is_empty():continue
			var multi=s.scope=="enemies"
			for j in foes:
				if multi and j!=foes[0]:continue
				for bp in range(mini(a.bp,3)+1):
					var score=0.0
					var count=s.count+(bp if idx==0 else 0)
					for k in (foes if multi else [j]):
						var u=units[k]
						var n=Gear.count_known(s.tags,u)
						var exploratory=Gear.pending(s.tags,u)
						var factor=Gear.multiplier(s.name,u.broken,n)
						var power=s.power*count*(1.0+0.5*bp if idx!=0 else 1.0)*factor*a.get("factor",1.)
						if a.burst>0:power*=1.35
						score+=minf(power,u.hp)+float(power>=u.hp)*90
						if exploratory:
							for tag in s.tags:
								if tag not in u.tried:score+=35. if u.broken else 68.
						if not u.broken:
							var pressure=maxi(n*count,int(s.name=="银海潮汐"))
							score+=39*mini(pressure,u.shield)
							if pressure>=u.shield:score+=155 if u.id==4 else 64
							if k==4 and u.enraged and n>0:score+=64
					score-=float(bp)*35+float(s.cost)*1.6
					if score>best:
						best=score
						plan=[idx,j,bp]
						chosen=page
	if change_page:stance(chosen)
	return plan

func rank_letter():
	if result!="win":return "—"
	if units[4].get("duel",false):
		if stats.downs==0 and round_no<=11:return "S"
		return "A" if stats.downs<=2 and round_no<=15 else "B"
	if stats.downs==0 and round_no<=[4,5,7][stage]:return "S"
	if stats.downs<=1 and round_no<=[7,8,10][stage]:return "A"
	return "B"


## A preview uses the same rules on an isolated snapshot. It never touches the
## queue, inventory or sync gauges of the active match.
func forecast(index, target, amount, public_only=false):
	if result!="" or actor<0 or actor>=4:return {}
	if index not in command_indices():return {}
	var copy=get_script().new()
	copy.roster=roster.duplicate()
	copy.units=units.duplicate(true)
	copy.notebook=notebook.duplicate(true)
	if public_only:
		for foe in copy.units:
			if foe.id>=4:foe.weak=foe.known.duplicate()
	copy.stage=stage
	copy.hard=hard
	copy.action_clock=action_clock
	copy.timeline=timeline.duplicate(true)
	copy.actor=actor
	copy.round_no=round_no
	copy.kits=kits
	copy.stats=stats.duplicate(true)
	var outcome=copy.act(index,target,amount)
	if outcome.is_empty():return {}
	var result_map={}
	for h in outcome.hits:
		if not h.id in result_map:
			result_map[h.id]={"total":0,"shield":h.shield,"break":false,"weak":false,"hits":0,"down":false,"revive":false}
		var r=result_map[h.id]
		# Use the last impact, before rollover can refill a shield on R+2.
		r.shield=h.shield
		r.total+=h.damage
		r.dual=h.get("dual",false)
		r.pending=public_only and h.id>=4 and Gear.pending(outcome.get("tags",[]),units[h.id])
		r.hits+=1
		r["break"]=r["break"] or h.broken
		r.weak=r.weak or h.weak
		r.down=r.down or h.dead
		r.revive=r.revive or h.revived
	return result_map
