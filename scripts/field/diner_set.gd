extends "res://scripts/field/set_kit.gd"
## A Man's after-hours kitchen. The furniture is solid. Lanterns, soup
## steam, trains, noren panels and each piece of tableware sit at their own depths.
const LACQUER=Color("943b31")
const CELADON=Color("365853")
const CLOTH=Color("b84c41")
const PLUM=Color("df9e9c")
func compose():
	# The wet street beyond the door lies below an uninterrupted tile floor.
	course(-181.,1835.,346.,928.,-.89,-.89)
	course(-140,1749,918.,1136.,-15.,-15.)
	draw_part("BacklitTiles",mat_grade)
	mapped_front(-131.,160.,-132.,403.,406.)
	mapped_front(616.,847.,-136.,393.,380.)
	mapped_front(1433.,1729.,-156.,493.,456.)
	mapped_front(66.,836.,-168.,30.,377.)
	mapped_front(114.,635.,176.,306.,375.)
	wall(102.,639.,304.,384.)
	var table_h=lens.facade(306.,384.,0.)
	course(107.,643.,277.,306.,table_h,table_h)
	course(816.,1496.,276.,382.,lens.facade(276.,371.),-.11)
	course(816.,1496.,245.,276.,lens.facade(276.,371.),lens.facade(276.,371.))
	mapped_front(809.,1494.,-155.,269.,322.,6.)
	for span in [[53.,246.],[1383.,1563.]]:
		patch_rect(span[0],span[1],366.,497.,73.)
	draw_part("ServiceCounterAndWindowBar",mat_grade)
	# Street view and a passing elevated train. Occluded by window frame and shelves.
	for x in [12.,307.,596.]:
		var block=p(x,203.,-166.)
		prop("tenement",block,1.28,.023)
		box(block-Y*316.,Vector3(322.,633.,242.),BRICK)
	var line=p(358.,124.,-228.)
	beam(line-X*850.,line+X*850.,9.,-1,IRON)
	beam(line-X*850.+Y*6.,line+X*850.+Y*6.,2.,-1,ICE,.78)
	draw_part("ElevatedTrack",null,Vector3.ZERO,[],false)
	flight(line+Y*23.,119.,Color("bedcf3"))
	draw_part("EveningExpress",null,line,["travel",-1.13,20.,.37],false)
	for x in [131.,293.,482.,636.]:
		var a=vertical(x,278.,375.)+Z*3.;var b=vertical(x,-40.,375.)+Z*3.
		beam(a,b,9.,WOOD,W,0.,16.)
		beam(a+X*3.5+Z*8.,b+X*3.5+Z*8.,1.86,BRASS)
	for y in [21.,184.,279.]:beam(vertical(127.,y,375.),vertical(640.,y,375.),9.,WOOD,W,0.,17.)
	var sign_spot=vertical(204.,121.,375.)+Z*14.
	for j in 2:
		var c=sign_spot-Y*j*78.
		box(c,Vector3(66.,68.,7.),-1,INK)
		for side in [-1,1]:beam(c+X*side*24.,c+X*side*24.+Y*90.,1.6,BRASS)
		glow(c+Z*6.,69.,PINK if j==0 else ICE,.29)
		draw_part("MenuLightBox")
		facade_panel(c+Z*4.,62.,64.,[24,39,27,25][j%4])
		draw_part("MenuSign")
	# Radio cabinet, live potted foliage and two seats at the window.
	var bar=vertical(394.,303.,384.)+Z*7.
	box(bar,Vector3(490.,7.,46.),WOOD)
	box(bar+Z*24.-Y*2.,Vector3(493.,6.,4.),BRASS)
	var radio=vertical(531.,270.,378.)+Z*16.
	box(radio,Vector3(84.,51.,29.),WOOD)
	var c=radio+Y*31.
	beam(c-X*21.,c+X*21.,4.,BRASS)
	for side in [-1,1]:beam(c+X*side*21.,c+X*side*21.-Y*8.,4.,BRASS)
	draw_part("OldRadio")
	facade_panel(radio+Z*15.,79.,45.,CRT)
	draw_part("RadioScale")
	for x in [427.,547.]:
		var q=p(x,380.)
		box(q+Y*47.,Vector3(59.,9.,47.),WOOD)
		box(q+Y*54.,Vector3(60.,8.,48.),-1,CLOTH,.12)
		for i in [-1,1]:
			for j in [-1,1]:beam(q+X*i*24.+Z*j*17.,q+Y*46.+X*i*24.+Z*j*17.,5.,WOOD)
		contact(q,93.,70.)
	for pos in [[356.,300.,89.,42.],[650.,383.,0.,47.],[1426.,351.,24.,33.]]:
		var planter=p(pos[0],pos[1],pos[2])
		shrub(planter,pos[3]*.65,Color("658359"))
		foliage(planter+Y*pos[3]*.62,1,91.,98.,.14)
		foliage(planter+Y*pos[3]*.93+X*15.,0,72.,69.,-.26)
	draw_part("BouquetsAndWindowSeats")
	kitchen()
	dining_table(p(281.,634.),false)
	dining_table(p(1299.,631.),true)
	entrance()
func kitchen():
	var counter=vertical(1139.,274.,371.)
	box(counter+Z*4.,Vector3(619.,7.,43.),WOOD)
	box(counter+Z*26.,Vector3(622.,5.,5.),BRASS)
	box(counter+Z*23.-Y*6.,Vector3(610.,3.,3.),-1,WARM,.57)
	for x in [850.,977.,1104.,1232.,1358.,1451.]:
		var s=p(x,371.)
		beam(s,s+Y*106.,7.,WOOD)
		box(s+Y*4.,Vector3(12.,8.,13.),BRASS)
	for x in [1018.,1148.,1263.]:noodle_stool(p(x,395.),73.,28.)
	for j in range(3):
		var at=vertical(938.+j*15.,274.,371.)+Y*5.
		if j==0:bowl(at,21.)
		else:bottle(at+X*39.,7.,28.+j*6.,Color("985038") if j==1 else DARKWOOD)
	for j in 2:
		var base=vertical(1334.+j*49.,274.,371.)+Y*3.
		lathe(base,10.,11.,23.,10,BRASS)
		for k in range(10):
			var at=base+Vector3(sin(k*2.3)*7.,19.,cos(k*2.3)*8.)
			beam(at,at+Vector3(sin(k*4.2)*9.,rng.randf_range(15.,30.),1.),1.6,-1,COPPER)
	var pot=vertical(1215.,236.,323.)+Z*31.
	lathe(pot,48.,51.,47.,22,STEEL)
	lathe(pot+Y*43.,55.,55.,5.,22,BRASS)
	lathe(pot+Y*48.,51.,51.,1.5,22,-1,Color("b46939"),.51)
	for k in 22:
		var a=k*2.39
		var drop=pot+Y*50.+Vector3(cos(a)*37.,.0,sin(a)*37.)*rng.randf_range(.1,1.)
		lathe(drop,3.,4.,.9,6,-1,Color("dbaf69") if k%3 else Color("ece6c5"),.24)
	for side in [-1,1]:box(pot+Y*38.+X*side*55.,Vector3(17.,5.,10.),BRASS)
	for j in 4:
		fx(pot+Y*(111.+j*5.)+X*(j-1.5)*16.,Vector2(91.,160.),Color("f4e9d2"),.57,1,false,1.42*j)
	for j in range(3):
		var a=vertical(837.,148.+j*51.,322.)+Z*14.
		var b=vertical(1042.,148.+j*51.,322.)+Z*14.
		beam(a,b,4.5,WOOD,W,0.,22.)
		for k in range(5):
			var q=a.lerp(b,(k+.48)/5.)+Y*1.8
			if j==0:
				for t in 3:lathe(q+Y*t*6.,10.,16.,9.,12,-1,PORCELAIN,.11)
			elif j==1:bottle(q,9.,27.+k%2*7.,[DARKWOOD,LACQUER,CELADON][k%3])
	var r=vertical(1143.,24.,353.)+Z*28.
	beam(r-X*321.,r+X*321.,15.,WOOD,W,0.,18.)
	draw_part("KitchenAndCooker")
	for j in 5:
		var hook=r+X*(j-2.)*124.
		beam(hook,hook-Y*37.,2.6,BRASS)
		lantern(hook-Y*64.,25.,Color("eb855d"))
		var swing=["sway",.089,1.42-j*.088,j*1.16]
		draw_part("HangingMenuLantern",null,hook,swing)
		barrel_inlay(hook-Y*80.,25.8,25.8,32.,6,16)
		draw_part("EmbroideredBowl",null,hook,swing,false)
func bottle(q,r,h,hue):
	lathe(q,r*.85,r,h*.67,9,-1,hue,.14)
	lathe(q+Y*h*.65,r,r*.49,h*.13,9,-1,hue,.14)
	lathe(q+Y*h*.78,r*.46,r*.46,h*.21,9,BRASS)
	lathe(q+Y*h*.35,r*1.015,r*1.025,h*.20,9,-1,Color("d4b481"),.15)
	lathe(q+Y*h*.97,r*.55,r*.49,h*.15,8,-1,INK)
func dining_table(q,round_top):
	var r=126. if round_top else 148.
	var height=86.
	var top=q+Y*height
	if round_top:
		lathe(q,42.,37.,10.,20,BRASS)
		lathe(q+Y*9.,33.,25.,height-19.,16,WOOD)
		lathe(top-Y*19.,33.,69.,11.,16,BRASS)
		lathe(top-Y*9.,r-4.,r,13.,32,WOOD)
		hoop(top,r,3.,COPPER,.07,40)
		hoop(top+Y*4.5,r-13.,2.,COPPER,.16,44)
		# Radial slab top uses planar woodgrain, eliminating a star at its center.
		draw_part("CommunalTable")
		for k in 36:
			var a=TAU*k/36.;var b=TAU*(k+1.)/36.
			var v=Vector3(cos(a),0.,sin(a))
			var w=Vector3(cos(b),0.,sin(b))
			var center=top+Y*4.21
			var start=vc.size()
			_tri(center,center+v*(r-2.),center+w*(r-2.),WOOD,Color("fff6eb"),.07,Y)
			uv[start]=Vector2(.5,.5);uv[start+1]=Vector2(v.x,v.z)*.49+Vector2(.5,.5);uv[start+2]=Vector2(w.x,w.z)*.49+Vector2(.5,.5)
		contact(q,r*3.23,r*2.72,.76)
	else:
		box(top-Y*2.,Vector3(299.,13.,157.),WOOD)
		box(top-Y*6.,Vector3(300.,2.,158.),BRASS)
		for side in [-1,1]:
			box(top-Y*18.+Z*side*66.,Vector3(284.,23.,9.),WOOD)
			for dir in [-1,1]:
				var leg=q+Vector3(dir*129.,0.,side*65.)
				box(leg+Y*40.,Vector3(14.,80.,14.),WOOD)
				box(leg+Y*11.,Vector3(16.,6.,16.),BRASS)
				box(leg+Y*74.,Vector3(17.,15.,17.),BRASS)
			box(top+Y*4.9+Z*side*70.,Vector3(277.,1.6,1.8),-1,COPPER,.28)
		contact(q,482.,327.,.75)
	var setpoint=top+Y*4.9
	for side in [-1,1]:
		for dir in [-1,1]:
			var pos=q+Vector3(dir*(86. if round_top else 71.),0.,side*(106. if round_top else 105.))
			var turn=(0. if side==-1 else PI)+(dir*side*.742 if round_top else 0.)
			chair(pos,turn,dir<0)
		var at=setpoint+X*side*71.+Z*17.
		bowl(at,22.)
		fx(at+Y*40.,Vector2(39.,59.),PORCELAIN,.37,1,false,side*1.5)
	var tray=setpoint-Z*17.
	box(tray,Vector3(68.,5.,39.),WOOD)
	for j in range(3):bottle(tray+X*(j-1.92)*13.+Y*3.,5.8,24.+j%2*6.,DARKWOOD if j!=1 else LACQUER)
	var lamp=tray+X*18.+Y*3.
	for h in [0.,48.]:
		lathe(lamp+Y*h,15.,14.,6.,8,BRASS)
	lathe(lamp+Y*5.,12.,12.,43.,8,-1,WARM,1.)
	for j in 4:
		var edge=lamp+Vector3(cos(j*1.57+.785),0.,sin(j*1.57+.785))*13.
		beam(edge,edge+Y*52.,2.5,STEEL)
	hoop(lamp+Y*57.,7.,1.77,COPPER,.15,14,1.,0.,TAU,Basis(X,PI*.5))
	glow(lamp+Y*24.,89.,WARM,.5)
	fx(tray+Y*7.,Vector2(267.,212.),Color("ffa362"),.34,2,true,3.2)
	draw_part("FourPlaces")
func chair(q,turn,red_chair):
	var b=Basis(Y,turn)
	var tint=LACQUER if red_chair else CELADON
	for sign_x in [-1,1]:
		for sign_z in [-1,1]:
			var toe=q+b.x*sign_x*36.+b.z*sign_z*26.
			var high=113. if sign_z==-1 else 43.
			box(toe+Y*high*.5,Vector3(7.,high,7.),-1,tint,.076,b)
			box(toe+Y*5.,Vector3(8.,7.,8.),BRASS,W,0.,b)
	box(q+Y*42.,Vector3(81.,10.,64.),WOOD,W,0.,b)
	box(q+Y*49.,Vector3(78.,10.,60.),LINEN,Color("de8d85"),.1,b)
	var back=q-b.z*26.
	for h in [68.,103.,111.]:
		box(back+Y*h,Vector3(79.,7.,6.),-1,tint,.08,b)
	for j in range(-2,3):
		box(back+Y*85.+b.x*j*12.,Vector3(4.,33.,5.),-1,tint,.08,b)
	box(back+Y*87.,Vector3(47.,4.,6.1),BRASS,W,0.,b)
	contact(q,119.,97.,.65)
func entrance():
	for span in [[-163.,577.],[990.,1764.]]:
		var back=span[0];var front=span[1]
		patch_rect(back,front,827.,955.,98.)
	draw_part("WallsToAlley",mat_grade)
	for x in [550.,1021.]:
		var q=p(x,933.)
		box(q+Y*113.,Vector3(43.,226.,52.),WOOD)
		box(q+Y*95.+Z*29.,Vector3(24.,125.,7.),-1,WARM,.98)
		for h in [7.,153.,166.,204.,221.]:box(q+Y*h,Vector3(54.,7.,61.),BRASS)
		glow(q+Y*103.+Z*32.,75.,WARM,.31)
		box(q+Y*109.+Z*34.,Vector3(4.,115.,3.),-1,DARKWOOD)
	var a=p(540.,930.)+Y*215.
	var b=p(1022.,930.)+Y*215.
	beam(a,b,12.,WOOD)
	for k in range(12):
		var q=a.lerp(b,(k+.5)/12.)
		box(q,Vector3(7.,16.,16.),BRASS)
	draw_part("ServingHouseDoors")
	for i in 3:
		var hook=a.lerp(b,(i+.5)/3.)
		var w=a.distance_to(b)/3.-8.
		# Articulated fabric folds, with separate hanging pivots at the lintel.
		for j in 12:
			var u=j/12.;var v=(j+1.)/12.
			var top=hook+X*w*(u-.5)+Z*sin(PI*6.*u)*3.
			var end=hook+X*w*(v-.5)+Z*sin(PI*6.*v)*3.
			var d=top-Y*(135.+sin(PI*u*4.)*4.)+Z*(12.+sin(PI*u*6.)*5.)
			var c=end-Y*(135.+sin(PI*v*4.)*4.)+Z*(12.+sin(PI*v*6.)*5.)
			_face(top,end,c,d,6,Color("7089a4"),.15,Vector3.BACK,Rect2(u,0.,1./12.,1.))
		draw_part("IndigoCurtain",null,hook,["curtain",794.,758.,float(i)*1.7,[-.47,.095,.47][i]])
	for x in [64.,397.,1184.,1492.]:
		var q=p(x,881.)
		var pot=41. if x==397. else 33.
		shrub(q,pot,Color("7e946a"),false)
		foliage(q+Y*33.,2 if x==64. else 1,115.,119.,-.19)
		foliage(q+Y*46.,4 if x==64. else 0,97.,78.,.38)
	var rack=p(1114.,933.)
	for side in [-1,1]:
		var pos=rack+X*side*51.
		box(pos+Y*47.,Vector3(5.,94.,8.),WOOD)
	for h in [7.,80.]:beam(rack+Y*h-X*56.,rack+Y*h+X*56.,5.5,BRASS)
	for j in 4:
		var q=rack+X*(j-1.5)*25.
		var col=[LACQUER,Color("815679"),Color("58658c"),Color("734757")][j]
		lathe(q+Y*12.,4.,14.,88.,8,-1,col,.21)
		beam(q+Y*94.,q+Y*121.,3.,BRASS)
		hoop(q+Y*121.+X*6.,6.,3.,COPPER,.36,12,1.,PI,PI,Basis(X,PI*.5))
	draw_part("UmbrellaLibrary")

