extends "res://程序/世界/travel_ui.gd"
## Uses the actual travel picker without adding the visit to Journey.surveys.
var previous_hud=true
var dragging=false
const SLIDER_LEFT=344.
const SLIDER_WIDTH=172.
func drag_pitch(x):
	Journey.pitch_step=roundi(clampf((x-SLIDER_LEFT)/SLIDER_WIDTH,0.,1.)*20.)
	app.pitch=app.walk_pitch()
	app.refresh(0.,true)
	queue_redraw()
func open_menu():
	dragging=false
	previous_hud=app.hud.visible
	app.hud.visible=false
	app.state="visit"
	app.selection=0
	visible=true
	queue_redraw()
func close_menu():
	dragging=false
	app.state="walk"
	app.hud.visible=previous_hud
	visible=false
func _draw():
	buttons.clear()
	if not visible or app==null:return
	if app.state=="warp":
		_warp()
		return
	draw_rect(Rect2(0,0,1600,900),Color("080d1c74"))
	_frame(Rect2(60,94,515,710),.975)
	Moon.sky(self,Rect2(68,101,499,138))
	_heading("双溪镇",106,181)
	_text("独立游览    ·    不改变当前旅程位置",109,222,18,PALE)
	_rule(105,249,530,249,Moon.LINE)
	var labels=["继续游览","行走镜头俯角","景深","水面倒影","快捷传送","返回原地"]
	var values=["","",HOUR[maxi(0,[0.,.64,1.,1.22].find(Journey.lens))],"关闭" if Journey.lite else "开启","选择地点",Journey.NAMES[Journey.area]]
	for i in labels.size():
		_row(Rect2(90,272+i*64,454,54),labels[i],i,22,values[i])
	var tone=GOLD if app.selection==1 else SEA
	var x=SLIDER_LEFT+SLIDER_WIDTH*Journey.pitch_step/20.
	_text("‹",SLIDER_LEFT,367,28,DIM if Journey.pitch_step==0 else tone,font,1)
	_text("%.1f°" % app.walk_pitch(),430,367,20,PAPER,strong,1)
	_text("›",SLIDER_LEFT+SLIDER_WIDTH,367,28,DIM if Journey.pitch_step==20 else tone,font,1)
	_rule(SLIDER_LEFT,381,SLIDER_LEFT+SLIDER_WIDTH,381,Color("46526b"),3.)
	if Journey.pitch_step>0:_rule(SLIDER_LEFT,381,x,381,tone,3.)
	draw_circle(Vector2(x,381),5.,tone,true,-1.,true)
	_rule(105,672,530,672,Moon.LINE)
	_text("左右或拖动调整俯角，确认恢复默认角度" if app.selection==1 else "滚轮缩放    ·    0 复位    ·    T 切换昼夜",107,712,17,PALE)
	_controls(107,757,[["← →","调整"],["E","确认"],["Esc","返回"]])
func adjust(step):
	match app.selection:
		1:
			Journey.pitch_step=clampi(Journey.pitch_step+step,0,20)
			app.pitch=app.walk_pitch()
		2:
			var choices=[0.,.64,1.,1.22]
			Journey.lens=choices[posmod(choices.find(Journey.lens)+step,4)]
			app.weather.focus_ratio=Journey.lens
		3:
			Journey.lite=not Journey.lite
			app.weather.set_quality(Journey.lite)
	app.refresh(0.,true)
	queue_redraw()
func choose(i):
	dragging=false
	if app.state=="warp":
		if i==Journey.WARP_STOPS.size():back()
		elif i>=0 and i<Journey.WARP_STOPS.size():app.depart(Journey.WARP_STOPS[i])
		return
	match i:
		0:close_menu()
		1:adjust(20)
		2,3:adjust(1)
		4:
			app.state="warp"
			app.selection=Journey.WARP_STOPS.size()-1
		5:app.depart()
	queue_redraw()
func back():
	if app.state=="warp":
		app.state="visit"
		app.selection=4
		queue_redraw()
	else:close_menu()
func handle(event):
	var count=Journey.WARP_STOPS.size()+1 if app.state=="warp" else 6
	var key=0
	if event is InputEventMouseMotion or event is InputEventMouseButton:
		var point=make_input_local(event).position
		if dragging:
			if event is InputEventMouseMotion:
				drag_pitch(point.x)
				return
			if event.button_index==MOUSE_BUTTON_LEFT and not event.pressed:
				dragging=false
				return
		var i=hit(point)
		if i>=0:app.selection=i
		if event is InputEventMouseButton and event.pressed:
			match event.button_index:
				MOUSE_BUTTON_RIGHT:back()
				MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN:
					var up=event.button_index==MOUSE_BUTTON_WHEEL_UP
					if app.state=="visit" and i==1:
						adjust(1 if up else -1)
						return
					key=KEY_UP if up else KEY_DOWN
				MOUSE_BUTTON_LEFT:
					if i>=0:
						if app.state=="visit" and i==1:
							if point.x>=310. and point.y>=372.:
								dragging=true
								drag_pitch(point.x)
							elif point.x>=310. and point.x<382.:adjust(-1)
							elif point.x>478.:adjust(1)
							else:choose(i)
						else:choose(i)
	elif event is InputEventKey and event.pressed:
		if event.echo and event.keycode not in [KEY_LEFT,KEY_RIGHT,KEY_DOWN,KEY_UP,KEY_W,KEY_A,KEY_S,KEY_D]:return
		key=event.keycode
	elif event is InputEventJoypadButton and event.pressed:
		key={JOY_BUTTON_A:KEY_E,JOY_BUTTON_B:KEY_ESCAPE,JOY_BUTTON_DPAD_UP:KEY_UP,JOY_BUTTON_DPAD_DOWN:KEY_DOWN,JOY_BUTTON_DPAD_LEFT:KEY_LEFT,JOY_BUTTON_DPAD_RIGHT:KEY_RIGHT}.get(event.button_index,0)
	match key:
		KEY_UP,KEY_W:app.selection=posmod(app.selection-1,count)
		KEY_DOWN,KEY_S:app.selection=posmod(app.selection+1,count)
		KEY_LEFT,KEY_A,KEY_RIGHT,KEY_D:
			if app.state=="warp":
				var rows=ceili(Journey.WARP_STOPS.size()*.5)
				app.selection=mini(app.selection+rows,count-2) if app.selection<rows else (app.selection-rows if app.selection<count-1 else 0)
			elif app.selection in [1,2,3]:adjust(-1 if key in [KEY_LEFT,KEY_A] else 1)
		KEY_ESCAPE,KEY_P:back()
		KEY_ENTER,KEY_E,KEY_KP_ENTER,KEY_SPACE:choose(app.selection)
	queue_redraw()
