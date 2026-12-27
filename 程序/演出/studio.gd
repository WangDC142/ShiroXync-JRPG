extends RefCounted
## Rehearsal-only transport. Reconstruct a beat by replaying the exact cue path
## without sound, never by teleporting the overworld or guessing a room state.
var d
var marks=[]
var choices={}
var focus_idx=0
var base=[]
var audition=false
var status=""
var status_left=.0
var first=0
var display_names={"luna":"露娜","teacher":"老师","pupil":"同门","rig":"白模","staff":"持杖白模"}
const VISIBLE_MARKS=9
func setup(director):d=director
func reset():
	marks=[]
	choices={}
	base=[]
	status=""
	status_left=.0
	focus_idx=0
	first=0
	audition=false
func notice(value):
	status=value
	status_left=3.4

func open():
	if not d.showcase or d.mode!="play" or d.reason!="":return
	marks.clear()
	for c in d.runner.book.cues:
		if c[0]=="mark":marks.append(c[1])
	choices.merge(d.runner.decisions,true)
	d.stage.pause_audio(true)
	d._change("studio")
	lock_camera()
	refresh()

func lock_camera():
	base=d.stage._shot.duplicate()
	audition=false
func refresh():
	first=clampi(marks.find(d.runner.last_mark)-4,0,maxi(0,marks.size()-VISIBLE_MARKS))
func resume():
	if d.reason!="":d._settle();return
	if audition:
		d.stage._shot=base.duplicate()
		d.stage._position_camera()
	d.runner.automatic=d.automatic
	d._was_choice=false
	d.resume()
func tick(dt):
	status_left=maxf(.0,status_left-dt)
	if d.reason!="":d._settle()

func new_take(data):
	d.reason=""
	d.result={}
	d._make_stage(data,d.Sequence.new())
	d.stage.muted=true
	d.stage.pause_audio(true)
	d.runner.automatic=false
	d.runner.ended.connect(d._on_ended)
	d.runner.start(data)

func seek(which:int):
	if marks.is_empty() or not is_instance_valid(d.stage):return
	var target=marks[posmod(which,marks.size())]
	var source=d.runner.book
	choices.merge(d.runner.decisions,true)
	new_take(source)
	var r=d.runner
	var made_choice=false
	for i in 3072:
		if r.last_mark==target or r.gate=="done":break
		match r.gate:
			"line":
				r.tick(r.words.length()/r.letters_per_second+clampf(.94+r.words.length()*.061,1.36,4.6)+.00001)
				r.next_line()
			"wait":r.tick(maxf(.00001,r.remaining))
			"choice":
				if not choices.has(r.index-1):made_choice=true
				r.choose(choices.get(r.index-1,0))
			_:break
	if r.gate=="done" or r.last_mark!=target:
		d.reason=""
		new_take(source)
		notice("这条分支没有经过该分镜，已回到场首。")
	elif made_choice:notice("跨过未选分支时，暂以第一项排练。")
	else:notice("已定位到「"+target+"」")
	d.stage.muted=false
	d.runner.automatic=d.automatic
	d.stage.step(0.)
	d._duck(d.stage.gain)
	d.sheet.hits.clear()
	lock_camera()
	refresh()

func jump(offset):
	if not marks.is_empty():seek(marks.find(d.runner.last_mark)+offset)

func nudge(seconds):
	var r=d.runner
	if r.gate=="done":return
	if audition:
		d.stage._shot=base.duplicate()
		d.stage._position_camera()
	d.stage.muted=true
	var was=r.automatic
	r.automatic=false
	r.tick(seconds)
	r.automatic=was
	d.stage.muted=false
	# Never leave camera audition edits on the original animated track.
	lock_camera()
	refresh()
	if r.gate=="choice":notice("按数字键选择，本次排练不写入存档。")

func proceed():
	if audition:reset_view()
	var r=d.runner
	match r.gate:
		"line":r.next_line()
		"wait":nudge(maxf(.00002,r.remaining))
		"choice":notice("按数字键选择分支。")
	lock_camera()
	refresh()

func adjust(i,amount):
	if d.stage.roll_left>0.:notice("画卷使用固定构图，请切到课堂分镜。");return
	var v=d.stage._shot
	var lo=[-14.,-1.,-14.,1.25,-27.,-175.]
	var hi=[14.,7.,14.,30.,78.,175.]
	v[i]=clampf(v[i]+amount,lo[i],hi[i])
	d.stage._position_camera()
	audition=true
func reset_view():
	d.stage._shot=base.duplicate()
	d.stage._position_camera()
	audition=false
func actor_next():
	if d.stage.roll_left>0.:return
	var actors=d.stage.actors.values()
	for i in actors.size():
		var a=actors[focus_idx%actors.size()]
		focus_idx=(focus_idx+1)%actors.size()
		if a.visible:
			var v=d.stage._shot
			v[0]=a.position.x;v[1]=a.height*.57;v[2]=a.position.z;v[3]=5.95
			d.stage._position_camera()
			audition=true
			notice("对焦  "+display_names.get(a.role,str(a.name)))
			return
func line():
	var values=[]
	for v in d.stage._shot:values.append(snappedf(v,.001))
	return JSON.stringify(["shot",values,0.], "",false)
func copy():
	if d.stage.roll_left>0.:notice("画卷使用固定构图。");return
	DisplayServer.clipboard_set(line())
	notice("已复制镜头指令，可粘入场次的 cues 列表。")

func tap(id):
	var op=id.get_slice("/",0)
	match op:
		"mark":seek(int(id.get_slice("/",1)))
		"prior":jump(-1)
		"later":jump(1)
		"reset":reset_view()
		"leave":resume()
		"step":nudge(1./30.)
		"next":proceed()
		"actor":actor_next()
		"copy":copy()
		"more":nudge(.25)
		"answer":answer(int(id.get_slice("/",1)))
func answer(i):
	if audition:reset_view()
	if d.runner.gate=="choice" and d.runner.choose(i):
		choices.merge(d.runner.decisions,true)
		lock_camera()
		refresh()
func key(code):
	match code:
		KEY_D:
			adjust(0,.12)
		KEY_A:adjust(0,-.12)
		KEY_W:adjust(1,.09)
		KEY_S:adjust(1,-.09)
		KEY_Q:adjust(2,-.16)
		KEY_E:adjust(2,.16)
		KEY_LEFT:adjust(5,-3.)
		KEY_RIGHT:adjust(5,3.)
		KEY_UP:adjust(4,2.)
		KEY_DOWN:adjust(4,-2.)
		KEY_MINUS,KEY_KP_SUBTRACT:adjust(3,.36)
		KEY_EQUAL,KEY_KP_ADD:adjust(3,-.36)
		KEY_R:reset_view()
		KEY_C:copy()
		KEY_TAB:actor_next()
		KEY_PAGEUP,KEY_BRACKETLEFT:jump(-1)
		KEY_PAGEDOWN,KEY_BRACKETRIGHT:jump(1)
		KEY_PERIOD:nudge(1./30.)
		KEY_F:nudge(.25)
		KEY_N,KEY_ENTER:proceed()
		KEY_ESCAPE,KEY_SPACE,KEY_F9:resume()
		KEY_1,KEY_2,KEY_3,KEY_4:answer(code-KEY_1)

func paint(s):
	var track=d.runner
	var st=d.stage
	s.draw_rect(Rect2(0,0,1600,105),Color("0f1722f2"))
	s.draw_texture_rect(s.low,Rect2(0,552,1600,348),false)
	s.draw_rect(Rect2(0,731,1600,169),Color("111824f5"))
	s.chapter_head("分 镜 排 练",58,47)
	s.txt("第 %d 条    /    %.2f 秒"%[track.index,track.elapsed],60,83,17,s.MUTED)
	s.txt(d.program.books[d.current].title+"     ·     "+track.last_mark,315,46,25,s.BONE,s.serif)
	var cast=[]
	for a in st.actors.values():
		if a.visible:cast.append(display_names.get(a.role,str(a.name))+"  "+a.clip)
	s.txt("      ".join(cast),315,82,17,s.COOL)
	s.tag("actor","Tab  对焦",974,63,134)
	s.tag("reset","R  还原",1113,63,114)
	s.tag("copy","C  复制镜头",1233,63,148)
	s.tag("leave","空格  继续",1390,63,151,19,true)
	for x in [533,1067]:s.draw_line(Vector2(x,105),Vector2(x,643),Color(s.BONE,.105))
	for y in [300,600]:s.rule(0,1600,y,Color(s.BONE,.105))
	var v=st._shot
	if st.roll_left>0.:
		s.txt("历史画卷     %.2f / 24.00 秒"%st.roll_time,67,654,19,s.BRASS)
	else:
		s.txt("目标  %.2f    %.2f    %.2f       距离  %.2f       俯角  %.1f°       偏航  %.1f°"%v,66,653,19,s.BRASS if audition else s.BONE)
	if track.gate=="choice":
		for i in track.options.size():
			var x=800.-track.options.size()*166.+i*332.
			s.draw_rect(Rect2(x,541,323,54),Color("151824ed"))
			s.tag("answer/"+str(i),str(i+1)+"  "+track.options[i][0].left(14),x,577,323,18)
	if status_left>0.:s.txt(status,66,705,20,s.COOL,s.strong)
	elif track.gate=="line":s.txt(track.speaker+"　"+track.words.left(44),66,705,20,s.BONE)
	elif track.caption_left>0.:s.txt(track.caption_name+"　"+track.caption_text.left(44),66,705,20,s.BONE)
	elif track.gate=="choice":s.txt("按数字键选择分支，或点按上方选项。",66,705,19,s.COOL)
	else:s.txt("等待    %.2f 秒"%track.remaining,66,705,19,s.MUTED)
	s.tag("step",".   逐帧",1045,697,115,18)
	s.tag("more","F  +0.25 秒",1178,697,142,18)
	s.tag("next","N   下一条",1339,697,159,18)
	s.tag("prior","‹",40,790,66,31)
	s.tag("later","›",1495,790,66,31)
	var span=1368./maxi(1,mini(VISIBLE_MARKS,marks.size()))
	for i in range(first,mini(first+VISIBLE_MARKS,marks.size())):
		var x=116.+(i-first)*span
		s.tag("mark/"+str(i),marks[i].left(7),x,788,span-6.,18,marks[i]==track.last_mark)
	if marks.is_empty():s.txt("在剧本中加入 mark 即可定位分镜。",800,787,19,s.MUTED,s.body,1)
	s.rule(68,1532,822,Color(s.BRASS,.28))
	s.txt("WASD  平移      Q E  前后      方向键  旋转      滚轮  推拉      [  ]  切镜      试调仅供预览，继续时恢复原机位",800,868,18,s.MUTED,s.body,1)
