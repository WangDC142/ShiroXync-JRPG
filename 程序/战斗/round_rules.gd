extends RefCounted
## Pure-data records. Slot IDs 4 and 5 both belong to unit 4.
const Gear=preload("res://程序/战斗/arsenal.gd")
const Dragon=preload("res://程序/战斗/dragon.gd")
# Two positions share the original single-action damage budget.
const POSITION_POWER=.55
const HIGH=[24,26,30,34]
const EXTRA=[["破势","截剑式"],["精准瞄准","警戒射击","压制射击"],["速咏","抵消","压制","月光阵"],["预置治疗","预防护盾","生命维持"]]
const BP={"破势":1,"截剑式":2,"精准瞄准":1,"警戒射击":2,"压制射击":1,"速咏":1,"抵消":1,"压制":2,"月光阵":0,"预置治疗":1,"预防护盾":1,"生命维持":2}
const PREP=["截剑式","警戒射击","抵消","压制","预置治疗","预防护盾","生命维持"]
const MAGIC=["breath","thunder","midnight","quake"]
const DESC={"破势":"交叉刃首次命中额外削 1 盾","截剑式":"指定双爪，命中前拦截；落空转防御","精准瞄准":"射击咽喉打断吐息，破绽关闭则普通射击","警戒射击":"部署后按条件射击一次，未触发转防御","压制射击":"推迟指定蓄力或释放一位","速咏":"月陨天幕当场释放，威力 75%","抵消":"等量抵消敌术，剩余己方强度消散","压制":"胜方按剩余强度比例反击，平局消散","月光阵":"本轮起 3 轮，星术实际消耗减少 4 SP","预置治疗":"受击后仍存活且低于生命线，治疗一次","预防护盾":"下一段直接伤害减半，仅一次","生命维持":"第一次致命伤害前保留 1 HP"}
const STATUS=["正常","待命","取消","完成"]
static func command(index=0):
	return {"index":index,"target":0,"rush":0,"after":-1,"boost":0,"bind":-1,"condition":0,"fallback":false,"strict":false,"spell":1}

static func skill(a,c):
	var i=c.index
	var variant="" if i<6 else EXTRA[a.id][i-6]
	if i>=6:i={"破势":1,"精准瞄准":0,"警戒射击":0,"压制射击":0,"速咏":4,"抵消":c.spell,"压制":c.spell,"预置治疗":1}.get(variant,3)
	var m=Gear.describe(a,i,0,Gear.rows(a,0)[i],"")
	m.si=i
	m.variant=variant
	m.label=m.name if variant=="" else variant
	m.bp=BP.get(variant,0)+c.boost
	if i==4:m.cost=HIGH[a.id]
	if variant=="月光阵":m.cost=8
	if variant=="速咏":m.power=roundi(m.power*.75)
	if variant in ["抵消","压制"]:m.strength=70 if i==1 else 120
	if variant!="":m.desc=DESC[variant]
	elif i==3:m.desc="本轮减伤 65%，恢复 12 SP，下轮提前"
	elif i==4 and a.id==2:m.desc="跨轮吟唱，起手支付一半 SP，下轮释放"
	return m

static func opening(units,kits,practice=false):
	var u=units.duplicate(true)
	for a in u:
		a.bp=1
		a.sync=0
		a.burst=0
		a.spent=false
		a.posture=0
		a.guard=false
		a.cover=false
	var s={"units":u,"round":1,"seed":1729,"kits":kits,"field":0,"charge":0,"cast":{},"practice":practice,"outcome":"","slots":{},"order":[]}
	if practice:
		s.round=2
		s.charge=1
		u[4].known=["手枪"]
		u[4].shield=3
		u[1].bp=3
		u[2].bp=2
	return open_round(s)

static func open_round(s):
	var u=s.units
	var f=u[4]
	s.slots={}
	s.order=[]
	for a in u.slice(0,5):
		if a.hp<=0:continue
		if a.id<4 and s.round>1 and not a.spent and not (s.practice and s.round==2):a.bp=mini(5,a.bp+1)
		if a.id<4 and s.round>1 and not (s.practice and s.round==2):
			a.sp=mini(a.max_sp,a.sp+a.get("regen",0))
		a.spent=false
		a.guard=a.get("carry",false)
		a.carry=false
		a.cover=false
		if a.broken:
			a.shield=a.max_shield
			a.broken=false
		if a.id<4:
			s.order.append(a.id)
			s.slots[a.id]={"id":a.id,"owner":a.id,"speed":a.speed+a.posture,"reason":"","status":0}
		a.open_speed=a.speed+a.posture
		a.posture=0
	var cycle=Dragon.CYCLE[f.phase-1]
	for id in [4,5]:
		var mode=""
		if id==4 and s.charge>0:mode="breath"
		else:
			mode=cycle[f.cycle%cycle.size()]
			f.cycle+=1
			if mode=="breath":mode="prepare"
		if s.practice and s.round==2 and id==5:mode="talon"
		var label="凝聚吐息" if mode=="prepare" else Dragon.MOVES[mode][0]
		var rule={"talon":"最高HP · 近战","prism":"SP比例前二 · 1/2/1","prepare":"下轮全体 · 蓄力"}.get(mode,"全体 · 魔法")
		var intent={"mode":mode,"label":label,"rule":rule,"charge":s.charge if mode=="breath" else 0}
		s.slots[id]={"id":id,"owner":4,"speed":f.open_speed-35*(id-4),"intent":intent,"reason":"","status":0}
		s.order.append(id)
	s.order.sort_custom(func(x,y):return s.slots[x].speed>s.slots[y].speed if s.slots[x].speed!=s.slots[y].speed else x<y)
	if s.practice and s.round==2:s.order=[2,0,4,3,1,5]
	f.intent=s.slots[4].intent.label
	f.mode=s.slots[4].intent.mode
	return s

static func next_round(result):
	var s=result.end_state.duplicate(true)
	s.round+=1
	return open_round(s)

static func validate(s,d):
	var q=s.order.duplicate()
	var errors=[]
	var reserve={}
	var kits=0
	for id in s.order:
		if id>=4:continue
		var a=s.units[id]
		if not d.has(id):
			errors.append(a.name+"尚未下令")
			continue
		var c=d[id]
		if c.index<0 or c.index>=6+EXTRA[id].size() or c.spell not in [1,2] or c.condition not in [0,1,2]:
			return {"order":q,"errors":["招式或条件无效"],"reserve":reserve}
		var m=skill(a,c)
		var bp=m.bp+c.rush
		var sp=m.cost
		if id==2 and not s.cast.is_empty():
			if c.index!=4 or bp!=0 or c.after!=-1:errors.append("月陨已锁定释放位置")
			sp=s.cast.left
		reserve[id]=[sp,bp]
		if c.index==5:kits+=1
		if bp>mini(3,a.bp):errors.append("%s 先手%d + 用法%d，缺%d BP"%[a.name,c.rush,m.bp,bp-mini(3,a.bp)])
		if sp>a.sp:errors.append("%s 缺%d SP"%[a.name,sp-a.sp])
		if c.boost<0 or c.rush<0 or c.rush>3 or (c.boost>0 and (not m.boostable or c.index>=6)):errors.append("无效增幅")
		if c.target not in [0,1,2,3]:errors.append("无效目标")
		if c.after!=-1:
			var chain=[id]
			var k=c.after
			while k!=-1:
				if k in chain or k not in q or c.rush>0:
					errors.append("延后循环或改序冲突")
					break
				chain.append(k)
				k=d[k].after if d.has(k) else -1
			if c.after in q and s.order.find(c.after)>s.order.find(id):
				q.erase(id)
				q.insert(q.find(c.after)+1,id)
			else:errors.append(a.name+"须延后到后方位置")
	# Resolve transitive follow links after moving their anchors.
	var reverse_order=s.order.duplicate()
	reverse_order.reverse()
	for id in reverse_order:
		if id>=4 or not d.has(id):continue
		var anchor=d[id].after
		if anchor in q and q.find(id)<q.find(anchor):
			q.erase(id)
			q.insert(q.find(anchor)+1,id)
	if kits>s.kits:errors.append("急救包预留超出库存")
	for id in s.order:
		if id>=4 or not d.has(id):continue
		var c=d[id]
		if c.rush>0:
			var pos=q.find(id)
			if pos==0 or (c.rush<3 and pos<c.rush):errors.append(s.units[id].name+" 无法跨越指定位置")
			else:
				q.erase(id)
				q.insert(0 if c.rush==3 else pos-c.rush,id)
	for id in d:
		if id not in q or id>=4:
			errors.append("无效行动位置")
			continue
		var c=d[id]
		var m=skill(s.units[id],c)
		if m.variant in ["抵消","压制","截剑式","压制射击","精准瞄准"]:
			var mode=s.slots[c.bind].intent.mode if c.bind in [4,5] else ""
			var allowed={"截剑式":["talon"],"压制射击":["prepare","breath"],"精准瞄准":["breath"]}.get(m.variant,MAGIC)
			if mode not in allowed:errors.append(m.label+" 请指定匹配的敌招")
			elif q.find(id)>=q.find(c.bind):errors.append(m.label+" 部署晚于触发点")
			elif m.variant=="压制射击" and q.back()==c.bind:errors.append("末位无法再推迟")
	return {"order":q,"errors":errors,"reserve":reserve}

var state
var units
var queue
var events
var log_lines
var prepared
var uncertain
var public_only
var current
var draft
var cancellations
var event_limit=128
var cast_locked=false

func resolve(snapshot,commands,preview=false):
	var v=validate(snapshot,commands)
	if not v.errors.is_empty():return v
	state=snapshot.duplicate(true)
	cast_locked=not snapshot.cast.is_empty()
	units=state.units
	public_only=preview
	if preview:units[4].weak=units[4].known.duplicate()
	queue=v.order.duplicate()
	draft=commands.duplicate(true)
	events=[]
	log_lines=[]
	prepared={}
	uncertain=false
	cancellations={}
	for id in draft:
		var c=draft[id]
		if c.rush>0:pay(id,0,c.rush,"抢先")
	for pos in queue.size():
		current=queue[pos]
		var slot=state.slots[current]
		if slot.reason!="":continue
		if units[slot.owner].hp<=0:
			cancel(current,"倒地")
			continue
		slot.status=3
		if current<4:ally(current,draft[current])
		else:enemy(slot)
		if events.size()+log_lines.size()>event_limit:return {"errors":["事件超限，已退回规划起点"]}
		if live().is_empty() or units[4].hp<=0:
			state.outcome="lose" if live().is_empty() else "win"
			for k in queue.slice(pos+1):cancel(k,"战斗结束")
			break
	for id in prepared:
		if prepared[id].variant in ["截剑式","警戒射击"]:units[id].carry=true
		note(units[id].name+" 未触发，释放预留 SP"+("，转防御" if units[id].carry else ""))
	if state.field>0:state.field-=1
	for key in state.slots:
		if state.slots[key].status==1:state.slots[key].status=3
	if units[2].hp<=0:state.cast={}
	return {"errors":[],"order":queue,"events":events,"log":log_lines,"end_state":state,"uncertain":uncertain,"cancelled":cancellations,"reserve":v.reserve}

func live():
	return [0,1,2,3].filter(func(i):return units[i].hp>0)

func note(msg):
	log_lines.append(("？" if uncertain else "")+msg)

func pay(id,sp,bp,label):
	var a=units[id]
	a.sp-=sp
	a.bp-=bp
	a.spent=a.spent or bp>0
	if sp or bp:note("%s · %s  −%d SP  −%d BP"%[a.name,label,sp,bp])

func cancel(id,reason):
	var slot=state.slots[id]
	if slot.status!=0:return
	slot.status=2
	slot.reason=reason
	cancellations[id]=reason
	if id>=4 and slot.intent.mode=="breath":state.charge=0
	var by=mini(current,4)
	if reason=="截剑式":by=0
	if reason in ["压制","抵消"]:by=2
	note("第%d位 %s → %s × %s"%[queue.find(id)+1,units[by].name,slot.intent.label if id>=4 else units[id].name,reason])

func event(id,label):
	return {"id":events.size(),"slot":current,"actor":id,"name":label,"label":label,"skill":0,"element":"防御","boost":0,"burst":false,"hits":[],"frames":[],"notes":[],"round":state.round,"before":units.duplicate(true),"was_timeline":[],"prior":cancellations.duplicate()}

func finish(e):
	if e.frames.is_empty():e.frames.append(units.duplicate(true))
	e.after=units.duplicate(true)
	e.total=0
	for h in e.hits:e.total+=abs(h.damage)
	e.cancelled=cancellations.duplicate()
	e.charge=state.charge
	e.field=state.field
	e.kits=state.kits
	events.append(e)
	note("第%d位  %s · %s%s"%[queue.find(e.slot)+1,units[e.actor].name,e.label,"  "+str(e.total) if e.total else ""])

func hit(e,id,amount,broken=false,msg="",matches=[]):
	var a=units[id]
	var old=a.hp
	a.hp=clampi(a.hp-amount,0,a.max_hp)
	if a.hp==0 and id<4:
		if prepared.has(id):note(a.name+" 倒地，预案终止")
		if id==2 and not state.cast.is_empty():note("月陨天幕被打断，释放未付预留")
		prepared.erase(id)
		a.cover=false
		a.guard=false
		if id==2:state.cast={}
	e.hits.append({"id":id,"damage":old-a.hp,"weak":not matches.is_empty(),"matches":matches,"dual":matches.size()>1,"broken":broken,"dead":old>0 and a.hp==0,"revived":old==0 and a.hp>0,"text":msg,"beat":e.frames.size(),"hp":a.hp,"shield":a.shield})

func price(id,m):
	return maxi(0,m.cost-(4 if state.field>0 and id==2 and m.si!=3 else 0))

func ally(id,c):
	var a=units[id]
	var m=skill(a,c)
	var v=m.variant
	var e=event(id,m.label)
	var sp=price(id,m)
	a.guard=false
	if v in PREP:
		if v in ["抵消","压制","截剑式"] and cancellations.has(c.bind):
			if c.fallback and id==2:
				m.variant=""
				m.bp=0
				e.label=m.name+" · 转普通施法"
				v=""
			else:
				note(a.name+" 目标已取消，解除预留")
				return
		else:
			pay(id,0,m.bp,v)
			prepared[id]={"variant":v,"command":c,"cost":sp,"skill":m,"slot":current}
			state.slots[id].status=1
			e.simple=true
			finish(e)
			return
	if v=="月光阵":
		pay(id,sp,0,v)
		state.field=3
		e.simple=true
		finish(e)
		return
	if id==2 and c.index==4:
		if state.cast.is_empty() and cast_locked:
			note("吟唱中断，取消释放")
			return
		if state.cast.is_empty():
			var half=ceili(sp*.5)
			pay(id,half,0,"吟唱")
			state.cast={"left":sp-half,"target":4}
			e.label="月陨天幕 · 吟唱"
			e.simple=true
			finish(e)
			return
		sp=state.cast.left
		state.cast={}
	var targets=[4]
	if m.scope=="ally":
		var t=c.target
		if units[t].hp==units[t].max_hp:
			if c.strict:
				note("锁定目标已满血，跳过")
				return
			var choices=[0,1,2,3].filter(func(k):return units[k].hp<units[k].max_hp and (m.revive or units[k].hp>0))
			if choices.is_empty():
				note("全员满血，解除预留")
				return
			choices.sort_custom(func(x,y):return float(units[x].hp)/units[x].max_hp<float(units[y].hp)/units[y].max_hp)
			t=choices[0]
			note("治疗转向 "+units[t].name)
		targets=[t]
	elif m.scope=="allies":
		targets=[0,1,2,3] if m.revive else live()
		if m.element=="治疗" and targets.all(func(k):return units[k].hp==units[k].max_hp):
			note("全员满血，解除预留")
			return
	elif m.scope=="self":targets=[id]
	if v=="精准瞄准" and (state.charge==0 or cancellations.has(c.bind)):
		m.bp=0
		m.variant=""
		e.label="破绽关闭 · 普通射击"
	if v=="压制射击":
		var at=queue.find(c.bind)
		if cancellations.has(c.bind) or at==queue.size()-1:m.bp=0
		else:
			queue.remove_at(at)
			queue.insert(at+1,c.bind)
			note("推迟 "+state.slots[c.bind].intent.label)
	pay(id,sp,m.bp,e.label)
	if m.si==5:
		state.kits-=1
		note("急救包 −1，剩余 %d"%state.kits)
	if m.si==0:a.sp=mini(a.max_sp,a.sp+4)
	if m.si==4:a.posture=-20
	if m.name in ["掩护阵列","苍蓝守界"]:a.cover=true
	decorate(e,m,c.boost)
	if m.si==3:
		a.guard=true
		a.sp=mini(a.max_sp,a.sp+12)
		a.posture=32
		hit(e,id,0,false,"防御")
	elif m.element=="防御":
		for k in targets:hit(e,k,0,false,"掩护")
	elif m.element=="治疗":
		for k in targets:
			if m.si==4:units[k].sp=mini(units[k].max_sp,units[k].sp+16)
			hit(e,k,-roundi(m.power*a.factor*(1.+.5*c.boost)),false,"复苏" if units[k].hp==0 else "治疗")
	else:attack(e,m,c,1.)
	finish(e)
	if id!=1 and e.before[4].shield!=units[4].shield:watch("盾")

func decorate(e,m,boost):
	e.name=m.name
	e.skill=m.si
	e.element=m.element
	e.sheet=m.sheet
	e.weapon=m.weapon
	e.affinity=m.affinity
	e.tags=m.tags
	e.boost=boost
	# Legacy animation adapter only. No status or damage bonus.
	e.burst=m.si==4

func attack(e,m,c,scale):
	var f=units[4]
	for k in m.count+(c.boost if m.si==0 else 0):
		if f.hp<=0:break
		var matched=[]
		var initial_shield=f.shield
		var found=[]
		for tag in m.tags:
			if public_only and tag not in f.tried and tag not in f.known and not (state.practice and state.round==2 and m.name=="弧光连射"):uncertain=true
			if state.practice and state.round==2 and m.name=="弧光连射" and tag!="手枪":continue
			if tag not in f.tried:f.tried.append(tag)
			if tag in f.weak and tag not in matched:
				matched.append(tag)
				if tag not in f.known:
					f.known.append(tag)
					found.append(tag)
					note("发现弱点 · "+tag)
		var layers=maxi(matched.size(),int(m.si==4 and e.actor in [1,2]))
		if state.practice and state.round==2 and m.name=="弧光连射":layers=1
		if m.variant=="破势" and k==0:layers+=1
		var value=roundi(m.power*units[e.actor].factor*scale*Gear.multiplier(m.name,f.broken,matched.size())*(1. if m.si==0 else 1.+.5*c.boost))
		var br=false
		var precise=m.variant=="精准瞄准" and state.charge>0 and not cancellations.has(c.bind)
		if not f.broken and layers>0:
			f.shield=maxi(0,f.shield-layers)
			if f.shield==0:
				br=true
				f.broken=true
				var remaining=queue.filter(func(j):return j>=4 and state.slots[j].status==0)
				if remaining.is_empty():f.posture=-30
				elif not precise:cancel(remaining[0],"破盾")
		if precise:cancel(c.bind,"咽喉被命中"+(" · 破盾" if br else ""))
		hit(e,4,value,br,"",matched)
		e.hits[-1].stripped=initial_shield-f.shield
		e.hits[-1].found=found
		e.frames.append(units.duplicate(true))
	if public_only:
		if f.hp<f.max_hp and f.phase<3 and not (state.practice and state.round==2):uncertain=true
		return
	if f.hp<=0:return
	var phase=3 if f.hp<=f.max_hp*Dragon.PIVOTS[1] else (2 if f.hp<=f.max_hp*Dragon.PIVOTS[0] else 1)
	if phase>f.phase:
		f.phase=phase
		f.cycle=0
		f.speed=87 if phase==2 else 74
		f.weak=Dragon.WEAK[phase-1].duplicate()
		f.known=[]
		f.tried=[]
		f.max_shield=Dragon.PLATES[phase-1]
		f.shield=0 if f.broken else f.max_shield
		state.charge=0
		for j in [4,5]:cancel(j,"转阶段")
		e.phase_shift=phase
		note("转阶段 · "+Dragon.PHASES[phase-1])

func watch(trigger,targets=[]):
	if not prepared.has(1) or units[4].hp<=0:return
	var p=prepared[1]
	var c=p.command
	if (c.condition==0 and trigger=="蓄力") or (c.condition==1 and trigger=="盾" and units[4].shield==1) or (c.condition==2 and c.target in targets):
		prepared.erase(1)
		var e=event(1,"警戒射击 · 触发")
		decorate(e,p.skill,0)
		attack(e,p.skill,c,1.)
		finish(e)

func enemy(slot):
	var mode=slot.intent.mode
	var f=units[4]
	var id=slot.id
	if mode=="prepare":
		var prep=event(4,"凝聚吐息 · 咽喉暴露")
		prep.simple=true
		state.charge=state.round
		finish(prep)
		watch("蓄力")
		return
	var row=Dragon.MOVES[mode]
	var ids=live()
	if mode in ["prism","talon"]:
		ids.sort_custom(func(x,y):
			var a=units[x].hp if mode=="talon" else float(units[x].sp)/units[x].max_sp
			var b=units[y].hp if mode=="talon" else float(units[y].sp)/units[y].max_sp
			return a>b if a!=b else x<y)
		ids=ids.slice(0,2 if mode=="prism" else 1)
	var scale=1.
	for owner in [0,2]:
		if not prepared.has(owner) or prepared[owner].command.bind!=id:continue
		var p=prepared[owner]
		prepared.erase(owner)
		var r=event(owner,p.variant+" → "+row[0])
		pay(owner,p.cost,0,p.variant)
		r.simple=true
		if owner==0:scale=0.
		else:
			var strength=p.skill.strength
			scale=maxf(0.,1.-strength/100.)
			r.label+=" · %d 对 100"%strength
			if strength>100 and p.variant=="压制":
				r.simple=false
				decorate(r,p.skill,0)
				attack(r,p.skill,p.command,float(strength-100)/strength)
		if scale<=0:
			slot.status=0
			cancel(id,p.variant)
			note("%s → %s · %s 成功"%[units[owner].name,row[0],p.variant])
		finish(r)
		if scale<=0:return
	var prior_form=f.phase
	slot.status=0
	watch("攻击",ids)
	if f.hp<=0 or f.phase!=prior_form or slot.status==2:return
	slot.status=3
	if mode=="breath":state.charge=0
	var e=event(4,row[0])
	e.label+=" → "+("全队" if mode not in ["talon","prism"] else "、".join(ids.map(func(t):return units[t].name)))
	e.dragon_move=mode
	e.element="侵蚀"
	
	for k in row[1].size():
		var victims=live() if mode not in ["talon","prism"] else [ids[k%ids.size()]]
		if victims.is_empty() or units[victims[0]].hp<=0:break
		for t in victims:
			var a=units[t]
			var damage=roundi(row[1][k]*scale*POSITION_POWER*a.armor*[1.,1.055,1.095][f.phase-1]*(.35 if a.guard else 1.)*(.6 if units[0].cover else 1.))
			var p=prepared.get(3,{})
			var msg="抵御" if a.guard or units[0].cover else ""
			if not p.is_empty() and p.command.target==t:
				if p.variant=="预防护盾":
					damage=roundi(damage*.5)
					msg=p.variant
				elif p.variant=="生命维持" and damage>=a.hp:
					damage=a.hp-1
					msg=p.variant
				if msg==p.variant:
					prepared.erase(3)
					note(msg+" · "+a.name)
			hit(e,t,damage,false,msg)
			if prepared.has(3) and p.variant=="预置治疗" and p.command.target==t and a.hp>0 and a.hp<a.max_hp*[.5,.75,.3][p.command.condition]:
				prepared.erase(3)
				pay(3,p.cost,0,"预置治疗")
				hit(e,t,-roundi(188*units[3].factor),false,"预置治疗")
				note("预置治疗 · "+a.name)
		e.frames.append(units.duplicate(true))
	finish(e)

