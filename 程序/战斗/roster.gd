extends RefCounted
## The selection screen owns just two lists. Each fight receives a fresh snapshot.
const Rules=preload("res://程序/战斗/combat.gd")
const FOES=["jelly","mantis","wolf","vendor","tortoise","gargoyle","spider","maple","reed","frog","crab","bristle","pine","ridge","bear","dragon"]
const START=4+len(FOES)
const EXIT=START+1
const SOUND=START+2
const SCREEN=START+3
const ALL=START+4
const CLEAR=START+5
const UNDO=START+6
const BOSSES=["bear","dragon","ridge"]
const COLUMNS=6
const WEAPONS=["双刀 / 大剑","手枪 / 机枪","星术 / 杖击","无人机 / 匕首"]
var heroes=[0,1,2,3]
var foes=[]
var focus=4
var keyboard=false

func valid():
	if heroes.is_empty() or heroes.size()>4 or foes.is_empty() or foes.size()>3:return false
	for i in heroes:
		if i not in [0,1,2,3] or heroes.count(i)!=1:return false
	for id in foes:
		if id not in FOES or (id in BOSSES and foes.size()>1):return false
	return true

func toggle(index,solo=false):
	if index<4:
		if solo:heroes=[index]
		elif index in heroes:
			if heroes.size()==1:return "至少保留一名出战队员。"
			heroes.erase(index)
		else:
			heroes.append(index)
			heroes.sort()
	else:
		var kind=FOES[index-4]
		if solo:foes=[kind]
		elif kind in BOSSES and kind in foes:foes.clear()
		elif kind in BOSSES or (not foes.is_empty() and foes[0] in BOSSES):foes=[kind]
		elif foes.size()<3:foes.append(kind)
		else:return "普通对手最多三只。右键移除一只，R 键单选。"
	return ""

func remove_one(index):
	if index>=4 and index<START:
		var pos=foes.rfind(FOES[index-4])
		if pos>=0:foes.remove_at(pos)

func navigate(dx,dy):
	if focus==START:
		focus=START-1 if dy<0 else (0 if dx<0 else 4)
	elif focus<4:
		if dx!=0:
			if dx>0 and focus%2==1:focus=4 if focus==1 else 4+2*COLUMNS
			elif dx<0 and focus%2==0:focus=3+COLUMNS if focus==0 else START-1
			else:focus+=dx
		else:
			var next=focus+dy*2
			focus=next if next>=0 and next<4 else START
	else:
		var k=focus-4
		if dx<0 and k%COLUMNS==0:focus=1 if k<COLUMNS else 3
		elif dx>0 and (k%COLUMNS==COLUMNS-1 or focus==START-1):focus=0 if k<COLUMNS else 2
		else:
			var next=focus+dx+dy*COLUMNS
			focus=next if next>=4 and next<START else START

func foe_name(kind):
	return "受侵蚀的白熊" if kind=="bear" else Rules.BESTIARY[kind][0]

func caption():
	var names=PackedStringArray()
	for key in foes:names.append(foe_name(key))
	return " · ".join(names)

func encounter():
	var boss=foes[0] in BOSSES
	var count=heroes.size()-1
	var life=[.315,.56,.79,1.][count] if boss else [.59,.76,.9,1.][count]
	# Separate the two authored boss timelines from all field formations.
	return {"opening_rush":not boss and foes.size()<=2,"roster":heroes.duplicate(),"wave":foes.duplicate(),"stage":2 if foes[0] in ["bear","dragon"] else (1 if "spider" in foes else 0),
		"life":life,"power":[.57,.75,.9,1.][count],"id":Rules.Bear.ID if foes[0]=="bear" else foes[0]}

func party():
	var data={"team":[],"kits":3}
	for i in 4:
		var row=Rules.TEAM[i]
		var hp=row[0]+[84,70,66,75][i]
		data.team.append({"hp":hp,"current":hp,"sp":row[1]+10,"remaining":row[1]+10,"spd":row[2],
			"sync":7,"bp":0,"pow":12,"def":5,"regen":2,"move":[],"learned":[4,5]})
	return data

