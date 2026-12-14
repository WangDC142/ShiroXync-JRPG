extends RefCounted
## Deterministic, presentation-independent turn resolver. IDs 0–3 are the squad.
## start() opens a fresh encounter. act() is the only mutator during play.
const Dragon=preload("res://scripts/dragon.gd")
const NAMES = ["律","悠","露娜","绘茉"]
const EN = ["RITSU","HARUKA","ASTRA","EMA"]
const ROLES = ["前卫队长","高速突击","星术解析","医疗支援"]
const ELEMENTS = ["斩击","脉冲","星光","电弧"]
const UT = ["苍蓝守界","霓虹乱流","月陨天幕","晨星复苏"]
const BESTIARY = {
	"vendor":["拟态售货机","B",2470,4,["斩击","电弧"],43,"一张撕开货架的嘴。它伏在站台灯下，等列车靠站时才挪动脚。"],
	"jelly":["浮光水母","C",510,2,["脉冲","星光"],54,"伞盖上滚动着过期的广告。它吸附在滞留的信号上，靠电流浮起。"],
	"spider":["窥镜蛛","A",3180,5,["电弧","星光"],52,"废弃的镜头成了它的眼睛。脚下的光纤感受到震动，就会收紧。"],
	"mantis":["电路螳螂","B",810,3,["斩击","脉冲"],67,"翅脉中通着微弱的电。两片前肢全亮时，下一击就要落下了。"],
	"gargoyle":["断翼石像鬼","A",1160,3,["星光","斩击"],46,"从旧楼顶坠落的守卫。城市广播响起时，胸前的裂隙会发出金光。"],
	"tortoise":["散热盾龟","B",1490,4,["电弧","星光"],29,"它原本替抽水机分流废热。背甲上的风扇一齐停下时，下一口冷气会覆盖整队。"],
	"wolf":["银鬃机械狼","A",1080,3,["斩击","脉冲"],75,"搜救队留下的伴随终端。听见别人的脚步，它就沿着一条早已拆除的路线往回跑。"],
	"bear":["极昼守库熊","S",7800,7,["电弧","星光","脉冲"],50,"在入库清单里，最后一只保存舱存着饲养员的声音。它停在门口，守着一声晚安。"],
	"dragon":["代码巨龙","S",Dragon.HP,Dragon.ARMOR,Dragon.WEAK[0],88,"井底的旧钟每响一声，它就蜕下一层鳞。冰晶长满翼骨，最后从裂缝里亮起炉火。"]
}
const WAVES = [["vendor","jelly","jelly"],["spider","mantis","mantis"],["dragon"]]
const TEAM = [
	[552,45,86,85], [422,51,79,65], [398,58,62,60], [450,62,58,70]
]
const MOVES = [
	[["瞬斩","斩击","enemy",0,74,1,"单体斩击，恢复 4 SP。每点增幅多攻击 1 次。"],
	 ["交叉刃","斩击","enemy",9,68,2,"连斩 2 次，命中弱点时每击削减 1 层护盾。"],
	 ["掩护阵列","防御","allies",10,0,0,"全队受到的伤害降低 40%，持续至律下次行动。"],
	 ["苍蓝守界","斩击","enemies",0,96,3,"全体斩击 3 次，同时用护盾掩护全队。"]],
	[["脉冲弹","脉冲","enemy",0,69,1,"单体脉冲，恢复 4 SP。每点增幅多攻击 1 次。"],
	 ["弧光连射","电弧","enemy",10,46,3,"连续 3 次电弧攻击，适合快速击碎护盾。"],
	 ["霓虹散射","脉冲","enemies",13,88,1,"对所有敌人发射脉冲，逐个检验弱点。"],
	 ["霓虹乱流","脉冲","enemy",0,93,5,"集中火力攻击单个敌人 5 次，无视弱点削盾。"]],
	[["星屑","星光","enemy",0,78,1,"单体星光，恢复 4 SP。每点增幅多攻击 1 次。"],
	 ["月相回旋","星光","enemies",14,52,2,"两轮星光扫过所有敌人，可同时破防。"],
	 ["雷云坠落","电弧","enemy",12,165,1,"单体高威力电弧。对已破防目标额外增伤 30%。"],
	 ["月陨天幕","星光","enemies",0,161,2,"两轮陨星轰击敌方全体，无视弱点削盾。"]],
	[["电流针","电弧","enemy",0,64,1,"单体电弧，恢复 4 SP。每点增幅多攻击 1 次。"],
	 ["生命回路","治疗","ally",9,188,0,"为一位队员恢复生命，也能救起倒下的队员。"],
	 ["群体修复","治疗","allies",16,114,0,"治疗所有仍在战斗的队员。增幅提高治疗量。"],
	 ["晨星复苏","治疗","allies",0,300,0,"救起并治疗全队，所有队员另恢复 16 SP。"]]
]
var stage = 0
var hard = false
var units: Array = []
var order: Array = []
var next_order: Array = []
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
		"bp":1,"burst":0,"sync":0,"guard":false,"cover":false,"priority":false,"spent":false,
		"shield":0,"max_shield":0,"weak":[],"broken":false,"recover_round":0,
		"intent":"","mode":"","mark":-1,"feeding":false,"enraged":false,"age":0,"phase":1}

func start(which: int, advanced = false, party = {}, encounter = {}):
	stage = clampi(which,0,2)
	hard = advanced
	units = []
	stats = {"damage":0,"healed":0,"breaks":0,"bursts":0,"downs":0,"actions":0,"peak":0}
	kits = 1 if hard else 2
	history = []
	result = ""
	round_no = 1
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
			u.speed=cfg.spd
			u.sync=clampi(u.sync+cfg.sync,0,100)
			u.bp=mini(5,u.bp+cfg.bp)
			u.factor=1.+cfg.pow*.01
			u.armor=clampf(1.-cfg.def*.01,.5,1.)
			u.regen=cfg.regen
			u.custom=cfg.move.duplicate(true)
			kits=party.kits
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
		var u = _unit(j+4,a[0]+suffix,key,roundi(a[2]*scale_hp*(1.34 if hard else 1.0)*(1.85 if stage==2 and key=="jelly" else 1.0)),0,a[5]-j*2)
		if j>=line.size():u.hp=0
		u.zone_power=encounter.get("power",1.)
		if encounter.get("preempt",false):u.speed-=22
		u.shield = a[3] + int(hard) + int(hard and j==0)
		u.max_shield = u.shield
		u.weak = a[4].duplicate()
		if stage==2 and key=="dragon" and line.size()==1:
			Dragon.setup(u)
			# A practice roster spans Lv.1 through postgame. Compensate only for
			# part of the squad's permanent power; better equipment still pays off.
			if not party.is_empty():
				var power=.0 if encounter.get("practice",false) else -.92
				for h in units:power+=h.get("factor",1.)-1.
				u.max_hp=roundi(u.max_hp*(1.+clampf(power*.17,.0,.58)))
				u.hp=u.max_hp
		units.append(u)
	for i in range(4,7):
		if units[i].hp>0:_plan(units[i])
	order = _queue(1)
	_advance()

## The break window is tied to the encounter clock, never to a monster's
## speed, prior action, or the number of strikes in a combo. A break on R
## removes its remaining R slot and the whole of R+1. It may act on R+2.
static func available_on(u, r):
	return u.hp>0 and (not u.broken or r>=u.recover_round)

func _queue(r):
	var q = []
	var initiative = {}
	for u in units:
		if not available_on(u,r):continue
		q.append(u.id)
		initiative[u.id] = u.speed + (100 if u.priority else 0) + ((r*11+u.id*7)%13-6)
		if u.kind == "dragon" and not u.get("duel",false) and u.phase == 2: initiative[u.id] += 14
		if u.get("duel",false) and u.broken and r==u.recover_round:initiative[u.id]+=29
	q.sort_custom(func(a,b):return initiative[a]>initiative[b])
	return q

func living(heroes:bool):
	var ids = []
	for i in (range(0,4) if heroes else range(4,7)):
		if units[i].hp > 0: ids.append(i)
	return ids

func _advance():
	if living(true).is_empty(): result="lose"
	elif living(false).is_empty(): result="win"
	if result!="":
		actor = -1
		order.clear()
		next_order.clear()
		return
	order = order.filter(func(i):return available_on(units[i],round_no))
	if order.is_empty():
		round_no += 1
		order = _queue(round_no)
		for u in units:
			u.priority = false
			if u.hp<=0: continue
			if u.id < 4:
				if not u.spent: u.bp=mini(5,u.bp+1)
				u.spent=false
			elif u.broken and round_no>=u.recover_round:
				u.broken=false
				u.recover_round=0
				if u.get("duel",false):u.max_shield=[Dragon.ARMOR,9,10][u.phase-1]+2*int(hard)
				u.shield=u.max_shield
				_plan(u)
	actor = order[0]
	var a = units[actor]
	if actor < 4:
		a.guard = false
		a.cover = false
	for j in living(false):
		var f=units[j]
		if not f.broken and ((f.mark>=0 and units[f.mark].hp<=0) or (f.get("second",-1)>=0 and units[f.second].hp<=0)): _plan(f)
	next_order = _queue(round_no+1)

func skills():
	if actor<0 or actor>=4: return []
	var a=units[actor]
	var ms=MOVES[actor].duplicate(true)
	if not a.get("custom",[]).is_empty():ms[1]=a.custom
	var out=[]
	var list=[ms[0],ms[1],ms[2],["防御","防御","self",0,0,0,"减伤 65%，恢复 12 SP，并在下回合优先行动。"],ms[3],
		["急救包","治疗","ally",0,162,0,"消耗 1 个共用急救包，恢复 162 HP，可救起队员。"]]
	for i in list.size():
		var d=list[i]
		var why=""
		if a.sp<d[3]: why="SP 不足，可用普攻或防御恢复。"
		if i==4:
			if a.burst>0: why="爆发强化中，还剩 %d 次行动。"%a.burst
			elif a.sync<100: why="同步值达到 100 后可用。当前 %d / 100。"%a.sync
		if i==5 and kits<1: why="急救包已用完。"
		out.append({"name":d[0],"element":d[1],"scope":d[2],"cost":d[3],"power":d[4],
			"count":d[5],"desc":d[6],"enabled":why=="","reason":why,
			"boostable":i<3 and d[1]!="防御","revive":(actor==3 and i in [1,4]) or i==5})
	return out

func targets(index):
	if index<0 or index>5 or actor<0 or actor>=4: return []
	var m=skills()[index]
	if m.scope=="self":return [actor]
	if m.scope.begins_with("enem"):return living(false)
	if m.revive:return [0,1,2,3]
	return living(true)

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
	if f.get("duel",false):
		Dragon.plan(f,team,units)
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
	if u.get("duel",false) and u.second>=0:return u.intent+"  ›  "+NAMES[u.mark]+"、"+NAMES[u.second]
	if u.enraged:return "激怒  ·  将反扑全队"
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
			u.priority=false
	else:
		stats.damage+=maxi(0,net)
		if u.kind=="dragon" and not u.get("duel",false) and u.phase==1 and u.hp>0 and u.hp<=u.max_hp*0.5:
			u.phase=2
			e.notes.append("代码巨龙展开双翼，进入高速阶段")
	e.hits.append({"id":u.id,"damage":net,"weak":w,"broken":b,"dead":down,"revived":revive,"text":msg,
		"beat":e.frames.size(),"hp":u.hp,"shield":u.shield})
	return net

func _resolve_ally(e,a,m,si,t,boost):
	var all_ids=targets(si) if m.scope in ["allies","enemies"] else [t]
	a.bp-=boost
	a.sp-=m.cost
	a.spent=boost>0
	var over=a.burst>0
	if si==4:
		a.sync=0
		a.burst=2
		stats.bursts+=1
		e.burst=true
		e.notes.append("爆发后强化 2 次行动")
	if si==0:a.sp=mini(a.max_sp,a.sp+4)
	if si==5:kits-=1
	if a.id==0 and si in [2,4]:a.cover=true
	var multi=(1.35 if over and si!=5 else 1.0)*(1.0 if si==0 else 1.0+0.5*boost)
	if si!=5:multi*=a.get("factor",1.)
	var broke=false
	var weakness=false
	if si==3:
		a.guard=true
		a.priority=true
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
				var weak=m.element in u.weak
				var can_crack=weak or (si==4 and a.id in [1,2]) or (m.name=="银海潮汐" and k==0)
				var br=false
				var factor=1.75 if u.broken else (1.16 if weak else 1.0)
				if u.broken and a.id==2 and si==2:factor*=1.3
				if u.broken and m.name=="破晓三式":factor*=1.35
				if can_crack and not u.broken:
					u.shield=maxi(0,u.shield-1)
					weakness=true
					if u.shield==0:
						if u.get("duel",false):Dragon.on_break(u,e)
						u.broken=true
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
	if units[4].get("duel",false):Dragon.check_phase(units[4],e,living(true),units)
	stats.actions+=1

func _resolve_enemy(e,f):
	# Disabled units never become actors, even for an empty animation.
	assert(not f.broken)
	if f.get("duel",false):
		Dragon.resolve(self,e,f)
		return
	e.name=f.intent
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
		"hits":[],"frames":[],"notes":[],"round":round_no,"before":units.duplicate(true),"was_order":order.duplicate(),"was_next":next_order.duplicate()}
	if actor<4:
		if skill_index<0 or skill_index>5:return {}
		var m=skills()[skill_index]
		if not m.enabled or boost<0 or boost>mini(a.bp,3) or (boost>0 and not m.boostable):return {}
		var valid=targets(skill_index)
		if valid.is_empty():return {}
		if target_id==-1:target_id=valid[0]
		if target_id not in valid:return {}
		e.name=m.name
		e.element=m.element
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
	if e.has("interrupted"):
		entry+="    打断"+e.interrupted+"  ·  第 %d 回合恢复"%(e.round+2)
	elif not e.notes.is_empty():entry+="    "+str(e.notes[-1])
	history.push_front(entry)
	if history.size()>60:history.pop_back()
	order.pop_front()
	_advance()
	e.after=units.duplicate(true)
	last_event=e
	return e


## Used by the optional squad auto-command, observation mode, and regression checks.
func recommend():
	if actor<0 or actor>=4:return [0,-1,0]
	var a=units[actor]
	var choices=skills()
	var victim=0
	var hurt=0
	for j in 4:
		var u=units[j]
		if float(u.hp)/u.max_hp<float(units[victim].hp)/units[victim].max_hp:victim=j
		if u.hp<u.max_hp*0.57:hurt+=1
	var v=units[victim]
	if actor==3:
		if choices[4].enabled and (hurt>=1 or round_no>=3):return [4,victim,0]
		if (v.hp==0 or (choices[1].scope=="allies" and hurt>=2)) and choices[1].enabled:return [1,victim,mini(a.bp,1)]
		if hurt>=2 and choices[2].enabled:return [2,actor,mini(a.bp,2)]
		if v.hp<v.max_hp*0.46 and choices[1].enabled:return [1,victim,mini(a.bp,1)]
	if (v.hp==0 or (v.hp<v.max_hp*0.22 and actor!=3)) and kits>0:return [5,victim,0]
	var foes=living(false)
	if choices[4].enabled and actor!=3:return [4,foes[0],0]
	var best=-INF
	var plan=[0,foes[0],0]
	for idx in 3:
		var s=choices[idx]
		if not s.enabled or s.element in ["防御","治疗"]:continue
		var multi=s.scope=="enemies"
		for j in foes:
			if multi and j!=foes[0]:continue
			for bp in range(mini(a.bp,3)+1):
				var score=0.0
				var count=s.count+(bp if idx==0 else 0)
				for k in (foes if multi else [j]):
					var u=units[k]
					var weak=s.element in u.weak
					var factor=1.75 if u.broken else (1.16 if weak else 1.0)
					var power=s.power*count*(1.0+0.5*bp if idx!=0 else 1.0)*factor*a.get("factor",1.)
					if s.name=="破晓三式" and u.broken:power*=1.35
					if a.burst>0:power*=1.35
					if a.id==2 and idx==2 and u.broken:power*=1.3
					score+=minf(power,u.hp)+float(power>=u.hp)*90
					if weak and not u.broken:
						score+=27*mini(count,u.shield)
						if count>=u.shield:score+=155 if u.id==4 else 64
					if k==4 and u.enraged and not u.broken and weak:score+=64
				score-=float(bp)*35+float(s.cost)*1.6
				if score>best:
					best=score
					plan=[idx,j,bp]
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
func forecast(index, target, amount):
	if result!="" or actor<0 or actor>=4:return {}
	if index<0 or index>5:return {}
	var copy=get_script().new()
	copy.units=units.duplicate(true)
	copy.stage=stage
	copy.hard=hard
	copy.order=order.duplicate()
	copy.next_order=next_order.duplicate()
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
		r.hits+=1
		r["break"]=r["break"] or h.broken
		r.weak=r.weak or h.weak
		r.down=r.down or h.dead
		r.revive=r.revive or h.revived
	return result_map
