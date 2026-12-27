extends RefCounted
## Actions in the rehearsal room are the very same textures played on stage.
const Rig=preload("res://演出/动作/library.gd")
const Actor=preload("res://程序/演出/player.gd")
const ROLES=["rig","luna","teacher","pupil"]
const NAMES=["白模","露娜","老师","同门"]
const TIMES=[1.,.5,.25,1.5,2.]
const DIRS={"S":"正面","N":"背面","W":"左","E":"右","SE":"右前","SW":"左前","NE":"右后","NW":"左后"}
const ACTIONS={"sleep":"伏案小憩","seated":"坐姿","book":"翻课本","reach":"伸手","letter":"持信","bird":"捧纸雁","draw":"取杖","cast":"点灯","look_up":"仰望","hands":"俯身询问","chalk":"举起粉笔","throw":"抛出粉笔","fold":"抱臂","hand":"摊开手","wave":"挥手","laugh":"忍笑","carry":"抱书","turn":"转身","read":"读信"}
var tab=0
var row=0
var angle=1
var frame=0
var paused=false
var rate=0
var elapsed=0.
var page=0
var bank=[]
var groups=[]
var texture
var display={}
var row_keys=[26,0,0,0]
var rig_names={}
var compare=false
var partner
const ROWS=9

func setup():
	var rigs=[]
	for a in Rig.CLIPS:
		var label=a[1] if a[7]!="staff" else "持杖 · "+a[1]
		rig_names[a[0]]=a[1]
		rigs.append({"id":a[0],"title":label,"path":a[2],"frames":a[3],"ms":a[4],"dirs":a[5],"mode":a[6],"revision":a[7]})
	groups.append(rigs)
	for who in ["luna","teacher","pupil"]:
		var list=[]
		for id in Actor.CLIPS[who]:
			var clip=Actor.CLIPS[who][id]
			list.append({"id":id,"title":ACTIONS.get(id,rig_names.get(id,id)),"atlas":clip[0],"order":clip[1],"frames":clip[1].size(),"ms":roundi(clip[2]*1000),"dirs":["E","W"],"mode":clip[3],"revision":who})
		groups.append(list)
	set_tab(0)

func set_tab(t):
	tab=posmod(t,groups.size())
	bank=groups[tab]
	select(row_keys[tab])

func select(index):
	var d=direction() if not display.is_empty() else "E"
	row=posmod(index,bank.size())
	row_keys[tab]=row
	page=floori(float(row)/ROWS)
	display=bank[row]
	texture=load(display.path) if tab==0 else Actor.ATLAS[display.atlas]
	frame=0
	elapsed=0.
	angle=maxi(0,display.dirs.find(d))
	compare=tab==0 and display.id=="run" and display.revision!="staff" and direction() in ["E","W"]
	partner=Actor.ATLAS["run"] if compare else null

func direction():return display.dirs[angle]
func move(amount):select(row+amount)
func turn(amount):
	set_angle(posmod(angle+amount,display.dirs.size()))
func set_angle(i):
	angle=i
	compare=tab==0 and display.id=="run" and display.revision!="staff" and direction() in ["E","W"]
	partner=Actor.ATLAS["run"] if compare else null

func tick(dt):
	if paused:return
	elapsed+=1000.*dt*TIMES[rate]
	var hold=0. if display.mode=="loop" or display.frames==1 else 410.
	var period=display.ms*display.frames+hold
	elapsed=fposmod(elapsed,period)
	frame=mini(display.frames-1,floori(elapsed/display.ms))

func step(i):
	paused=true
	frame=posmod(i,display.frames)
	elapsed=float(frame*display.ms)
func source(i):
	if tab==0:return Rect2(128*i,128*angle,128,128)
	var n=display.order[i]
	var cols=8 if display.atlas=="run" else 4
	return Rect2(n%cols*128,floori(float(n)/cols)*128,128,128)

func tap(code):
	var a=code.get_slice("/",0)
	var v=int(code.get_slice("/",1))
	match a:
		"tab":set_tab(v)
		"clip":select(v)
		"dir":set_angle(v)
		"frame":step(v)
		"prev":step(frame-1)
		"next":step(frame+1)
		"play":paused=not paused
		"speed":rate=(rate+1)%TIMES.size()
		"page":select(posmod(page+v,ceili(float(bank.size())/ROWS))*ROWS)

func key(code):
	match code:
		KEY_UP,KEY_W:move(-1)
		KEY_DOWN,KEY_S:move(1)
		KEY_LEFT,KEY_A:turn(-1)
		KEY_RIGHT,KEY_D:turn(1)
		KEY_Q,KEY_COMMA:step(frame-1)
		KEY_R,KEY_PERIOD:step(frame+1)
		KEY_TAB:set_tab(tab+1)
		KEY_T:tap("speed/0")
		KEY_SPACE,KEY_ENTER,KEY_E:paused=not paused
		KEY_PAGEUP:tap("page/-1")
		KEY_PAGEDOWN:tap("page/1")
		KEY_1,KEY_2,KEY_3,KEY_4:set_tab(code-KEY_1)
