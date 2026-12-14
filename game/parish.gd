extends "res://game/ward.gd"
const OXIDE=Color("789291")
const COPPER=Color("cea576")
const GREY=Color("9aacc9")
const VIOLET=Color("645697")
const WICK=Color("ffe9a9")
const ICE=Color("a2deff")
func pointed(q,half,h,thick,c,dep=.1,g=.0):
	# Pair of segmental ribs meeting at a lancet apex.
	for side in [-1.,1.]:
		var start=q+X*half*side
		for j in range(1,10):
			var t=j*.11111111
			var at=q+X*side*half*(1.-pow(t,1.77))+Y*h*t
			strut(start,at,thick,-1,c,g,dep)
			start=at
func lancet(q,w,h,kind=13,indoor=false,dir=0.):
	var b=Basis(Y,dir)
	var v=b.z;var u=b.x
	var matc=BRONZE if indoor else GREY
	box(q+Y*h*.5,Vector3(w+.25,h+.18,.217),20 if indoor else 1,WHITE,.0,b)
	front(q+Y*h*.5+v*.13,w,h,kind,WHITE,.14,b)
	for side in [-1,1]:
		var at=q+u*side*(w*.5+.082)+v*.136
		box(at+Y*(h*.39),Vector3(.134,h*.783,.14),21 if indoor else 1,WHITE,0.,b)
		box(at+Y*(h*.39)+v*.071,Vector3(.033,h*.769,.046),-1,matc,.135,b)
		box(at+Y*.109,Vector3(.233,.288,.325),20 if indoor else 0,WHITE,0.,b)
	for y in [-.12,.02]:
		box(q+Y*y+v*.11,Vector3(w+.522,.112,.44),20 if indoor else 1,WHITE,.0,b)
	if absf(dir)<.005:
		pointed(q+Y*h*.688+Z*.189,w*.559,h*.357,.103,matc,.197,.095)
		pointed(q+Y*h*.686+Z*.215,w*.508,h*.322,.041,BLACK,.091)
	glow(q+Y*h*.55+v*.25,w*1.18,Color("ffe6be") if indoor else Color("96cffb"),.217)
func saint(q,side):
	# Weathered bronze heralds. Folded wing vanes, short cape, raised lamp.
	for a in [[0.,.86,.13,0],[.13,.704,.513,1],[.642,.836,.087,0]]:
		box(q+Y*(a[0]+a[2]*.5),Vector3(a[1],a[2],a[1]),a[3])
	front(q+Z*.36+Y*.386,.58,.442,14,MILK,.19)
	column(q+Y*.737,.314,.323,.099,12,-1,BRONZE,.18)
	ornament(q+Y*.772+Z*.015,1.983,2.164,0,side>0,Color("dbe7dc"))
	glow(q+Y*2.315-X*side*.427,.316,GOLD,.23)

func cathedral(q):
	# Imbricated nave, rose window above a deeply recessed twin door and
	# repeated flying buttresses on the square's north side.
	box(q+Y*5.1-Z*4.77,Vector3(30.,10.37,7.53),1,Color("c5d2e3"),0.,Basis.IDENTITY,1.76)
	for s in [-1,1]:
		var wing=q+X*s*6.531-Z*.83
		box(wing+Y*4.39-Z*1.79,Vector3(7.7,8.8,3.6),1,WHITE,0.,Basis.IDENTITY,1.83)
		for j in 3:
			var post=q+X*s*(2.39+j*3.017)-Z*(.22+j*.362)
			box(post+Y*4.16-Z*.421,Vector3(.799,8.49,1.49),1,WHITE,0.,Basis.IDENTITY,1.22)
			for r in [[.19,1.19,.43],[.49,1.083,.149],[2.99,.93,.18],[4.91,1.16,.241],[6.84,1.16,.242]]:
				box(post+Y*r[0]-Z*.377,Vector3(r[1],r[2],1.731),1,MILK)
				box(post+Y*(r[0]+r[2]*.55)-Z*.379,Vector3(r[1]+.047,.062,1.77),3,MILK)
			if j<2:
				lancet(wing+X*s*(-2.77+j*3.083)+Y*1.04,1.19,3.35,13)
				lancet(wing+X*s*(-2.77+j*3.083)+Y*4.87,1.34,3.32,13)
			for signx in [-1,1]:
				box(post+X*.326*signx+Z*.39+Y*3.66,Vector3(.123,7.21,.18),1,MILK)
				box(post+X*.326*signx+Z*.501+Y*3.66,Vector3(.025,7.19,.037),-1,ROCK,.18)
		var tower=q+X*s*10.26-Z*1.42
		box(tower+Y*5.95-Z*1.73,Vector3(3.84,12.,3.555),1,WHITE,0.,Basis.IDENTITY,1.696)
		for h in [1.11,5.44,9.12]:lancet(tower+Y*h,1.45,3.04)
		# Snow-covered parapets withdraw behind each pilaster.
		for i in range(5):
			var p=q+X*s*(5.84+i*.953)-Z*.829
			drift(p,2.06,1.59,1.01+.178*i,Color("acbed9"))
	box(q+Y*4.284-Z*.379,Vector3(4.088,8.59,.763),1,WHITE,0.,Basis.IDENTITY,1.72)
	var door=q+Y*.092+Z*.076
	for s in [-1.,1.]:
		var c=door+X*s*.681
		box(c+Y*1.226+Z*.079,Vector3(1.329,2.45,.096),-1,Color("442b28"),.39)
		box(c+Y*.129+Z*.461,Vector3(1.34,.141,.715),0)
		for j in 3:
			var base=door+X*s*(1.38+.144*j)+Z*(.17+j*.083)
			column(base,.106,.087,2.793,8,1,MILK)
			for y in [.101,.311,2.332,2.545]:
				column(base+Y*y,.16,.14,.104,8,-1,ROCK)
		var ridge=door+Y*2.49+X*s*1.91+Z*.49
		var apex=door+Y*5.018+Z*.49
		strut(ridge,apex,.257,1,WHITE,0.,.35)
		strut(ridge+Y*.127,apex+Y*.127,.096,3,MILK,0.,.39)
		strut(ridge+Y*.024+Z*.195,apex+Y*.024+Z*.195,.032,-1,WHITE,.38)
		box(door+Y*1.365+X*s*1.895+Z*.354,Vector3(.204,2.73,.464),1)
		for j in range(4):
			var t=float(j)*.213+.058
			var a=ridge.lerp(apex,t)
			column(a+Y*.081,.091,.027,.244,5,-1,ROCK)
		saint(q+X*s*4.463+Z*1.48-Y*.455,s)
		torchiere(q+X*s*2.33+Z*2.453-Y*.465,1.024)
	box(door+Y*1.237+Z*.123,Vector3(.193,2.56,.19),1)
	for y in [2.36,2.541]:box(door+Y*y+Z*.318,Vector3(3.7,.17,.361),1)
	for j in 3:pointed(door+Y*2.34+Z*(.341+j*.074),1.33+j*.157,1.37+j*.236,.103,GREY if j!=1 else GOLD,.148,.11)
	for s in [-1,1]:
		var v=door+Y*2.64+X*s*.77+Z*.491
		ring(v,.241,.052,GREY,.072,0,TAU,12)
		strut(v-X*.184,v+X*.184,.035,-1,GOLD)
		strut(v-Y*.183,v+Y*.183,.037,-1,GOLD)
		front(door+Y*2.24+X*s*.647+Z*.529,.184,.227,12)
	var badge=door+Y*3.191+Z*.66
	column(badge,.312,.33,.09,10,-1,BRONZE,.09,Basis(X,PI*.5))
	front(badge+Z*.096,.446,.446,12,BONE,.19)
	var glass=door+Y*6.037+Z*.063
	front(glass,2.762,2.762,26,WHITE,.26)
	for i in range(2):ring(glass+Z*.116,1.42+.12*i,.138,ROCK,.22,0.,TAU,32)
	glow(glass+Z*.221,2.55,Color("a9d7fe"),.41)
	# Recessed portal with carved quatrefoil moulding. The two open lancets
	# behind it make a bright threshold at the top of the stairs.
	var carved=door+Z*.709
	for side in [-1.,1.]:
		var plinth=carved+X*side*1.553
		for j in 5:
			var foot=plinth+Y*(.43+j*.339)
			column(foot,.115,.106,.318,8,1,Color("bfd2e6"),.044)
			column(foot+Y*.327,.126,.121,.044,8,-1,GREY,.193)
		var leaf=carved+X*side*.688+Y*2.454
		for k in 3:
			var pt=leaf+Y*.243+X*side*(k-1)*.309+Y*(1-k)*.061
			var u=pt+Y*.162
			for slant in [-1.,1.]:
				strut(u+Y*.207,pt+X*.142*slant,.042,-1,BRONZE,.223,.059)
				strut(pt+X*.142*slant,pt-Y*.123,.045,-1,GREY,.179,.051)
		for h in [2.047,2.167,2.251]:
			column(plinth+Y*h,.159,.173,.086,8,-1,BRONZE,.142)
		var flare=q+X*side*2.24+Z*.558+Y*2.019
		glow(flare+Z*.361,1.49,WARM,.266)
		practical(flare+Z*1.07,Color("ffa668"),3.331,1.962)
		# A second set of articulated ribs sits just clear of the masonry.
		for j in 6:
			var t=(j+.5)/6.
			var foot=carved+Y*(2.343+t*2.149)+X*side*(1.59*(1.-pow(t,1.77)))
			front(foot,.108,.128,12,Color("ffe4ae"),.531)
	for i in range(9):
		var t=i*TAU/9.
		var at=glass+Vector3(cos(t)*.926,sin(t)*.926,.139)
		ring(at,.271,.051,GREY,.112,0.,TAU,10,1.,.188)
	var crest=carved+Y*3.448+Z*.026
	ring(crest,.279,.06,BRONZE,.083,0,TAU,8,1.,.328)
	for i in range(8):
		var t=i*PI/4.
		var axis=Vector3(cos(t),sin(t),0.)
		strut(crest+axis*.125,crest+axis*(.454 if i%2==0 else .276),.03,-1,GOLD,.474)
	practical(door+Y*3.22+Z*1.62,Color("b8dfff"),5.42,1.258)
	flush("AbbeyGateAndTransept")
	hinged_entry(door)
func hinged_entry(door):
	# Each leaf is a pivoted, two-sided panel. Its inner face stays visible
	# when it swings toward the plaza. Shutters and masonry remain stationary.
	for s in [-1.,1.]:
		var x=door+X*s*.691
		front(x+Y*1.37+Z*.137,.714,1.831,24,Color("cd8854"),.49)
		for k in range(4):
			var ledge=x+Y*(.337+k*.073)+Z*(.32-k*.05)
			box(ledge,Vector3(1.29,.066,.114),22,Color("b9835b"),.223)
		glow(x+Y*1.172+Z*.173,1.08,Color("ffb563"),.366)
	flush("DoorwayLight")
	for side in [-1.,1.]:
		var anchor=door+X*side*1.304+Z*.519
		var base=-X*side*.642
		box(base+Y*1.287,Vector3(1.288,2.156,.154),7,Color("866b5a"))
		for zsign in [-1.,1.]:
			var center=base+Z*zsign*.088
			front(center+Y*1.294,1.203,2.148,15,Color("787a86"),.02,Basis(Y,.0 if zsign>0. else PI))
			for k in range(8):
				var a=center+X*(k-3.5)*.141
				box(a+Y*1.267+Z*zsign*.018,Vector3(.057,1.975,.038),-1,Color("243147"),.041)
			for h in [.343,2.124,2.208]:
				box(center+Y*h+Z*.046*zsign,Vector3(1.238,.055,.054),-1,BRONZE,.223)
				for k in [-1,0,1]:
					box(center+Y*h+X*k*.487+Z*.093*zsign,Vector3(.051,.071,.045),-1,GOLD,.241)
			for signx in [-1.,1.]:
				var arm=center+X*.526*signx+Y*1.778+Z*.044*zsign
				strut(arm,center+Y*2.072+Z*.044*zsign,.045,-1,BRONZE,.179,.042)
			var grip=center-X*side*.414+Y*1.127+Z*.084*zsign
			box(grip,Vector3(.133,.229,.096),-1,BRONZE,.222)
			ring(grip+Z*.059*zsign,.097,.028,GOLD,.04,0.,TAU,9,1.17,.235)
		var leaf=flush("CarvedDoor")
		leaf.position=anchor
		leaf.set_meta("swing",side)
	var fan=effect(door+Z*1.394+Y*.12,Vector2(2.47,3.66),Color("ffb267"),.193,4)
	fan.name="DoorLight"

func sky_ridge():
	# A deep valley of towers and pin lights, seen through the break in the cliffs.
	var dark=Color("213557")
	var mid=Color("3e5d8b")
	var near=Color("1a2d4d")
	floor_tile(-95.,95.,-145.,88.,-11.,3,Color("34456a"),18.)
	box(Vector3(0,9,-94.),Vector3(220.,105.,1.),-1,Color("617aad"),.79)
	for j in 4:
		for i in range(-12,13):
			var x=i*3.76+rng.randf_range(-1.11,1.11)
			var z=-24.-j*9.55+rng.randf_range(-4.,1.)
			var y=rng.randf_range(-3.,6.)+j*1.65
			var q=Vector3(x,y,z)
			var w=rng.randf_range(2.,5.94)
			var c=near.lerp(mid,j*.163+rng.randf()*.24)
			box(q-Y*10.,Vector3(w,20.,4.5),-1,c,.23)
			if i%2==0:
				column(q,w*.67,.09,rng.randf_range(2.05,8.62),5,-1,c.darkened(.22))
			for k in 7:
				var at=q+Vector3((rng.randf()-.5)*w*.78,-.372-k*1.06,2.259)
				var ink=[Color("93c4e9"),Color("f2cd9b"),Color("b3bff2")][(i+k+15)%3]
				front(at,.13+rng.randf()*.151,.39+rng.randf()*.414,-1,ink,rng.randf_range(.36,.998))
		flush("WinterSkyline",-1,false)
	for lane in [-1,1]:
		for j in 15:
			var q=Vector3(lane*rng.randf_range(17.,22.),-2.,j*2.86-17.)
			if room==0 and lane>0 and q.z>-.24 and q.z<14.39:q.x+=10.6
			cliff(q,3.17,2.94,4.37+rng.randf()*1.8,10.)
			fir(q+Y*5.37,rng.randf_range(3.22,6.92),j%4,.37)
		flush("FarRidge",-1,false)
func valley_lamps():
	# Dozens of individual windows and snow-lit chimneys fade into the depth
	# of the ravine. Positions stay in world space during a camera pan.
	var local=RandomNumberGenerator.new();local.seed=72053
	for j in range(96):
		var pos=Vector3(local.randf_range(-24.,24.),local.randf_range(-4.33,10.61),local.randf_range(-23.,-18.23))
		var hue=[Color("bae7ff"),Color("ffe1b3"),Color("acd2f9"),Color("babbff"),Color("e3faff")][j%5]
		var w=local.randf_range(.246,.872)
		effect(pos,Vector2.ONE*w,hue,local.randf_range(.36,.91),8)
		if j%6==0:glow(pos,1.62,hue,.36)
	mist(Vector3(1.56,3.587,-16.53),25.8,11.63,.391)
func street_bell(q):
	# The hood and clapper form a single pierced silhouette. Keep the old
	# roof generator's random sequence for the neighbouring hillside.
	for j in maxi(1,ceili(.751/.258)):rng.randf()
	fixture(q-Y*.023,P.BELLHOUSE,1.759,2.559,.162,Basis.IDENTITY,Color("d6d2d0"),.088,.063)
	var stem=q+Z*.211+Y*1.318
	glow(stem,.72,WARM,.222)
	ao(q,1.823,1.017,.835)
	practical(q+Y*1.036+Z*.917,WARM,3.184,1.44)
	var echo=effect(stem,Vector2(1.743,1.743),Color("ffcd69"),.42,2)
	echo.name="BelfryAnswer"
	echo.visible=false
	barrier(q,1.432,.466)
	flush("BellAndHood")
func lower_causeway():
	# Continue the road into depth, so that the north exit has no visible cliff.
	terrace(-2.443,2.443,-19.79,-9.951,-.043,4.86,2,1.351)
	for s in [-1.,1.]:
		var a=Vector3(s*2.158,.038,-9.94)
		var b=Vector3(s*2.158,.038,-19.491)
		fence(a,b,.652)
		kerb(a-X*s*.157,b-X*s*.157,.242,.077)
		for j in 3:
			var f=Vector3(s*2.444,-.012,-11.478-3.021*j)
			fixture(f,P.BRAZIER,.917,1.251,.441,Basis.IDENTITY,Color("b3c0d2"),.101,.117,.0,false,Rect2i(0,12,39,41))
			column(f+Y*1.172,.311,.274,.065,8,3,MILK)
			var lamp=f+Y*1.536
			lantern(lamp,1.19)
			glow(lamp,1.17,TOAST,.317)
	for j in 4:
		var at=Vector3((j-1.5)*3.59,-.117,-19.49)
		cottage(at,3.478,1 if j%2==1 else 2,3.267,1,j%2==0,true,false,j+22)
	mist(Vector3(.0,.992,-11.238),11.756,5.573,.417)
	valley_lamps()
	flush("DistantVia",-1,false)
func meadow(q,rad,amount):
	for i in amount:
		var a=rng.randf()*TAU
		var pos=q+Vector3(cos(a),0.,sin(a)*.58)*rng.randf_range(.0,rad)
		var shade=[Color("7085a0"),Color("b6c7da"),Color("4e6586")][i%3]
		var l=rng.randf_range(.066,.224)
		for signx in [-1.,1.]:
			var half=X*rng.randf_range(.012,.028)
			tri(pos+Y*l+X*signx*.047,pos-half,pos+half,-1,shade,.09)
func hill():
	sky_ridge()
	# Lower approach, little keeper's house and an elevated landing in the middle.
	floor_tile(-23.,23.,-13.64,30.,-.041,3,Color("b3cae0"),3.26)
	walk(-12.31,12.31,-.64,9.42,0.)
	walk(-2.63,2.63,9.4,16.5,0.)
	paving(-2.29,2.29,7.46,19.4,.002,2,1.34)
	for s in [-1,1]:
		var start=Vector3(s*2.27,.006,7.54);var end=Vector3(s*2.27,.006,18.42)
		kerb(start,end,.196,.066,0,.317)
		kerb(start+X*s*.174,end+X*s*.174,.121,.056,0,.264)
		for j in 6:
			var q=Vector3(s*(3.94+rng.randf_range(-.79,1.42)),0.,10.3+j*1.582)
			drift(q,2.096,1.732,.91+rng.randf()*.47)
			if j in [1,3,4]:fir(q+X*s*.875,rng.randf_range(3.77,5.72),j%4,.12)
		for j in range(9):
			var q=Vector3(s*(5.25+rng.randf_range(.41,5.31)),0.,rng.randf_range(7.4,10.07))
			drift(q,2.006,1.62,rng.randf_range(.38,1.08))
		for j in range(6):
			var q=Vector3(s*(11.77+rng.randf_range(.62,2.12)),0.,j*2.16-4.)
			cliff(q,1.67,2.9,1.99+rng.randf()*1.099,6.)
			fir(q+Y*2.723,4.86+rng.randf(),j%4,.21)
		for j in 4:
			var q=Vector3(s*(5.031+rng.randf()*.55),0.,-1.023-j*1.181)
			cliff(q,2.19,1.76,rng.randf_range(1.6,2.2),5.)
			fir(q+Y*1.807,3.46+rng.randf()*1.48,j%4,.04)
		var at=Vector3(s*5.918,0.,.639 if s<0 else 3.583)
		fir(at+Z*.604+X*(.539 if s<0 else .0),3.48 if s<0 else 3.92,0 if s<0 else 2)
		drift(at,1.083,1.266,.56)
		barrier(at,1.526,1.623)
		for j in [0,1,2,3]:
			var c=Vector3(s*(5.5+j*1.98),0.,5.721+rng.randf_range(-.663,.7))
			meadow(c,1.009,41)
		for j in [0,1]:
			fir(Vector3(s*(8.98+j*2.295),0.,8.641+j*1.41),[3.419,5.48][j],j%4)
		flush("Snowline")
	ornament(Vector3(4.151,.013,6.206),2.009,2.197,2)
	barrier(Vector3(4.151,.01,6.206),.387,.476)
	ornament(Vector3(-10.497,.0,5.721),1.928,1.736,3)
	ornament(Vector3(-10.926,.0,.898),4.383,4.923,1)
	ornament(Vector3(6.615,.02,1.621),4.233,4.39,1,true)
	ao(Vector3(-10.497,.0,5.721),2.,1.122,.69)
	# Two flights on the visual axis of the church. The upper court
	# and lower cottages are separated by a real, 3.6-metre change of level.
	var top=3.60;var half=1.80
	terrace(-15.5,15.5,-17.5,-2.6,top,5.1,3,2.72)
	paving(-2.329,2.329,-10.1,-2.608,top+.018,2,1.32)
	walk(-8.46,8.46,-9.757,-2.558,top+.02)
	terrace(-2.88,2.88,.141,4.786,half,3.1,2,1.325)
	walk(-2.666,2.666,.093,4.85,half+.029)
	stairs(-2.055,2.055,-2.679,.264,top+.022,half+.034,11,.213,0,true)
	stairs(-2.197,2.197,4.57,7.674,half+.031,0.,11,.204,0,true)
	
	ground[0][0]=Rect2(-12.31,1.04,9.281,8.44)
	walk(3.016,12.32,1.04,9.48,0.)
	walk(-4.62,4.62,7.708,9.642,0.)
	# A lateral dogleg is built as a short stair turning west.
	for s in [-1,1]:
		var start=Vector3(s*2.876,top,-2.632)
		var a=start+X*s*4.34
		var b=a+Vector3(s*1.816,0.,-1.291)
		var end=b+X*s*6.333
		for pair in [[start,a],[a,b],[b,end]]:fence(pair[0],pair[1],.795)
		for x in [2.344,2.502]:kerb(Vector3(s*x,top+.041,-9.06),Vector3(s*x,top+.041,-2.689),.148,.061)
		torchiere(Vector3(s*2.709,top+.024,-2.959),1.039)
		torchiere(Vector3(s*2.566,half+.01,.637),.949)
		torchiere(Vector3(s*2.996,0.,7.855),1.038)
		for z in [.77,4.189]:barrier(Vector3(s*2.61,half,z),.612,.616)
		var q=Vector3(s*2.84,half,1.23)
		if s>0:
			fence(q,q+Z*3.466,.614)
			for j in 3:cliff(Vector3(3.818,0.,j*1.6+.4),1.13,1.05,rng.randf_range(.42,1.31),2.07)
		else:
			fence(q,q+Z*.747,.623);fence(q+Z*2.752,q+Z*3.45,.624)
		for x in [4.44,5.53,7.56]:
			var side_base=Vector3(x*s,top+.02,-9.62+rng.randf_range(-.48,.51))
			drift(side_base,2.124,1.586,rng.randf_range(.51,.961))
		for j in 3:
			var at=Vector3(s*(7.081+j*1.016),top,-5.874+j*.38)
			fir(at,3.65+rng.randf()*1.942,j%4,.087)
		dust(Vector3(s*2.035,top+.036,-5.858),1.471,109)
		dust(Vector3(s*1.952,.023,8.858),1.25,73)
		drift(Vector3(s*3.807,0.,8.407),1.232,1.404,.584)
		flush("WatchFires")
	west_stair()
	ornament(Vector3(-7.59,top+.04,-8.335),3.956,4.623,1)
	ornament(Vector3(7.636,top+.04,-7.93),4.198,4.821,1,true)
	var church=Vector3(0.,4.06,-11.655)
	terrace(-2.28,2.28,-13.1,-10.879,4.06,.577,1,1.456)
	stairs(-1.753,1.753,-10.952,-9.282,4.079,3.627,4,.16,0)
	walk(-1.68,1.68,-11.254,-10.94,4.079)
	cathedral(church)
	for s in [-1.,1.]:
		fir(Vector3(s*11.16,3.62,-8.39),6.02,1,.14)
		light_patch(Vector3(s*2.49,top+.039,-6.48),6.,7.52,Color("cde4ff"),.116)
		block(s*4.463-.512,s*4.463+.512,-10.9,-9.407)
		barrier(Vector3(s*2.33,3.62,-9.24),.79,.856)
		barrier(Vector3(s*2.709,3.62,-2.916),.738,.771)
		barrier(Vector3(s*2.996,.0,7.855),.851,.797)
		barrier(Vector3(s*7.824,3.62,-5.591),1.298,1.576)
	cottage(Vector3(-8.241,0.,3.166),3.522,1,3.38,1,false,false,true,0)
	cottage(Vector3(9.806,0.,2.28),3.472,1,3.41,-1,false,true,false,17)
	cask(Vector3(-6.056,0.,3.599),.862)
	cask(Vector3(-6.471,0.,3.868),.706)
	cask(Vector3(7.721,0.,2.86),.881)
	for i in range(7):
		drift(Vector3(-10.39,0.,1.246+i*.658),1.07,.76,.37+rng.randf()*.18)
		fir(Vector3(10.893+rng.randf()*1.52,.04,2.933-i*1.2),3.88+rng.randf(),i%4)
	dust(Vector3(-6.533,.025,4.726),1.88,76)
	# Soft reservoirs of reflected sky between the warm beacon pairs.
	mist(Vector3(-2.694,4.933,-4.292),10.628,5.169,.394)
	mist(Vector3(.479,3.892,-1.491),12.469,4.816,.287)
	mist(Vector3(-5.491,1.169,3.863),7.792,4.136,.233)
	mist(Vector3(4.785,1.252,1.39),7.241,3.157,.269)
	for patch in [[-6.09,2.8,1.24,11.2,3.13,.32],[3.76,2.956,.018,8.13,2.84,.23],[-1.949,4.859,-6.648,10.7,3.77,.37],[.0,1.34,11.08,12.01,3.81,.16],[.0,4.241,-3.372,12.88,4.68,.39],[-5.661,1.256,5.397,8.926,3.35,.177],[4.106,1.292,12.072,11.15,3.44,.272]]:
		mist(Vector3(patch[0],patch[1],patch[2]),patch[3],patch[4],patch[5])
	prompt("enter_church",church+Z*.878,"进入大教堂","gate",1.482)
	prompt("to_lane",Vector3(0,0,15.163),"前往钟楼下街","gate",1.79)
	prompt("lantern",Vector3(2.668,3.636,-3.589),"守夜灯","inspect",1.33)
	person("guide",Vector3(1.267,half+.04,2.77),0,"守阶人",1.079,true)
	person("snowgirl",Vector3(-7.97,0.,5.151),7,"朝圣者",1.003)
	person("reader",Vector3(-3.793,top+.01,-6.064),6,"抄写员",1.019,true)
	person("messenger",Vector3(3.653,top+.01,-6.693),3,"邮差",1.01)
	person("nun",Vector3(-1.417,3.851,-10.142),4,"引路修女",1.024)
func west_stair():
	var xa=-2.854;var xb=-5.719;var z0=2.047;var z1=3.998
	for j in 11:
		var a=lerpf(xa,xb,float(j)/11.);var b=lerpf(xa,xb,float(j+1)/11.)
		var h=lerpf(1.814,.0,float(j)/11.)
		box(Vector3((a+b)*.5,h*.5-.028,(z0+z1)*.5),Vector3(absf(a-b)+.004,h+.058,z1-z0),0,MILK,0.,Basis.IDENTITY,1.28)
		strut(Vector3(b,h,z0),Vector3(b,h,z1),.047,0,Color("c2cdcf"))
		for side in [-1,1]:
			var edge_z=z0 if side<0 else z1
			var length=.157+.286*absf(cos(j*3.72+side*.58))
			box(Vector3((a+b)*.5,h+.017,edge_z+length*(-side)*.5),Vector3(absf(a-b)+.021,.047,length),3,MILK)
	for z in [z0,z1]:
		var a=Vector3(xa,1.859,z);var b=Vector3(xb,.061,z)
		strut(a,b,.166,0);strut(a+Y*.081,b+Y*.081,.047,3)
		if z==z0:
			# Keep the player-facing edge open while climbing.
			for s in range(6):
				var post=a.lerp(b,s/5.)
				strut(post,post+Y*.563,.067,7,WOOD_DARK)
				box(post+Y*.553,Vector3(.122,.112,.124),0)
			strut(a+Y*.58,b+Y*.58,.082,7)
			strut(a+Y*.621,b+Y*.621,.041,3,MILK)
	ground.append([Rect2(xb-.024,z0+.082,xa-xb+.424,z1-z0-.164),0.,1.82,true])
	flush("KeeperSteps")

func lane():
	sky_ridge()
	# Lower ward. Two sloping connections leave the central street, one leading
	# to the high shop row, the other to the inn terrace and lookout.
	floor_tile(-22.,22.,-18.,27.,-4.63,3,Color("a7bdd9"),2.65)
	terrace(-3.359,12.591,-10.,8.679,0.,5.11,3,2.388)
	paving(-1.968,1.963,-9.982,8.664,.018,2,1.35)
	paving(-3.338,12.553,3.14,6.777,.024,2,1.42)
	walk(-3.0,2.711,-9.41,8.288,.019)
	walk(-3.16,12.293,2.815,8.24,.025)
	for s in [-1,1]:
		for x in [2.0,2.185]:
			kerb(Vector3(s*x,.04,-9.983),Vector3(s*x,.04,3.087),.15,.068,0,.286)
		torchiere(Vector3(s*2.136,.047,-7.956),.957)
		kerb(Vector3(-3.146,.057,4.946+s*1.88),Vector3(12.463,.057,4.946+s*1.88),.17,.073)
		for j in range(5):
			var q=Vector3(s*(2.96+rng.randf_range(.41,1.683)),.04,rng.randf_range(-8.39,-1.53))
			drift(q,1.154,1.535,rng.randf_range(.33,1.163))
		dust(Vector3(1.992*s,.051,-4.531),1.941,81)
	fence(Vector3(-3.248,.024,8.561),Vector3(4.148,.024,8.561))
	fence(Vector3(4.148,.024,8.561),Vector3(12.595,.024,8.561))
	for x in [-2.65,4.62,11.8]:torchiere(Vector3(x,.066,7.963),.982,true)
	# The shop terrace and west landing have their own enclosing masonry.
	terrace(-15.896,-3.296,-8.556,2.893,1.948,7.56,3,2.37)
	terrace(-15.896,-6.341,2.874,7.967,1.948,7.56,2,1.249)
	terrace(-6.341,-3.27,3.66,7.988,-.068,5.69,2,1.41)
	# The steps face down-screen and return around the corner at their foot.
	stairs(-6.293,-3.229,2.879,6.42,1.98,.044,12,.154,0,true)
	walk(-6.625,-2.922,6.427,7.706,.049)
	walk(-15.515,-3.541,-8.046,2.958,1.982)
	walk(-15.49,-6.656,2.791,7.594,1.98)
	paving(-15.786,-3.306,.204,2.877,1.978,2,1.421)
	for z in [.27,2.793]:
		kerb(Vector3(-15.666,2.,z),Vector3(-6.34,2.,z),.126,.032,0,.294)
	fence(Vector3(-15.894,1.987,7.956),Vector3(-6.54,1.987,7.956))
	fence(Vector3(-6.537,1.987,7.97),Vector3(-6.537,1.987,3.413))
	fence(Vector3(-3.308,1.987,-7.925),Vector3(-3.308,1.987,2.528))
	fence(Vector3(-15.628,1.987,-7.925),Vector3(-15.628,1.987,7.813))
	fence(Vector3(-6.38,.057,7.916),Vector3(-3.31,.057,7.916))
	for x in [-6.57,-3.14]:
		torchiere(Vector3(x,1.979,2.689),.997,true)
		light_patch(Vector3(x,1.994,2.486),2.6,3.2,Color("f2b676"),.13)
	prop_stall(Vector3(-8.323,1.988,5.76))
	winter_detail(Vector3(-11.929,1.987,6.461),6,1.629,1.104,false,.201)
	winter_detail(Vector3(-13.461,1.997,4.292),7,1.292,1.039,true,-.14)
	ornament(Vector3(2.624,.037,3.568),1.914,2.14,2,true)
	ornament(Vector3(7.184,.038,-2.843),3.316,4.051,1)
	winter_detail(Vector3(11.707,.036,3.225),11,1.986,1.358,true,-.179,Color("e2dbd2"))
	winter_detail(Vector3(6.949,.03,-.981),7,1.462,1.137,false,-.139)
	winter_detail(Vector3(4.964,.059,7.952),10,1.17,.737,false,.09,Color("c8c9cb"))
	winter_detail(Vector3(-2.262,.042,7.974),10,1.217,.78,true,.03,Color("c8c9cb"))
	ornament(Vector3(-14.665,1.991,2.138),3.921,4.643,1)
	ornament(Vector3(-7.854,1.994,-4.341),4.244,4.996,1,true)
	ao(Vector3(11.707,.049,3.225),2.4,1.436,.5)
	barrier(Vector3(2.664,.0,3.624),.244,.34)
	barrier(Vector3(11.707,.036,3.225),1.447,.871)
	barrier(Vector3(-11.929,1.987,6.461),1.471,.881)
	# Houses of different profiles along both sides of the market and high walk.
	cottage(Vector3(-13.589,1.977,-.714),3.138,2,3.364,-1,false,false,false,12)
	cottage(Vector3(-8.337,1.978,-.741),5.088,1,4.027,-1,true,false,false,4)
	cottage(Vector3(-11.283,1.975,4.939),3.126,1,2.68,1,false,true,true,0)
	cottage(Vector3(5.759,.053,-1.443),4.16,2,4.077,-1,true,false,false,8)
	walk(7.315,11.657,2.288,3.266,.049)
	cottage(Vector3(9.617,.057,2.254),3.852,1,3.832,-1,false,false,true,1)
	barrier(Vector3(5.759,.05,-2.114),4.286,1.955)
	walk(2.316,7.394,-1.058,3.233,.03)
	# Separate two-storey house at the west overlook.
	stairs(-5.656,-3.849,-5.12,-1.05,3.891,1.989,12,.121,0,true)
	terrace(-10.226,-3.406,-11.65,-5.006,3.872,6.5,2,1.45)
	walk(-9.908,-3.687,-11.14,-5.112,3.891)
	cottage(Vector3(-7.01,3.91,-8.128),4.431,1,3.271,1,true,true,false,3)
	for x in [-9.967,-3.647]:
		fence(Vector3(x,3.896,-11.413),Vector3(x,3.896,-5.079))
	fence(Vector3(-9.96,3.904,-5.05),Vector3(-5.821,3.904,-5.05))
	torchiere(Vector3(-5.987,3.926,-5.34),.955,true)
	practical(Vector3(-7.61,5.05,-7.411),Color("ffe8b2"),3.07,.613)
	for j in 3:
		var q=Vector3(-13.423+j*.74,1.984,.226-j*.071)
		crate(q,.687)
		if j==0:crate(q+Y*.729,.546)
	# Passage, watch fires, stacked timber and a belvedere.
	for row in [[2.958,-1.71],[3.219,1.741],[10.783,2.786],[-14.13,6.982],[-6.909,2.098]]:
		var q=Vector3(row[0],1.957 if row[0]<-4. else .02,row[1])
		cask(q,.974)
		cask(q+Vector3(.493,0.,.23),.772)
		ao(q,1.633,.938)
	for i in range(8):
		var q=Vector3(rng.randf_range(8.637,12.82),.031,rng.randf_range(-9.11,-4.129))
		cliff(q,1.589,1.779,rng.randf_range(1.488,3.661),6.)
		fir(q+Y*2.608,rng.randf_range(3.292,6.118),i%4,.13)
	for j in 6:
		var q=Vector3(-14.835+j*1.98,1.979,-7.87-rng.randf()*2.)
		fir(q,rng.randf_range(4.94,7.236),j%4,.22)
	for k in range(3):
		var q=Vector3(13.863,.031,-1.891+k*2.42)
		fir(q,rng.randf_range(3.76,5.47),k)
		drift(q,1.066,1.306,.63)
	# The near bank has real roofs below the railing, out of focus at this depth.
	for j in range(6):
		var q=Vector3(-15.233+j*5.816,-4.93,15.003+(j%2)*1.6)
		cottage(q,4.03+(j%3)*.32,1 if j%2 else 2,4.479,1,j%3==0,j%4==0,false,18+j)
		fir(q+Vector3(-2.681,0.,-2.84),5.41+j*.2,j%4,.172)
	for q in [Vector3(-8.74,-2.74,9.547),Vector3(6.866,-3.183,10.143),Vector3(1.489,-2.48,10.92)]:
		fir(q,4.974,1,.17)
	fence(Vector3(12.495,.037,6.629),Vector3(12.495,.037,8.562))
	east_pass()
	# Rounded terraces bridge the transition into the deep valley.
	for s in [-1,1]:
		for j in 3:
			var pt=Vector3(s*(3.821+j*.999),-.071,-9.655-j*1.134)
			cliff(pt,1.685,1.799,rng.randf_range(.53,1.727),5.3)
			fir(pt+Y*1.32,3.487+j*.519,j%4,.13)
	for k in 6:
		var q=Vector3(1.114*k-2.848,-4.444,-15.286-rng.randf()*2.15)
		fir(q,4.272+rng.randf(),k%4,.46)
	mist(Vector3(.25,1.228,-4.407),10.26,3.487,.37)
	mist(Vector3(-9.09,3.271,1.116),10.978,3.55,.227)
	mist(Vector3(7.326,1.767,-2.84),6.8,3.175,.203)
	mist(Vector3(0.,-1.24,10.627),26.38,4.74,.406)
	mist(Vector3(-4.073,3.08,-3.882),9.874,3.745,.266)
	for pt in [Vector3(-12.438,1.994,1.93),Vector3(2.068,.056,5.014),Vector3(7.376,.055,4.975),Vector3(-6.678,2.,5.167)]:dust(pt,1.421,73)
	person("hawker",Vector3(-7.16,1.981,6.177),2,"卖灯人",1.015,true)
	person("lookout",Vector3(-7.157,3.921,-5.941),3,"巡夜人",1.04,false)
	person("patron",Vector3(-11.938,1.989,1.36),6,"风琴师",1.07,true)
	person("child",Vector3(-2.115,.052,4.94),1,"面包学徒",.931)
	person("post",Vector3(1.273,.053,-2.97),3,"见习邮差",.981,true)
	person("gatekeeper",Vector3(4.438,.073,1.419),0,"点灯人",1.096,true)
	person("traveller",Vector3(8.427,.057,6.21),7,"旅人",1.028,true)
	prompt("to_hill",Vector3(0.,.037,-8.826),"前往雪阶广场","gate",1.734)
	prompt("overlook",Vector3(.07,.037,7.909),"看山谷里的灯","inspect",1.36)
	lower_causeway()
	street_bell(Vector3(-4.591,3.904,-8.311))
	prompt("westclock",Vector3(-4.559,3.943,-7.574),"石栏上的铜铃","inspect",1.46)
	flush("Market")
func prop_stall(q):
	box(q+Y*.423,Vector3(2.187,.839,.782),7)
	box(q+Y*.885,Vector3(2.291,.111,.863),7)
	front(q+Y*.585+Z*.418,1.741,.639,18)
	for s in [-1,1]:
		var a=q+X*s*.981
		box(a+Y*.464+Z*.43,Vector3(.087,.83,.068),7)
		box(a+Y*.936,Vector3(.221,.045,.812),0)
		var lamp=a+Y*1.187
		lantern(lamp,.783)
	winter_detail(q+Vector3(-.359,.94,.11),6,1.028,.683,true,.014)
	winter_detail(q+Vector3(.479,.94,.173),8,.693,.629,false,-.16)
	winter_detail(q+Vector3(.0,.284,.454),9,2.27,.701,false,.0,Color("d2bcbc"),.019)
	barrier(q,2.212,.921)

func east_pass():
	# An illuminated gate on the original lower promenade. The level bridge
	# shares the elevation and the kerb of the existing main street.
	terrace(12.51,25.3,3.48,6.659,.026,6.3,2,1.38,false)
	walk(12.15,16.56,3.763,6.367,.047)
	for z in [3.54,6.592]:
		fence(Vector3(12.54,.04,z),Vector3(21.26,.04,z),.702)
		for x in [13.03,17.48]:
			var p=Vector3(x,.064,z)
			# A low masonry return supports the snowy pierced pedestal.
			column(p,.312,.246,1.033,8,0,Color("9fa8b4"))
			fixture(p+Z*.211,P.BRAZIER,.758,1.145,.123,Basis.IDENTITY,Color("ced3dc"),.094,.067,.0,false,Rect2i(0,13,39,40))
			column(p+Y*1.057,.271,.237,.08,8,3,MILK)
			torchiere(p+Y*1.118,.792,true)
		for j in 8:
			var p=Vector3(12.89+j*.883,-.216,z)
			box(p,Vector3(.843,.37,.42),0)
			box(p+Y*.222,Vector3(.807,.081,.423),3)
	for k in range(6):
		var p=Vector3(15.24+1.446*k,-.617,2.03-k%3*.894)
		cliff(p,1.36,1.58,.711,6.31)
		fir(p+Y*.592,4.146+rng.randf()*1.768,k%4,.15)
	for k in range(4):
		var p=Vector3(16.115+k*1.62,-2.312,8.271+(k%2)*.634)
		fir(p,3.23+rng.randf()*.86,k%4,.23)
	var board=Vector3(14.206,.072,3.84)
	fingerpost(board,1,false,0)
	winter_detail(board+Vector3(-.43,.0,-.117),4,.728,.597,true,.21,Color("dae4ea"))

	# Plant the outer ridge all the way to the horizon. The path into
	# the woods remains clear even when viewed from the west and above.
	var saved=rng.state
	for k in 13:
		var p=Vector3(19.198+k*.885,-2.848,-3.06+sin(k*2.462)*1.063)
		var h=3.313+1.53*absf(sin(k*.741))
		cliff(p,2.064,2.231,h,7.814)
		fir(p+Y*(h-.08),3.83+rng.randf()*3.05,(k+1)%4,.319)
	for k in 6:
		var p=Vector3(22.896+k*1.352,-1.59,1.72+(k%3)*.51)
		cliff(p,1.741,1.521,1.442,6.181)
		fir(p+Y*1.25,3.57+sin(k*2.74)*1.213,k%4,.195)
		drift(p+Y*1.346+Z*.866,.924,.619,.567)
	for k in 5:
		var p=Vector3(21.71+1.272*k,-1.194,7.622+sin(k*1.762))
		fir(p,3.021+.682*cos(k*1.843),k%4,.218)
	rng.state=saved
	mist(Vector3(24.51,2.171,3.551),8.184,6.321,.343)
	mist(Vector3(19.225,1.48,5.374),9.63,5.762,.445)
	prompt("to_trail",Vector3(15.756,.047,5.083),"雾松林道","gate",1.986)
