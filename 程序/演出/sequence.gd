extends RefCounted
## Discrete story interpreter. One local clock, no delayed callbacks on world nodes.
## Every non-blocking command is emitted in order. wait, line and choice form barriers.
signal command(cue: Array)
signal advanced(delta: float)
signal ended(reason: String, result: Dictionary)

const MAX_OPS = 2048
const ARITY = {
	"wait":2, "caption":4, "line":3, "choice":3, "label":2, "goto":2, "if":4, "set":3, "end":1,
	"pose":3, "orient":3, "face":3, "at":4, "move":6, "show":3, "emotion":4, "shot":3, "focus":5,
	"shake":3, "fade":3, "sfx":2, "volume":3, "history":3, "effect":3, "prop":3, "mark":2,
	"wait_pose":2, "wait_move":2, "join":1, "breathe":3, "speed":3, "light":3
}
const ACTOR_OPS = ["pose","orient","face","at","move","show","emotion","focus","wait_pose","wait_move","breathe","speed"]
var book: Dictionary
var labels: Dictionary = {}
var flags: Dictionary = {}
var index := 0
var gate := ""
var remaining := 0.0
var elapsed := 0.0
var revealed := 0.0
var hold := 0.0
var letters_per_second := 28.0
var automatic := true
var speaker := ""
var words := ""
var options: Array = []
var transcript: Array = []
var last_mark := ""
var caption_name := ""
var caption_text := ""
var caption_left := 0.
var caption_duration := 0.
var _tail: Dictionary = {}
var _hops := 0
var _finished := false
var fault := ""
var decisions:Dictionary={}

static func numeric(v) -> bool:
	return (v is int or v is float) and is_finite(v) and absf(v)<100000.0

static func check(data: Dictionary, actor_bank, effects, sounds) -> String:
	for key in ["id","title","set","cast","cues","ending"]:
		if not data.has(key):return "缺少字段 "+key
	if not data.id is String or data.id.is_empty() or not data.title is String:return "无效场次"
	if data.get("place","") is String and data.get("place","").length()>42:return "地点名不得超过 42 字"
	if data.id.length()>60 or data.title.length()>18 or data.title.strip_edges().is_empty():return "场次名需要 1 至 18 字"
	if data.set not in ["school","home","loft"]:return "场景未注册"
	if not data.cast is Dictionary or not data.cues is Array or not data.ending is Dictionary:return "分镜格式错误"
	if data.cast.is_empty() or data.cast.size()>16:return "演员数量应在 1 至 16 之间"
	if not data.get("sockets",{}) is Dictionary or not data.get("props",[]) is Array or not data.get("hide",[]) is Array:return "道具配置有误"
	for key in data.get("sockets",{}):
		var point=data.sockets[key]
		if key not in ["lamp","letter","bird","nest","chalk_start","chalk_end"] or not point is Array or point.size()!=3:return "道具位置有误 "+str(key)
		for v in point:
			if not numeric(v) or absf(v)>128.:return "道具坐标无效 "+str(key)
	for key in data.get("props",[]):
		if key not in ["stand","bird","lamp","glow","letter","book","quills","chalk_mark","chalk"]:return "道具未注册 "+str(key)
		if key in ["book","quills"] and data.set!="school":return "书页和羽毛笔只在学舍中使用"
	if data.get("hide",[]).size()>64 or data.get("props",[]).size()>32:return "道具数量过多"
	for id in data.get("hide",[]):
		if not id is String or id.is_empty() or id!=id.validate_node_name() or id in [".",".."]:return "只能隐藏本场的道具"
	if data.cues.size()>MAX_OPS or data.cues.is_empty():return "分镜长度超出范围"
	for who in data.cast:
		if not who is String or who.is_empty() or who.length()>40 or who in [".",".."] or who!=who.validate_node_name():return "演员名无效"
		var row=data.cast[who]
		if not row is Array or row.size()!=5 or not row[0] is String or not row[4] is String or not actor_bank.has(row[0]):return "演员未注册 "+str(who)
		if not numeric(row[1]) or not numeric(row[2]) or absf(row[1])>128. or absf(row[2])>128. or (not numeric(row[3]) or absf(row[3])!=1.) or not actor_bank[row[0]].has(row[4]):return "初始姿势错误 "+str(who)
	var defined: Dictionary = {}
	var targets: Array = []
	var marked:Dictionary={}
	for n in data.cues.size():
		var c=data.cues[n]
		var err="第 %d 条指令  "%(n+1)
		if not c is Array or c.is_empty() or not c[0] is String or ARITY.get(c[0],-1)!=c.size():return err+"指令或参数个数不正确"
		var op=c[0]
		if op in ACTOR_OPS and (not c[1] is String or not data.cast.has(c[1])):return err+"没有演员 "+str(c[1])
		match op:
			"label":
				if not c[1] is String or c[1].is_empty() or defined.has(c[1]):return err+"重复或无效标签"
				defined[c[1]]=n
			"goto":targets.append(c[1])
			"if":
				if not c[1] is String or c[1].is_empty():return err+"条件变量名无效"
				targets.append(c[3])
			"choice":
				if not c[1] is String or c[1].length()>38 or not c[2] is Array or c[2].size()<2 or c[2].size()>4:return err+"选项应为 2 至 4 项"
				for opt in c[2]:
					if not opt is Array or opt.size()!=2 or not opt[0] is String or opt[0].is_empty() or opt[0].length()>24:return err+"选项需要 1 至 24 字和目标标签"
					targets.append(opt[1])
			"line","caption":
				if not c[1] is String or not c[2] is String or c[2].is_empty():return err+"台词为空"
				if c[1].length()>24 or c[2].length()>110:return err+"单句过长，请拆分台词"
			"mark","set":
				if not c[1] is String or c[1].is_empty() or c[1].length()>64:return err+"标记名无效"
				if op=="mark":
					if marked.has(c[1]) or c[1].length()>24:return err+"分镜名重复或过长"
					marked[c[1]]=true
			"emotion":
				if not c[2] is String or c[2].length()>6:return err+"表情符号过长"
			"pose":
				if not actor_bank[data.cast[c[1]][0]].has(c[2]):return err+"角色不支持动作 "+str(c[2])
			"move","at":
				if not numeric(c[2]) or not numeric(c[3]) or absf(c[2])>128. or absf(c[3])>128.:return err+"目标坐标不正确"
				if op=="move":
					if not numeric(c[4]) or c[4]<=0 or c[4]>300 or not actor_bank[data.cast[c[1]][0]].has(c[5]):return err+"移动时长或动作错误"
			"orient":
				if c[2] not in ["E","W","S","N","NE","NW","SE","SW"]:return err+"方向无效"
				if data.cast[c[1]][0] not in ["rig","staff"] and c[2] not in ["E","W"]:return err+"该角色仅提供左右演出"
			"face":
				if (not numeric(c[2]) or absf(c[2])!=1.) and not data.cast.has(c[2]):return err+"朝向对象不存在"
			"shot":
				if not c[1] is Array or c[1].size()!=6:return err+"镜头需要目标点、距离、俯角和偏航"
				for x in c[1]:
					if not numeric(x):return err+"镜头数值无效"
				if c[1][3]<=0.1 or absf(c[1][4])>86.0:return err+"镜头范围错误"
			"focus":
				if not numeric(c[2]) or not numeric(c[3]) or c[2]<1.:return err+"对焦参数错误"
			"effect","prop":
				if c[1] not in effects:return err+"没有道具或效果 "+str(c[1])
				if op=="effect" and c[1] not in ["chalk","dust","flight","ignite","extinguish"]:return err+"不是动态效果"
				if op=="prop" and (c[1] in ["dust","flight","ignite","extinguish"] or not c[2] is bool):return err+"道具显隐有误"
				if c[1] in ["book","quills"] and data.set!="school":return err+"羽毛笔只在学舍中使用"
			"sfx":
				if c[1] not in sounds:return err+"音效未注册 "+str(c[1])
			"fade","volume","light","shake","history":
				if not numeric(c[1]):return err+"参数必须为数字"
				if c[1]<0 or (op in ["fade","volume","shake"] and c[1]>1) or (op=="light" and c[1]>4):return err+"强度超出范围"
			"speed","breathe":
				if not numeric(c[2]) or c[2]<0 or c[2]>5 or (op=="speed" and c[2]<.05):return err+"速度范围 0.05 到 5，呼吸范围 0 到 5"
			"show":
				if not c[2] is bool:return err+"显示状态必须为布尔值"
		if op in ["wait","caption","shot","focus","emotion","shake","fade","volume","history","effect","light"] and (not numeric(c[-1]) or c[-1]<0 or c[-1]>300):return err+"时长超出范围"
		if op=="history" and c[1]+c[2]>24.001:return err+"历史画卷总长 24 秒"
	for label in targets:
		if not label is String or not defined.has(label):return "目标标签不存在 "+str(label)
	if data.cues[-1]!=["end"]:return "剧本最后一条应为 end"
	return ""

func start(data: Dictionary, initial: Dictionary = {}):
	book=data
	flags=initial.duplicate(true)
	index=0
	_hops=0
	_finished=false
	elapsed=0.
	labels.clear()
	fault=""
	transcript.clear()
	decisions.clear()
	_tail.clear()
	last_mark=""
	caption_left=0.
	caption_text=""
	caption_name=""
	gate=""
	_reset_line()
	for i in book.cues.size():
		if book.cues[i][0]=="label":labels[book.cues[i][1]]=i+1
	_pump()

func _reset_line():
	speaker=""
	words=""
	options=[]
	revealed=0.
	hold=0.
	remaining=0.

func _pump():
	# Bound accidental loops even if the entire loop consists of zero-time commands.
	var count=0
	while not _finished and gate=="":
		count+=1
		_hops+=1
		if index>=book.cues.size() or count>MAX_OPS or _hops>MAX_OPS*8:
			fault="分镜越界或跳转形成死循环"
			close("error")
			return
		var c: Array=book.cues[index]
		index+=1
		match c[0]:
			"wait":
				if c[1]>0:remaining=float(c[1]);gate="wait"
			"caption":
				caption_name=c[1];caption_text=c[2];caption_left=c[3];caption_duration=c[3]
				transcript.append([caption_name,caption_text])
				timed("caption",c[3])
			"line":
				caption_left=0.
				speaker=c[1];words=c[2];revealed=0.;hold=0.;gate="line"
				transcript.append([speaker,words])
			"choice":
				speaker="";words=c[1];revealed=words.length();options=c[2];gate="choice"
			"label":pass
			"mark":last_mark=c[1]
			"goto":index=labels[c[1]]
			"set":flags[c[1]]=c[2]
			"if":
				if flags.get(c[1])==c[2]:index=labels[c[3]]
			"end":close("complete")
			"wait_pose","wait_move","join":
				var until=elapsed
				if c[0]=="join":
					for v in _tail.values():until=maxf(until,v)
				else:until=_tail.get(c[0].trim_prefix("wait_")+":"+str(c[1]),elapsed)
				if until>elapsed+.00001:remaining=until-elapsed;gate="wait"
			_:command.emit(c)

func timed(track:String, seconds:float):
	_tail[track]=elapsed+maxf(0.,seconds)

func tick(dt:float):
	if _finished or dt<=0.:return
	# A long frame can cross multiple wait boundaries. Advance the stage exactly
	# to each cue before issuing the next, never moving a later actor too early.
	var left=dt
	while left>.000001 and not _finished:
		if gate=="wait":
			var part=minf(remaining,left)
			remaining-=part
			elapsed+=part
			caption_left=maxf(0.,caption_left-part)
			advanced.emit(part)
			left-=part
			if remaining<.000001:gate="";_pump()
		else:
			elapsed+=left
			caption_left=maxf(0.,caption_left-left)
			advanced.emit(left)
			if gate=="line":
				var needed=maxf(0.,words.length()-revealed)/letters_per_second
				revealed=minf(words.length(),revealed+left*letters_per_second)
				hold+=maxf(0.,left-needed)
				if automatic and hold>=clampf(.94+words.length()*.061,1.36,4.6):next_line()
			left=0.

func next_line():
	if gate!="line" or _finished:return
	if revealed<words.length():revealed=words.length();hold=0.;return
	_reset_line()
	gate=""
	_pump()

func choose(which:int):
	if gate!="choice" or _finished or which<0 or which>=options.size():return false
	var opt=options[which]
	decisions[index-1]=which
	index=labels[opt[1]]
	transcript.append(["选择",opt[0]])
	_reset_line()
	gate=""
	_pump()
	return true

func close(reason:String):
	if _finished:return
	_finished=true
	gate="done"
	var result={}
	if reason in ["complete","skip"]:
		result=book.ending.duplicate(true)
		if reason=="complete":result.merge(flags,true)
	ended.emit(reason,result)
