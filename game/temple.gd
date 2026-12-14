extends "res://game/hollow.gd"
func build(which):
	init_world(which)
	match which:
		0:lane()
		1:hill()
		2:nave()
		3:forest()
		4:arena()
	return finish()
func pew(q,w=3.689):
	# seat, back board facing south, raised carving, feet, end caps
	box(q+Y*.361,Vector3(w,.098,.548),22,Color("c69c89"),0.,Basis.IDENTITY,1.084)
	box(q+Y*.518+Z*.219,Vector3(w,.601,.102),22,Color("bd9a92"),0.,Basis(X,.086),.867)
	box(q+Y*.798+Z*.253,Vector3(w+.042,.069,.145),22,Color("e2bda3"))
	box(q+Y*.831+Z*.277,Vector3(w,.019,.077),-1,GOLD,.19)
	for s in [-1,1]:
		var end=q+X*(w*.5-.029)*s
		box(end+Y*.391,Vector3(.141,.768,.61),22,Color("b7a693"))
		box(end+Y*.774,Vector3(.169,.074,.646),22)
		box(end+Y*.849+Z*.23,Vector3(.155,.127,.158),-1,BRONZE,.13)
		box(end+Y*.062,Vector3(.191,.136,.696),22)
	for j in 3:
		var pos=q+X*w*(j-1)/3.
		front(pos+Y*.534+Z*.293,w*.302,.391,23,Color("a48678"),.015)
		box(pos+Y*.19,Vector3(.137,.377,.427),22)
	ao(q,w*1.19,1.185,.747)
	barrier(q,w+.146,.914)
func candle(q,s=1.,humid=false):
	column(q,.084*s,.058*s,.067*s,7,-1,BRONZE)
	column(q+Y*.064*s,.052*s,.052*s,.243*s,7,-1,Color("ffe2aa"),.55)
	var lit=q+Y*.388*s
	column(lit-Y*.086*s,.047*s,.01*s,.194*s,6,-1,LIT,.999)
	glow(lit,.423*s,Color("ff983f"),.56)
	if humid:practical(lit+Z*.074,WARM,2.76,.695)
func candlestand(q,s=1.,tier=3,enabled=true):
	var w=(.892 if tier==5 else .644)*s
	var h=1.459*s
	fixture(q,P.CANDLES,w,h,.056*s,Basis.IDENTITY,Color("eddfcd"),.172,.046*s)
	for k in range(-2,3):
		var at=q+Vector3(w*k*.204,h*(.994-.06*absf(k)),.092)
		glow(at,.343*s,Color("ffb167"),.406)
	if enabled:practical(q+Y*1.174*s,WARM,3.518,.932)
func capital(q,h=5.66,r=.593):
	# Bundled marble shaft with four standing fins and carved bronze canopy.
	for row in [[0.,1.22,1.22,.21,21],[.202,1.196,1.16,.145,20],[.335,1.15,1.,.137,21],[.461,1.,.849,.192,20],[.65,.873,.86,1.97,21],[2.616,.98,1.026,.14,21],[2.744,1.05,.842,.248,27],[2.975,.807,.83,h-2.972,21]]:
		column(q+Y*row[0],r*row[1],r*row[2],row[3],8,row[4],Color("e9d3bb"))
	for hh in [.174,.43,.669,2.568,2.771,h-.869,h-.291]:
		var w=r*(1.22 if hh<.5 else 1.022)
		column(q+Y*hh,w,w,.055,8,-1,GOLD,.134)
	for j in 8:
		var a=j*PI*.25
		var side=Vector3(sin(a),0.,cos(a))
		var at=q+side*r*.85
		column(at+Y*.437,r*.141,r*.114,2.179,6,21)
		column(at+Y*.421,.143,.131,.117,7,-1,BRONZE)
		column(at+Y*2.469,.119,.165,.187,7,-1,BRONZE)
		var cap=at+Y*2.61
		for s in [-1.,1.]:
			var start=cap+side.cross(Y)*s*.17
			strut(start,cap+Y*.424+side*.067,.059,-1,GOLD,.134)
		box(q+Y*(h+2.559)*.5+side*r*.797,Vector3(.11,h-2.61,.116),21)
	for row in [[-.88,1.,1.18,.25,21],[-.627,1.23,1.36,.45,27],[-.186,1.42,1.49,.17,21]]:
		column(q+Y*(h+row[0]),r*row[1],r*row[2],row[3],8,row[4])
	ao(q,2.731,1.828,.84)
	barrier(q,1.46,1.47)
func chandelier(q,r=.997):
	# A hanging, pierced metal hoop. Lamps have their own fronts and returns.
	strut(q+Y*1.237,q+Y*4.36,.033,-1,BRONZE)
	for j in 12:
		var v=Vector3(cos(j*TAU/12.),0.,sin(j*TAU/12.))*r
		var next=v.rotated(Y,-TAU/12.)
		var at=q+v
		strut(at,q+next,.069,22,Color("be9674"),.084,.088)
		strut(at-Y*.056,q+next-Y*.056,.021,-1,GOLD,.172,.069)
		if j%3==0:strut(at,q+Y*1.416,.032,-1,BRONZE,.17)
		if j%2==0:
			lantern(at+Y*.177,.707)
		else:
			# Brass drop below each mounting.
			strut(at,at-Y*.124,.02,-1,GOLD,.161)
			box(at-Y*.171,Vector3(.084,.084,.057),-1,GOLD,.23,Basis(Z,PI*.25))
	glow(q+Y*.27,r*1.628,Color("f89249"),.252)
	practical(q+Y*.336,Color("ffab65"),5.742,2.783)
func processional(x,z0,z1,y,w=2.552):
	var a=x-w*.5;var b=x+w*.5
	floor_tile(a,b,z0,z1,y,18,Color("c2bdd3"),1.512)
	for s in [-1.,1.]:
		var dx=x+s*(w*.5-.194)
		quad(Vector3(dx-.161,y+.008,z0),Vector3(dx+.161,y+.008,z0),Vector3(dx+.161,y+.008,z1),Vector3(dx-.161,y+.008,z1),19,Color("efd6ae"),.07,Vector2(1.,(z1-z0)/.82),Y)
		for delta in [-.183,.181]:
			box(Vector3(dx+delta,y+.013,(z0+z1)*.5),Vector3(.022,.009,z1-z0),-1,GOLD,.285)
func red_desk(q,w=3.89):
	box(q+Y*.438,Vector3(w,.861,.731),22)
	box(q+Y*.88,Vector3(w+.117,.095,.924),22)
	box(q+Y*.953,Vector3(w-.209,.054,.883),28,Color("8c2341"))
	for i in range(5):
		front(q+Vector3((i-2)*w*.187,.502,.396),w*.179,.641,28,Color("b46a73"),.078)
	for s in [-1.,1.]:
		box(q+X*w*.461*s+Y*.482,Vector3(.12,.978,.934),21)
		candle(q+X*s*(w*.5-.25)+Y*.99,1.35,true)
	if w>2.:
		fixture(q+Vector3(.0,.011,.489),P.DESK,1.419,1.548,.12,Basis.IDENTITY,Color("e6d1c4"),.142,.067,.186)
	else:
		front(q+Vector3(.0,.476,.448),.683,.942,28,Color("a95349"),.178)
	ao(q,w*1.344,2.36,.87)
	barrier(q,w+.125,1.05)
func tabernacle(q):
	# An open, four-pier baldachin on an octagonal stone pavement. The
	# crown, rear screen, open side aisles, podium and font occupy separate
	# depths. The central nave stays open from a low camera angle.
	var pale=Color("c3b4a6")
	var edge=Color("a5815c")
	column(q,1.948,1.914,.134,8,20,pale)
	column(q+Y*.126,1.859,1.814,.155,8,17,Color("beb4a7"))
	column(q+Y*.28,1.806,1.764,.077,8,20,Color("bdab98"))
	column(q+Y*.349,1.762,1.740,.034,8,-1,edge,.171)
	column(q+Y*.382,1.704,1.681,.044,8,18,Color("959ec2"))
	for i in 16:
		var a=TAU*i/16.+PI/16.
		var d=Vector3(sin(a),0.,cos(a))
		var n=Vector3(cos(a),0.,-sin(a))
		var p=q+Y*.435
		var point=p+d*(1.524 if i%2==0 else 1.181)
		var start=p+d*.493
		var mid=p+d*.956
		var tint=Color("a1a2bd") if i%2==0 else Color("8e7e81")
		quad(start,mid-n*.043,point,mid+n*.043,-1,tint,.112,Vector2.ONE,Y)
		var add=p+d*1.415
		if i%2==1:box(add,Vector3(.065,.012,.065),-1,edge,.239,Basis(Y,a+PI*.25))
	# The rear pilasters stay narrower and darker in the light from the apse.
	for side in [-1.,1.]:
		var back=q+Vector3(side*1.086,.417,-.841)
		var near=q+Vector3(side*1.282,.412,.628)
		fixture(back,P.PILASTER,.397,3.216,.103,Basis.IDENTITY,Color("ad937f"),.074,.067,.0,side>0.)
		fixture(near,P.PIER,.581,3.047,.166,Basis.IDENTITY,Color("eadac3"),.154,.08,.0,side<0.)
		strut(back+Y*3.071,near+Y*2.95,.142,22,Color("bb8d68"),.083,.173)
		strut(back+Y*3.131,near+Y*3.017,.033,-1,edge,.233,.183)
		for j in 3:
			var base=back.lerp(near,(j+.5)/3.)+Y*2.937
			var drop=.159+.061*(j%2)
			strut(base,base-Y*drop,.022,-1,edge,.138)
			box(base-Y*drop,Vector3(.063,.084,.063),-1,Color("84b2d4"),.319,Basis(Z,.785))
	fixture(q+Vector3(.0,3.286,-.884),P.BALDAQUIN,3.741,1.364,.099,Basis.IDENTITY,Color("8e8082"),.061,-.139,-.748,false,Rect2i(0,21,161,62))
	fixture(q+Vector3(.0,3.061,.546),P.BALDAQUIN,4.184,2.332,.163,Basis.IDENTITY,Color("e8d8c5"),.2,.421,.891)
	# The animated votive flame sits inside the bowl, not over the gilding.
	fixture(q+Vector3(.0,.427,.016),P.FONT,1.301,1.316,.148,Basis.IDENTITY,Color("e9dfd5"),.159,.153)
	var fire=q+Vector3(.0,2.184,.185)
	effect(fire,Vector2(1.162,1.353),Color("779fff"),.974,5)
	effect(fire+Y*.515,Vector2(1.061,1.492),Color("b3dfff"),.887,9)
	glow(fire,2.53,Color("456fff"),.386)
	glow(fire,.974,Color("a9edff"),.641)
	practical(fire+Z*.142,Color("80b0ff"),4.57,2.379)
	light_patch(q+Y*.448,3.379,3.046,Color("6d9eff"),.343)
	barrier(q,3.211,2.976)
	flames.append(fire)
	flush("Sanctuary")
func nave():
	# The foreground of the hall is left open like a cutaway. Light is
	# concentrated at the columns, narrow windows and the central crossing.
	floor_tile(-28.,28.,-49.,26.,-.155,17,Color("473e42"),1.761)
	floor_tile(-12.55,12.55,-12.61,24.24,0.,16,Color("dfded4"),1.621)
	for s in [-1.,1.]:
		var x=s*9.064
		floor_tile(x-1.841,x+1.841,-12.43,24.203,.008,17,Color("d5bab3"),1.689)
		for d in [7.236,7.299,10.781]:box(Vector3(d*s,.016,2.34),Vector3(.055,.03,29.31),-1,BRONZE,.04)
		var a=Vector3(s*11.06,.0,-17.44);var b=Vector3(s*11.06,.0,24.271)
		if s<0:
			wall(a+Y*10.,Vector3(a.x,10.,10.072),11.,20,Color("e4c1aa"),1.563)
			wall(Vector3(b.x,10.,12.946),b+Y*10.,11.,20,Color("e4c1aa"),1.563)
			wall(Vector3(a.x,10.,10.072),Vector3(b.x,10.,12.946),6.56,20,Color("e4c1aa"),1.563)
		else:wall(a+Y*10.,b+Y*10.,11.,20,Color("e4c1aa"),1.563)
		for k in 9:
			var at=Vector3(s*10.798,.0,-12.604+k*3.689)
			if s<0 and k==6:continue
			lancet(at+Y*1.76,1.948,4.645,24,true,-s*PI*.5)
			var pier=at+Z*1.72-X*s*.035
			box(pier+Y*3.619,Vector3(.668,7.233,.537),21)
			for hh in [.24,.836,2.995,3.162,5.002]:box(pier+Y*hh,Vector3(.78,.151,.682),20)
			if k%2==1:practical(at+Y*2.006-X*s*.87,WARM,5.288,2.18)
		for k in range(5):
			var post=Vector3(s*6.882,.014,10.1-k*5.218)
			capital(post,6.817,.692)
			if k<4:
				var arch=post+Y*5.11
				strut(arch,arch-Z*5.22,.314,21)
			if k%2==0:chandelier(post-X*s*.628+Y*4.543,.973)
			else:practical(post+Vector3(-s*.58,2.731,.76),Color("ffa757"),5.614,3.733)
			var flag=post+Z*.787+Y*5.369
			front(flag,.881,2.583,28,Color("b3819d"),.15)
		flush("Arcade")
	processional(0.,-8.58,24.2,.023,2.568)
	walk(-10.181,10.184,-8.902,16.853,.03)
	for s in [-1.,1.]:
		for j in 9:
			var at=Vector3(s*3.46,.023,9.441-j*1.503)
			pew(at,3.846)
			if j%3==0:
				candle(at+X*s*1.914+Z*.22+Y*.91,.731)
		flush("ChoirStalls")
	var rear=Vector3(0.,.0,-8.64)
	stairs(-2.176,2.176,-9.986,-8.471,.718,.031,5,.14,17)
	for step in 5:
		var z=-9.986+step*.303
		var h=.726-step*.1374
		processional(0.,z,z+.307,h+.019,2.422)
		front(Vector3(0.,h-.041,z+.312),2.408,.134,18,Color("aba5c6"),.115)
	floor_tile(-10.923,10.923,-20.977,-9.886,.699,16,Color("ebeadf"),1.623)
	processional(0.,-17.772,-9.986,.734,2.512)
	walk(-9.779,9.777,-19.569,-9.918,.751)
	for s in [-1,1]:
		var a=Vector3(2.183*s,.729,-9.921);var b=Vector3(10.851*s,.729,-9.921)
		wall(a,b,.741,21,WHITE,1.263)
		fence(a,b,1.052,false)
		for x in [2.342,4.665,6.997,9.295]:
			var at=Vector3(x*s,.709,-9.945)
			fixture(at,P.PILASTER,.314,1.683,.13,Basis.IDENTITY,Color("c7a889"),.091,.033)
		for i in 3:
			var q=Vector3((3.758+i*2.726)*s,.739,-17.822+2.31*i)
			candlestand(q,1.386,5,i==0)
		for j in range(5):
			var q=Vector3(s*(1.34+j*2.389),.748,-20.369+minf(1.,.5*j))
			box(q+Y*4.214-Z*.544,Vector3(2.584,8.47,.816),20,WHITE,0.,Basis.IDENTITY,1.38)
			lancet(q+Y*1.254,1.39,4.367,25 if j==0 else 24,true)
			var at=q+X*s*1.199
			box(at+Y*3.272,Vector3(.37,6.612,.586),21)
			box(at+Y*.464,Vector3(.491,.909,.699),20)
			if j in [0,2]:
				effect(q+Y*3.417+Z*1.365,Vector2(3.229,7.41),Color("ffecd0"),.275,6)
				practical(q+Y*2.13+Z*1.982,Color("ffe4bc"),6.611,2.187)
		flush("Apse")
	tabernacle(Vector3(0.,.742,-16.338))
	stairs(-1.727,1.727,-15.063,-14.019,1.158,.744,3,.097,17,false,false)
	red_desk(Vector3(0.,.035,-6.684),3.577)
	box(Vector3(0.,4.53,-20.65),Vector3(23.279,9.141,.427),20,WHITE,0.,Basis.IDENTITY,1.746)
	front(Vector3(0.,6.13,-20.387),3.11,3.11,26,WHITE,.518)
	glow(Vector3(0.,6.13,-20.121),2.967,Color("cde6ff"),.35)
	# A small chapel opens into the western aisle. Red carpet, icon, votive lights.
	aisle()
	person("acolyte",Vector3(1.665,.033,10.653),4,"见习修女",1.036)
	person("organist",Vector3(-5.781,.022,-5.928),6,"风琴师",1.061)
	person("priest",Vector3(1.909,.036,-5.458),5,"司祭",1.132)
	person("traveller_nave",Vector3(-4.41,.021,11.269),7,"远行人",1.068,true)
	person("caretaker",Vector3(7.877,.044,-2.216),0,"教堂守门人",1.043)
	for j in 11:
		var i=[0,6,4,1,3,6,2,7,1,4,5][j]
		var x=[-4.727,-3.141,-2.49,-4.421,3.752,4.827,2.706,4.143,-4.061,-2.416,3.926][j]
		var q=Vector3(x,.202,9.441-[0,1,1,3,1,2,4,4,5,7,6][j]*1.503-.389)
		person("pew"+str(j),q,i,"",.928,j%2==0,false)
	prompt("outside",Vector3(0.,.032,16.07),"回到雪阶广场","gate",1.861)
	prompt("blue_flame",Vector3(0.,.74,-14.535),"靠近圣火","inspect",1.717)
	prompt("ledger",Vector3(.0,.032,-6.034),"摊开的名册","inspect",1.483)
func aisle():
	# The south-west transept. It remains part of the nave; the daylight through
	# the two high windows falls across the little red carpet and the offering table.
	var q=Vector3(-14.275,.0,6.65)
	floor_tile(-18.292,-10.935,1.15,12.585,.021,22,Color("e3c5a7"),1.63)
	walk(-17.465,-10.034,4.396,11.771,.066)
	block(-11.23,-10.324,.37,10.089)
	# The outer aisle doors can be visited from a southern branch.
	walk(-18.857,-9.073,10.198,12.542,.06)
	floor_tile(-15.093,-10.062,10.207,12.542,.055,17,Color("c9b4a1"),1.64)
	floor_tile(-17.48,-11.181,4.577,10.843,.059,28,Color("ce969c"),2.571)
	box(q+Vector3(0,3.88,-5.452),Vector3(7.908,7.859,.816),20,WHITE,0.,Basis.IDENTITY,1.384)
	for s in [-1.,1.]:
		var at=q+X*s*1.059-Z*4.767+Y*1.348
		lancet(at,1.648,4.093,24,true)
		effect(at+Y*1.093+Z*1.948,Vector2(3.331,7.756),Color("ffecc4"),.284,6)
		practical(at+Y*.253+Z*1.374,WARM,5.7,2.39)
		var base=q+X*s*3.627
		if s<0:box(base+Y*3.86,Vector3(.563,7.841,10.652),20,WHITE,0.,Basis.IDENTITY,1.352)
		else:box(base+Y*3.86-Z*1.068,Vector3(.563,7.841,8.515),20,WHITE,0.,Basis.IDENTITY,1.352)
		for z in [-3.662,1.457,3.211]:
			if s>0 and z>3.:continue
			capital(base+Z*z,5.876,.456)
		for k in 2:
			var seat=q+X*s*2.144-Z*(3.046-k*1.512)
			box(seat+Y*.371,Vector3(1.577,.72,.817),22)
			box(seat+Y*.764,Vector3(1.593,.152,.828),28)
			barrier(seat,1.648,.913)
	var c=q+X*.827+Z*1.659
	red_desk(c,1.773)
	candlestand(c+Y*1.047,1.,3,true)
	var ans=effect(c+Y*2.513+Z*.241,Vector2(1.06,1.451),Color("ffd89c"),.958,1)
	ans.name="CandleAnswer"
	ans.visible=false
	chapel_entry(q)
	person("choir",q+Vector3(-1.195,.078,.465),1,"唱诗班领唱",1.022)
	prompt("votive",c+Z*.807,"点一支蜡烛","inspect",1.197)
	flush("VotiveChapel")


func chapel_entry(q):
	# A transverse passage links this chapel to the long aisle. Warm alcoves,
	# suspended banners and a red inner door define its western boundary.
	floor_tile(-26.3,-10.058,9.994,17.422,.04,17,Color("d6bdb6"),1.68)
	floor_tile(-19.16,-10.12,10.086,12.745,.059,17,Color("f0cdb5"),1.82)
	var left=Vector3(-18.196,.021,9.656)
	box(left+Vector3(-2.139,3.469,-.387),Vector3(4.44,7.233,.789),20,WHITE,.0,Basis.IDENTITY,1.62)
	box(Vector3(-19.34,3.126,11.834),Vector3(.501,6.62,4.477),20,WHITE,.0,Basis.IDENTITY,1.81)
	var door=Vector3(-18.624,.057,9.672)
	front(door+Y*1.197+Z*.076,1.641,2.405,29,Color("c2928d"),.06)
	pointed(door+Z*.139+Y*1.407,.876,1.216,.171,BRONZE,.152,.087)
	light_patch(door+Z*.843+Y*.03,2.817,3.16,Color("ff8e5d"),.286)
	for s in [-1.,1.]:
		var pilaster=q+X*s*3.413+Z*3.41
		box(pilaster+Y*3.31,Vector3(.748,6.674,.831),20,Color("e4d0bd"),.0,Basis.IDENTITY,1.058)
		for h in [.137,.763,2.689,2.913,5.074]:
			box(pilaster+Y*h,Vector3(.895,.117,.96),21)
			box(pilaster+Y*(h+.079),Vector3(.867,.042,.944),-1,GOLD,.138)
		var hang=pilaster+Z*.485+Y*4.498
		front(hang,.694,2.868,28,Color("905c9f"),.192)
		for dx in [-.358,.358]:strut(hang+X*dx-Y*1.444,hang+X*dx+Y*1.444,.032,-1,GOLD,.341)
		strut(hang+X*.402-Y*1.413,hang-X*.402-Y*1.413,.046,-1,GOLD,.227)
		var lamp=pilaster+Z*.72-X*s*.109+Y*2.121
		lantern(lamp,1.123)
		glow(lamp+Z*.142,.896,WARM,.361)
		practical(lamp+Z*.291,WARM,3.631,1.811)
		barrier(pilaster,.807,.894)
	for j in range(3):
		var at=Vector3(-18.974,.081,10.213+j*.883)
		box(at+Y*.344,Vector3(.402,.709,.689),22)
		candle(at+Y*.727,.772)
	var sill=Vector3(-14.117,.069,10.161)
	box(sill,Vector3(5.44,.077,.331),21)
	for s in [-1.,1.]:
		var at=q+X*s*2.836+Y*.084
		for j in 3:
			var block_at=at+Z*(.187+j*.76)
			box(block_at+Y*.262,Vector3(.46,.497,.687),22)
			box(block_at+Y*.519,Vector3(.481,.038,.695),28,Color("a24245"))
			barrier(block_at,.482,.727)
	# Light enters through the paired high windows and falls on the rug.
	effect(q+Y*2.293-Z*2.629,Vector2(4.624,6.71),Color("ffe7c4"),.37,6)
	light_patch(q+Y*.083-Z*.097,4.824,5.972,Color("ffdbaf"),.225)
