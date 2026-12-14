extends "res://game/timber.gd"
## Remnants of the old winter network. Warm light is reserved for inhabited
## places. The clear blue lamps belong to the signal system beyond the town.
func cabin_camp(q):
	# Raised timber shelter with a fitted canvas fly, stove pipe and stacked
	# provisions. It is open toward the player, with the back wall half glazed.
	var w=4.613;var d=2.761;var h=2.032
	var right=q+X*w*.5;var left=q-X*w*.5
	box(q-Z*d*.5+Y*.11,Vector3(w+.12,.214,d+.15),7,Color("b0a499"),.0,Basis.IDENTITY,1.238)
	for j in 3:
		box(q+Y*(.033+j*.065)+Z*(.52-j*.221),Vector3(2.611,.087,.279),7)
	for post in [left,right,left-Z*d,right-Z*d]:
		box(post+Y*h*.5,Vector3(.199,h,.212),7)
		for y in [.25,1.771,1.93]:box(post+Y*y,Vector3(.249,.092,.247),-1,IRON)
		var inner=X*(-signf(post.x-q.x))
		strut(post+Y*1.32,post+Y*1.99+inner*.712,.124,7)
		strut(post+Y*1.407,post+Y*1.93+Z*signf(q.z-d*.5-post.z)*.568,.127,7)
	for j in 10:
		var center=q-Z*d+Y*(.281+j*.19)
		box(center,Vector3(w,.185,.194),7,Color("b69a83"),.0,Basis.IDENTITY,1.366)
		if j<4:
			for side in [-1,1]:box(q+Vector3(side*w*.5,.281+j*.19,-d*.5),Vector3(.155,.18,d),7)
	for k in [-1,1]:
		var v=q+Vector3(k*1.066,1.14,-d+.12)
		mullion(v,1.116,1.125,10,false)
		glow(v,1.948,Color("ffa258"),.171)
	var ridge=q+Y*h-Z*d*.5
	pitched(ridge,d+1.076,w+.991,1.698,true,true,true)
	for j in 16:
		var z=q.z+.393
		var spot=Vector3(q.x+(j-7.5)*.319,ridge.y+.033,z)
		if j%3!=2:icicle(spot,rng.randf_range(.184,.647))
	var pipe=q+Vector3(-1.413,.68,-1.513)
	column(pipe,.129,.127,3.13,8,-1,IRON)
	column(pipe+Y*3.136,.194,.17,.125,8,7)
	column(pipe+Y*3.25,.207,.164,.081,7,3)
	mist(pipe+Y*4.248,1.779,2.848,.339)
	crate(left+Vector3(.538,.223,-.434),.721)
	crate(left+Vector3(1.24,.223,-.61),.552)
	cask(right+Vector3(-.362,.214,-.566),.91)
	var tool=q+Y*.724-X*.069-Z*.68
	box(tool,Vector3(1.988,.132,.72),7)
	for k in [-1,1]:
		box(tool+X*k*.742-Y*.317,Vector3(.137,.517,.49),7)
	for j in 4:
		var pos=tool+X*(.282*j-.437)+Y*.116
		fixture(pos+Z*.161,P.BOTTLE if j%2 else P.CANISTER,.168,.24+j*.027,.074,Basis.IDENTITY,[Color("efc391"),ICE,Color("f19170"),BONE][j],.081,.03)
	woven_rope(left+Y*2.01+Z*.12,right+Y*2.01+Z*.12,.428,.027,-1,WOOD_DARK,true)
	guiding_light(right+X*.158+Z*.281,2.046,1.,true)
	practical(q+Vector3(-.572,1.301,-.832),Color("ffb66c"),4.08,2.68)
	light_patch(q+Z*.178,4.81,3.961,Color("ffa975"),.188)
	ao(q+Z*.371,5.23,1.944,.729)
	log_stack(left-X*.534+Z*.981,.882)
	winter_detail(q+Vector3(-1.476,.237,-.195),8,1.073,.996,false,-.177,Color("f6e8d8"))
	winter_detail(q+Vector3(1.372,.206,-.098),7,1.329,1.102,true,.094)
	winter_detail(q+Vector3(-1.87,1.536,.354),9,1.626,.526,false,.0,Color("e5c8c1"),.019)
	winter_detail(q+Vector3(.046,1.526,.348),9,2.153,.594,false,.0,Color("e6cbbe"),.019)
	winter_detail(q+Vector3(1.928,1.542,.354),9,1.529,.514,false,.0,Color("e6cdbe"),.019)
	flush("WayStation")

func firepit(q):
	# Three independent depths. The hanging kettle is clear of the fire,
	# with the rack behind, and a foreshortened circle of glowing logs.
	for j in 11:rng.randf()
	var birch=Color("e2d8c9")
	var embers=Color("dbd2c9")
	fixture(q+Z*.31-Y*.013,P.COALS,1.737,.531,.048,Basis.IDENTITY,embers,.107,.041,.822)
	fixture(q-Z*.087-Y*.024,P.RACK,2.48,1.971,.072,Basis.IDENTITY,birch,.115,.078,.171)
	var hot=q+Y*.556+Z*.238
	effect(hot,Vector2(.923,.794),WARM,1.,1)
	effect(hot+Y*.791,Vector2(1.28,1.621),Color("ffdd8e"),.854,9)
	glow(hot,.876,Color("ffba68"),.275)
	glow(hot,2.282,Color("ff8948"),.245)
	glow(hot,3.661,Color("ffae68"),.119)
	light_patch(q,4.743,4.139,Color("ff963d"),.199)
	ao(q,2.343,1.767,.839)
	flames.append(hot)
	practical(hot+Y*.136,Color("ff9d60"),4.01,1.433)
	mist(q+Vector3(.0,1.709,-.068),.681,1.511,.142)
	for k in [-1,1]:
		var pos=q+X*k*1.554+Z*.157
		fixture(pos+Z*.379-Y*.014,P.LOGS,.825,.615,.104,Basis(Y,-k*.225),Color("c2bdb9"),.083,.042,.576,k==1)
		ao(pos,1.091,1.627,.716)
	flush("WatchFire")

func relay(q,id):
	var east=id=="relay_e"
	# Carved blue-stone frame, real cut-through openings and a bronze bell.
	# Position the lamp at the inset jewel, away from the engraved surface.
	fixture(q-Y*.033,P.RELAY,1.638,2.855,.172,Basis.IDENTITY,Color("e1e1e8"),.177,.092,.0,east)
	ao(q,2.691,1.879,.817)
	drift(q-X*.622,.847,.798,.414)
	berry(q+X*.613+Z*.461,.847,true)
	barrier(q,1.39,1.33)
	prompt(id,q+Z*.698,"接通"+("西岸铃" if id=="relay_w" else "东岸铃"),"relay",1.742)
	flush("RelayBell")
	signal_answer(q,id,1.379)

func signal_answer(q,id,high):
	# The response is a lit jewel and motes ascending through the arch.
	# A soft, restrained reflection keeps the physical bell legible.
	var summit=id=="summit"
	var p=q+Y*high+Z*(.353 if summit else .242)
	var glow_at=p if summit else q+Y*.473+Z*.244
	var glint=glow(glow_at,1.587 if summit else .749,Color("88f5fb"),.74)
	var halo=glow(p,2.112 if summit else 1.328,JADE,.447 if summit else .341)
	var pool=light_patch(q+Z*.271,3.42,3.03,JADE,.224)
	var sparks=effect(p+Y*.492,Vector2(1.19,1.382),JADE,.811,9)
	var light=effect(glow_at,Vector2(.394,.583) if summit else Vector2(.152,.231),Color("bbf3ff"),.854,8)
	for ob in [halo,glint,pool,sparks,light]:
		ob.visible=false;ob.set_meta("signal",id)

func cache(q,id):
	ao(q,1.81,1.218,.839)
	flush("ChestSurround")
	# Keep the empty coffer on site. Only the open state is visible after
	# looting and restoring a save, even across an encounter on its doorstep.
	fixture(q+Z*.079-Y*.022,P.OPEN,1.133,1.213,.181,Basis.IDENTITY,Color("cbc3c2"),.089,.056,.236)
	var empty=flush("OpenedCoffer")
	empty.set_meta("cache",id);empty.set_meta("looted",true);empty.visible=false
	fixture(q+Z*.091-Y*.022,P.CHEST,1.144,.951,.187,Basis.IDENTITY,Color("e5d6bb"),.144,.061,.143)
	var lid=flush("Lid")
	var sparkle=glow(q+Y*.421+Z*.243,.471,WARM,.47)
	for ob in [lid,sparkle]:ob.set_meta("cache",id)
	barrier(q,1.086,.716)
	prompt(id,q+Z*.287,"打开补给箱","cache",1.448)

func mill(q):
	# The raceway discharges beside a slowly turning overshot wheel.
	var base=q+Y*.18
	box(base-Y*1.351-Z*1.38,Vector3(4.341,2.746,2.965),GRANITE)
	box(base-Z*1.527+Y*1.376,Vector3(4.013,2.752,3.064),0,Color("a8abaf"),.0,Basis.IDENTITY,1.51)
	for k in [-1,1]:
		box(base+X*k*1.936+Y*1.451+Z*.063,Vector3(.175,2.902,.201),7)
		mullion(base+Vector3(k*1.149,1.764,.044),.781,1.201,10,false)
	for y in [.32,1.031,2.533,2.725]:box(base+Y*y+Z*.067,Vector3(4.212,.118,.165),7)
	pitched(base+Y*2.729-Z*1.51,4.84,3.92,1.951,false,true,true)
	for j in 13:
		if j%3:icicle(base+Vector3((j-6)*.343,2.761,.453),rng.randf_range(.273,.783))
	woven_rope(base-X*2.037+Y*2.677+Z*.217,base+X*2.037+Y*2.677+Z*.217,.474,.023,-1,IRON,true)
	practical(base+Vector3(1.23,1.624,.269),WARM,4.66,1.984)
	var v=q+Vector3(1.509,.81,1.05)
	millwheel(v,2.367)
	for j in 3:
		var b=q+Vector3(1.483,.0,-.67)+Z*j*.842
		strut(b-X*1.861,b+X*.925,.131,7)
	for j in 6:
		var pos=q+Vector3(-1.638+j*.269,.194,.581)
		box(pos,Vector3(.25,.152,.943),7)
		if j%2:icicle(pos+Z*.44,.649)
	flush("SluiceHouse")

func signal_tower(q):
	# A weathered network repeater, assembled as a belfry. Octagonal drums,
	# flying braces and broken aerial rings echo the doors of the cathedral.
	ao(q,8.438,5.271,.836)
	for row in [[.0,2.621,2.461,.378],[.373,2.312,2.214,.27],[.638,2.092,1.912,2.684],[3.289,2.109,2.191,.261],[3.547,2.16,2.254,.216]]:
		column(q+Y*row[0],row[1],row[2],row[3],8,0,Color("b8b7b3"))
	for j in 8:
		var angle=TAU*j/8.;var v=Vector3(sin(angle),.0,cos(angle));var b=Basis(Y,angle)
		var foot=q+v*1.864
		box(foot+Y*1.872,Vector3(.82,2.356,.161),-1,IRON,.0,b)
		front(foot+Y*1.859+v*.103,.675,1.979,13,Color("8390a4"),.187,b)
		var corner=q+v.rotated(Y,.392699)*2.023
		strut(corner+Y*.501+v*.293,corner+Y*3.286,.214,1)
		var pier=q+v.rotated(Y,.392699)*1.524+Y*3.747
		column(pier,.16,.134,2.717,8,1)
		for h in [.2,2.416]:column(pier+Y*h,.221,.22,.11,8,-1,BRONZE)
		box(pier+Y*1.829,Vector3(.234,.716,.232),-1,LARCH)
	# A continuous eight-sided slate steeple. Lead seams follow the pitch.
	# Individual hoods have their own return walls, sill and snow caps.
	var profile=[[6.271,2.285],[6.56,1.944],[7.42,1.506],[8.52,1.036],[10.927,.111]]
	column(q+Y*6.158,2.034,2.295,.176,8,7,Color("8b705e"))
	column(q+Y*6.285,2.329,2.25,.112,8,3,Color("cfdee0"))
	for j in 8:
		var basis=Basis(Y,TAU*j/8.)
		var left=basis.z.rotated(Y,-PI/8.)
		var right=basis.z.rotated(Y,PI/8.)
		for band in range(profile.size()-1):
			var lo=profile[band];var hi=profile[band+1]
			var p0=q+Y*lo[0]+left*lo[1]
			var p1=q+Y*lo[0]+right*lo[1]
			var p2=q+Y*hi[0]+left*hi[1]
			var p3=q+Y*hi[0]+right*hi[1]
			var n=(basis.z*(hi[0]-lo[0])+Y*(lo[1]-hi[1])).normalized()
			quad(p2,p3,p1,p0,4,Color("9fb2c2") if j%2 else Color("b9cbd2"),.026,Vector2(maxf(1.,roundf(lo[1]*1.22)),(hi[0]-lo[0])*1.412),n)
			strut(p0,p2,.062,-1,IRON,.069)
			if j%3!=2:strut(p0+left*.032,p2+left*.032,.027,-1,Color("9eaeb1"),.137)
			if band<2:
				for k in range(7):
					var f=(k+.5)/7.
					var depth=.083+absf(sin(j*7.12+k*5.41))*.257
					if (j+k+band)%4==0:continue
					var rim=p0.lerp(p1,f)+n*.023
					var up=p2.lerp(p3,f)-p0.lerp(p1,f)
					if band==1 and k not in [0,1,6]:continue
					strut(rim,rim+up*depth,.045,3,Color("c5d4e2"),.0,lo[1]*.104)
		var curb=q+Y*6.316+basis.z*2.069
		if j%2==0:
			var a=curb-Y*.073
			box(a+Y*.433-basis.z*.356,Vector3(.759,.926,.952),1,Color("c5beb0"),.0,basis)
			front(a+Y*.46+basis.z*.126,.436,.769,13,Color("e3c99f"),.267,basis)
			for side in [-1,1]:
				var start=a+basis.x*side*.49+Y*.753+basis.z*.224
				var end=a+Y*1.373+basis.z*.224
				quad(end,end-basis.z*1.301,start-basis.z*1.301,start,4,WHITE,.05,Vector2(1.,1.),(basis.x*side+Y*.72).normalized())
				strut(start,end,.151,7,Color("ae9074"))
				strut(start+Y*.083,end+Y*.083,.069,3,MILK)
				strut(a+basis.x*side*.323+basis.z*.164,a+basis.x*side*.323+basis.z*.164+Y*.867,.074,7)
			tri(a+Y*1.36+basis.z*.17,a-basis.x*.465+Y*.758+basis.z*.17,a+basis.x*.465+Y*.758+basis.z*.17,7,WHITE,.061,basis.z)
			box(a+basis.z*.208,Vector3(.836,.085,.207),3,MILK,.0,basis)
		else:
			for k in 3:icicle(curb+basis.x*((k-1)*.413),.296+.236*absf(cos(.737+j+k*2.32)))
	column(q+Y*10.528,.258,.173,.352,8,-1,BRONZE,.14)
	column(q+Y*10.899,.151,.037,.824,8,-1,GOLD,.21)
	ring(q+Y*11.333,.257,.047,GOLD,.056,.0,TAU,12,1.,.212)
	box(q+Y*11.316,Vector3(.153,.153,.143),-1,BONE,.42,Basis(Z,.785))

	# The bell repeats the engraved solar motif on the chapel roof.
	fixture(q+Y*3.993+Z*.273,P.BELL,1.866,2.161,.231,Basis.IDENTITY,Color("d9d6ca"),.24,.172)
	for s in [-1.,1.]:
		fixture(q+X*s*1.429+Y*3.693+Z*.612,P.PILASTER,.348,2.628,.113,Basis.IDENTITY,Color("b8b2b4"),.123,.04)
	practical(q+Vector3(.381,5.298,1.476),Color("ffcd86"),2.77,1.123)
	# Dark evergreen branches and a few fragments of the fallen cornice.
	for side in [-1,1]:
		winter_detail(q+Vector3(1.928*side,.019,1.748),4,1.328,.817,side>0,.24*side,Color("b7c5c7"))
		winter_detail(q+Vector3(1.449*side,.018,2.079),3,1.07,.53,side<0,.274*side,Color("b3bbc6"))
		for j in range(3):
			var root_at=q+Vector3((.769+j*.169)*side,3.556,1.479)
			icicle(root_at,.18+.23*absf(sin(j*2.8+side)))
	for j in [-1,1]:
		var edge=q+Vector3(j*2.986,.0,1.64)
		torchiere(edge,.979)
		woven_rope(edge+Y*1.323,q+Y*3.602+X*1.774*j+Z*.787,.678,.043,-1,LARCH,true)
	var console_at=q+Z*2.544
	var marble=Color("bfccdf")
	fixture(console_at+Z*.145,P.RELAY,1.496,.74,.377,Basis.IDENTITY,marble,.127,.026,.036,false,Rect2i(0,68,57,26))
	fixture(console_at+Vector3(.0,.671,.255),P.CONTROL,1.373,.428,.132,Basis.IDENTITY,Color("d5d6da"),.219,.043,.411)
	for side in [-1.,1.]:
		fixture(console_at+X*side*.645+Z*.228,P.PIER,.197,.768,.11,Basis.IDENTITY,Color("cbbdaf"),.123,.047,.0,side>0.,Rect2i(0,61,22,41))
		fixture(console_at+X*side*.645+Z*.148+Y*.761,P.LAMP,.236,.402,.048,Basis.IDENTITY,WHITE,-.112,.023)
		glow(console_at+X*side*.645+Y*.909+Z*.237,.511,JADE,.313)
	ao(console_at,2.493,1.42,.764)
	flush("WeatherBeacon")
	signal_answer(q,"summit",4.882)
	barrier(q,4.677,5.743)
	prompt("summit",console_at+Z*.412,"重启北境中继塔","relay",1.748)
