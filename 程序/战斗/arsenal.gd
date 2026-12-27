extends RefCounted
## Damage channels are separate from the item used to cast a spell. Only a
## physical staff strike tests staff. The medic drone has no physical channel.
const PHYSICAL=["双刀","大剑","手枪","机枪","法杖","匕首"]
const MAGIC=["闪电","火焰","冰霜","神秘"]
const ELEMENTS=PHYSICAL+MAGIC
const PAGES=[["双刀","大剑"],["手枪","机枪"],["星术","杖击"],["治疗无人机","匕首"]]
const GEAR=[["双刀","大剑"],["手枪","机枪"],["法杖","法杖"],["治疗无人机","匕首"]]
const CELLS=[["twin","heavy"],["sidearm","volley"],["","staff"],["","dagger"]]
const FINISH=["大剑","浮游炮","法杖","治疗无人机"]
# [title, main channel, targets, SP, power/beat, beats, help, optional infusion]
const PRIMARY=[
	[["瞬斩","双刀","enemy",0,74,1,"双刀快斩。每点增幅多一击，恢复 4 SP。"],
	 ["交叉刃","双刀","enemy",9,68,2,"左右双刃交错切入，连续攻击 2 次。"],
	 ["掩护阵列","防御","allies",10,0,0,"全队减伤 40%，持续至律下次行动。"],
	 ["苍蓝守界","大剑","enemies",0,96,3,"冰霜巨剑横扫全体 3 次，同时掩护全队。","冰霜"]],
	[["脉冲弹","手枪","enemy",0,69,1,"手枪单射。每点增幅多一击，恢复 4 SP。"],
	 ["弧光连射","手枪","enemy",10,46,3,"附电连射 3 次，每击可探明两项弱点。","闪电"],
	 ["霓虹散射","手枪","enemies",13,88,1,"跃起向敌方全体散射，逐个检验弱点。"],
	 ["霓虹乱流","闪电","enemy",0,93,5,"五束浮游炮集中轰击，每击至少削 1 盾。"]],
	[["星屑","神秘","enemy",0,78,1,"星术单击。每点增幅多一击，恢复 4 SP。"],
	 ["月相回旋","神秘","enemies",14,52,2,"两轮月弧掠过敌方全体。"],
	 ["雷云坠落","闪电","enemy",12,165,1,"唤雷重击一人，对失衡目标额外增伤 30%。"],
	 ["月陨天幕","神秘","enemies",0,161,2,"紫月撞击与地震波及全体，每击至少削 1 盾。"]],
	[["电流针","闪电","enemy",0,64,1,"无人机放电。每点增幅多一击，恢复 4 SP。"],
	 ["生命回路","治疗","ally",9,188,0,"无人机救起或治疗一位队员。"],
	 ["群体修复","治疗","allies",16,114,0,"无人机治疗仍在战斗的全队，增幅提高治疗量。"],
	 ["晨星复苏","治疗","allies",0,300,0,"救起并治疗全队，每人再恢复 16 SP。"]]
]
const SECONDARY=[
	[["重斩","大剑","enemy",0,89,1,"大剑重劈。每点增幅多一击，恢复 4 SP。"],
	 ["山崩斩","大剑","enemy",12,172,1,"蓄力砸落，护盾已破时额外增伤 30%。"],
	 ["横断","大剑","enemies",12,103,1,"贴地旋身，横扫敌方全体。"]],
	[["点射","机枪","enemy",0,73,1,"机枪点射。每点增幅多一击，恢复 4 SP。"],
	 ["逐光扫射","机枪","enemies",14,46,2,"两轮弹雨横扫全体，分别判定弱点。"],
	 ["冷凝弹幕","机枪","enemy",13,78,2,"冰霜弹幕连击 2 次，每击最多削 2 盾。","冰霜"]],
	[["杖击","法杖","enemy",0,80,1,"杖头敲击。每点增幅多一击，恢复 4 SP。"],
	 ["燎火环","火焰","enemies",13,103,1,"在全体敌人脚下点燃火环。"],
	 ["冰棱雨","冰霜","enemy",12,55,3,"三枚冰棱依次落下，逐击削盾。"]],
	[["突刺","匕首","enemy",0,70,1,"匕首突进。每点增幅多一击，恢复 4 SP。"],
	 ["夜缝","匕首","enemy",10,63,2,"暗影中反手二连刺，同时试探神秘弱点。","神秘"],
	 ["闪切","匕首","enemies",12,84,1,"掠过敌阵，以电刃攻击敌方全体。","闪电"]]
]
const VARIANTS=[
	[["回风刃","双刀","enemies",13,51,2,"双刀回身，连斩全体 2 次。"],["破晓三式","双刀","enemy",14,69,3,"单体三连斩，对失衡目标额外增伤 35%。"]],
	[["磁暴连锁","手枪","enemies",14,54,2,"附电手枪横扫全体 2 次。","闪电"],["穿云五连","手枪","enemy",16,44,5,"对单个目标连续发动 5 次射击。"]],
	[["坠星","神秘","enemy",12,65,3,"对单个目标连续发动 3 次星术。"],["银海潮汐","神秘","enemies",19,68,2,"星潮扫过全体 2 次，第一击至少削 1 盾。"]],
	[["双向接驳","治疗","ally",12,218,0,"救起或治疗一人，并为其恢复 12 SP。"],["返航信标","治疗","allies",24,140,0,"一次治疗全队，并救起所有倒下的队员。"]]
]
# New techniques have a dedicated command on each page. The two original
# variants still replace the primary page's second slot, preserving old saves.
const ARTS=[
	[["燎原双刃","双刀","enemy",13,77,2,"双刀缠火连攻 2 次。双弱点共削 4 盾。","火焰"],
	 ["霜落断岳","大剑","enemy",17,97,2,"冰剑上挑再坠地。双命中时每击削 2 盾。","冰霜"]],
	[["焰尾弹","手枪","enemies",14,111,1,"火弹贯穿全体，同时试探手枪与火焰。","火焰"],
	 ["雷光齐射","机枪","enemy",18,45,4,"四轮雷光集火，每击最多削 2 盾。","闪电"]],
	[["星轨叩击","法杖","enemy",13,74,2,"以星轨牵引杖头，两次敲击带神秘属性。","神秘"],
	 ["霜花杖","法杖","enemies",17,58,2,"杖头碎冰，震出两圈冰霜，攻击全体。","冰霜"]],
	[["光谱扫描","神秘","enemy",8,92,1,"无人机试探神秘，再揭示 1 个未知弱点。"],
	 ["薄冰回刃","匕首","enemy",14,56,3,"绕背三连击。每击试探匕首与冰霜。","冰霜"]]
]
const DEFEND=["防御","防御","self",0,0,0,"减伤 65%，恢复 12 SP，下次行动的等待时间减半。"]
const KIT=["急救包","治疗","ally",0,162,0,"消耗 1 个共用急救包，恢复 162 HP，可救起队员。"]

static func rows(a,page):
	var base=PRIMARY[a.id]
	var row=base if page==0 else SECONDARY[a.id]
	var custom=a.get("custom",[])
	var out=[row[0],custom if page==0 and not custom.is_empty() else row[1],row[2],DEFEND,base[3],KIT]
	if 4+page in a.learned:out.append(ARTS[a.id][page])
	return out

static func describe(a,i,page,d,why):
	var tags=[]
	if d[1] in ELEMENTS:tags.append(d[1])
	if d.size()>7:tags.append(d[7])
	var weapon=FINISH[a.id] if i==4 else GEAR[a.id][page]
	if i in [3,5]:weapon=""
	var affinity=d[1] if d[1] in MAGIC else (d[7] if d.size()>7 else "")
	var sheet=CELLS[a.id][page]
	if i==4:sheet="heavy" if a.id==0 else ""
	if i in [3,5] or d[1]=="防御":sheet=""
	if a.id==2:sheet="staff" if "法杖" in tags else ""
	return {"name":d[0],"element":d[1],"scope":d[2],"cost":d[3],"power":d[4],"count":d[5],
		"desc":d[6],"enabled":why=="","reason":why,"tags":tags,"affinity":affinity,"weapon":weapon,"sheet":sheet,
		"boostable":i in [0,1,2,6] and d[1]!="防御","revive":d[0] in ["生命回路","双向接驳","返航信标","晨星复苏","急救包"]}

static func channel_key(u):
	return u.kind+"_"+str(u.phase) if u.kind=="dragon" else u.kind

static func silhouette(u,n):
	var name=u.weak[n]
	return name if name in u.known else "未知"

static func count_known(tags,u):
	var count=0
	for tag in tags:
		if tag in u.known:count+=1
	return count

static func pending(tags,u):
	if u.known.size()>=u.weak.size():return false
	for tag in tags:
		if tag not in u.tried:return true
	return false

static func multiplier(name,broken,n):
	if broken:
		if name=="破晓三式":return 1.75*1.35
		if name in ["雷云坠落","山崩斩"]:return 1.75*1.3
		return 1.75
	return [1.,1.16,1.24][clampi(n,0,2)]
