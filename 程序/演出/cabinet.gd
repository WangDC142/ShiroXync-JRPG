extends RefCounted
## Canvas painting helpers shared with the main dialogue overlay.
var s
var r
var gold
var ivory
var grey
var aqua
func bind(screen):
	s=screen
	gold=s.BRASS
	ivory=s.BONE
	grey=s.MUTED
	aqua=s.COOL

func _tile(tex,region,center_x,center_y,side,flip=false):
	var dst=Rect2(center_x-side*.5,center_y-side*.5,side,side)
	if flip:dst.size.x=-side
	s.draw_texture_rect_region(tex,dst,region)

func paint(data):
	r=data
	s.draw_rect(s.FULL,Color("141924"))
	s.draw_texture_rect(s.velvet,s.FULL,false)
	s.chapter_head("风 铃 渡    /    动 作 排 练",80,80)
	s.tag("back","Esc   选场",1379,83,149)
	for i in 4:s.tag("tab/"+str(i),r.NAMES[i],513+i*152,84,128,22,r.tab==i)
	s.rule(76,1524,120,Color(gold,.36))
	s.draw_line(Vector2(456,151),Vector2(456,806),Color(gold,.21))
	s.txt("%02d  /  %02d"%[r.row+1,r.bank.size()],93,184,23,gold,s.latin)
	s.tag("page/-1","上一页",213,184,100,17)
	s.tag("page/1","下一页",319,184,100,17)
	var start=r.page*r.ROWS
	for i in range(start,mini(start+r.ROWS,r.bank.size())):
		var y=246+(i-start)*62
		var hot=s.box(Rect2(76,y-38,351,52),"clip/"+str(i)) or r.row==i
		if hot:
			s.draw_texture_rect(s.plate,Rect2(56,y-43,394,60),false)
			s.diamond(Vector2(89,y-9),5.,gold)
		s.txt("%02d"%(i+1),107,y-1,18,gold if hot else s.DIM,s.latin)
		s.txt(r.bank[i].title,158,y,21,gold if hot else ivory,s.strong if hot else s.body)
	s.txt(r.display.title,517,193,36,ivory,s.serif)
	var tag={"v4":"露娜骨架  V4","v3":"露娜骨架  V3","staff":"持杖骨架  V3","luna":"露娜","teacher":"老师","pupil":"同门"}[r.display.revision]
	s.txt(tag+"    /    "+r.display.id,520,231,18,grey)
	for j in r.display.dirs.size():
		var x=1510-(r.display.dirs.size()-j)*90
		s.tag("dir/"+str(j),r.DIRS[r.display.dirs[j]],x,192,82,19,j==r.angle)
	var mid=1009.
	var rt=r.tab!=0 and r.direction()=="W"
	var slot=mid-189. if r.compare else mid
	var veil=Color(.73,.79,.91,.049)
	for i in range(-12,13):
		var x=mid+i*35.
		s.draw_line(Vector2(x,262),Vector2(x,583),veil)
	for i in 10:s.rule(582,1436,263+i*35,veil)
	s.rule(582,1436,555,Color(gold,.28))
	_tile(r.texture,r.source(r.frame),slot,415,384,rt)
	if r.compare:
		_tile(r.partner,Rect2(128*r.frame,0,128,128),mid+189,415,384,r.direction()=="W")
		s.txt("交叉配色白模",slot,592,18,grey,s.body,1)
		s.txt("露娜  ·  无杖",mid+189,592,18,grey,s.body,1)
	elif r.tab==0:
		s.txt("左手  /  右腿",mid-103,606,17,aqua,s.body,1)
		s.txt("右手  /  左腿",mid+103,606,17,Color("ffae76"),s.body,1)
	else:
		s.txt("角色关键帧    ·    左右镜像预览",mid,606,17,grey,s.body,1)
	var first=mid-((r.display.frames-1)*104.)*.5
	for k in r.display.frames:
		var cx=first+k*104.
		var area=Rect2(cx-46,629,92,96)
		var hot=s.box(area,"frame/"+str(k)) or k==r.frame
		s.draw_rect(area,Color(1,.91,.68,.113) if hot else Color(.62,.67,.84,.064))
		_tile(r.texture,r.source(k),cx,676,96,rt)
		if hot:s.rule(cx-46,cx+46,725,gold)
	s.tag("prev","上一帧",525,787,108,19)
	s.tag("play","播放" if r.paused else "暂停",640,787,101,19,true)
	s.tag("next","下一帧",748,787,110,19)
	s.tag("speed",str(r.TIMES[r.rate]).trim_suffix(".0")+"×",882,787,93,19)
	var state={"once":"单次","loop":"循环","hold":"末帧停留"}[r.display.mode]
	s.txt("%s    ·    %d ms    ·    %02d / %02d"%[state,r.display.ms,r.frame+1,r.display.frames],1491,787,20,grey,s.body,2)
	s.rule(76,1524,821,Color(gold,.233))
	s.txt("↑ ↓   动作         ← →   方向         Tab   角色         空格   播放 / 暂停         Q  R   逐帧         T   变速",800,866,18,grey,s.body,1)
