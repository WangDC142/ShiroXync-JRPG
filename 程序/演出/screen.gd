extends Control
## Single 1600 × 900 design grid, canvas_items scales it for the game's window.
const INK=Color("11151e")
const BONE=Color("fff5df")
const BRASS=Color("f2cb84")
const COOL=Color("a1decf")
const MUTED=Color("c6c3be")
const DIM=Color("9d9fa5")
const FULL=Rect2(0,0,1600,900)
const MENU=["继续观看","对白回看","重新开始","跳过本场","退出演出"]
const Cabinet=preload("res://程序/演出/cabinet.gd")
var d
var body
var strong
var serif
var latin
var hits=[]
var capture_mode=false
var left
var low
var high
var plate
var velvet
var halo
var rack_ui=Cabinet.new()
var text_cache={}
var measure={}

func bind(director):
	d=director
	body=d.app.hud.font
	strong=d.app.hud.strong
	serif=d.app.hud.title
	latin=d.app.hud.numerals
	mouse_filter=Control.MOUSE_FILTER_IGNORE
	size=FULL.size
	texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
	left=gradient([0.,.22,.4,.56,.77,1.],[.985,.94,.8,.44,.04,.0],false,Color("101622"))
	low=gradient([0.,.14,.37,.65,1.],[.0,.045,.31,.81,.97],true,Color("0d0d16"))
	high=gradient([0.,.25,.66,1.],[.76,.51,.09,.0],true,Color("11111d"))
	plate=gradient([0.,.17,.61,.87,1.],[.06,.52,.45,.18,.0],false,Color("946b35"))
	velvet=gradient([0.,.57,1.],[.98,.93,.98],true,Color("141b26"))
	halo=GradientTexture2D.new()
	halo.fill=GradientTexture2D.FILL_RADIAL
	halo.width=320;halo.height=320
	halo.fill_from=Vector2(.5,.5);halo.fill_to=Vector2(1.,.5)
	var lamp_colors=Gradient.new()
	lamp_colors.offsets=PackedFloat32Array([0.,.12,.23,.42,.66,1.])
	lamp_colors.colors=PackedColorArray([Color("fffdf7fd"),Color("fff3ffe4"),Color("e2b7ff9e"),Color("ae85ff55"),Color("a17dff22"),Color("9581ff00")])
	halo.gradient=lamp_colors
	rack_ui.bind(self)
	queue_redraw()

func gradient(stops,opacity,vertical:bool,hue:Color):
	var ramp=Gradient.new()
	ramp.offsets=PackedFloat32Array(stops)
	var colors=PackedColorArray()
	for o in opacity:colors.append(Color(hue,o))
	ramp.colors=colors
	var tex=GradientTexture2D.new()
	tex.width=4 if vertical else 512
	tex.height=512 if vertical else 4
	tex.fill_from=Vector2.ZERO
	tex.fill_to=Vector2.DOWN if vertical else Vector2.RIGHT
	tex.gradient=ramp
	return tex

func hit(p):
	for i in range(hits.size()-1,-1,-1):
		if hits[i][0].has_point(p):return hits[i][1]
	return ""
func box(r,id):
	hits.append([r,id])
	return d.hovered==id
func txt(t,x,y,px=22,c=BONE,f=null,align=0):
	if f==null:f=body
	var at=Vector2(roundf(x),roundf(y))
	if align!=0:at.x-=roundf(w(t,px,f)*(.5 if align==1 else 1.))
	draw_string(f,at,t,HORIZONTAL_ALIGNMENT_LEFT,-1,px,c)
func w(t,px,f=null):
	if f==null:f=body
	var key=[f,px,t]
	if not measure.has(key):
		if measure.size()>2400:measure.clear()
		measure[key]=f.get_string_size(t,HORIZONTAL_ALIGNMENT_LEFT,-1,px).x
	return measure[key]
func wrap_lines(t:String,px:int,max_w:float,f=null):
	if f==null:f=body
	var key=[f,t,px,max_w]
	if text_cache.has(key):return text_cache[key]
	var lines=[]
	var s=""
	for ch in t:
		if ch=="\n":lines.append(s);s="";continue
		if s!="" and w(s+ch,px,f)>max_w and not ch in "，。！？；：、……」』）”":
			lines.append(s);s=""
		s+=ch
	if s!="":lines.append(s)
	if text_cache.size()>180:text_cache.clear()
	text_cache[key]=lines
	return lines
func diamond(p,r,c,inner=false):
	var edge=PackedVector2Array([p+Vector2.LEFT*r,p+Vector2.UP*r,p+Vector2.RIGHT*r,p+Vector2.DOWN*r,p+Vector2.LEFT*r])
	if inner:draw_polyline(edge,c,1.55,true)
	else:draw_colored_polygon(edge,c)
func rule(x1,x2,y,c):
	draw_line(Vector2(x1,y),Vector2(x2,y),c,1.,true)
func tag(id,t,x,y,breadth=110,px=19,active=false):
	var r=Rect2(x,y-32,breadth,48)
	var hot=box(r,id)
	if hot or active:
		draw_rect(r,Color(1,.88,.65,.14 if hot else .09))
		rule(x+8,x+breadth-8,y+14,Color(BRASS,.84))
	txt(t,x+breadth*.5,y,px,BRASS if hot or active else BONE,body,1)
func sprig(x,y,length):
	rule(x,x+length,y,Color(BRASS,.53))
	diamond(Vector2(x,y),4.5,BRASS)
	diamond(Vector2(x+length+7,y),3.5,BRASS,true)
func chapter_head(s,x,y):
	sprig(x+4,y-7,42)
	txt(s,x+74,y,19,BRASS,strong)
func _draw():
	hits.clear()
	if d==null or d.closed:return
	if d.mode=="rack":rack_ui.paint(d.rack);return
	draw_rect(FULL,INK)
	if not is_instance_valid(d.stage):return
	draw_texture_rect(d.view.get_texture(),FULL,false)
	if d.mode=="menu":
		_menu()
		return
	var st=d.stage
	if st.props.lamp_strength>.005 and st.props.pieces.lamp.visible and st.roll_left<=0.:
		var source=st.props.lamp_position+Vector3.UP*.32
		var p=st.point_at(source)
		var extent=st.point_at(source+st.lens.global_basis.y*.85).distance_to(p)
		var power=st.props.lamp_strength
		var radius=extent*(.46+.54*power)*(.97+.027*sin(st.clock*8.2))
		draw_texture_rect(halo,Rect2(p-Vector2.ONE*radius,Vector2.ONE*(2.*radius)),false,Color(1,1,1,power))
	if not d.clean and st.roll_left<=0.:_reactions(st)
	if st.shade>.0001:draw_rect(FULL,Color(.028,.024,.041,st.shade))
	if d.clean:return
	if d.mode=="play":_performance()
	if d.mode=="studio":d.studio.paint(self)
	if d.mode=="pause":_pause()
	if d.mode=="log":_log()

func _menu():
	draw_texture_rect(left,FULL,false)
	draw_texture_rect(low,Rect2(0,715,1600,185),false,Color(1,1,1,.68))
	chapter_head("风 铃 渡     /     演 出 排 练",107,118)
	txt("放学以后",104,209,63,BONE,serif)
	var keys=d.program.books.keys()
	var n=keys.size()
	var top=clampi(d.selected-2,0,maxi(0,n-3))
	for i in range(top,mini(n,top+3)):
		var book=d.program.books[keys[i]]
		var y=305+(i-top)*106
		var hot=box(Rect2(98,y-53,586,98),"item/"+str(i)) or d.selected==i
		if hot:
			draw_texture_rect(plate,Rect2(79,y-49,578,92),false)
			diamond(Vector2(107,y-6),7.,BRASS,true)
			diamond(Vector2(107,y-6),2.6,BRASS)
		txt("%02d"%(i+1),136,y,24,BRASS if hot else DIM,latin)
		txt(book.title,194,y,32 if book.title.length()<11 else 23,BRASS if hot else BONE,serif)
		if d.seen(keys[i]):txt("已看",530,y-3,16,COOL)
		txt(book.get("blurb","").left(25),195,y+35,18,BONE if hot else MUTED)
	rule(112,566,598,Color(BONE,.23))
	for j in 2:
		var y=653+j*61
		var hot=box(Rect2(95,y-40,451,53),"item/"+str(n+j)) or d.selected==n+j
		if hot:diamond(Vector2(108,y-8),6.,BRASS)
		txt(["动作排练","返回旅程"][j],136,y,25,BRASS if hot else BONE,strong)
		if j==0:txt("R",326,y-1,18,BRASS,latin)
	if d.program.books.has("lesson"):
		var hover=box(Rect2(91,786,324,51),"lesson")
		txt("Q     直接看课堂",113,819,19,BRASS if hover else MUTED)
	txt("↑ ↓   选场      确定   播放      Esc   返回",1501,820,19,BONE,body,2)
	tag("draft","Ctrl V    载入草稿",374,819,196,19)
	if d.note_left>0.:txt(d.note.left(74),112,866,18,COOL)
	elif d.warning!="":txt(d.warning.left(74),107,865,17,Color("ffa49e"))
func _reactions(st):
	for a in st.actors.values():
		if not a.visible or a.mood_left<=0. or st.lens.is_position_behind(a.global_position):continue
		var u=1.-a.mood_left/maxf(.01,a.mood_span)
		var p=st.point_at(a.global_position+st.lens.global_basis.y*(a.height+.13))
		p.y-=sin(PI*minf(1.,u*3.7))*22.
		if p.x<18 or p.x>1582 or p.y>858:continue
		p.y=clampf(p.y,106.,821.)
		var alpha=clampf(minf(u*12.,(1.-u)*5.),0.,1.)
		var r=33.+5.*sin(PI*minf(1.,u*3.7))
		draw_circle(p+Vector2(1,3),r+1.8,Color(.05,.032,.055,.43*alpha),true,-1,true)
		draw_circle(p,r,Color(INK,.87*alpha),true,-1,true)
		draw_arc(p,r-2.,0.,TAU,48,Color(BRASS,.92*alpha),2.,true)
		txt(a.mood,p.x,p.y+12,34,Color(BONE,alpha),strong,1)

func _performance():
	var track=d.runner
	var history=d.stage.roll_left>0.
	if not capture_mode:
		draw_texture_rect(high,Rect2(0,0,1600,144),false,Color(1,1,1,.8))
		if history:tag("intro","Q   跳到课堂",42,59,154)
		if not history and track.elapsed<4.4:
			txt(d.program.books[d.current].get("place",""),64,60,19,Color(BONE,.87))
		if d.showcase:tag("studio","D   分镜",919,59,108,18)
		tag("auto","A   自动" if d.automatic else "A   手动",1040,59,112,18,d.automatic)
		tag("rate","R   "+str(d.RATES[d.pace]).trim_suffix(".0")+"×",1160,59,101,18)
		tag("log","Tab   回看",1272,59,117,18)
		tag("pause","Esc   暂停",1397,59,138,18)
	if track.gate=="choice":
		_choices(track)
		return
	if track.gate=="line":
		_dialogue(track.speaker,track.words,int(track.revealed))
	elif track.caption_left>.0:
		var alpha=clampf(minf(track.caption_left*5.,(track.caption_duration-track.caption_left)*8.),.0,1.)
		if history:
			draw_texture_rect(low,Rect2(0,560,1600,340),false,Color(1,1,1,.83*alpha))
			txt(track.caption_text,802,793,32,Color(INK,.94*alpha),serif,1)
			txt(track.caption_text,800,791,32,Color(BONE,alpha),serif,1)
			sprig(770,826,54)
		else:_dialogue(track.caption_name,track.caption_text,track.caption_text.length(),false,alpha)

func _dialogue(speaker,words,count,continue_hint=true,alpha=1.):
	var points=30
	var lines=wrap_lines(words,points,1100.,body)
	if lines.size()==2 and lines[1].length()<9:
		var goal=ceili(words.length()*.5)
		for i in range(goal-6,goal+9):
			if i>=0 and words.substr(i,1) in ["，","。","？","！","…","、"]:
				goal=i+1
				break
		lines=[words.left(goal),words.substr(goal)]
	var pad=maxi(0,lines.size()-1)*45
	var y=771-pad
	var veil=Color(1,1,1,alpha)
	draw_texture_rect(low,Rect2(0,497-pad,1600,403+pad),false,veil)
	var col=COOL if "绘茉" in speaker else BRASS
	if speaker!="":
		txt(speaker,223,y-58,27,Color(col,alpha),strong)
		var x=246+w(speaker,27,strong)
		rule(x,x+66,y-68,Color(col,.58*alpha))
		diamond(Vector2(x+71,y-68),4.,Color(col,alpha))
	var left_count=count
	for line in lines:
		if left_count>0:
			var piece=line.left(left_count)
			txt(piece,224,y+2,points,Color(.03,.02,.04,.87*alpha))
			txt(piece,223,y,points,Color(BONE,alpha))
		left_count-=line.length()
		y+=45
	if continue_hint and not capture_mode and count>=words.length():
		var x=1372.
		var py=784.+sin(d.clock*3.7)*3.
		diamond(Vector2(x,py),8.,Color(BRASS,.86),true)
		diamond(Vector2(x,py),2.7,BRASS)
	if continue_hint and not d.automatic:txt("空格  继续",1361,852,17,Color(MUTED,.81),body,2)

func _choices(track):
	var start=789-(track.options.size()-1)*65
	draw_texture_rect(low,Rect2(0,start-315,1600,1215-start),false)
	txt(track.words,800,start-82,28,BONE,serif,1)
	for i in track.options.size():
		var t=track.options[i][0]
		var y=start+i*65
		var r=Rect2(442,y-40,716,55)
		var active=box(r,"item/"+str(i)) or d.selected==i
		draw_rect(r,Color("403526ed") if active else Color("101721ce"))
		if active:
			rule(r.position.x,r.end.x,r.position.y,Color(BRASS,.89))
			rule(r.position.x,r.end.x,r.end.y,Color(BRASS,.89))
			diamond(Vector2(463,y-12),4.5,BRASS)
		txt("%02d"%(i+1),490,y-3,19,BRASS if active else DIM,latin)
		txt(t,810,y-3,23,BRASS if active else BONE,strong,1)

func _pause():
	draw_rect(FULL,Color(.027,.03,.05,.43))
	draw_texture_rect(left,FULL,false)
	chapter_head("演 出 暂 停",147,172)
	txt(d.program.books[d.current].title,142,253,51,BONE,serif)
	txt(d.runner.last_mark,151,304,21,MUTED)
	for i in MENU.size():
		var y=404+i*68
		var label=MENU[i]
		if i==4:label="回到选场" if d.showcase else "放弃并返回旅程"
		var hot=box(Rect2(126,y-43,435,60),"item/"+str(i)) or d.selected==i
		if hot:
			draw_texture_rect(plate,Rect2(101,y-47,510,68),false)
			diamond(Vector2(153,y-10),6.5,BRASS)
		txt(label,185,y,27,BRASS if hot else BONE,strong if hot else body)
	var tip=["空格   推进对白      A   自动播放      H   隐藏界面","可查看到目前为止的对白与选择。","从本场开头重播。","直接结束本场，不代选答案。","退出本次排练。" if d.showcase else "不记下本次选择。"][d.selected]
	txt(tip,148,811,19,MUTED)

func _log():
	draw_rect(FULL,Color(.041,.052,.082,.941))
	chapter_head("对 白 回 看",171,117)
	txt(d.program.books[d.current].title,1425,117,27,BONE,serif,2)
	rule(170,1430,153,Color(BONE,.29))
	var log=d.runner.transcript
	var top=maxi(0,log.size()-6-d.log_offset)
	if log.is_empty():txt("还没有对白",800,460,27,MUTED,body,1)
	for i in range(top,mini(log.size(),top+6)):
		var item=log[i]
		var y=222+(i-top)*91
		var col=COOL if item[0] in ["选择","绘茉的信","绘茉的旧信"] else BRASS
		txt(item[0].left(10),181,y,21,col,strong)
		var font_px=23 if item[1].length()<=84 else 18
		var lines=wrap_lines(item[1],font_px,1006.)
		for j in mini(2,lines.size()):txt(lines[j],401,y+33*j,font_px,BONE)
		rule(171,1430,y+53,Color(BONE,.106))
	tag("older","↑  前文",161,807,122)
	tag("newer","↓  后文",292,807,122)
	txt("%d / %d"%[log.size()-d.log_offset,log.size()],800,808,23,MUTED,latin,1)
	tag("back","Esc   返回",1285,807,155)
