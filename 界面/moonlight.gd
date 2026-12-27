## Drawing primitives shared by the exploration, atlas and combat canvases.
## All coordinates use the game's 1600 x 900 design size.
extends RefCounted

const INK=Color("101525")
const DEEP=Color("0c1221")
const BLUE=Color("23334d")
const IVORY=Color("fcf6e8")
const GOLD=Color("f3d398")
const FAINT=Color("abb9cf")
const LIGHT=Color("a3dedc")
const LINE=Color("8697b15a")
const SERIF=["Noto Serif SC","Source Han Serif SC","STZhongsong","Songti SC","SimSun","Microsoft YaHei"]

static func heading_font():
	var face=SystemFont.new()
	face.font_names=PackedStringArray(SERIF)
	face.font_weight=600
	return face

static func wash(d,r,first,last,across=true):
	var a=r.position
	var b=Vector2(r.end.x,a.y)
	var c=r.end
	var e=Vector2(a.x,c.y)
	var colors=[first,last,last,first] if across else [first,first,last,last]
	d.draw_polygon(PackedVector2Array([a,b,c,e]),PackedColorArray(colors))

static func star(d,p,r,c):
	var vs=PackedVector2Array()
	for i in 8:
		var v=Vector2.from_angle(PI*.25*i)
		vs.append(p+v*(r if i%2==0 else r*.295)*Vector2(.78,1.))
	d.draw_colored_polygon(vs,c)

static func moon(d,p,r,c):
	# Two arcs with the same end points leave the sky visible inside the crescent.
	var v=PackedVector2Array()
	var rotation=-.80
	var span=1.39
	var off=Vector2.from_angle(rotation)*.55
	var upper=Vector2.from_angle(rotation+span)-off
	for j in 33:
		v.append(p+Vector2.from_angle(rotation+span+(TAU-2.*span)*j/32.)*r)
	var turn=atan2(sin(span),cos(span)-.55)
	for j in range(1,32):
		v.append(p+(off+Vector2.from_angle(rotation-turn-(TAU-2.*turn)*j/32.)*upper.length())*r)
	d.draw_colored_polygon(v,c)
	v.append(v[0])
	d.draw_polyline(v,c,.72,true)
	star(d,p+Vector2(.34,-.27)*r,.38*r,c)

static func seal(d,p,s,c):
	moon(d,p,s*.65,c)
	d.draw_arc(p,s,-1.77,.86,32,Color(c,c.a*.67),1.15,true)
	d.draw_arc(p,s,1.40,4.12,40,Color(c,c.a*.67),1.15,true)
	star(d,p+Vector2.from_angle(1.13)*s,s*.18,c)
	star(d,p+Vector2.from_angle(-1.97)*s,s*.115,c)
	d.draw_circle(p+Vector2(.79,-.69)*s,s*.063,c,true,-1.,true)

static func sky(d,r,opacity=1.):
	var p=r.position
	var w=r.size.x
	var h=r.size.y
	var coords=[[.05,.34,1.3],[.12,.14,1.7],[.20,.43,1.1],[.33,.16,1.1],[.44,.33,1.7],[.53,.74,1.2],[.62,.41,1.1],[.68,.25,2.7],[.76,.54,1.3],[.82,.12,1.5],[.91,.36,3.6],[.96,.61,1.35],[.69,.82,1.65],[.87,.78,1.1],[.47,.88,1.]]
	for q in coords:
		var at=p+Vector2(w*q[0],h*q[1])
		var c=Color(GOLD,opacity*(.50 if q[2]>2. else .27))
		if q[2]>2.:star(d,at,q[2],c)
		else:d.draw_circle(at,q[2]*.71,c,true,-1.,true)

static func curtain(d,width):
	# Confine the contrast layer to the text column, leaving the scene unobstructed.
	d.draw_rect(Rect2(0,0,1600,900),Color("070e1e38"))
	wash(d,Rect2(0,0,width,900),Color("0f1729fc"),Color("111a2bec"))
	wash(d,Rect2(width,0,218,900),Color("111a2bec"),Color("111a2b00"))
	wash(d,Rect2(0,0,width,322),Color("2d3c5d64"),Color("2d3c5d00"),false)
	var p=Vector2(width*.57,-width*.62)
	for k in [0.,9.]:
		d.draw_arc(p,width*.90+k,.99,2.25,72,Color(GOLD,.095 if k==0. else .04),1.,true)
	sky(d,Rect2(0,0,width,164))
	wash(d,Rect2(0,708,width,192),Color("080e1b00"),Color("080e1b6b"),false)

static func strip(d,r,active=true):
	var c=GOLD if active else LIGHT
	wash(d,r,Color(c,.17 if active else .09),Color(c,.0))
	d.draw_line(r.position+Vector2(0,6),Vector2(r.position.x,r.end.y-6),c,2.,true)

static func key(d,face,label,p,opacity=1.,sz=16):
	var w=maxf(30.,face.get_string_size(label,HORIZONTAL_ALIGNMENT_LEFT,-1,sz).x+16.)
	var r=Rect2(p.x,p.y-15.,w,29.)
	d.draw_rect(r,Color(INK,.64*opacity))
	d.draw_rect(r,Color(FAINT,.52*opacity),false,1.,true)
	d.draw_string(face,Vector2(p.x,p.y+sz*.34).round(),label,HORIZONTAL_ALIGNMENT_CENTER,w,sz,Color(IVORY,opacity))
	return w

static func icon(d,name,p,r,c):
	# Single-weight pen icons. Each path is described on a 24-unit grid.
	var paths=[]
	var rings=[]
	var stroke=maxf(1.3,r*.135)
	match name:
		"walk":
			paths=[[-9,8,0,-10,9,8,0,4,-9,8],[0,-8,0,3]]
		"map":
			paths=[[-10,-7,-4,-10,4,-7,10,-10,10,7,4,10,-4,7,-10,10,-10,-7],[-4,-10,-4,7],[4,-7,4,10]]
		"bag":
			paths=[[-9,8,-9,-3,-7,-7,7,-7,9,-3,9,8,7,10,-7,10,-9,8],[-4,-7,-3,-10,3,-10,4,-7],[-9,-2,-3,1,3,1,9,-2],[-2,0,-2,4,2,4,2,0]]
		"sword":
			paths=[[-6,3,6,-9,10,-10,9,-6,-3,6],[-9,0,0,9],[-5,5,-10,10],[-8,10,-10,8]]
		"settings":
			rings=[[0,0,3.2],[0,0,8.]]
			for a in 8:
				var u=Vector2.from_angle(a*PI*.25)
				paths.append([u.x*8.,u.y*8.,u.x*11.,u.y*11.])
		"book":
			paths=[[-8,8,-8,-7,-6,-10,8,-10,8,6,-6,6,-8,8,-6,10,8,10],[-3,-10,-3,0,0,-2,3,0,3,-10]]
		"restart":
			paths=[[-10,-8,-10,-2,-4,-2]]
			d.draw_arc(p,r*.77,-2.84,2.44,36,c,stroke,true)
		"exit":
			paths=[[-1,-10,-9,-10,-9,10,-1,10],[-3,0,10,0],[5,-5,10,0,5,5]]
		"coin":
			rings=[[0,0,9.5]]
			paths=[[0,-6,4,0,0,6,-4,0,0,-6]]
		"herb":
			paths=[[-2,-5,-2,-8,-4,-8,-4,-10,4,-10,4,-8,2,-8,2,-5,8,2,8,7,5,10,-5,10,-8,7,-8,2,-2,-5],[-7,2,-2,3,3,1,7,2]]
		"rest":
			moon(d,p,r*.82,c)
			return
		"feather":
			paths=[[-10,10,5,-5],[-5,5,-5,-2,0,-8,9,-10,8,-2,5,1,1,1,2,3,-1,5,-5,5]]
		"lamp":
			paths=[[-8,-5,0,-9,8,-5,-8,-5],[-6,-4,-5,6,5,6,6,-4],[-7,9,7,9],[0,-9,0,-12]]
			star(d,p+Vector2(0,1),r*.33,c)
		"bell":
			paths=[[-9,5,-6,1,-5,-5,-3,-8,3,-8,5,-5,6,1,9,5,-9,5],[-3,8,0,10,3,8],[0,-8,0,-11]]
		"crystal":
			paths=[[-10,-3,-5,-8,5,-8,10,-3,0,10,-10,-3,10,-3],[-4,-3,0,10,4,-3,0,-8,-4,-3]]
		"letter":
			paths=[[-10,-7,10,-7,10,7,-10,7,-10,-7],[-10,-6,0,2,10,-6]]
		"key":
			rings=[[4,-4,5.4]]
			paths=[[0,0,-9,9],[-7,7,-4,10],[-4,4,-2,6]]
		"chest":
			paths=[[-10,8,-10,-5,-7,-8,7,-8,10,-5,10,8,-10,8],[-10,-1,10,-1],[-2,-1,-2,3,2,3,2,-1]]
		"pin":
			rings=[[0,-3,3.1]]
			paths=[[-7,-1,-7,-5,-4,-9,0,-10,4,-9,7,-5,7,-1,0,10,-7,-1]]
		"clock":
			rings=[[0,0,9.4]]
			paths=[[0,-6,0,0,4,3]]
		"sound":
			paths=[[-10,-3,-6,-3,-1,-8,-1,8,-6,3,-10,3,-10,-3]]
			for v in [.47,.80]:d.draw_arc(p,r*v,-1.,1.,21,c,stroke,true)
		_:
			star(d,p,r*.78,c)
			return
	for ring in rings:
		d.draw_arc(p+Vector2(ring[0],ring[1])*r/12.,ring[2]*r/12.,0.,TAU,32,c,stroke,true)
	for path in paths:
		var points=PackedVector2Array()
		for i in range(0,path.size(),2):points.append(p+Vector2(path[i],path[i+1])*r/12.)
		d.draw_polyline(points,c,stroke,true)

