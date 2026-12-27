extends Node
## Shared state across scene changes. Battle keeps its own turn resolver and UI.
## The two pieces of information the valley takes back are encounter ID and result.
const TOWN="town"
const ROAD="passage"
const NAMES={"town":"风铃渡","passage":"望雁古道","fen":"芦湾水径·西","estuary":"芦湾水径·东","lake":"镜湖乡·南","chimes":"镜湖乡·北","col":"北境山口","mist":"雾松林道","snow":"雪钟镇","levee":"潮痕海堤","port":"白帆港","downs":"风犁丘陵","gold":"金穗原","root":"眠根幽谷","crown":"翠冠森庭","hollow":"幽邃地窟"}
const ROADS=["town","fen","estuary","lake","chimes","col","mist","snow","levee","port","passage","downs","gold","root","crown","hollow"]
# A visit does not create a survey, exit, discovery, or save-file region.
const VISIT_ID="twinstreams"
const WARP_STOPS=ROADS+[VISIT_ID]
const VISIT_SCENE="res://地图/风铃渡/双溪镇/双溪镇.tscn"
const NOTES={
	"hollow":"沿岩桥登上石冠台，或从桥下绕向北厅",
	"fen":"沿土坡下到听芦洲，往东接上长栈道","estuary":"穿过提水闸，沿蓝旗走到湖岸渡口","lake":"引航钟西侧的枫脊步道通往北半岛","chimes":"穿过调音坊，登上花园拉响千铃塔",
	"col":"往北寻雾灯，往西下到海堤","mist":"循青色雾灯，越过林中的旧桥",
	"snow":"沿钟庭东街寻找供暖炉，或循石阶上山敲钟","levee":"沿下堤往西到白帆港，上堤向东通北境山口",
	"port":"在蓝旗码头乘船，探访水上的旧城","downs":"过提水塔，顺车辙翻过东边的麦丘",
	"gold":"穿过麦浪，寻找收种人的谷仓","root":"绕开暴长的树根，寻找发光的路标",
	"crown":"循藤桥探访高处的树冠聚落"}
var surveys={}
var sailing=false
var heading=.0
var last_pier=""
var discoveries={}
var waypoint=""
var links={}
func _network():
	for origin in surveys:
		links[origin]={}
		for id in surveys[origin].get("transits",{}):
			var gate=surveys[origin].transits[id]
			if surveys.has(gate.to):links[origin][gate.to]=id
	if links.has("town") and links.has("passage"):
		links["town"]["passage"]="east"
		links["passage"]["town"]="west"

func itinerary(origin,destination):
	if destination=="" or not links.has(origin) or not links.has(destination):return []
	var que=[[origin]]
	var seen={};seen[origin]=true
	while not que.is_empty():
		var leg=que.pop_front()
		var z=leg.back()
		if z==destination:return leg
		for nxt in links[z]:
			if not seen.has(nxt):
				que.append(leg+[nxt])
				seen[nxt]=true
	return []

func bearing():
	var trail=itinerary(area,waypoint)
	if trail.size()<2:return ""
	if area=="port":
		if sailing:return "port_west"
		if last_pier not in ["","port_west"]:return last_pier
	return links[area][trail[1]]

func roadside():
	var trail=itinerary(area,waypoint)
	if trail.size()<2:return ""
	var gate=surveys[area].get("transits",{}).get(links[area][trail[1]],{})
	if sailing:return "返回古道渡口靠岸" if area==ROAD else "在南面的交易所浮桥靠岸"
	if area=="port" and last_pier not in ["","port_west"]:return "在蓝旗乘船，返回交易所浮桥"
	var way="东门" if area=="town" else "西口"
	if not gate.is_empty():
		way={"E":"东侧出口","W":"西侧出口","S":"南侧出口","N":"北侧出口"}[gate.axis]
		if gate.manual:way="蓝旗渡口"
		if area=="hollow":way="南侧洞口"
		if area=="chimes":way="枫脊南口"
		if area=="lake":way="枫脊北口" if trail[1]=="chimes" else {"S":"南渡","W":"西渡","N":"东北渡口"}[gate.axis]
		if area=="passage":way="桥下洞口" if trail[1]=="hollow" else "东侧山口"
	return way+"   ›   "+NAMES[trail[1]]

var SPOILS={
	"millcache":["磨坊的铜匙",38],"quaycache":["旧渡票",24],"pilgrimcache":["行吟者的谱页",45],
	"reedcache":["琥珀石",52],"bearcache":["雪纹护符",88],"ruincache":["蓝釉碎片",62]}
var PRIZES={"wolf":76,"bear":160,"lantern":38}
const DEFAULT_POS=Vector2(-2.19,4.61)
var area=TOWN
var passage_y=2.35
var hollow_y=6.45
var snow_y=3.6
var snow_room=-1
var snow_floor=0
var foot=DEFAULT_POS
var facing=0
var dusk=false
var story=0
var opened={}
var beaten={}
var known={}
var silver=32
var herbs=0
var rested=false
var town_room=""
var room_foot=Vector2.ZERO
var lite=false
var quiet=false
var lens=1.0
var pitch_step=20
var last_zone=""
var pending={}
var notice=""
var cutscene=false
var new_visit=true
var arrival_zoom=1.
var seconds=0.
var default_path="user://crossing.cfg"
var no_disk=false
var checkpoint=true
var last_saved=true
var _loaded=false
var carried={}
var fresh=true
var allow_qa=false
var main_active=false

func _ready():
	for area_id in ROADS:
		var file=preload("res://程序/系统/资源路径.gd").scene(area_id)+".json"
		if not FileAccess.file_exists(file):continue
		var info=JSON.parse_string(FileAccess.get_file_as_string(file))
		surveys[area_id]=info
		for k in info.get("loot",{}):SPOILS[k]=info.loot[k]
		for k in info.get("hunt",{}):PRIZES[k]=int(info.hunt[k][2])
	_network()
	no_disk="--qa" in OS.get_cmdline_user_args()
	allow_qa=no_disk
	if not no_disk:read_save()
	elif "--qa-passage" in OS.get_cmdline_user_args():
		fresh=false
		change_area(ROAD,true)
	_loaded=true

func read_save():
	var f=ConfigFile.new()
	if f.load(default_path)!=OK:return
	if f.get_value("crossing","schema",0)!=1:return
	var zone=str(f.get_value("crossing","zone",TOWN))
	if not surveys.has(zone):return
	area=zone
	town_room=str(f.get_value("crossing","room","")) if area=="town" else ""
	var indoor=f.get_value("crossing","room_foot",Vector2.ZERO)
	if indoor is Vector2 and indoor.is_finite():room_foot=indoor
	sailing=area in ["port","passage"] and bool(f.get_value("crossing","sailing",false))
	heading=float(f.get_value("crossing","heading",0.))
	last_pier=str(f.get_value("crossing","pier",""))
	var p=f.get_value("crossing","foot",DEFAULT_POS)
	if p is Vector2 and p.is_finite():foot=p
	if area=="snow":
		if int(f.get_value("crossing","snow_layout",0))!=int(surveys.snow.layout_revision):
			foot=Vector2(surveys.snow.spawn[0],surveys.snow.spawn[1])
			snow_y=3.6
			snow_room=-1
			snow_floor=0
		else:
			snow_y=float(f.get_value("crossing","snow_y",3.6))
			snow_room=int(f.get_value("crossing","snow_room",-1))
			snow_floor=clampi(int(f.get_value("crossing","snow_floor",0)),0,1)
	if area=="hollow":
		hollow_y=float(f.get_value("crossing","hollow_y",6.45))
		if not is_finite(hollow_y) or int(f.get_value("crossing","hollow_layout",1))!=int(surveys.hollow.layout_revision):
			foot=Vector2(surveys.hollow.spawn[0],surveys.hollow.spawn[1])
			hollow_y=6.45
	if area==ROAD:
		passage_y=float(f.get_value("crossing","passage_y",2.35))
		if int(f.get_value("crossing","passage_layout",0))<surveys.passage.layout_revision:
			foot=Vector2(surveys.passage.spawn[0],surveys.passage.spawn[1])
			passage_y=2.35
			sailing=false
	# Positions in the old mainland village can now be in deep water or inside a house.
	if area=="fen" and int(f.get_value("crossing","fen_layout",1))<2:
		foot=Vector2(surveys.fen.spawn[0],surveys.fen.spawn[1])
	if area=="lake" and int(f.get_value("crossing","lake_layout",1))<int(surveys.lake.get("layout_revision",1)):
		foot=Vector2(surveys.lake.spawn[0],surveys.lake.spawn[1])
	facing=clampi(int(f.get_value("crossing","facing",0)),0,3)
	dusk=bool(f.get_value("crossing","night",false))
	story=clampi(int(f.get_value("progress","story",0)),0,4)
	for k in ["opened","beaten","known","carried","discoveries"]:
		var value=f.get_value("progress",k,{})
		if value is Dictionary:set(k,value)
	silver=maxi(0,int(f.get_value("progress","silver",32)))
	herbs=clampi(int(f.get_value("progress","herbs",0)),0,3)
	rested=bool(f.get_value("progress","rested",false))
	seconds=maxf(0.,f.get_value("progress","playtime",.0))
	lite=bool(f.get_value("preferences","low",false))
	quiet=bool(f.get_value("preferences","quiet",false))
	pitch_step=clampi(int(f.get_value("preferences","pitch_step",20)),0,20)
	lens=clampf(f.get_value("preferences","focus",1.),.0,1.25)
	waypoint=str(f.get_value("progress","waypoint",""))
	if itinerary(area,waypoint).size()<2:waypoint=""
	fresh=false
	new_visit=false

func save_now():
	if no_disk or not _loaded:return true
	var f=ConfigFile.new()
	f.set_value("crossing","schema",1)
	if area=="snow":
		f.set_value("crossing","snow_layout",surveys.snow.layout_revision)
		f.set_value("crossing","snow_y",snow_y)
		f.set_value("crossing","snow_room",snow_room)
		f.set_value("crossing","snow_floor",snow_floor)
	f.set_value("crossing","zone",area)
	f.set_value("crossing","foot",foot)
	f.set_value("crossing","passage_layout",surveys.passage.layout_revision)
	f.set_value("crossing","passage_y",passage_y)
	if area=="hollow":
		f.set_value("crossing","hollow_y",hollow_y)
		f.set_value("crossing","hollow_layout",surveys.hollow.layout_revision)
	f.set_value("crossing","room",town_room if area=="town" else "")
	f.set_value("crossing","room_foot",room_foot)
	f.set_value("crossing","fen_layout",2)
	f.set_value("crossing","lake_layout",surveys.lake.get("layout_revision",1))
	f.set_value("crossing","facing",facing)
	f.set_value("crossing","night",dusk)
	f.set_value("crossing","sailing",sailing)
	f.set_value("crossing","heading",heading)
	f.set_value("crossing","pier",last_pier)
	for k in ["opened","beaten","known","silver","story","herbs","rested","carried","discoveries","waypoint"]:f.set_value("progress",k,get(k))
	f.set_value("progress","playtime",seconds)
	f.set_value("preferences","low",lite)
	f.set_value("preferences","quiet",quiet)
	f.set_value("preferences","focus",lens)
	f.set_value("preferences","pitch_step",pitch_step)
	var path=ProjectSettings.globalize_path(default_path)
	var err=f.save(path+".writing")
	if err==OK:err=DirAccess.rename_absolute(path+".writing",path)
	last_saved=err==OK
	if not last_saved:push_warning("保存失败 "+error_string(err))
	return last_saved

func battle_exit():
	return "返回古道" if area=="passage" else "返回"+NAMES.get(area,"原地")

func quest_text():
	if sailing:return "沿河游览，返回古道渡口按交互键上岸" if area==ROAD else "沿水道航行，靠近蓝旗按交互键登岸"
	if NOTES.has(area):return NOTES[area]
	match story:
		0:return "在集市石阶旁与琳恩交谈" if area==TOWN else "过吊桥，前往山顶的雁归门"
		1:return "出东门，过吊桥，登上雁归门" if area==TOWN else "过吊桥后向北上石阶，前往雁归门"
		2:return "调查石拱门下的旧铃绳" if area==ROAD else "从东门返回古道，调查石拱门"
		3:return "回到风铃渡，找钟楼前的守钟人"
		_:return "钟声已归，继续在河谷中旅行"

func change_area(zone:String,quick=false):
	if not surveys.has(zone) or (zone=="root" and not quick):return false
	last_zone=area
	town_room=""
	area=zone
	snow_room=-1
	snow_floor=0
	snow_y=3.6
	sailing=false
	heading=0.
	last_pier=""
	var dst=surveys[zone]
	var reverse=dst.get("transits",{}).get(zone+"_to_"+last_zone,{})
	if quick:
		foot=Vector2(dst.spawn[0],dst.spawn[1])
		facing=0
	elif not reverse.is_empty():
		foot=Vector2(reverse.landing[0],reverse.landing[1])
		facing=int(reverse.face)
	elif zone==ROAD and last_zone==TOWN:
		foot=Vector2(dst.spawn[0],dst.spawn[1])
		facing=2
	elif zone==TOWN and last_zone==ROAD:
		foot=Vector2(20.527,3.841)
		facing=1
	else:
		foot=Vector2(dst.spawn[0],dst.spawn[1])
		facing=0
	if zone=="hollow":hollow_y=6.45
	if zone==ROAD:
		passage_y=2.35 if quick or reverse.is_empty() else float(reverse.at[1])
	new_visit=not quick
	discoveries[area]=true
	if waypoint==area:
		waypoint=""
		notice="已经到达    ·    "+NAMES[area]
	elif waypoint!="" and itinerary(area,waypoint).is_empty():waypoint=""
	save_now()
	return true

func collect(id):
	if opened.has(id) or not SPOILS.has(id):return ""
	var item=SPOILS[id]
	opened[id]=true
	silver+=int(item[1])
	carried[item[0]]=true
	save_now()
	return item[0]+"    ·    银币  +"+str(item[1])

func begin_encounter(key,wave=[]):
	save_now()
	pending={"key":key,"wave":wave.duplicate(),"free":key=="practice","credited":false}
	notice=""
	main_active=false
	RenderingServer.global_shader_parameter_set("province",0)
	RenderingServer.global_shader_parameter_set("vessel",Vector4.ZERO)
	get_tree().change_scene_to_file("res://battle.tscn")

func victory():
	if pending.is_empty() or pending.free or pending.credited:return
	pending.credited=true
	var id=pending.key
	if not beaten.has(id):
		beaten[id]=true
		var reward=PRIZES.get(id,0)
		silver+=reward
		notice="战斗胜利    ·    银币  +"+str(reward)
		if id=="wolf":
			story=maxi(2,story)
			notice="狼群散去    ·    调查雁归门下的铃绳"
		elif id=="bear":
			notice="白熊已获救    ·    银币  +"+str(reward)
		elif id=="lantern":
			notice="河滩恢复了平静    ·    银币  +"+str(reward)
		rested=false
		carried.erase("温麦饼")
		carried.erase("秋苹果")
		save_now()

func return_from_battle():
	if not pending.is_empty() and not pending.free and not pending.credited:notice="暂时撤回    ·    可以再次发起挑战"
	pending={}
	new_visit=false
	Input.set_default_cursor_shape(Input.CURSOR_ARROW)
	get_tree().auto_accept_quit=true
	get_tree().change_scene_to_file("res://voyage.tscn")

func restart():
	town_room=""
	room_foot=Vector2.ZERO
	area=TOWN
	sailing=false;heading=0.;last_pier=""
	discoveries.clear()
	waypoint=""
	foot=DEFAULT_POS
	facing=0
	dusk=false
	story=0
	silver=32
	herbs=0
	rested=false
	seconds=0.
	for x in [opened,beaten,known,carried,pending]:x.clear()
	new_visit=true
	fresh=true
	notice=""
	save_now()

