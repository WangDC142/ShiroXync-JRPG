extends "res://scripts/ui_base.gd"
## Exploration. The same trail metadata supplies world pins, the radar and
## the navigable survey. No baked map image or duplicated hit rectangles.
const LOC=["钟楼下街","雪阶广场","祈光大教堂","雾松林道"]
const MARKS=["LOWER WARD","PILGRIM STEPS","CHAPEL OF FIRST LIGHT","WHISPERING PINES"]
const ORBIT=Vector2(1473.,752.)
const DUMMY=Rect2(0,0,1600,900)
var draw_mode="?"
var map_ids=[]
var chart_imgs={}
var stock_art=preload("res://game/stock_art.gd").new()
var illustration=preload("res://game/survey.gd").new()
var preview_key=[]
var trace=PackedVector2Array()
func outline_route(entry):
	if entry.size()<5:return
	var key=[app.room,app.hero,entry[0],entry[1]]
	if key!=preview_key:
		preview_key=key;trace.clear()
		var path=app.nav.path(app.hero,entry[1],entry[4])
		if path.is_empty():return
		trace.append(chart_space(app.hero))
		for waypoint in path:
			var dot=chart_space(waypoint)
			if dot.distance_to(trace[-1])>1.01:trace.append(dot)
	if trace.size()<2:return
	var accent=HOT if entry[3]=="beast" else GILT
	draw_polyline(trace,alpha(CARBON,.87),5.58,true)
	draw_polyline(trace,alpha(accent,.953),2.31,true)
	var span=fposmod(app.panel_age*25.,27.)
	for j in range(1,trace.size()):
		var a=trace[j-1];var b=trace[j]
		var length=a.distance_to(b)
		if length<.03:continue
		while span<length:
			var q=a.lerp(b,span/length)
			draw_circle(q,2.92,RICE,true,-1.,true)
			span+=27.
		span-=length

var adjust=Vector2.ZERO
var map_center=Vector2(548,463)
var map_scale=1.
var map_clip=Rect2(47,128,971,682)
var prompt_rect=Rect2()
var pointer_code=""
var soft_alpha=1.
var icon_at=[]
var fog_chips=[]
var current_topic=""
func _ready():
	prepare_type(true)
	book_text.base_font=CN;book_bold.base_font=CN
	var axis=TextServerManager.get_primary_interface().name_to_tag("weight")
	book_text.variation_opentype={axis:470.};book_bold.variation_opentype={axis:625.}
	var gen=RandomNumberGenerator.new();gen.seed=194053
	for j in 70:fog_chips.append(Vector3(gen.randf_range(75.,1452.),gen.randf_range(26.,859.),gen.randf()))
func book_icon(row):
	var id=row[0]
	if id=="quarter":return "shop"
	if id in ["westclock","relay_e","relay_w"]:return "bell"
	if id=="summit":return "rhythm"
	if id in ["votive","blue_flame"]:return "learn"
	if id in ["to_trail","from_trail"]:return "mountain" if id=="to_trail" else "train"
	return {"gate":"gate","enter":"tent","talk":"talk","camp":"camp","cache":"box","record":"book","relay":"bell","beast":"mask"}.get(row[3],"learn")
func event_title(row):
	if row[0]=="quarter":return "林道商店"
	if row[0] in ["relay_e","relay_w","summit"] and app.book.has(row[0]):return "已连通"
	return row[2]
func destination(row):
	# A map label describes a place, even after its action has been used.
	var id=row[0]
	if row[3]=="beast":return row[2]
	if row[3]=="enter" and str(id).begins_with("cabin"):
		var number=int(str(id).trim_prefix("cabin"))
		if number>=0 and number<app.HOUSES[app.room].size():return app.HOUSES[app.room][number]
	var places={"quarter":"林道商店","rest":"营地篝火","cache_w":"西岸补给箱","cache_e":"东岸补给箱","cache_ridge":"高地补给箱","cache_summit":"北坡补给箱","relay_w":"西岸铃","relay_e":"东岸铃","summit":"北境中继塔","vista":"北坡观景点","overlook":"山谷观景点","enter_church":"祈光大教堂","outside":"雪阶广场","blue_flame":"圣火","votive":"祈愿烛台"}
	return places.get(id,str(row[2]).trim_prefix("前往"))
func small_pin(q,what,important=false,opacity=1.,size=14.):
	var tone=GILT if important else RICE
	draw_circle(q+Vector2(1,2),size+1.217,alpha(CARBON,.689*opacity),true,-1.,true)
	if important:
		kite(q,size*1.268,alpha(CARBON,.94*opacity))
		draw_arc(q,size*1.041,.761,4.891,23,alpha(GILT,.947*opacity),1.8,true)
	else:draw_circle(q,size,alpha(CARBON,.756*opacity),true,-1.,true)
	glyph(what,q.x,q.y,size*1.31,alpha(tone,opacity),2.14)
func world_ink():
	for m in app.roamers:
		if not m.alive:continue
		var u=m.unit
		var p=app.screen(u.pos+app.lens_up*(u.h+u.rise+.284))
		if p.x<13 or p.y<13 or p.x>1586 or p.y>862:continue
		var selected=app.chase_id==m.id
		var over=app.cursor.distance_to(p+Vector2(0,u.h*46.))<u.h*49.
		if m.alert:
			var k=1.-smoothstep(.0,.47,m.spotted)
			kite(p,18.+k*5.,CARBON,.744)
			kite(p,15.821+k*5.,ACC,.727)
			center("!",p.x-13.,p.y+8.+k*2.,26.,25.+k*5.,RICE,display)
		elif selected or over or m.pack.boss:
			small_pin(p,"mask" if m.pack.boss else "claw",m.pack.boss,1.,15.1)
		else:
			var d=app.hero.distance_to(u.pos)
			if d<8.766:
				var a=1.-smoothstep(6.21,8.766,d)
				kite(p,9.286,alpha(CARBON,a))
				kite(p,5.716,alpha(HOT,a))
		if selected or over:
			var caption=u.name
			label(caption,p-Vector2(0.,29.),18,IVORY,1,book_bold)
	resident_ink()

# Original Frostbell lettering and ornaments. Keep the blue-grey / brass
# interaction layer separate from inventory and battle controls.
const CN=preload("res://fonts/NotoSansSC.ttf")
const NUMBER=preload("res://fonts/Rajdhani-Bold.ttf")
const IVORY=Color("fff4d9")
const FROST=Color("b9d6ec")
const BRASS=Color("e5bd79")
const FROST_CYAN=Color("8addec")
const DARK=Color("071022")
const SNOW_TEXT=Color("f9f7ef")
var book_text=FontVariation.new()
var book_bold=FontVariation.new()

func line(a,b,c,width=1.):draw_line(a,b,c,width,true)
func ink(points,c,width=1.6):
	draw_polyline(PackedVector2Array(points),c,width,true)
func poly(points,c):
	draw_colored_polygon(PackedVector2Array(points),c)
func snow_diamond(p,s,c,solid=false):
	var pnts=[p+Vector2(0.,-s),p+Vector2(s,0.),p+Vector2(0.,s),p+Vector2(-s,0.)]
	if solid:poly(pnts,c)
	else:ink(pnts+[pnts[0]],c,1.4)
func label(txt,p,size=20,c=SNOW_TEXT,align=0,font=null,shadow=true):
	if txt=="":return
	if not font:font=book_text
	var pos=p
	if align!=0:pos.x-=font.get_string_size(txt,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x*(.5 if align==1 else 1.)
	pos=pos.round()
	if shadow:
		draw_string_outline(font,pos+Vector2(.0,1.),txt,HORIZONTAL_ALIGNMENT_LEFT,-1,size,4,alpha(Color("060d18"),c.a*.45))
	draw_string(font,pos,txt,HORIZONTAL_ALIGNMENT_LEFT,-1,size,c)
func wide(txt,p,size=16,c=FROST,gap=2.7,font=NUMBER):
	var x=p.x
	for ch in txt:
		label(ch,Vector2(x,p.y),size,c,0,font,false)
		x+=font.get_string_size(ch,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x+gap
func fade_box(rect,ink_color,vertical=false,invert=false,curve=1.):
	var slices=55
	for i in slices:
		var mid=(i+.5)/slices
		var factor=pow(mid if invert else 1.-mid,curve)
		var a=rect.position;var sz=rect.size
		if vertical:a.y+=sz.y*i/slices;sz.y/=slices
		else:a.x+=sz.x*i/slices;sz.x/=slices
		draw_rect(Rect2(a,sz),alpha(ink_color,factor),true)
func flick(p,r,c):
	var a=r*.264
	poly([p-Vector2(0,r),p+Vector2(a,-a),p+Vector2(r*.793,.0),p+Vector2(a,a),p+Vector2(0,r),p+Vector2(-a,a),p-Vector2(r*.793,0),p+Vector2(-a,-a)],c)
func snowstar(p,r,c):
	for i in 6:
		var u=Vector2.from_angle(i*PI/3.-PI*.5)
		var v=u.orthogonal()
		line(p+u*r*.18,p+u*r,c,1.4)
		for s in [-1.,1.]:
			line(p+u*r*.63,p+u*r*.811+v*s*r*.155,c,1.2)
	draw_circle(p,r*.21,c,false,1.38,true)

func speech(p,r,c):
	var s=r/10.
	var vs=[]
	for v in [Vector2(-9,-5),Vector2(-6,-8),Vector2(6,-8),Vector2(10,-5),Vector2(10,2),Vector2(7,5),Vector2(1,5),Vector2(-3,9),Vector2(-3,5),Vector2(-7,5),Vector2(-10,2),Vector2(-10,-5)]:
		vs.append(p+v*s)
	poly(vs,c);ink(vs+[vs[0]],alpha(DARK,c.a*.91),1.35)
	for j in [-1,0,1]:draw_circle(p+Vector2(4.*j,-1.51)*s,1.04*s,alpha(DARK,c.a),true,-1,true)

func snow_key(p,key,amount=1.,small=false):
	var w=maxf(26.,key.length()*10.+14.);var h=23. if small else 26.
	var a=Rect2(p-Vector2(w,h)*.5,Vector2(w,h))
	draw_rect(a,alpha(Color("101928"),.77*amount))
	draw_rect(a,alpha(IVORY,.8*amount),false,1.1,true)
	line(a.position+Vector2(1.,h-2.),a.end-Vector2(1.,2.),alpha(IVORY,.36*amount),.85)
	label(key,p+Vector2(0,6),17 if small else 18,alpha(IVORY,amount),1,NUMBER,false)

func title_card():
	var seconds=app.arrival
	if seconds<=0.:return
	var a=smoothstep(.0,.72,seconds)
	var p=Vector2(75.-18.*(1.-a),722.)
	if app.startup>.0:p.y-=21.
	var name=app.zone_title()
	var w=book_bold.get_string_size(name,HORIZONTAL_ALIGNMENT_LEFT,-1,36).x
	var en=MARKS[app.room] if app.roof<0 else "A WARM HEARTH"
	var begin=p+Vector2(0.,-12.)
	var j=alpha(BRASS,a)
	wide("FROSTBELL    /    "+en,p+Vector2(2.,-44.),15,alpha(FROST,a*.94),1.46)
	label(name,p+Vector2(0.,3.),36,alpha(SNOW_TEXT,a),0,book_bold)
	var v=begin+Vector2(-24.,1.)
	snowstar(v,11.,j)
	for k in range(18):
		var u=p+Vector2(float(k)*15.3,21.)
		line(u,u+Vector2(15.33,0.),alpha(BRASS,a*(1.-float(k)/18.)*.84),1.)
	snow_diamond(p+Vector2(-1.,21.),3.9,j,true)
func early_help():
	var a=smoothstep(.0,.55,app.startup)
	if a<=0.:return
	var p=Vector2(102.,810.)
	var keys=[[0.,"WASD","移动"],[126.,"SHIFT","跑步"],[246.,"E","交互"],[336.,"M","地图"],[434.,"F1","操作"]]
	if app.pad:keys=[[0.,"L","移动"],[99.,"RT","跑步"],[204.,"A","交互"],[317.,"VIEW","地图"]]
	for r in keys:
		snow_key(p+Vector2(r[0],0.),r[1],a,true)
		label(r[2],p+Vector2(r[0]+(40. if r[1].length()>2 else 23.),6.),17,alpha(SNOW_TEXT,.95*a))

func resident_ink():
	var near=app.closest
	var pending=app.marker_row
	if app.route_end!=Vector3.INF:
		var p=app.screen(app.route_end)
		var h=.5+.5*sin(app.clock*4.86)
		snow_diamond(p,9.9+h*1.83,alpha(IVORY,.743))
		flick(p,4.1,FROST_CYAN)
		for i in range(0,app.click_path.size()-1):
			var pt=app.screen(app.click_path[i])
			draw_circle(pt,2.37,alpha(IVORY,.63),true,-1,true)
	for row in app.options:
		if not app.eligible(row):continue
		var important=not pending.is_empty() and pending[0]==row[0] and app.guided
		var active=not near.is_empty() and near[0]==row[0]
		if active:continue
		var dist=app.hero.distance_to(row[1])
		if dist>11.5 or (dist>5.47 and not important):continue
		var pos=app.screen(row[1]+app.lens_up*1.319)
		if row[0]=="blue_flame":pos=app.screen(Vector3(.0,3.643,-16.216))
		elif row[0] in ["relay_e","relay_w"]:pos=app.screen(row[1]+app.lens_up*3.065)
		elif row[0]=="westclock":pos=app.screen(row[1]+app.lens_up*2.781)
		elif row[3]=="camp":pos=app.screen(row[1]+app.lens_up*2.303)
		if row[0]=="votive":pos=app.screen(row[1]+Vector3(.0,2.039,-.807))
		var a=1.-smoothstep(4.3,5.49,dist)
		if important:a=1.-smoothstep(8.6,11.5,dist)
		if pos.x<32 or pos.x>1568 or pos.y<37 or pos.y>836:continue
		if row[3]=="talk" and (important or dist<3.68):
			speech(pos,12.1 if important else 10.7,alpha(BRASS if important else IVORY,a*.964))
		elif row[3]!="talk":
			if row[3]=="enter":pos=app.screen(row[1]+app.lens_up*2.306)
			elif row[3]=="gate" and row[0]=="enter_church":pos=app.screen(row[1]+app.lens_up*2.394)
			if row[3] in ["gate","enter"] and dist>3.947 and not important:continue
			if important:snow_diamond(pos,12.,alpha(BRASS,a*.8))
			flick(pos,8.4,alpha(BRASS if important else IVORY,a*.937))
	if near.is_empty() or app.hide_prompt>0.:return
	var text=event_title(near)
	var p=app.screen(near[1]+app.lens_up*1.57)
	if near[0]=="blue_flame":p=app.screen(Vector3(.0,3.676,-16.309))
	elif near[0]=="votive":p=app.screen(near[1]+Vector3(.0,2.237,-.807))
	elif near[0] in ["relay_w","relay_e"]:p=app.screen(near[1]+app.lens_up*3.19)
	elif near[0]=="westclock":p=app.screen(near[1]+app.lens_up*2.883)
	elif near[3]=="camp":p=app.screen(near[1]+app.lens_up*2.472)
	elif near[3]=="enter" or near[0]=="enter_church":p.y-=32.
	var w=book_bold.get_string_size(text,HORIZONTAL_ALIGNMENT_LEFT,-1,20).x
	p=p.clamp(Vector2(w*.5+69.,62.),Vector2(1536.-w*.5,810.)).round()
	var width=w+67.
	var a=p-Vector2(width*.5,19.)
	prompt_rect=Rect2(a,Vector2(width,38.))
	var lit=clickable(prompt_rect.grow(4.),"event")
	poly([a+Vector2(7,0),a+Vector2(width,.0),a+Vector2(width-7,38.),a+Vector2(0.,38.)],Color(.021,.044,.08,.863))
	line(a+Vector2(9,.0),a+Vector2(width,.0),alpha(BRASS,1. if lit else .78),1.75 if lit else 1.)
	var key="A" if app.pad else "E"
	snow_key(a+Vector2(23.,19.),key,1.,true)
	label(text,a+Vector2(44.,26.),20,IVORY,0,book_bold,false)
	snow_diamond(p+Vector2(0.,22.),4.,BRASS,true)

func page_lines(txt,font,sz,w):
	var result=[]
	for para in txt.split("\n"):
		var s=""
		for letter in para:
			if font.get_string_size(s+letter,HORIZONTAL_ALIGNMENT_LEFT,-1,sz).x>w and letter not in "！？。』」、，·…）":
				result.append(s);s=""
			s+=letter
		result.append(s)
	return result
func dialogue():
	var page=app.dialog[app.page]
	var rise=5.*(1.-smoothstep(.0,.167,app.reading))
	var lines=page_lines(page[1],book_text,26,950.)
	var p=Vector2(308.,690.+rise-40.*maxi(0,lines.size()-2))
	fade_box(Rect2(0.,505.,1600.,395.),Color(.008,.019,.042,.989),true,true,.97)
	fade_box(Rect2(0.,553.,1600.,347.),Color(.018,.023,.055,.843),true,true,.55)
	flick(p+Vector2(-27.,-11.),11.,BRASS)
	label(page[0],p,25,BRASS,0,book_bold)
	var w=book_bold.get_string_size(page[0],HORIZONTAL_ALIGNMENT_LEFT,-1,25).x
	line(p+Vector2(w+25.,-9.),p+Vector2(w+97.,-9.),alpha(BRASS,.579),1.03)
	snow_diamond(p+Vector2(w+98.,-9.),3.5,BRASS,true)
	var remaining=int(3.+app.reading*45.)
	for j in lines.size():
		label(lines[j].left(maxi(0,remaining)),p+Vector2(0.,53.+40.*j),26,SNOW_TEXT)
		remaining-=lines[j].length()
	var last=app.page==app.dialog.size()-1
	var q=Vector2(1298,808)+Vector2(.0,2.*sin(app.clock*3.))
	if int(3.+app.reading*45.)>=page[1].length():
		if last:snow_diamond(q,7.,BRASS,true)
		else:poly([q-Vector2(7.,5.),q+Vector2(7.,-5.),q+Vector2(0.,4.8)],BRASS)
	for j in app.dialog.size():snow_diamond(Vector2(305.+j*14.,823.),3.85,alpha(IVORY,1. if j==app.page else .37),j==app.page)



func bearing():
	var p=ORBIT
	var over=clickable(Rect2(p-Vector2.ONE*87.,Vector2.ONE*174.),"open_map")
	var s=11.6;var radius=72.
	draw_circle(p,radius+4.,alpha(CARBON,.48),true,-1.,true)
	draw_circle(p,radius,Color("101926b1"),true,-1.,true)
	var selection=app.objective_id()
	draw_arc(p,radius+2.9,-1.21,4.035,93,alpha(RICE,.74),1.65,true)
	draw_arc(p,radius+6.8,-.014,1.153,37,GLACIER,2.3,true)
	for j in 28:
		var v=Vector2.UP.rotated(j*TAU/28.)
		draw_line(p+v*(radius-3.),p+v*(radius-(10. if j%7==0 else 5.7)),alpha(CHALK,.789),1.28,true)
	for j in range(3):
		draw_arc(p,21.47*(j+1),.0,TAU,58,Color("bbd2ee1e"),1.,true)
	if not app.builders.has(app.room):
		# One textured, clipped disc instead of hundreds of tiny rectangles.
		if not chart_imgs.has(app.room):bake_chart()
		if compass_imgs.has(app.room):
			var tex=compass_imgs[app.room]
			var mid=(app.flat(app.hero)-app.nav.ORIGIN)/app.nav.STEP+Vector2.ONE*48.5
			var ring=PackedVector2Array();var uv=PackedVector2Array()
			for j in 46:
				var step=Vector2.RIGHT.rotated(TAU*j/46.)*61.
				ring.append(p+step);uv.append((mid+step/(s*app.nav.STEP))/tex.get_size())
			draw_polygon(ring,PackedColorArray([Color(1.,1.,1.,.428)]),uv,tex)

	for row in app.options:
		if not app.eligible(row) or row[0]==selection:continue
		var v=(app.flat(row[1])-app.flat(app.hero))*s
		if v.length()>60. or v.length()<7.117:continue
		if row[3]=="talk" and row[0]!="quarter":draw_circle(p+v,2.72,PALE,true,-1.,true)
		else:glyph(book_icon(row),p.x+v.x,p.y+v.y,13.,GILT,2.59)
	for m in app.roamers:
		if not m.alive:continue
		var rel=(app.flat(m.unit.pos)-app.flat(app.hero))*s
		if rel.length()<=62.:
			if m.pack.boss:kite(p+rel,8.8,GILT);kite(p+rel,6.8,CARBON)
			kite(p+rel,5.777,HOT)
	if not app.marker_row.is_empty():
		var rel=(app.flat(app.marker_row[1])-app.flat(app.hero))*s
		var v=rel.normalized()
		if rel.length()>61.:
			var at=p+v*(radius+2.)
			tri(at+v*11.,at-v*5.+v.orthogonal()*7.,at-v*5.-v.orthogonal()*7.,GILT)
			cutstar(at-v*6.,6.731,RICE)
		elif rel.length()>7.:cutstar(p+rel,8.62,GILT)
	var v=app.LOOK[app.direction]
	var ort=v.orthogonal()
	shape([p+v*10.631,p-v*6.+ort*6.297,p-v*3.1,p-v*6.-ort*6.297],GLACIER)
	center("N",p.x-13.,p.y-79.,26.,16,RICE,small,true)
	tab_key("M" if not app.pad else "VIEW",p.x-13.,p.y+98.)
	if over:tag_hint("地图",p.x,p.y-139.,141.)

func dock():
	var icons=["journal","squad","bag","settings"]
	var keys=["J","C","I","ESC"]
	var tips=["行程","队伍","背包","菜单"]
	var operations=["open_journal","open_page","open_page","open_menu"]
	var idx=[0,0,3,0]
	if app.pad:
		icons=["settings"];keys=["START"];tips=["菜单"];operations=["open_menu"];idx=[0]
	for j in icons.size():
		var x=1542.-(icons.size()-1-j)*61.
		var y=52.
		var area=Rect2(x-26,y-24,53,64)
		var hot_now=clickable(area,operations[j],idx[j])
		draw_circle(Vector2(x+1,y+1),20.7,alpha(CARBON,.685),true,-1.,true)
		if hot_now:kite(Vector2(x,y),25.7,ACC,1.01)
		glyph(icons[j],x,y,23.,RICE,2.16)
		center(keys[j],x-28,y+37,56,15,RICE,small,true)
		if hot_now:tag_hint(tips[j],x,99.,132.)
func world_footer():
	# Room titles occupy the lower left only during arrival. A new lead
	# has a separate short line so it never covers the name of the place.
	if app.toast_time>0.:
		var a=smoothstep(.0,.417,app.toast_time)
		if app.toast_item!="":draw_texture_rect(stock_art.texture(app.toast_item),Rect2(57.,758.,42.,42.),false,alpha(Color.WHITE,a))
		else:flick(Vector2(81.,789.),7.8,alpha(BRASS,a))
		label(app.toast,Vector2(105.,796.),20,alpha(SNOW_TEXT,a),0,book_bold)
	else:
		title_card()
		early_help()
	if app.guided and app.objective_hint>.0:
		var a=smoothstep(.0,.48,app.objective_hint)
		var hint=app.objective_text()
		var w=dimension(hint,book_bold,19)+56.
		gradient(Rect2(0,15,w+99.,74.),Color(.018,.042,.082,.56*a),Color(.018,.042,.082,.0),true)
		flick(Vector2(47.,52.),8.4,alpha(BRASS,a))
		label(hint,Vector2(68.,59.),19,alpha(IVORY,a),0,book_bold)
		clickable(Rect2(28.,27.,w,48.),"open_journal")

var compass_imgs={}
func bake_chart():
	if app.builders.has(app.room) or app.nav.present.is_empty():return
	var nav=app.nav
	var data=nav.survey.get("chart",PackedByteArray())
	if data.size()!=nav.W*nav.H*4:data=nav.make_paper()
	var img=Image.create_from_data(nav.W,nav.H,false,Image.FORMAT_RGBA8,data)
	chart_imgs[app.room]=ImageTexture.create_from_image(img)
	var padded=Image.create_empty(nav.W+96,nav.H+96,false,Image.FORMAT_RGBA8)
	padded.fill(Color.TRANSPARENT)
	padded.blit_rect(img,Rect2i(0,0,nav.W,nav.H),Vector2i(48,48))
	compass_imgs[app.room]=ImageTexture.create_from_image(padded)

func chart_space(p):return map_center+(app.flat(p)-adjust)*map_scale
func un_chart(p):return app.at_xy((p-map_center)/map_scale+adjust)
func pick_map(p):
	var margin=23.;var result=[]
	for row in map_ids:
		var d=row[0].distance_to(p)
		if d<margin:result=row[1];margin=d
	if not result.is_empty():return result
	if map_clip.has_point(p):
		var q=un_chart(p)
		if q.y> -10.:return ["floor",q]
	return []
func chart_pip(p,row,tracking,selected):
	var enemy=row[3]=="beast"
	var color=HOT if enemy else (GILT if tracking else (GLACIER if row[3] in ["camp","gate","enter","relay"] else RICE))
	var size=15.73 if row[3]!="talk" or selected or tracking or row[0]=="quarter" else 12.662
	if selected:size=18.342
	if tracking:
		var wave=fposmod(app.panel_age*.664,1.)
		draw_arc(p,19.+wave*13.43,.0,TAU,36,alpha(GILT,(1.-wave)*.766),1.52,true)
	if selected:draw_arc(p,size+4.,.0,TAU,32,RICE,2.,true)
	if enemy:
		if row[0]=="sentinel":kite(p,size*1.529,GILT)
		kite(p,size*1.31,CARBON);kite(p,size*1.124,ACC)
		glyph("mask",p.x,p.y,19.,RICE,2.114)
	else:
		draw_circle(p,size+1.1,alpha(color,.841),true,-1.,true)
		draw_circle(p,size,CARBON,true,-1.,true)
		glyph(book_icon(row),p.x,p.y,size*1.318,color,2.088)
func chart():
	map_ids.clear()
	var r=app.room;var nav=app.nav
	draw_rect(DUMMY,Color("080e17ed"))
	gradient(Rect2(0.,0.,1134.,900.),Color("1a3041b6"),Color("09152711"),true)
	for j in 19:
		var p=Vector2(38.+j*55.,0)
		draw_line(p,p+Vector2.DOWN*900.,Color("81b7d50d"),1.)
	for j in 17:
		ln(0.,22.+j*55.,1104.,22.+j*55.,Color("81b7d50d"))
	for k in 4:draw_arc(map_center,103.+k*93.,.0,TAU,121,alpha(GLACIER,.064),1.373,true)
	shape([Vector2(1123,0),Vector2(1600,0),Vector2(1600,900),Vector2(1024,900)],Color("101522fa"))
	ln(1112.,0.,1014.,900.,alpha(GLACIER,.26),1.5)
	dots(Vector2(1108.,493.),19,13,11.,Color("abc7db18"))
	page_mark("map",app.zone_title(),"MAP   0"+str(r+1))
	corner_back("back",1513.,64.,app.pad)
	adjust=[Vector2(.38,-1.134),Vector2(.0,2.043),Vector2(-3.123,-1.341),Vector2(.0,-6.96)][r]
	map_scale=[26.38,22.47,16.12,14.837][r]
	if not chart_imgs.has(r):bake_chart()
	var north=Vector2(956.,146.)
	flare_mark(north,21.,GLACIER)
	center("N",north.x-15.,north.y-26.,31.,19,RICE,small)
	if chart_imgs.has(r):
		var tex=chart_imgs[r]
		var pos=map_center+(nav.ORIGIN-adjust)*map_scale
		var dest=Rect2(pos-Vector2.ONE*map_scale*nav.STEP*.5,tex.get_size()*map_scale*nav.STEP)
		if r==3:
			illustration.paint(self)
		else:
			draw_texture_rect(tex,Rect2(dest.position+Vector2(-3.,7.),dest.size),false,Color("273646"))
			draw_texture_rect(tex,dest,false)

		var target_id=app.objective_id()
		var focus_point=[]
		for row in app.map_list():
			var q=chart_space(row[1])
			map_ids.append([q,row])
			if app.map_highlight and not app.chart_targets.is_empty() and row[0]==app.chart_targets[app.chart_row][0]:focus_point=[q,row]
		if not focus_point.is_empty():outline_route(focus_point[1])
		elif not app.chart_targets.is_empty():outline_route(app.chart_targets[app.chart_row])
		for m in map_ids:
			var active=m[1][0]==target_id
			chart_pip(m[0],m[1],active,not focus_point.is_empty() and m[1][0]==focus_point[1][0])
		var leader=chart_space(app.hero)
		var v=app.LOOK[app.direction];var ort=v.orthogonal()
		draw_circle(leader,14.,alpha(CARBON,.914),true,-1.,true)
		shape([leader+v*14.,leader-v*8.+ort*8.6,leader-v*4.,leader-v*8.-ort*8.6],GLACIER)
		if not focus_point.is_empty():tag_hint(destination(focus_point[1]),focus_point[0].x,focus_point[0].y-67.,351.)
		elif map_clip.has_point(app.cursor) and un_chart(app.cursor).y> -10.:glyph("target",app.cursor.x,app.cursor.y,25.,RICE)
	else:
		flare_mark(map_center,35.,GLACIER);center("绘制路线中",map_center.x-90.,527.,180.,21,CHALK,strong)
	num("ROUTE",1166.,189.,22,GLACIER)
	txt(app.tracked_title(),1164.,239.,34,RICE,382.,0,heavy)
	paragraph(app.objective_text(),1165.,283.,354.,20,CHALK,8.,strong)
	if not app.chart_targets.is_empty():
		var point=app.chart_targets[app.chart_row]
		var foe=app.find_beast(point[0]) if point[3]=="beast" else null
		var act=clickable(Rect2(1141.,324.,399.,99.),"route")
		var y=351. if foe else 372.
		glyph("mask" if foe else "compass",1173.,y,29.,ACC if act else (HOT if foe else GILT))
		var goal=destination(point)
		txt(("追击  " if foe else "前往  ")+goal,1204.,y+8.,21,RICE,299.,0,strong)
		glyph("next",1522.,y,22.,ACC if act else CHALK)
		if foe:
			var info=app.Rules.BESTIARY[foe.kind]
			symbol("防御",Vector2(1173.,397.),11.1,GLACIER)
			num(str(info[3]),1194.,405.,23,GLACIER)
			ln(1227.,387.,1223.,407.,alpha(METAL,.74),1.44)
			for k in info[4].size():
				var e=info[4][k]
				if e not in app.book.d.research.get(foe.kind,[]):e="未知"
				symbol(e,Vector2(1251.+k*32.,397.),10.4,E.get(e,RICE))
			glyph("squad",1417.,397.,22.,METAL)
			num("× "+str(foe.pack.wave.size()),1436.,405.,21,CHALK)
	dash_line(Vector2(1138,437),Vector2(1533,437),alpha(METAL,.545))
	txt("快速前往",1135.,491.,24,RICE,-1,0,heavy)
	if app.pad:tab_key("Y",1270.,490.,"返回地图" if app.chart_action>=0 else "选择")
	for j in app.travel_rows().size():
		var y=523.+60.*j;var x=1126.-j*6.
		var hit=clickable(Rect2(x-9.,y-6.,392.,54.),"teleport",j)
		var selected=app.pad and app.chart_action==j
		if hit or selected:brush(Rect2(x-13.,y-6.,399.,54.),ACC,14.,4.)
		if selected:tab_key("A",x+7.,y+30.)
		elif app.pad:glyph("gate",x+19.,y+21.,22.,GLACIER)
		else:tab_key(str(j+1),x+7.,y+30.)
		txt(app.TRIPS[j],x+58.,y+31.,21,RICE,282.,0,strong)
		glyph("arrow",x+351.,y+22.,24.,RICE)
	if r==3:
		glyph("box",1128.,772.,22.,GILT)
		var opened=0
		for id in app.BOUNTY:opened+=int(app.book.has(id))
		num("%d / 4"%opened,1150.,779.,22,RICE)
		glyph("bell",1264.,772.,23.,GLACIER);num("%d / 2"%app.signal_count(),1286.,779.,22,RICE)
		glyph("mask",1407.,772.,23.,HOT)
		var left=0
		for m in app.roamers:left+=int(m.alive)
		num("%d / 6"%left,1429.,779.,22,RICE)
	for j in 4:
		var x=84.+j*161.
		var keys=["squad","gate","learn","mask"]
		var values=["居民","通道","调查","故障兽"]
		if j==3 and r!=3:continue
		glyph(keys[j],x,842.,21.,[RICE,GLACIER,GILT,HOT][j])
		txt(values[j],x+27.,848.,17,CHALK)
	tab_key("A" if app.pad else "ENTER",769.,848.,"出发" if app.pad and app.chart_action>=0 else "寻路")
	tab_key("D-PAD" if app.pad else "TAB",920.,848.,"切换")
func photo_caption():
	gradient(Rect2(0,742,1600,158),Color("03061200"),Color("030612c3"))
	var keys=[["L","平移"],["R","环绕"],["X","定格"],["A","拍摄"],["B","返回"]] if app.pad else [["Q E","环绕"],["R T","俯仰"],["P","定格"],["F12","拍摄"],["F2","返回"]]
	for j in keys.size():
		var item=keys[j]
		tab_key(item[0],467.+j*144.,845.,item[1])
