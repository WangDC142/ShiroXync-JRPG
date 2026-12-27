extends Node3D
## Shared timber joinery and props. Dimensions are in metres, +Z faces the street.
const WOOD="ad7853"
const DARK="674538"
const GOLD="e8b662"
const IVORY="ffebbd"
const INK="243338"
const BOOKS=["a64531","3a716f","c39458","664655","486181","734034"]
var cache={}
var blocks=[]
var inside=false
var ink_font
var rng=RandomNumberGenerator.new()
var base:Node3D
var fireflies=[]
var windows=[]
var lamps=[]
var swing=[]
var cuts=[]
var hands=[]
var room_w=6.
var room_d=4.
var tint="386e70"
var hero
var lens
var fittings=[]
var clock=0.

func _init():
	base=self
	rng.seed=41723

func frame(x,y,z,ang=0.):
	var n=Node3D.new()
	base.add_child(n)
	n.position=Vector3(x,y,z)
	n.rotation.y=ang
	return n

func material(c,tex="",glow=0.):
	var key=str([c,tex,glow])
	if cache.has(key):return cache[key]
	var m=StandardMaterial3D.new()
	m.albedo_color=Color(c)
	if inside and tex=="barnwood":tex="oak"
	m.roughness=.85
	if tex!="":
		if tex in ["wall","lime","oak","barnwood","woven","sackcloth"]:
			m.uv1_triplanar=true
			m.uv1_scale=Vector3.ONE*({"lime":.47,"wall":.47,"woven":3.4,"sackcloth":1.41}.get(tex,.72))
		m.albedo_texture=load(preload("res://程序/系统/资源路径.gd").surface(tex+".png"))
		m.texture_filter=BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	if glow>0. or not inside:
		m.emission_enabled=true
		m.emission=Color(c)
		m.emission_texture=m.albedo_texture
		m.emission_energy_multiplier=glow if glow>0. else .31
		if not inside and glow==0.:fittings.append(m)
	cache[key]=m
	return m

func part(mesh,x,y,z,c,tex="",glow=0.):
	var n=MeshInstance3D.new()
	n.mesh=mesh
	n.position=Vector3(x,y,z)
	n.material_override=material(c,tex,glow)
	base.add_child(n)
	return n

func box(x,y,z,w,h,d,c=WOOD,tex="",glow=0.):
	var m=BoxMesh.new()
	m.size=Vector3(w,h,d)
	return part(m,x,y,z,c,tex,glow)

func orb(x,y,z,w,h,d,c,glow=0.):
	var m=SphereMesh.new()
	m.radial_segments=10
	m.rings=5
	var n=part(m,x,y,z,c,"",glow)
	n.scale=Vector3(w,h,d)
	return n

func drum(x,y,z,r,h,c,ratio=1.,tex="",glow=0.):
	var m=CylinderMesh.new()
	m.radial_segments=16
	m.top_radius=r*ratio
	m.bottom_radius=r
	m.height=h
	return part(m,x,y,z,c,tex,glow)

func hoop(x,y,z,r,t,c,lit=0.):
	var m=TorusMesh.new()
	m.inner_radius=r-t
	m.outer_radius=r+t
	m.rings=32
	m.ring_segments=6
	return part(m,x,y,z,c,"",lit)

func rod(a,b,w,c,tex="",lit=0.):
	var v=b-a
	var k=a.lerp(b,.5)
	var n=box(k.x,k.y,k.z,w,v.length(),w,c,tex,lit)
	n.quaternion=Quaternion(Vector3.UP,v.normalized())
	return n

func label3(s,x,y,z,size,color):
	var n=Label3D.new()
	n.font=ink_font
	n.font_size=52
	n.pixel_size=size/52.
	n.text=s
	n.modulate=Color(color)
	n.outline_size=5
	n.outline_modulate=Color("251816")
	n.position=Vector3(x,y,z)
	n.double_sided=false
	base.add_child(n)
	return n

func light(x,y,z,c,power,r):
	var n=OmniLight3D.new()
	base.add_child(n)
	n.position=Vector3(x,y,z)
	n.light_color=Color(c)
	n.light_energy=power
	n.omni_range=r
	n.omni_attenuation=1.35
	return n

func wall_lamp(x,y,z):
	box(x,y+.51,z,.047,.82,.047,DARK)
	for dy in [-.2,.19]:drum(x,y+dy,z,.196,.087,"825330",.8)
	drum(x,y,z,.138,.348,"ffd47e",1.1,"",1.85)
	for s in [-1,1]:box(x+s*.125,y,z+.07,.035,.4,.038,DARK)
	if inside:lamps.append(light(x,y-.15,z+.27,"ffb65f",2.1,3.9))

func solid(x,z,w,d):
	blocks.append([x,z,w*.5,d*.5,0.])
	if inside:contact(x,z,w,d)

func pot(x,y,z,r,c="a4553a"):
	drum(x,y+r*.64,z,r*.72,r*1.28,c,1.32)
	drum(x,y+r*1.24,z,r*1.04,.075,c)
	drum(x,y+r*1.3,z,r*.89,.024,"493728")
	for i in 9:
		var a=i*TAU/9.
		var stem=orb(x+cos(a)*r*.61,y+r*1.92,z+sin(a)*r*.61,r*.52,r*rng.randf_range(1.6,2.8),r*.35,["507447","89a444","3a684e"][i%3])
		stem.rotation=Vector3(sin(a)*.62,0,-cos(a)*.62)

func sack(x,y,z,r):
	drum(x,y+r*.82,z,r*.84,r*1.59,"bfa980",1.17,"sackcloth")
	orb(x,y+r*1.56,z,r*1.88,r*.74,r*1.84,"b59d73")
	drum(x,y+r*1.99,z,r*.21,r*.46,"b7986c",1.7)
	hoop(x,y+r*1.8,z,r*.25,.024,DARK)

func apples(x,y,z,r=.39):
	drum(x,y+r*.52,z,r*.8,r,"edb26c",1.23,"basket")
	for h in [.22,.93]:hoop(x,y+r*h,z,r*(.82+h*.16),.026,"73412a")
	for i in 12:
		var a=i*2.4
		var k=r*(.66 if i<8 else .31)
		orb(x+cos(a)*k,y+r*(1. if i<8 else 1.32),z+sin(a)*k,r*.5,r*.46,r*.51,["b43420","ed6329","d24523","e3a22b"][i%4])

func loaf(x,y,z,r=.32):
	orb(x,y+.107,z,r*2,.215,r*.97,"cb702c")
	for i in [-1,0,1]:
		var p=orb(x+i*r*.41,y+.196,z,.048,.029,r*.61,"ffe0a0")
		p.rotation.y=.42

func book(x,y,z,c):
	box(x,y+.045,z,.43,.075,.32,c)
	box(x,y+.05,z+.02,.405,.038,.311,IVORY)

func bottle(x,y,z,c,k=1.):
	drum(x,y+.135*k,z,.114*k,.27*k,c,.98,"",.08)
	drum(x,y+.31*k,z,.111*k,.084*k,c,.44)
	drum(x,y+.39*k,z,.048*k,.11*k,c)
	drum(x,y+.465*k,z,.052*k,.06*k,"d6aa68")
	drum(x,y+.16*k,z,.117*k,.091*k,IVORY)

func sword(x,y,z,h,angle):
	var old=base
	base=frame(x,y,z)
	base.rotation.z=angle
	box(0,.09*h,0,.113*h,.69*h,.05,"bef0f3","",.18)
	box(0,.1*h,.026,.031*h,.65*h,.024,"789597")
	box(0,-.25*h,0,.41*h,.075*h,.094,GOLD)
	box(0,-.394*h,0,.081*h,.23*h,.067,"742b23")
	orb(0,-.51*h,0,.12*h,.12*h,.11,GOLD)
	base=old

func sigil(x,y,z,r,c):
	for k in [1.,.73]:
		hoop(x,y,z,r*k,.018,c,.54).rotation.x=PI*.5
	for i in 6:
		var a=TAU*i/6.
		var b=a+TAU/3.
		rod(Vector3(x+cos(a)*r*.82,y+sin(a)*r*.82,z),Vector3(x+cos(b)*r*.82,y+sin(b)*r*.82,z),.024,c,"",.45)
		orb(x+cos(a)*r,y+sin(a)*r,z,.093,.093,.05,IVORY,.55)

func broom(x,y,z,h):
	rod(Vector3(x,y+.12,z),Vector3(x+.135,y+h,z),.052,"bc8051")
	drum(x,y+.19,z,.148,.36,"d7aa60",.44,"straw")
	drum(x,y+.305,z,.093,.05,"843729")

func table(x,z,w,d,h=.86,front=false):
	solid(x,z,w,d)
	for s in [-1,1]:
		for f in [-1,1]:box(x+s*(w*.5-.11),h*.46,z+f*(d*.5-.1),.129,h*.92,.13,"be885b","oak")
	box(x,h-.11,z,w-.12,.18,d-.07,DARK)
	box(x,h,z,w,.117,d,"f0bc84","oak")
	if front:
		box(x,h*.47,z+d*.5-.067,w-.12,h*.84,.128,"bf8958","barnwood")
		for i in range(4):box(x+(i-1.5)*(w-.23)/3,h*.45,z+d*.5+.013,.092,h*.84,.076,"82432a")
		box(x,.13,z+d*.5,w,.13,.12,GOLD,"oak")
		box(x,h-.118,z+d*.5,w,.036,.092,GOLD)

func rug(x,z,w,d,c):
	box(x,.014,z,w,.026,d,"9f6943")
	box(x,.032,z,w-.11,.018,d-.11,c,"woven")
	for s in [-1,1]:
		box(x+s*(w*.5-.174),.044,z,.057,.012,d-.26,"d9aa66")
		box(x,.044,z+s*(d*.5-.174),w-.26,.012,.052,"d9aa66")
		for i in 9:
			box(x+(i-4)*(w-.39)/9.,.031,z+s*(d*.5+.048),.098,.024,.154,"d9b582")
	for i in [-1,0,1]:
		box(x+i*w*.24,.049,z,.34,.015,.34,"e5b76d").rotation.y=PI*.25
		box(x+i*w*.24,.06,z,.21,.014,.21,c).rotation.y=PI*.25

func shelf(x,z,w,stock):
	solid(x,z,w,.62)
	box(x,1.38,z-.23,w,2.76,.17,"936345","barnwood")
	for s in [-1,1]:box(x+s*(w*.5-.062),1.38,z,.14,2.8,.55,"cb9562","oak")
	for row in 5:
		var y=.19+row*.59
		box(x,y,z,w+.09,.11,.59,"e6af78","oak")
		if row==4:break
		var count=int((w-.32)/(.16 if stock=="books" else .386))
		for i in count:
			var u=x+(i-(count-1)*.5)*(w-.32)/count
			var c=BOOKS[rng.randi_range(0,5)]
			match stock:
				"books":
					var h=rng.randf_range(.32,.506)
					box(u,y+.06+h*.5,z+.091,.127,h,.298,c)
					box(u,y+.127,z+.246,.117,.024,.019,GOLD)
				"bread":loaf(u,y+.06,z+.068,.184)
				"jars":bottle(u,y+.06,z+.067,["40988c","a54842","5584b5","c69642"][i%4],rng.randf_range(.7,.99))
				_:
					drum(u,y+.22,z+.057,.143,.326,"bc915d",1.,"oak")
					hoop(u,y+.32,z+.057,.143,.017,"554239")
	box(x,2.71,z,w+.21,.169,.71,"daa371","oak")
	pot(x-w*.29,2.8,z,.178)

func bed(x,z,c):
	solid(x,z,1.86,2.72)
	box(x,.26,z,1.86,.51,2.72,"c29362","oak")
	box(x,.59,z,1.77,.22,2.67,IVORY)
	box(x,.69,z+.32,1.849,.172,2.05,c,"woven")
	box(x,.79,z-.49,1.87,.092,.31,"f7d798")
	box(x,.75,z-1.32,1.96,1.43,.142,"c48f5d","oak")
	orb(x,.776,z-.958,1.31,.26,.592,"fff0ca")
	for s in [-1,1]:
		box(x+s*.88,.61,z-1.31,.15,1.51,.19,DARK)
		orb(x+s*.88,1.42,z-1.31,.205,.22,.205,GOLD)
		box(x+s*.73,.801,z+.42,.065,.022,1.813,GOLD)

func pane(x,z):
	box(x,2.08,z,1.87,2.47,.16,DARK)
	var glass=box(x,2.08,z+.104,1.59,2.19,.074,"ffdfa0","",.71)
	windows.append(glass)
	for i in 5:
		var u=x-.63+i*.314
		box(u,2.067,z+.146,.028,2.077,.022,"af8b64").rotation.z=.165*sin(i*5.)
	for i in [-1,0,1]:
		box(x+i*.464,2.08,z+.168,.054,2.2,.072,"91644a")
		box(x,2.08+i*.564,z+.169,1.64,.068,.083,"936344")
	for s in [-1,1]:
		box(x+s*.99,2.08,z+.14,.32,2.59,.26,tint)
		box(x+s*.99,1.75,z+.28,.33,.127,.075,GOLD)
	box(x,.91,z+.22,2.43,.134,.5,"e0a069","oak")
	pot(x-.61,.986,z+.244,.145)
	windows.append(light(x,2.25,z+.77,"ffda98",1.75,4.3))

func stove(x,z,forge):
	solid(x,z,2.56,1.54)
	box(x,1.74,z-.23,1.73,3.48,1.12,"c79972","wall")
	box(x,.73,z,2.56,1.46,1.46,"ddac80","wall")
	box(x,.624,z+.74,1.65,1.126,.08,"241816")
	for i in 11:
		var a=PI*i/10.
		box(x+cos(a)*.956,.59+sin(a)*.813,z+.83,.294,.357,.26,"c69367","wall").rotation.z=a+PI/2.
	box(x,1.63,z,2.69,.224,1.76,"bc8663","wall")
	for i in 8:
		var u=x+rng.randf_range(-.59,.59)
		orb(u,.231,z+.89,.285,.178,.28,"f96f22",1.6)
		fireflies.append(orb(u,.47,z+.89,.167,rng.randf_range(.34,.746),.199,"ffae35",1.72))
	light(x,.77,z+1.28,"ff8839",2.47,4.26)
	if forge:
		sword(x,2.43,z+.586,1.42,.89)
		sword(x,2.43,z+.61,1.42,-.89)
	else:
		for i in 4:loaf(x+(i-1.5)*.56,1.75,z+.54,.26)

func shell():
	var w=room_w
	var d=room_d
	box(0,-.33,0,2*w+.51,.52,2*d+.43,"997452","wall")
	var rows=roundi(d*4.)
	for i in rows:
		var z=-d+(i+.5)*2*d/rows
		var shift=rng.randf_range(-1.44,1.44)
		for j in 3:
			var a=-w if j==0 else (j-1.5)*w*.73+shift
			var b=w if j==2 else (j-.5)*w*.73+shift
			var timber=box((a+b)*.5,-.06,z,b-a-.012,.116,2*d/rows-.012,WOOD,"oak")
			var m=ShaderMaterial.new()
			m.shader=preload("res://特效/环境特效/house_floor.gdshader")
			m.set_shader_parameter("board_tone",Color(["d1ad89","dfbf98","d7ae83","cb9e7c"][rng.randi_range(0,3)]))
			m.set_shader_parameter("oak",load("res://地图/公共资源/贴图/木材/oak.png"))
			m.set_shader_parameter("extent",Vector2(w,d))
			timber.material_override=m
	box(0,1.91,-d,2*w+.37,3.89,.283,"e9c79a","lime")
	for y in [.17,1.04,3.7]:box(0,y,-d+.16,2*w+.4,.219,.264,"ba8257","oak")
	for i in range(-3,4):
		box(w*i/3.,1.91,-d+.156,.183,3.83,.258,"ae7654","oak")
	for s in [-1,1]:
		var x=s*w
		for i in 3:
			var h=[3.9,2.34,.81][i]
			var z=-d+(i+.5)*2*d/3.
			box(x,h*.5,z,.279,h,d*.667,"cfac83","lime")
			box(x,h,z,.413,.16,d*.667+.109,"aa7850","oak")
			box(x,h*.5,z+d/3.,.36,h+.09,.297,"905831","oak")
		box(x,.18,0,.449,.33,2*d+.32,"b78b6b","wall")
		box(s*(w+1.04)*.5,.228,d,w-1.06,.5,.316,"cc9a65","oak")
		box(s*(w+1.04)*.5,.516,d,w-1.06,.086,.36,GOLD,"oak")
		box(s*1.063,.46,d,.214,.966,.34,DARK)
		orb(s*1.063,.99,d,.244,.239,.244,GOLD,.12)
		wall_lamp(s*(w-.45),2.71,-.91)
		rod(Vector3(x,2.62,-d+.36),Vector3(x-s*1.22,3.74,-d+.36),.163,"895534","oak")
	box(0,-.018,d+.253,2.17,.14,.711,"e8bd89","oak")
	box(0,.061,d-.314,1.83,.03,.874,tint)
	for i in [-1,1]:
		rod(Vector3(i*.36,.09,d-.476),Vector3(0,.09,d-.216),.066,"ffd78c","",.45)
	for i in 2:box(0,3.84,-d+.11+i*.31,w*2+.61,.169,.203,"b78552","oak")
	for i in 24:
		var dust=orb(rng.randf_range(-w+.4,w-.4),rng.randf_range(.45,3.16),rng.randf_range(-d+.44,d-.5),.024,.023,.023,"ffd983",.8)
		hands.append([dust,dust.position])

func school():
	pane(4.13,-room_d+.163)
	shelf(-4.51,-room_d+.6,2.63,"books")
	box(0,2.21,-room_d+.31,5.59,2.48,.215,"915332","oak")
	box(0,2.21,-room_d+.44,5.33,2.24,.093,"194443")
	sigil(-1.18,2.22,-room_d+.51,.903,"a5e9d3")
	label3("水脉缓冲",1.12,2.71,-room_d+.525,.364,"efe8bc")
	for i in 3:
		for k in 9:
			var x=.12+k*.222
			rod(Vector3(x,1.72+i*.23+.09*sin(k),-room_d+.523),Vector3(x+.22,1.72+i*.23+.09*sin(k+1),-room_d+.523),.022,"e2e7cc")
	table(-.63,-2.28,2.79,.83,.98,true)
	book(-1.23,1.04,-2.28,"843d2b")
	bottle(.22,1.04,-2.28,"486267",.67)
	for x in [-3.85,0.,3.85]:
		for z in [-.38,1.92]:
			table(x,z,2.06,.726,.765)
			table(x,z+.667,1.28,.394,.408)
			for side in [-1,1]:
				box(x+.14+side*.177,.854,z,.348,.039,.432,IVORY).rotation.z=side*.069
				for j in 4:box(x+.14+side*.176,.882,z-.098+j*.058,.236,.008,.012,"907555")
			bottle(x-.674,.83,z-.13,"284353",.424)
			rod(Vector3(x-.674,.994,z-.13),Vector3(x-.56,1.34,z-.21),.034,IVORY)
			if x>3. and z>0.:
				for s in [-1,1]:
					box(x+.692+s*.096,.969,z,.24,.032,.296,"fff4cc").rotation.z=s*.58
				box(x+.23,.901,z+.057,.19,.031,.032,"fffae2")
			else:book(x+.675,.829,z,"824a36")
	rug(-.32,-1.97,4.05,1.82,tint)

func shop(id):
	var z=-room_d+.65
	pane(0,-room_d+.16)
	rug(0,1.23,4.3,2.84,tint)
	table(-.54,-.836,4.67,.973,.922,true)
	box(-.55,.624,-.309,1.31,.68,.061,tint)
	box(-.55,.34,-.26,1.32,.053,.042,GOLD)
	var left=-room_w+1.72
	var right=-left
	match id:
		"smith":
			stove(left,z,true)
			box(right,1.64,z,2.621,2.95,.236,"c69763","barnwood")
			for i in 5:sword(right+(i-2)*.467,1.729,z+.168,1.82,.0)
			sword(-1.24,1.105,-.767,1.36,PI*.5)
			drum(right,.384,1.28,.49,.774,"996442",.8,"oak")
			box(right,.883,1.28,1.43,.321,.61,"485358")
			drum(right-.883,.912,1.28,.166,.47,"7d9094",.03).rotation.z=PI*.5
			solid(right,1.28,1.89,.827)
			for s in [-1,1]:hoop(.74,1.102+s*.063,-.836,.29,.062,"a6b2b6")
		"herbal":
			shelf(left,z,2.83,"jars")
			shelf(right,z,2.83,"jars")
			table(-3.012,.367,.948,2.337,.922,true)
			for i in 4:
				for j in 2:
					var x=-3.212+j*.374
					var u=-.362+i*.507
					box(x,1.073,u,.352,.172,.463,"c0905a","oak")
					for k in 4:orb(x+(k%2)*.127-.064,1.171,u+floori(k/2.)*.174-.087,.152,.086,.2,["8c8d3d","b4904e","844357","5c8c54"][i])
			for i in 7:bottle(-2.31+i*.46,.992,-.88,["8a3136","337e71","a77927","386795"][i%4],rng.randf_range(.72,1.25))
			for i in 5:
				var x=right+(i-2)*.37
				rod(Vector3(x,3.71,-1.47),Vector3(x,2.78,-1.47),.024,GOLD)
				for s in [-1,0,1]:orb(x+s*.08,2.61,-1.47,.136,.601,.15,"6c903e").rotation.z=s*.28
			table(right,1.44,1.53,1.21,.66)
			pot(right,.735,1.44,.347)
		"bakery":
			stove(left,z,false)
			shelf(right,z,2.76,"bread")
			for j in 2:
				for i in 5:loaf(-2.31+i*.702,.983,-1.06+j*.416,.326)
			table(right,1.33,1.97,1.41,.772)
			drum(right,.918,1.33,.599,.171,"d78a3e")
			for i in range(-2,3):
				for s in [-1,1]:box(right+i*.18,1.018,1.33,.05,.046,.84,"ffe19c").rotation.y=.75*s
		"inn":
			shelf(left,z,2.68,"casks")
			bed(right,-1.917,tint)
			box(right-1.32,1.37,-2.32,.166,2.75,3.52,"bb8051","barnwood")
			solid(right-1.32,-2.32,.166,3.52)
			book(-.78,.99,-.83,"a33e26")
			drum(.66,1.141,-.83,.162,.312,GOLD,.41)
			orb(.66,1.343,-.83,.133,.137,.133,GOLD)
			table(-3.84,1.42,1.76,1.12,.75)
			loaf(-3.72,.816,1.42)
			bottle(-4.29,.82,1.46,"5f8349")
			for s in [-1,1]:table(-3.84,1.42+s*.937,1.16,.47,.41)
	for s in [-1,1]:
		pot(s*(room_w-.51),0,room_d-.78,.33)
		solid(s*(room_w-.51),room_d-.78,.649,.65)

func home():
	pane(1.4,-room_d+.17)
	bed(-3.34,-1.638,"326475")
	rug(-.664,1.071,3.83,2.891,"933f35")
	table(1.31,-2.669,2.94,1.06,.785)
	table(1.33,-1.65,.686,.59,.431)
	book(.677,.85,-2.61,"984931")
	box(1.541,.875,-2.566,.563,.041,.393,IVORY)
	box(1.541,.9,-2.566,.114,.017,.114,"55779c").rotation.y=.76
	bottle(2.245,.868,-2.77,"37716a")
	shelf(3.92,-room_d+.59,1.84,"books")
	table(3.84,1.391,1.46,.84,.695)
	for s in [-1,1]:
		box(3.84+s*.233,.941,1.391,.248,.348,.316,"703e2c")
		box(3.84+s*.233,.844,1.613,.26,.165,.381,DARK)
		box(3.84+s*.233,.771,1.558,.272,.046,.568,IVORY)
	pot(-3.96,0,1.78,.38)
	solid(-3.96,1.78,.71,.71)
	wall_lamp(-1.764,1.621,-room_d+.68)

func mill():
	pane(3.689,-room_d+.17)
	var hub=frame(-2.52,1.841,-room_d+.851)
	base=hub
	for r in [1.31,1.55]:hoop(0,0,0,r,.12,"af7245").rotation.x=PI*.5
	for i in 12:
		var a=i*TAU/12.
		rod(Vector3.ZERO,Vector3(cos(a)*1.61,sin(a)*1.61,0),.121,"c89157","oak")
		box(cos(a)*1.55,sin(a)*1.55,0,.381,.175,.763,"eab875","oak").rotation.z=a
	drum(0,0,.24,.279,.751,"866448").rotation.x=PI*.5
	swing.append(hub)
	base=self
	solid(-2.52,-room_d+.851,3.47,1.252)
	for x in [-2.72,2.64]:
		drum(x,.39,.054,1.06,.746,"c2996f",.961,"oak")
		drum(x,.94,.054,1.141,.359,"ccc2a5",.94,"wall")
		hoop(x,1.138,.054,.726,.039,GOLD)
		drum(x,1.41,.054,.24,.647,DARK)
		solid(x,.054,2.29,2.29)
	for i in 6:
		var x=1.64+i*.61
		sack(x,0,-2.73,.343)
	solid(3.19,-2.73,3.86,.85)
	for i in 3:sack(-4.41+i*.649,0,2.61,.352)
	solid(-3.77,2.61,2.07,.73)

func furnish(id,palette,font):
	inside=true
	ink_font=font
	tint=palette
	room_w={"school":6.33,"home":5.13,"mill":5.69,"inn":6.15}.get(id,5.55)
	room_d={"school":4.47,"home":3.72,"mill":4.1,"inn":4.27}.get(id,3.95)
	shell()
	match id:
		"school":school()
		"home":home()
		"mill":mill()
		_:shop(id)
	details(id)
	lens=Camera3D.new()
	add_child(lens)
	lens.far=43.
	lens.cull_mask=1
	lens.environment=Environment.new()
	lens.environment.background_mode=Environment.BG_COLOR
	lens.environment.background_color=Color("100f16")
	lens.environment.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	lens.environment.ambient_light_color=Color("ffebd9")
	var sun=DirectionalLight3D.new()
	add_child(sun)
	sun.rotation_degrees=Vector3(-51,-31,0)
	sun.light_color=Color("ffdfb1")
	sun.shadow_enabled=true
	sun.shadow_blur=1.7
	sun.directional_shadow_max_distance=34.
	cuts.append(sun)
	relight()

func relight():
	var night=Journey.dusk
	lens.environment.ambient_light_energy=.39 if night else .48
	cuts[0].light_energy=.19 if night else .415
	cuts[0].light_color=Color("a9bded" if night else "ffdfb1")
	for node in windows:
		if node is OmniLight3D:
			node.light_color=Color("7693e4" if night else "ffdf9c")
			node.light_energy=.69 if night else 1.28
		else:node.material_override=material("425c80" if night else "eac596","",.32 if night else .37)

var view_settings=Vector3.ZERO

func tick(dt,app):
	clock+=dt
	# Anchor the view to the room. Walking changes neither the eye nor the projection.
	var screen=lens.get_viewport().get_visible_rect().size
	var settings=Vector3(app.walk_pitch(),app.zoom,screen.aspect())
	if settings!=view_settings:
		view_settings=settings
		# Share the outdoor pitch, but face the back wall squarely.
		var axis=app.camera_axis(deg_to_rad(settings.x),0.)
		var target=Vector3(0.,1.02,0.)
		lens.position=target+axis*app.plan.camera[0]
		lens.look_at(global_position+target)
		var slope=tan(deg_to_rad(14.5))*(room_d*1.99+10.66)/app.plan.camera[0]
		# Reserve space for the hat at both front corners even at maximum zoom.
		# Only room dimensions and display settings affect this limit.
		var nearest=app.plan.camera[0]-room_d*axis.z-.75*axis.y
		var fit=(room_w+.12)/(nearest*settings.z)
		var closest=maxf(slope*app.CAMERA_MIN,fit)
		var normal=maxf(slope,closest/.94)
		var amount=inverse_lerp(app.CAMERA_MIN,1.,settings.y)
		var framing=lerpf(closest,normal,amount) if settings.y<1. else normal*settings.y
		lens.fov=rad_to_deg(2.*atan(framing))
	for n in swing:n.rotation.z+=dt*.35
	for n in fireflies:n.scale.y=.47+.143*sin(clock*7.41+n.position.x*12.)
	for entry in hands:
		entry[0].position=entry[1]+Vector3(sin(clock*.66+entry[1].z)*.24,.19*cos(clock*.95+entry[1].x),0)
	for n in lamps:n.light_energy=(2.19 if Journey.dusk else .98)+.071*sin(clock*4.6+n.position.x)


func contact(x,z,w,d):
	var n=MeshInstance3D.new()
	n.mesh=PlaneMesh.new()
	n.mesh.size=Vector2(w*1.38+.48,d*1.37+.52)
	n.material_override=ShaderMaterial.new()
	n.material_override.shader=preload("res://特效/环境特效/footshade.gdshader")
	n.material_override.set_shader_parameter("density",.59)
	n.material_override.render_priority=-10
	n.position=Vector3(x,.067,z)
	n.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(n)

func details(id):
	var w=room_w
	var d=room_d
	for s in [-1,1]:
		for y in [.37,.89]:
			box(s*(w-.16),y,-d*.33,.095,.086,d*1.33,"ac754a","oak")
		for k in 5:
			var z=-d+.33+k*.94
			box(s*(w-.15),1.46,z,.196,2.47 if k<3 else 1.39,.124,"986543","oak")
		box(s*(w-.137),2.49,-d*.679,.129,.125,d*.663,"d19c70","oak")
		for k in 7:
			var x=s*(w-.31-k*.222)
			var h=.34+.29*sin(k*.81)
			rod(Vector3(x,3.69,-d+.327),Vector3(x,3.69-h,-d+.327),.021,"586938")
			for i in 3:
				orb(x+.045*sin(i*1.73+k),3.69-h*(i+1)/3.,-d+.352,.143,.174,.071,["819449","546c36","657d43"][i])
		for dy in [.11,.42]:
			box(s*(w+1.04)*.5,dy,d+.168,w-1.09,.049,.076,"644032")
		for k in 7:
			box(s*(1.25+k*(w-1.48)/6.),.232,d+.183,.06,.34,.049,"916c43")
		for i in range(1,4):
			var x=w*i/3.*s
			rod(Vector3(x,3.052,-d+.302),Vector3(x-.665*s,3.72,-d+.302),.096,"945935","oak")
	if id=="home":
		box(-3.37,2.391,-d+.33,1.8,1.327,.119,"6b4332","oak")
		box(-3.37,2.391,-d+.407,1.59,1.127,.05,"476768")
		orb(-3.06,2.613,-d+.45,.477,.484,.041,"f5d899",.24)
		orb(-2.944,2.697,-d+.482,.428,.417,.037,"476768")
		for i in 7:
			var x=-4.+.193*i
			orb(x,2.081+sin(i)*.07,-d+.47,.426,.19+.15*sin(.72*i),.057,"334d4b")
		for z in [-1.31,-.422,.361]:
			box(-3.34,.794,z,1.757,.048,.071,"d7ad64")
		for s in [-1,1]:
			box(-3.46+s*.195,.99,-.647,.048,.379,.048,"6c3826")
			box(3.84+s*.233,.989,1.391,.271,.041,.339,"b98a53")
		hoop(-3.46,1.191,-.942,.127,.029,DARK).rotation.x=PI*.5
		for i in 3:book(.269,.857+i*.096,-2.86,BOOKS[i])
		drum(1.994,.891,-2.56,.132,.091,"dbb263")
		for i in 4:drum(2.031,.951+i*.021,-2.56,.056,.02,GOLD)
		for i in 5:
			rod(Vector3(3.36,.774,1.529+i*.046),Vector3(3.29,.79,1.484+i*.046),.014,IVORY)
	elif id=="inn":
		box(2.223,2.11,-d+.35,1.18,1.28,.154,"ce985f","oak")
		for i in 3:
			for r in 2:
				var x=1.887+i*.334
				var y=2.47-r*.52
				hoop(x,y,-d+.477,.081,.022,GOLD).rotation.x=PI*.5
				box(x,y-.147,-d+.477,.041,.22,.04,GOLD)
				box(x+.049,y-.221,-d+.477,.108,.058,.041,GOLD)
	elif id=="herbal":
		var x=1.251
		drum(x,1.04,-.806,.213,.119,"b78a41")
		box(x,1.41,-.806,.043,.806,.042,GOLD)
		box(x,1.73,-.806,1.04,.049,.063,GOLD)
		for s in [-1,1]:
			for a in [-1,1]:
				rod(Vector3(x+s*.467,1.73,-.806),Vector3(x+s*.467+a*.176,1.328,-.806),.013,GOLD)
			drum(x+s*.467,1.302,-.806,.18,.062,"c99446",1.12)
	elif id=="bakery":
		table(-3.78,-.528,1.56,1.129,.801)
		box(-3.86,.871,-.44,1.131,.042,.831,"e6b781","oak")
		for i in 3:orb(-4.15+i*.331,.967,-.377,.284,.169,.255,"f0d399")
		drum(-3.796,.999,-.706,.093,1.306,"b97c48").rotation.z=PI*.5
		sack(-4.046,0,1.02,.52)
		sack(-3.392,0,1.387,.379)
		solid(-3.71,1.215,1.431,1.06)
	elif id=="smith":
		for i in 3:
			var x=-4.35+i*.438
			drum(x,.43,1.24,.193,.86,"ae7a52",.96,"oak")
			hoop(x,.768,1.24,.196,.026,"5a5e62")
			rod(Vector3(x,.76,1.24),Vector3(x+.16,1.826+i*.094,1.24),.069,"996647")
			box(x+.16,1.85+i*.094,1.24,.345,.138,.12,"939b9c")
		solid(-3.91,1.24,1.363,.551)
	elif id=="mill":
		for i in 4:
			var x=.107+i*.412
			box(x,2.39,-d+.457,.137,2.29,.156,"cdaa72","oak")
		rod(Vector3(-2.52,1.841,-d+1.23),Vector3(-2.72,1.841,.054),.218,"b17c4a","oak")
		for x in [-2.72,2.64]:
			drum(x,1.86,.054,.245,.616,"895437",1.,"oak")
			hoop(x,1.753,.054,.242,.034,"51463b")
		rod(Vector3(-2.72,2.199,.054),Vector3(-2.72,2.199,-d+.51),.111,"865531","oak")
		for x in [-2.72,2.64]:
			for i in 8:
				var a=i*PI/4.
				rod(Vector3(x+cos(a)*.3,1.13,.054+sin(a)*.3),Vector3(x+cos(a)*1.014,1.13,.054+sin(a)*1.014),.027,"716249")

