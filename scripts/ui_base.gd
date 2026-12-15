extends Node2D
## All graphics use a common 1600 x 900 logical canvas.
const Rules=preload("res://scripts/combat.gd")
const Story=preload("res://scripts/story.gd")
const WHITE=Color("f4f6f2")
const PAPER=Color("ebf3f4")
const CYAN=Color("75f2e4")
const GOLD=Color("ffd28e")
const RED=Color("ff8c80")
const SOFT=Color("acc3d1")
const DIM=Color("8aa0b4")
const INK=Color("100f16")
const DEEP=Color("07111df2")
var heavy:Font
const STEEL=Color("243e53")
const C=[Color("83cfff"),Color("6ee9e8"),Color("cbadff"),Color("92ecc2")]
const E={"双刀":Color("9fedff"),"大剑":Color("ffcc83"),"手枪":Color("8bd9ff"),"机枪":Color("ff9eb1"),
	"法杖":Color("ebc789"),"匕首":Color("85e9c0"),"火焰":Color("ff9364"),"冰霜":Color("82e5ff"),
	"闪电":Color("ffe379"),"神秘":Color("ceadff"),"未知":Color("aab7c3"),"斩击":Color("ffb989"),"脉冲":Color("75d8ff"),"星光":Color("c9a3ff"),"电弧":Color("ffe18b"),"治疗":Color("7cf1bb"),"防御":Color("9edaff"),"侵蚀":Color("ff9177"),"破防":Color("ffce70")}
const KINDS=["vendor","jelly","spider","mantis","gargoyle","dragon","tortoise","wolf","bear"]
const FACE=[Rect2(274,20,474,402),Rect2(274,12,464,395),Rect2(225,62,482,413),Rect2(278,20,476,406)]
var app
var font:Font
var strong:Font
var small:Font
var display:Font
var title_font:Font
var portraits=[]
var equipped
var art={}
var buttons:Array=[]
var hover=""
var time=0.0
var specks=[]
var glows=[]
var gradtex={}
var theme_col=CYAN
var mark

func _ready():
	prepare_type(false)
func prepare_type(winter):
	texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	var source=load("res://fonts/NotoSansSC.ttf")
	var tag=TextServerManager.get_primary_interface().name_to_tag("wght")
	heavy=FontVariation.new()
	heavy.base_font=source
	heavy.variation_opentype={tag:935.0}
	font=FontVariation.new()
	font.base_font=source
	font.variation_opentype={tag:490.0}
	strong=FontVariation.new()
	strong.base_font=source
	strong.variation_opentype={tag:720.0}
	small=load("res://fonts/Rajdhani-Bold.ttf")
	display=load("res://fonts/Display.ttf")
	title_font=load("res://fonts/DisplayBold.ttf")
	mark=load("res://ui/mark.svg")
	for i in 4:
		portraits.append([load("res://art/dialogue/h%d_0.png"%i),load("res://art/dialogue/h%d_1.png"%i)])
	if winter:return
	equipped=load("res://art/overdrive.png")
	for place in ["base","station","ruins","abyss"]:art[place]=load("res://art/env/"+place+".png")
	var rng=RandomNumberGenerator.new()
	rng.seed=7443
	for i in 195:specks.append(Vector4(rng.randf_range(-130,1660),rng.randf_range(-70,940),rng.randf(),rng.randf()))
	for i in 26:glows.append(Vector4(rng.randf_range(20,1600),rng.randf_range(50,810),rng.randf_range(1,3.1),rng.randf_range(0,TAU)))

func item_at(p):
	for j in range(buttons.size()-1,-1,-1):
		var it=buttons[j]
		if it[0].has_point(p):return [it[1],it[2]]
	return []

func reset_focus():
	buttons.clear()
	hover=""
	Input.set_default_cursor_shape(Input.CURSOR_ARROW)

func clickable(r,op,n=0):
	buttons.append([r,op,n])
	return hover==str([op,n])
func hot(op,n=0):
	return hover==str([op,n])
func alpha(c:Color,a:float):
	return Color(c,clampf(a,0.,1.))
func box(x,y,w,h,col):
	draw_rect(Rect2(x,y,w,h),col)
func stroke(x,y,w,h,col,weight=1.):
	draw_rect(Rect2(x,y,w,h),col,false,weight,true)
func ln(x,y,x2,y2,c,w=1.):
	draw_line(Vector2(x,y),Vector2(x2,y2),c,w,true)
func tri(a,b,c,color):
	if absf((b-a).cross(c-a))<.18 or color.a<.007:return
	draw_colored_polygon(PackedVector2Array([a,b,c]),color)
func shape(arr,col):
	draw_colored_polygon(PackedVector2Array(arr),col)
func polyline(arr,col,weight=1.5):
	draw_polyline(PackedVector2Array(arr),col,weight,true)

func txt(s,x,y,sz=20,col=WHITE,w=-1,al=0,f=null,shade=false):
	var face=font if f==null else f
	var z=int(sz)
	if w>0:
		var given=face.get_string_size(str(s),HORIZONTAL_ALIGNMENT_LEFT,-1,z).x
		if given>w+1:z=maxi(10,floori(z*w/given))
	var at=Vector2(roundf(x),roundf(y))
	if shade:draw_string_outline(face,at,str(s),al,w,z,5,Color("060f1ac7"))
	draw_string(face,at,str(s),al,w,z,col)

func num(s,x,y,sz,col=WHITE,w=-1,al=0):
	txt(s,x,y,sz,col,w,al,small)
func italic(s,x,y,sz,col=WHITE,w=-1,al=0):
	txt(s,x,y,sz,col,w,al,display)
func center(s,x,y,w,sz,col=WHITE,f=null,shade=false):
	txt(s,x,y,sz,col,w,HORIZONTAL_ALIGNMENT_CENTER,f,shade)
func right(s,x,y,w,sz,col=WHITE,f=null):
	txt(s,x,y,sz,col,w,HORIZONTAL_ALIGNMENT_RIGHT,f)
func spaced(s,x,y,sz,col,gap=5.0,f=null):
	var face=font if f==null else f
	for ch in str(s):
		txt(ch,x,y,sz,col,-1,0,face)
		x+=face.get_string_size(ch,HORIZONTAL_ALIGNMENT_LEFT,-1,sz).x+gap
	return x
func paragraph(text,x,y,w,sz,col=SOFT,gap=10,face=null):
	var f=font if face==null else face
	var line=""
	for ch in str(text):
		if ch=="\n" or (f.get_string_size(line+ch,HORIZONTAL_ALIGNMENT_LEFT,-1,sz).x>w and not ch in "，。？！、」）"):
			txt(line,x,y,sz,col,-1,0,f)
			line=""
			y+=sz+gap
			if ch=="\n":continue
		line+=ch
	if line!="":txt(line,x,y,sz,col,-1,0,f)
	return y

func gradient(rect:Rect2,from:Color,to:Color,horizontal=false):
	var a=rect.position
	var b=a+Vector2(rect.size.x,0)
	var c=rect.end
	var d=a+Vector2(0,rect.size.y)
	var colors=[from,to,to,from] if horizontal else [from,from,to,to]
	draw_polygon(PackedVector2Array([a,b,c,d]),PackedColorArray(colors))

func cutbox(r:Rect2,bg,edge=Color.TRANSPARENT,cut=10,th=1.0):
	var x=r.position.x
	var y=r.position.y
	var w=r.size.x
	var h=r.size.y
	var path=[Vector2(x+cut,y),Vector2(x+w,y),Vector2(x+w,y+h-cut),Vector2(x+w-cut,y+h),Vector2(x,y+h),Vector2(x,y+cut)]
	shape(path,bg)
	if edge.a>.001:
		path.append(path[0])
		polyline(path,edge,th)
func slant(r:Rect2,col,s=9.,edge=Color.TRANSPARENT):
	var p=r.position
	var q=r.end
	var path=[p+Vector2(s,0),Vector2(q.x,p.y),q-Vector2(s,0),Vector2(p.x,q.y)]
	shape(path,col)
	if edge.a>0:
		path.append(path[0])
		polyline(path,edge,1.25)
func diamond(x,y,r,col,filled=true):
	if r<.34 or col.a<.007:return
	var path=[Vector2(x,y-r),Vector2(x+r,y),Vector2(x,y+r),Vector2(x-r,y)]
	if filled:shape(path,col)
	else:
		path.append(path[0])
		polyline(path,col,1.35)
func star(x,y,r,col):
	if r<.45 or col.a<.007:return
	shape([Vector2(x,y-r),Vector2(x+r*.19,y-r*.17),Vector2(x+r*.76,y),Vector2(x+r*.16,y+r*.16),Vector2(x,y+r),Vector2(x-r*.16,y+r*.16),Vector2(x-r*.76,y),Vector2(x-r*.18,y-r*.16)],col)
func chevron(p,size,col,flip=false):
	var u=-1. if flip else 1.
	shape([p+Vector2(-size*.52*u,-size),p+Vector2(size*.48*u,0),p+Vector2(-size*.52*u,size),p+Vector2(-size*.12*u,0)],col)
func tiny_key(s,x,y,w=30,h=23,light=false):
	brush(Rect2(x,y,w,h),RICE if light else CHALK,5.,1.2)
	center(s,x+1,y+h*.76,w-2.,16,CARBON,small)
func keyhint(k,label,x,y,width=44):
	tiny_key(k,x,y-19,width,24,true)
	txt(label,x+width+9,y,17,RICE,-1,0,strong,true)
func badge(s,r,op,on=false,n=0):
	var over=clickable(r,op,n)
	if over or on:pick_stroke(r.position.x,r.position.y,r.size.x,r.size.y,true)
	else:brush(r,alpha(CARBON,.74),10.,3.)
	center(s,r.position.x+2,r.position.y+r.size.y*.68,r.size.x-4,18,RICE,strong)
func backbutton(x=57,y=43):
	var over=clickable(Rect2(x,y,112.,42.),"cancel")
	if over:brush(Rect2(x,y,112.,42.),ACC,11.,3.)
	glyph("back",x+21.,y+20.,23.,RICE)
	txt("返回",x+42.,y+29.,20,RICE,60,0,strong)
func primary(text,r,op,n=0,selected=true):
	var over=clickable(r,op,n)
	var bright=selected or over
	var p=r.position;var sz=r.size
	if bright:pick_stroke(p.x,p.y,sz.x,sz.y,true,over)
	else:brush(r,alpha(DUSK,.78),13.,3.)
	var c=RICE if bright else CHALK
	center(text,p.x+3,p.y+sz.y*.5+8.,sz.x-22.,22,c,heavy if bright else strong)
	if bright:glyph("next",r.end.x-28.,p.y+sz.y*.5+1.,19.,RICE)

func crop_tex(tex,dest,src,mod=Color.WHITE,sl=0.):
	var p=dest.position
	var q=dest.end
	if sl==0.:
		draw_texture_rect_region(tex,dest,src,mod)
		return
	var verts=PackedVector2Array([p+Vector2(sl,0),Vector2(q.x,p.y),q-Vector2(sl,0),Vector2(p.x,q.y)])
	var a=src.position/tex.get_size()
	var b=src.end/tex.get_size()
	var off=sl/dest.size.x*(b.x-a.x)
	var uv=PackedVector2Array([a+Vector2(off,0),Vector2(b.x,a.y),b-Vector2(off,0),Vector2(a.x,b.y)])
	draw_polygon(verts,PackedColorArray([mod,mod,mod,mod]),uv,tex)

func avatar(i,r,burst=false,shade=Color.WHITE,tilt=0.):
	var texture=portraits[i][0] if not burst else equipped
	var coords=FACE[i]
	var ratio=r.size.x/r.size.y
	var cx=[506.,505.,462.,512.][i]
	var cy=[230.,218.,282.,218.][i]
	var w=490.
	var h=w/ratio
	if not burst:
		if ratio<1.37:h=437.;w=h*ratio
		elif ratio>1.88:w=562.;h=w/ratio
		coords=Rect2(cx-w*.5,maxf(0.,cy-h*.49),w,h)
	else:
		var ir=texture.get_size().y/4.
		cx=texture.get_size().x*[.542,.571,.518,.637][i]
		cy=ir*(i+.485)
		h=ir*.96
		w=ratio*h
		coords=Rect2(cx-w*.5,cy-h*.48,w,h)
	crop_tex(texture,r,coords,shade,tilt)
func sprite(key,r,mod=Color.WHITE):
	var tex=app.stage.textures[key]
	var raw=tex.get_size()
	var fac=minf(r.size.x/raw.x,r.size.y/raw.y)
	var size=raw*fac
	draw_texture_rect(tex,Rect2((r.get_center()-size*.5).round(),size.round()),false,mod)

func symbol(which,p:Vector2,r:float,col):
	if r<.82 or col.a<.012:return
	var b=Vector2(1.,0)
	var u=Vector2(0,1.)
	var x=p.x
	var y=p.y
	match which:
		"未知":
			polyline([p+Vector2(-.43,-.38)*r,p+Vector2(-.22,-.71)*r,p+Vector2(.25,-.71)*r,p+Vector2(.46,-.42)*r,p+Vector2(.4,-.16)*r,p+Vector2(0,.17)*r,p+Vector2(0,.32)*r],col,maxf(1.7,r*.205))
			box(x-r*.13,y+r*.551,r*.256,r*.256,col)
		"双刀":
			for s in [-1.,1.]:
				var v=Vector2(.71*s,-.73)
				var t=Vector2(.88*s,.72)
				shape([p+v*r*1.3,p+v*r*.67+t*r*.14,p-v*r*.53+t*r*.092,p-v*r*.53-t*r*.102,p+v*r*.64-t*r*.12],col)
				draw_line(p-v*r*.48-t*r*.29,p-v*r*.48+t*r*.29,col,maxf(1.6,r*.18))
				draw_line(p-v*r*.46,p-v*r*.98,col,maxf(1.48,r*.17))
		"大剑":
			shape([p+Vector2(-.66,.11)*r,p+Vector2(.33,-.88)*r,p+Vector2(.964,-.98)*r,p+Vector2(.84,-.36)*r,p+Vector2(-.14,.62)*r],col)
			ln(x-.9*r,y+.044*r,x-.03*r,y+.9*r,col,maxf(1.8,r*.19))
			ln(x-.45*r,y+.42*r,x-.93*r,y+.939*r,col,r*.29)
		"匕首":
			shape([p+Vector2(0,-1.)*r,p+Vector2(.38,-.04)*r,p+Vector2(.0,.34)*r,p+Vector2(-.38,-.04)*r],col)
			ln(x-r*.56,y+r*.33,x+r*.56,y+r*.33,col,maxf(1.7,r*.17))
			ln(x,y+r*.33,x,y+r*.967,col,r*.263)
		"法杖":
			var a=p+Vector2(.326,-.434)*r
			draw_arc(a,r*.532,-.016,4.394,13,col,maxf(1.75,r*.231),true)
			draw_line(p+Vector2(-.66,1.)*r,a+Vector2(-.23,.37)*r,col,maxf(1.6,r*.22))
			diamond(x+.53*r,y-.64*r,r*.219,col)
		"手枪":
			shape([p+Vector2(-.88,-.31)*r,p+Vector2(.81,-.72)*r,p+Vector2(.939,-.17)*r,p+Vector2(.48,-.02)*r,p+Vector2(.13,.879)*r,p+Vector2(-.24,.772)*r,p+Vector2(-.12,.083)*r,p+Vector2(-.786,.19)*r],col)
			draw_line(p+Vector2(-.451,.41)*r,p+Vector2(.16,.271)*r,col,r*.145)
		"机枪":
			for n in 3:
				var a=p+Vector2(-.98+.023*n,-.43+.537*n)*r
				var v=Vector2(1.,-.243)*r
				shape([a,a+v*(1.357 if n==1 else 1.069)+u*r*.139,a+v*(2.02 if n==1 else 1.64),a+v*.32-u*r*.171],col)
		"火焰":
			var outline=[]
			for d in [Vector2(-.09,-1.07),Vector2(.413,-.33),Vector2(.59,-.612),Vector2(.8,.16),Vector2(.628,.696),Vector2(.056,.994),Vector2(.308,.48),Vector2(.032,.078),Vector2(-.328,.565),Vector2(-.286,.928),Vector2(-.72,.557),Vector2(-.79,.068),Vector2(-.378,-.349),Vector2(-.332,-.001)]:
				outline.append(p+d*r)
			shape(outline,col)
		"冰霜":
			for i in 6:
				var v=Vector2.from_angle(-PI*.5+i*PI/3.)*r
				draw_line(p,p+v,col,maxf(r*.148,1.43),false)
				for s in [-1.,1.]:
					draw_line(p+v*.47,p+v*.747+v.orthogonal()*s*.214,col,maxf(r*.115,1.27),false)
		"斩击","blade":
			shape([p+Vector2(-.62,.4)*r,p+Vector2(.39,-.77)*r,p+Vector2(.96,-.96)*r,p+Vector2(.78,-.35)*r,p+Vector2(-.43,.6)*r],col)
			ln(x-.84*r,y+.16*r,x-.17*r,y+.84*r,col,maxf(1.8,r*.16))
			ln(x-.46*r,y+.46*r,x-.89*r,y+.92*r,col,r*.2)
		"脉冲","pulse":
			draw_arc(p,r*.79,-1.32,3.03,22,col,maxf(1.5,r*.13),true)
			draw_arc(p,r*.79,3.36,4.45,10,col,maxf(1.5,r*.13),true)
			diamond(x,y,r*.4,col)
			for d in [u,b,-u,-b]:draw_line(p+d*r*.68,p+d*r*1.05,col,r*.13,true)
		"星光","神秘","star":
			draw_arc(p,r*.64,.1,6.08,24,col,r*.094,true)
			star(x,y,r*1.13,col)
			star(x+r*.65,y-r*.57,r*.36,col)
		"电弧","闪电","bolt":
			var vs=[]
			for v in [Vector2(.11,-.95),Vector2(.72,-.95),Vector2(.14,-.13),Vector2(.68,-.13),Vector2(-.47,1.03),Vector2(-.19,.16),Vector2(-.73,.16)]:vs.append(p+v*r)
			shape(vs,col)
		"防御","guard":
			var vs=[]
			for v in [Vector2(0,-.93),Vector2(.82,-.59),Vector2(.69,.3),Vector2(.45,.66),Vector2(0,.99),Vector2(-.45,.66),Vector2(-.69,.3),Vector2(-.82,-.59),Vector2(0,-.93)]:vs.append(p+v*r)
			polyline(vs,col,maxf(1.8,r*.14))
			shape([p-u*r*.62,p-u*r*.42+b*r*.54,p+u*r*.19+b*r*.42,p+u*r*.61],col)
		"治疗","kit":
			box(x-r*.2,y-r*.72,r*.4,r*1.44,col)
			box(x-r*.72,y-r*.2,r*1.44,r*.4,col)
			if which=="kit":
				cutbox(Rect2(x-r,y-r*.83,r*2,r*1.72),Color.TRANSPARENT,col,r*.17,r*.12)
				ln(x-r*.34,y-r*1.02,x+r*.34,y-r*1.02,col,r*.13)
		"burst":
			diamond(x,y,r*1.03,col,false)
			star(x,y,r*.83,col)
			for d in [1,-1]:
				polyline([p+Vector2(d*.53,-.83)*r,p+Vector2(d*1.29,0)*r,p+Vector2(d*.53,.83)*r],col,r*.095)
		"blade2":
			symbol("斩击",p-b*r*.2,r*.87,col)
			ln(x-r*.12,y+r*.88,x+r*1.04,y-r*.46,col,r*.15)
		"sound":
			shape([p+Vector2(-.8,-.24)*r,p+Vector2(-.4,-.24)*r,p+Vector2(.09,-.65)*r,p+Vector2(.09,.65)*r,p+Vector2(-.4,.24)*r,p+Vector2(-.8,.24)*r],col)
			if app.muted:
				ln(x+r*.34,y-r*.34,x+r*.94,y+r*.34,col,2.4)
				ln(x+r*.94,y-r*.34,x+r*.34,y+r*.34,col,2.4)
			else:
				for k in [.53,.85]:draw_arc(p,k*r,-.82,.82,10,col,1.9,true)
		_:diamond(x,y,r*.73,col,false);diamond(x,y,r*.31,col)

func _atmosphere():
	if app.stage.plate_name=="snowtrail":return
	var area=app.stage.area
	if app.reduce_motion or app.mode in ["archive","chapters"]:return
	if app.stage.plate_name in ["station","yard"]:
		for i in 145:
			var k=specks[i]
			var y=fposmod(k.y+time*(345.+k.z*310.),950.)-25.
			var x=fposmod(k.x-y*.067,1640.)-20.
			var a=.13 if y<445 else .048
			ln(x,y,x-1.3-k.w*1.55,y+11.+k.w*18.,alpha(Color("cef3ff"),a*k.z),.9)
		for i in 22:
			var g=specks[i]
			var f=fposmod(time*(.5+g.z)+g.w*8.,1.)
			var loc=Vector2(fposmod(g.x,1560.)+20,455.+g.w*303.)
			draw_set_transform(loc,0,Vector2(1,.26))
			draw_arc(Vector2.ZERO,4.+f*18.,0,TAU,21,alpha(Color("d2f7ff"),.24*(1.-f)),1.,true)
			draw_set_transform(Vector2.ZERO,0,Vector2.ONE)
	var col=[Color("b9eaff"),GOLD,Color("ebbbff"),Color("fff2bb")][area]
	if app.stage.plate_name=="ice":col=Color("b4eaff")
	if app.stage.plate_name=="plant":col=Color("ffa15c")
	for i in (22 if area<0 else 39):
		var a=specks[150+i]
		var pos=Vector2(fposmod(a.x+sin(time*.64+i)*15.+time*a.z*4.,1620.),fposmod(a.y-time*(4.+a.w*10.)*(-3.7 if app.stage.plate_name=="ice" else 1.),780.))
		var k=.3+.27*sin(time*1.42+i)
		var r=1.+a.z*1.1
		draw_circle(pos,r*2.3,alpha(col,k*.13))
		draw_rect(Rect2(pos,Vector2(r,r)),alpha(col,k))


# Night-line identity. 24-unit glyphs share a stroke grid even when they appear
# in a small map marker, an action key, or an oversize station emblem.
const ACC=Color("ef493b")
const HOT=Color("ff7051")
const BLACK=Color("100f16")
const BONE=Color("fff6e8")
const HAZE=Color("beb7b0")
const SHEET=Color("17161e")
const BLUEGRAY=Color("9fafc1")
const AQUA=Color("78ead4")
const SIGNALS=["squad","learn","gear","bag","journal","map","settings"]
const GLYPHS={
 "camp":[[-8,8,7,10],[-7,10,8,8],[-3,5,-7,2,-7,-4,-4,-1,0,-10,2,-5,2,-2,6,-5,8,0,6,4,1,6,-3,5]],
 "sword":[[-8,8,-3,3],[-7,-1,1,7],[-5,1,5,-9,10,-10,9,-5,-1,5],[-10,6,-6,10]],
 "mountain":[[-11,8,-2,-7,0,-4,4,-10,11,8,-11,8],[-7,1,-2,-2,0,0,3,-4,7,-1]],
 "bell":[[-9,6,-7,3,-6,-4,-4,-7,0,-9,4,-7,6,-4,7,3,9,6,-9,6],[-3,9,3,9],[-3,-10,3,-10]],
 "mask":[[-10,-7,-6,-5,0,-7,6,-5,10,-7,8,1,3,8,1,7,0,9,-1,7,-3,8,-8,1,-10,-7],[-6,-1,-3,1,-2,1],[2,1,3,1,6,-1]],
 "lock":[[-8,-1,8,-1,8,9,-8,9,-8,-1],[-5,-1,-5,-6,-3,-9,3,-9,5,-6,5,-1],[0,3,0,6]],
 "screen":[[-10,-7,10,-7,10,6,-10,6,-10,-7],[-4,9,4,9],[0,6,0,9]],
 "focus":[[-6,-9,-10,-9,-10,-5],[5,-9,10,-9,10,-5],[-6,9,-10,9,-10,5],[5,9,10,9,10,5],[-6,0,-2,-4,2,-4,6,0,2,4,-2,4,-6,0]],
 "go":[[-6,-9,8,0,-6,9,-6,-9]],
 "clock":[[-9,-4,-5,-8,0,-9,5,-8,9,-4,9,4,5,8,0,9,-5,8,-9,4,-9,-4],[0,-6,0,0,5,3]],
 "cross":[[-7,-7,7,7],[-7,7,7,-7]],
 "replay":[[-9,0,-7,-5,-3,-8,3,-8,8,-4,9,2,5,7,0,9,-5,7],[-10,-6,-9,0,-3,-2]],
 "rhythm":[[-10,0,-8,0],[-6,-4,-6,3],[-2,-8,-2,7],[2,-5,2,5],[6,-8,6,7],[10,-3,10,3]],
 "flurry":[[-9,9,-5,-2,4,-9,1,-3,-9,9],[-1,9,9,-2],[7,8,10,5]],
 "gem":[[-10,-2,-5,-8,5,-8,10,-2,0,10,-10,-2,10,-2],[-4,-2,0,10,4,-2,0,-8,-4,-2]],
 "level":[[-8,3,0,-5,8,3],[-8,9,0,1,8,9],[-8,-3,0,-11,8,-3]],
 "snow":[[0,-10,0,10],[-9,-5,9,5],[9,-5,-9,5],[-3,-8,0,-5,3,-8],[-3,8,0,5,3,8],[-8,-2,-5,-3,-5,-6],[8,2,5,3,5,6],[8,-2,5,-3,5,-6],[-8,2,-5,3,-5,6]],
 "tip":[[-8,-2,-8,-5,-5,-9,5,-9,8,-5,8,-2,1,3,0,5],[0,8,0,10]],
 "claw":[[-10,5,-6,-4,-3,-5,-4,0,-10,5],[-4,8,0,-6,4,-9,2,-1,-4,8],[2,10,6,-3,10,-6,8,2,2,10]],
 "stairs":[[-10,9,-10,4,-5,4,-5,0,0,0,0,-5,5,-5,5,-9,10,-9],[9,-3,9,6,0,6]],
 "flag":[[-8,10,-6,-9,8,-9,5,-4,8,1,-6,1]],
 "tent":[[-10,8,0,-9,10,8,-10,8],[-4,8,0,1,4,8]],
 "next":[[-5,-8,4,0,-5,8]],"prev":[[5,-8,-4,0,5,8]],"minus":[[-7,0,7,0]],
 "wind":[[-10,-3,2,-3,4,-5,4,-7,2,-9,0,-9,-2,-7],[-7,1,7,1,10,-2,10,-5],[0,5,5,5,7,7,5,9,2,9]],
 "archive":[[-10,-7,-4,-7,-2,-9,3,-9,5,-7,10,-7,10,8,-10,8,-10,-7],[-7,-3,7,-3],[-4,1,4,1]],
 "soundoff":[[-9,-3,-5,-3,1,-9,1,9,-5,3,-9,3,-9,-3],[5,-3,10,3],[5,3,10,-3]],
 "blade":[[-9,9,-2,2],[0,5,-5,0],[-2,-2,5,-9,10,-10,9,-5,2,2]],
 "cut":[[-10,8,8,-10,6,-3,-7,9,-10,8],[-9,-3,-2,-10],[2,9,10,1]],
 "guard":[[-9,-6,0,-10,9,-6,8,2,5,7,0,10,-5,7,-8,2,-9,-6],[0,-6,0,6]],
 "gear":[[-9,-6,-4,-10,0,-6,4,-10,10,-6,6,-1,6,8,-6,8,-6,-1,-9,-6],[-5,4,5,4],[-4,-9,-2,-3,0,-2,3,-4,4,-9]],
 "journal":[[-9,-8,-3,-9,0,-7,4,-9,10,-8,10,8,4,7,0,9,-4,7,-9,8,-9,-8],[0,-6,0,8],[4,-5,4,0,6,-1,7,0,7,-6]],
 "bag":[[-9,8,-9,-3,-6,-7,6,-7,9,-3,9,8,6,10,-6,10,-9,8],[-4,-8,-3,-10,3,-10,4,-8],[-5,8,-5,2,5,2,5,8],[-5,-2,5,-2]],
 "shop":[[-10,-3,-7,-9,7,-9,10,-3,8,0,4,0,2,-2,0,0,-2,0,-4,-2,-6,0,-8,0,-10,-3],[-8,1,-8,9,8,9,8,1],[-4,9,-4,4,1,4,1,9]],
 "map":[[-10,-7,-3,-10,3,-7,10,-10,10,6,3,9,-3,6,-10,9,-10,-7],[-3,-10,-3,6],[3,-7,3,9]],
 "squad":[[-10,9,-9,6,-3,3,3,3,9,6,10,9],[-5,-6,-3,-9,3,-9,5,-6,4,-2,1,0,-1,0,-4,-2,-5,-6]],
 "learn":[[-1,-11,2,-3,10,-1,3,2,1,10,-2,3,-10,1,-3,-2,-1,-11],[6,-8,10,-8],[8,-10,8,-6]],
 "heal":[[-3,-9,3,-9,3,-3,9,-3,9,3,3,3,3,9,-3,9,-3,3,-9,3,-9,-3,-3,-3,-3,-9]],
 "pulse":[[-10,0,-6,0,-3,-7,1,8,4,-3,6,0,10,0]],
 "shock":[[2,-10,-8,2,-1,2,-4,10,9,-3,2,-3,5,-10,2,-10]],
 "exit":[[1,-9,-8,-9,-8,9,1,9],[-3,0,10,0],[5,-5,10,0,5,5]],
 "arrow":[[-9,0,9,0],[2,-7,9,0,2,7]],
 "back":[[9,0,-9,0],[-2,-7,-9,0,-2,7]],
 "skip":[[-9,-7,-1,0,-9,7,-9,-7],[0,-7,8,0,0,7,0,-7],[10,-8,10,8]],
 "run":[[-10,5,-5,5,-1,0,-4,-5,0,-9,6,-3,10,-3],[-3,-6,-7,-5,-10,-1],[-1,0,5,3,3,10]],
 "relay":[[-9,-2,-9,-8,-3,-8],[3,-8,9,-8,9,-2],[9,3,9,9,3,9],[-3,9,-9,9,-9,3],[-6,0,6,0]],
 "compass":[[-7,9,-3,-3,8,-10,4,3,-7,9],[-3,-3,4,3]],
 "marker":[[-6,9,-6,-10],[-6,-9,8,-9,5,-5,8,-1,-6,-1]],
 "pin":[[0,10,-6,2,-8,-2,-7,-6,-3,-9,3,-9,7,-6,8,-2,6,2,0,10]],
 "talk":[[-9,-7,6,-7,10,-4,10,3,6,6,-1,6,-6,10,-5,6,-9,6,-9,-7]],
 "unit":[[-8,-7,-4,-4,4,-4,8,-7],[0,-4,0,1],[-8,7,-4,4,4,4,9,7]],
 "check":[[-9,-1,-3,6,10,-8]],
 "plus":[[-7,0,7,0],[0,-7,0,7]],
 "pause":[[-4,-8,-4,8],[4,-8,4,8]],
 "train":[[-8,6,-8,-7,-5,-10,5,-10,8,-7,8,6,-8,6],[-8,-1,8,-1],[-5,6,-8,10],[5,6,8,10],[0,-6,0,-1]],
 "gate":[[-10,9,-10,4,-7,4,-7,0,-3,0,-3,-4,1,-4,1,-8,9,-8],[5,-2,9,-2,9,6,3,6]],
 "item":[[-4,-9,4,-9,4,-5,2,-5,2,-3,7,2,7,6,4,9,-4,9,-7,6,-7,2,-2,-3,-2,-5,-4,-5,-4,-9],[-6,2,6,2]],
 "chip":[[-7,-7,7,-7,7,7,-7,7,-7,-7],[-3,10,-3,7],[3,10,3,7],[-3,-10,-3,-7],[3,-10,3,-7],[-10,0,-7,0],[10,0,7,0],[-2,-2,2,-2,2,2,-2,2,-2,-2]],
 "save":[[-9,-9,5,-9,9,-5,9,9,-9,9,-9,-9],[-4,-8,-4,-3,4,-3,4,-8],[-5,9,-5,2,5,2,5,9]],
 "box":[[-9,-5,-6,-8,6,-8,9,-5,9,7,-9,7,-9,-5],[-9,-1,-2,-1,-2,2,2,2,2,-1,9,-1]],
 "sound":[[-9,-3,-5,-3,1,-9,1,9,-5,3,-9,3,-9,-3],[5,-4,7,-1,7,1,5,4],[8,-7,11,-2,11,2,8,7]],
 "target":[[-10,0,-5,0],[5,0,10,0],[0,-10,0,-5],[0,5,0,10]],
 "settings":[[-8,-4,-8,-8,-4,-8,0,-10,4,-8,8,-8,8,-4,10,0,8,4,8,8,4,8,0,10,-4,8,-8,8,-8,4,-10,0,-8,-4]],
 "book":[[-7,7,-7,-10,7,-10,7,6,-6,6,-7,7,-6,9,7,9],[-3,-5,4,-5],[-3,-1,1,-1]],
 "spark":[[-10,6,-4,1,-1,3,9,-9,5,1,1,0,-10,6]],
 "cash":[[-8,-5,0,-9,8,-5,8,5,0,9,-8,5,-8,-5],[3,-3,-1,-3,-3,-1,-3,1,-1,3,3,3]],
 "auto":[[-8,4,-8,-5,0,-10,8,-5,8,4,0,9,-3,7],[-9,0,-8,4,-4,2],[-2,-3,3,0,-2,3,-2,-3]]
}
func glyph(key,x,y,size=24.,tint=WHITE,weight=2.1):
	var k=size/24.
	var q=Vector2(x,y)
	for path in GLYPHS.get(key,GLYPHS.learn):
		var line=PackedVector2Array()
		for j in range(0,path.size(),2):
			line.append(q+Vector2(path[j],path[j+1])*k)
		draw_polyline(line,tint,maxf(1.15,k*weight),true)
	match key:
		"talk":
			for i in [-1,0,1]:draw_circle(q+Vector2(4.*i,-.3)*k,1.33*k,tint,true,-1.,true)
		"train":
			for i in [-1,1]:draw_circle(q+Vector2(4.*i,3.)*k,1.2*k,tint)
		"pin","settings","target":draw_arc(q+Vector2(0.,-2.5 if key=="pin" else 0.)*k,k*({"pin":2.6,"settings":3.7,"target":7.6}[key]),0.,TAU,24,tint,k*weight,true)
		"run":draw_circle(q+Vector2(4.,-9.)*k,2.45*k,tint)
func wing(x,y,size=29.,col=ACC):
	var v=Vector2(x,y)
	var k=size/32.
	shape([v+Vector2(-17,-10)*k,v+Vector2(16,-16)*k,v+Vector2(11,-9)*k,v+Vector2(-8,-2)*k],col)
	shape([v+Vector2(-6,1)*k,v+Vector2(10,-6)*k,v+Vector2(3,5)*k,v+Vector2(-13,10)*k],col)
	tri(v+Vector2(-12,13)*k,v+Vector2(0,8)*k,v+Vector2(-8,17)*k,col)
func tape(x,y,w,h,col,notch=12.,lift=3.):
	shape([Vector2(x+notch,y+lift),Vector2(x+w,y),Vector2(x+w-notch*.78,y+h-lift*.37),Vector2(x,y+h)],col)
func dots(origin,cols,rows,step,tint,fade_x=true):
	for j in rows:
		for i in cols:
			var rad=minf(2.8,step*.29)*(1.-float(i)/cols if fade_x else 1.-float(j)/rows)
			if rad>.48:draw_circle(origin+Vector2((i+.5*(j%2))*step,j*step),rad,tint)
func keycap(name,x,y,w=24.,tint=BONE,bg=BLACK):
	tape(x,y,w,22.,tint,4.,.66)
	center(name,x+1,y+16.5,w-2,16,bg,small)
func tag_hint(text,x,y,cap=330.):
	var w=minf(cap,strong.get_string_size(text,HORIZONTAL_ALIGNMENT_LEFT,-1,17).x+38.)
	x=clampf(x-w*.5,10.,1590.-w)
	tape(x+3.,y+4.,w,35.,ACC,9.)
	tape(x,y,w,35.,BLACK,9.)
	center(text,x+10,y+24,w-20.,17,BONE,strong)

# Field guide typography and common printed motifs.
const RICE=Color("f7f2e6")
const CARBON=Color("0d111b")
const CHALK=Color("bbc8d5")
const GLACIER=Color("85e0ee")
const GILT=Color("fbd087")
const DUSK=Color("161f2c")
const METAL=Color("75879b")
const PUNCH=Color("f45142")
const PALE=Color("f9e1bd")

func kite(p,r,color,stretch=1.):
	shape([p+Vector2(1,-r),p+Vector2(r*stretch,-1),p+Vector2(-1,r),p+Vector2(-r*stretch,1)],color)
func cutstar(p,r,color):
	var vs=[]
	for k in 8:
		var ray=Vector2.UP.rotated(k*PI/4.+.162)
		vs.append(p+ray*(r if k%2==0 else r*.294))
	shape(vs,color)
func flare_mark(p,r,color,moon=true):
	if moon:
		draw_arc(p,r*.755,-1.129,1.071,28,color,r*.067,true)
		draw_arc(p,r*.755,1.989,4.161,28,color,r*.067,true)
	for j in 4:
		var dir=Vector2.UP.rotated(.187+PI*.5*j)
		var ort=dir.orthogonal()
		shape([p+dir*r,p+(dir*.07+ort*.178)*r,p+(dir*.17-ort*.021)*r,p-ort*r*.145+dir*.127*r],color)
	draw_circle(p,r*.066,color,true,-1.,true)
func brush(rect,c,margin=12.,rise=4.):
	rise=clampf(rise,-rect.size.y*.72,rect.size.y*.72)
	margin=clampf(margin,0.,rect.size.x*.48)
	var p=rect.position;var q=rect.end
	shape([p+Vector2(margin,rise),Vector2(q.x,p.y),q-Vector2(margin*.68,rise*.26),Vector2(p.x,q.y)],c)
func pick_stroke(x,y,w,h,live,bright=false):
	if not live:return
	var p=Vector2(x,y)
	var cut=clampf(h*.342,11.,24.)
	brush(Rect2(x-7.,y+6.,w+.5,h-1.),CARBON,cut,5.)
	brush(Rect2(x-1.,y+3.,w+15.,h+1.),RICE if not bright else GLACIER,cut+10.,7.)
	brush(Rect2(x+4.,y-2.,w,h),ACC,cut,4.)
	tri(p+Vector2(w*.63,h-2.),p+Vector2(w+14.,h-10.),p+Vector2(w-14.,h-7.),ACC)
	shape([p+Vector2(-14.,h+5.),p+Vector2(cut-15.,6.),p+Vector2(cut-10.,5.),p+Vector2(-11.,h+5.)],ACC)
func dash_line(a,b,tint=METAL,width=1.5,dash=5.,gap=6.):
	var step=dash+gap
	var n=floori(a.distance_to(b)/step)
	var u=a.direction_to(b)
	for i in n:draw_line(a+u*step*i,a+u*(step*i+dash),tint,width,true)
func meter(x,y,width,height,amount,tint,back=Color("394352"),slant_size=3.6):
	var k=clampf(amount,.0,1.)
	slant(Rect2(x,y,width,height),back,slant_size)
	if k>.001:slant(Rect2(x,y,maxf(slant_size+1.,width*k),height),tint,slant_size)
func tab_key(code,x,y,caption="",selected=false):
	var w=maxf(25.,small.get_string_size(str(code),0,-1,17).x+14.)
	var tint=RICE if not selected else GILT
	brush(Rect2(x-1,y-20,w+2,25),alpha(CARBON,.84),5.,1.)
	brush(Rect2(x,y-21,w,23),tint,5.,1.)
	center(str(code),x+1,y-3.,w-2.,16,CARBON,small)
	if caption!="":txt(caption,x+w+9.,y,17,tint,-1,0,strong,true)
	return w
func dimension(text,font_used,size):
	return font_used.get_string_size(str(text),0,-1,size).x
func staff_print(hero,rect,colour=ACC,face=0):
	# Registration marks are silhouettes made from the portrait's own alpha.
	var tex=portraits[hero][face]
	var dir=Vector2(10.,8.)
	draw_texture_rect(tex,Rect2(rect.position+dir*1.81,rect.size),false,Color(.039,.044,.068,.67))
	draw_texture_rect(tex,Rect2(rect.position+dir,rect.size),false,Color(colour.r*3.2,colour.g*1.46,colour.b,1.))
	draw_texture_rect(tex,Rect2(rect.position-Vector2(5.,2.),rect.size),false,Color(1.627,1.636,1.723,.967))
	draw_texture_rect(tex,rect,false,Color.WHITE)
func portrait_orbit(pos,r,tint,seed_value=.0):
	draw_arc(pos,r,.26+seed_value,4.35+seed_value,104,alpha(tint,.541),1.9,true)
	draw_arc(pos,r+12.,3.57+seed_value,5.77+seed_value,76,alpha(tint,.62),1.3,true)
	draw_arc(pos,r-13.,4.61+seed_value,5.917+seed_value,43,alpha(tint,.937),5.7,true)
	for j in 64:
		var v=Vector2.UP.rotated(TAU*j/64.+seed_value)
		if v.x>.8:continue
		var extent=16. if j%8==0 else (9. if j%2==0 else 4.)
		draw_line(pos+v*(r+4.),pos+v*(r+4.+extent),alpha(tint,.662),1.873 if j%8==0 else 1.37,true)
		if j%16==0:cutstar(pos+v*(r+34.),13.,tint)
func action_pill(icon,x,y,w,title,on=true,sz=22):
	if on:pick_stroke(x,y,w,48.,true)
	glyph(icon,x+32.,y+25.,25.,RICE if on else CHALK,2.31)
	txt(title,x+58.,y+33.,sz,RICE if on else CHALK,w-71.,0,heavy if on else strong)
func index_badge(tag,x,y,accent=ACC):
	brush(Rect2(x-6,y-22,40,30),accent,7.,1.)
	center(tag,x-3,y+1,34,24,RICE,display)
func page_mark(icon,title,english,x=72.,y=109.):
	glyph(icon,x+20.,y-14.,46.,ACC,2.03)
	txt(title,x+61.,y,46,RICE,-1,0,heavy,true)
	var end=x+68.+dimension(title,heavy,46)
	ln(end+15.,y+1,end+31.,y-34.,alpha(GLACIER,.83),2.06)
	num(english,end+48.,y-5.,22,alpha(CHALK,.92))
func corner_back(op="back",px=1513.,py=64.,pad=false):
	var h=clickable(Rect2(px-58,py-27,111,54),op)
	brush(Rect2(px-60,py-21,112,43),ACC if h else alpha(CARBON,.88),12.,3.)
	glyph("back",px-31,py+1,23,RICE)
	center("B" if pad else "ESC",px-16,py+8,50,21,RICE,small)
func table_row(x,y,w,h,on,icon,text,value="",soft=false):
	if on:pick_stroke(x,y,w,h,true)
	var color=RICE if on else (BLUEGRAY if soft else PAPER)
	if icon!="":glyph(icon,x+34.,y+h*.51,h*.463,color,2.1)
	txt(text,x+(62. if icon!="" else 23.),y+h*.5+9.,25 if on else 23,color,w*.57,0,heavy if on else strong)
	if value!="":right(value,x+w*.574,y+h*.5+8.,w*.426-40.,20,color,strong)
