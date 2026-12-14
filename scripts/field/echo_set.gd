extends "res://scripts/field/set_kit.gd"
## Echo Well. Five freestanding floor slabs float above the memory vaults.
const LILAC=Color("d1b4e6")
func ellipse(x,y,rx,ry,num=48):
	var pts=[]
	for j in num:
		var angle=TAU*j/num
		pts.append(Vector2(x+cos(angle)*rx,y+sin(angle)*ry))
	return pts
func compose():
	for j in range(18):
		var a=j*TAU/18.
		var q=Vector3(799.+cos(a)*858.,-986.,sin(a)*975.)
		var h=rng.randf_range(177.,627.)
		lathe(q,76.,51.,h,9,ENAMEL)
		lathe(q+Y*h,53.,56.,9.,9,-1,BLUE,.83)
		hoop(q+Y*(h+28.),68.,4.,LILAC,.89,20)
	draw_part("EchoSpindles",null,Vector3.ZERO,[],false)
	# Transits under the ether. The slot travels behind, between, then past the piers.
	for j in 2:
		var q=p(805.,666.+j*192.,-457.-j*77.)
		beam(q-X*1467.,q+X*1467.,8.,-1,IRON)
		beam(q-X*1467.+Y*5.,q+X*1467.+Y*5.,1.7,-1,BLUE,.75)
		for k in 12:
			var a=q+X*(k-5.5)*212.
			beam(a,a-Y*827.,9.,-1,IRON)
			beam(a-Y*33.,a+X*35.,8.,STEEL);beam(a-Y*33.,a-X*35.,8.,STEEL)
		draw_part("SpectralTracks",null,Vector3.ZERO,[],false)
		flight(q+Y*17.,83.,LILAC)
		draw_part("LostTrain",null,q,["travel",-1.38 if j else 1.72,30.,.86 if j else .21],false)
	var contour=ellipse(800,471,408,203,72)
	for j in contour.size():
		var pt=contour[j]
		if pt.y<382.:pt.y=maxf(308.,pt.y+29.)
		if pt.y>600.:pt.y+=6.
		contour[j]=pt
	platform_outline(contour,-.73,107.,BRICK,BRASS,4,func(v):return (absf(v.x-800.)>155. or v.y>375. and v.y<627.) and absf(v.y-415.)>35. and not (v.y<329. and absf(v.x-800.)<150.))
	for side in [-1,1]:
		var x=193. if side<0 else 1400.
		var island=ellipse(x,420.,147.,80.,40)
		platform_outline(island,-.7,95.,BRICK,BRASS,5,func(v):return absf(v.y-415.)>29. or (v.x-x)*side>0.)
		var a=278. if side<0 else 1138.
		var b=480. if side<0 else 1321.
		course(a,b,388.,447.,-.28,-.28)
		course(a,b,447.,475.,-.28,-39.)
		draw_part("BridgeSkin",mat_grade)
		for z in [388.,447.]:
			var west=p(a+33.,z);var east=p(b-34.,z)
			rail(west,east,17.,3,3.2,BRASS,false)
			for v in [west,east]:bridge_lamp(v,27.,6.5,WARM)
		var q=p(x,413.)
		var center=p(x+side*18.,354.)
		for k in [-1,1]:
			var at=center+X*k*55.
			box(at+Y*58.,Vector3(14.,116.,17.),BRICK)
			box(at+Y*55.+Z*10.,Vector3(6.,97.,2.),BRASS)
			lathe(at+Y*109.,14.,10.,9.,8,BRASS)
			lathe(at+Y*20.,12.,12.,7.,8,STEEL)
		box(center+Y*105.,Vector3(134.,16.,27.),STEEL)
		for k in 6:
			var at=center+X*(k-2.5)*24.+Y*(123.+absf(k-2.5)*4.)
			var b0=Basis(Z,(k-2.5)*.084)*Basis(X,.34)
			box(at,Vector3(28.,11.,63.),ROOF,W,0.,b0)
			box(at+b0.z*31.,Vector3(28.,6.,5.),BRASS,W,0.,b0)
		hoop(q+Y*1.23,53.,2.3,COPPER,.33,40,.86)
		hoop(q+Y*1.53,39.,1.2,BLUE,.69,40,.86)
		for k in 6:
			var a0=PI*k/3.
			var dir=Vector3(cos(a0),0.,sin(a0)*.86)
			beam(q+dir*36.+Y*1.9,q+dir*58.+Y*1.9,2.,BRASS)
		draw_part("StarHouse")
		facade_panel(center+Y*57.+Z*5.,93.,96.,29)
		draw_part("TwinDoor")
		for row in [[x+side*86.,448.],[x-side*35.,492.],[x+side*108.,377.]]:
			var v=p(row[0],row[1])
			bridge_lamp(v,49.,8.7)
			foliage(v,5,73.,109.,.12*side,true)
		draw_part("SatelliteLights")
		var id="gate_w" if side<0 else "gate_e"
		flags_point(floor_at(214 if side<0 else 1384,410.),id,25.)
		var hinge=center+Y*77.+Z*18.
		bearings(hinge,30.,15,4.,ICE)
		draw_part("Dial",null,hinge,["rotate_z",-.13*side])
		for k in range(3):
			var v=q+Y*(51.+k*13.)
			hoop(v,31.-k*5.,1.67,ICE,1.54,36,.86,2.12*k,PI*1.63)
		draw_part("Calibrated",mat_holo,q,["signal",id,true],false)
	# South causeway. Edges taper in reference space, giving a constant real width.
	ribbon([[661,940,637,-.36],[648,947,713,-.36],[621,974,888,-.36],[563,1031,1169,-.36]])
	course(670,926,209.,255.,63.35,63.35)
	steps(686.,917.,249.,329.,64.,11,16.,-.42)
	draw_part("NorthFlightAndSouthernCauseway",mat_grade)
	for side in [-1,1]:
		var a=p(798.+side*144.,706.);var b=p(798.+side*201.,1095.)
		rail(a,b,41.,8,6.69,STONE,true)
		beam(a-Y*28.,b-Y*28.,48.,BRICK,W,0.,22.)
		beam(a-Y*15.,b-Y*15.,4.,BRASS)
		for n in [0.,.60]:
			var v=a.lerp(b,n)
			bridge_lamp(v,64.,13.)
			lathe(v+X*side*36.-Y*186.,12.,51.,188.,8,BRICK)
			for k in 7:crystal(v+X*side*rng.randf_range(9.,60.)+Z*rng.randf_range(-31.,21.),rng.randf_range(17.,47.),LILAC)
		var top=p(800.+side*119.,254.,64.)
		var low=p(800.+side*136.,320.)
		rail(top,low,29.,4,4.9,BRASS,false)
		bridge_lamp(low+X*side*14.,79.,17.)
		for row in [[338.,365.],[324.,593.],[204.,645.],[211.,334.]]:
			var v=p(800.+side*row[0],row[1])
			lathe(v-Y*93.,10.,21.,95.,9,BRICK)
			bridge_lamp(v,62.,14.)
			for k in 3:
				crystal(v+X*side*(26.+k*10.)+Z*27.-Y*rng.randf_range(-3.,30.),rng.randf_range(16.,33.),LILAC)
			foliage(v+Z*10.+X*side*17.,5,76.,106.,.33*side,true)
			foliage(v+Z*12.+X*side*43.,6,64.,81.,.36*side,true)
	draw_part("CrystalGroveAndGateLights")
	var platform=p(800.,450.)
	for j in 44:
		var v=Vector3(cos(TAU*j/44.),0.,sin(TAU*j/44.)*.828)
		beam(platform+Y*1.9+v*(242.-(6. if j%4==0 else 0.)),platform+Y*1.9+v*249.,1.47,-1,COPPER,.47)
	hoop(platform+Y*1.3,249.,2.,COPPER,.27,84,.828)
	draw_part("IncisedIndex")
	for j in 3:hoop(platform+Y*2.,161.,1.5,BLUE,1.38,18,1.,2.094*j,1.73)
	draw_part("RunningMinutes",mat_holo,platform,["rotate_y",.096],false)
	orbits()
func orbits():
	var hub=vertical(801.,137.,224.,64.)
	var south=hub+Z*8.
	var b=Basis(X,PI*.5)
	# A convex aperture cut to the interior of the original star.
	var pts=ellipse(801.,135.,188.,161.,56)
	var poly=[]
	for pt in pts:poly.append(Vector3(pt.x,pt.y,lens.facade(pt.y,224.,64.)))
	project(poly)
	draw_part("EyeOfMemory",mat_grade)
	for side in [-1,1]:
		var q=p(801.+side*203.,250.,64.)
		lathe(q-Y*250.,11.,62.,247.,9,BRICK)
		lathe(q-Y*21.,67.,67.,23.,10,STONE)
		lathe(q-Y*12.,68.,69.,5.,10,BRASS)
		var ingress=p(801.+side*82.,241.,64.)
		beam(q-Y*21.,ingress-Y*21.,40.,BRICK,W,0.,91.)
		beam(q-Z*32.,ingress-Z*32.,7.,BRASS,W,0.,51.)
		beam(q+Z*29.,ingress+Z*29.,7.,BRASS,W,0.,51.)
		for row in [[0,41,26,31,STONE],[27,18,17,132,BRICK],[158,23,24,19,BRASS],[176,28,13,12,STONE]]:
			lathe(q+Y*row[0],row[1],row[2],row[3],8,row[4])
		box(q+Y*89.+Z*17.,Vector3(10.,112.,6.),-1,WARM,.91)
		for j in 5:
			var at=q+X*side*(28.+j*14.)-Z*37.
			lathe(at-Y*147.,2.,19.,149.,8,BRICK)
			crystal(at,24.+rng.randf_range(-6.,36.),LILAC)
		foliage(q+X*side*38.+Y*190.,5,105.,143.,.26*side,true)
	for r in [176.,189.,198.]:
		hoop(south,r,7.3,IRON,.09,70,1.,0.,TAU,b)
		hoop(south+Z*5.,r,1.8,WARM,.91,76,1.,0.,TAU,b)
	draw_part("ClockTower")
	for j in 2:
		var at=hub+Vector3((1 if j else -1)*262.,17.-j*64.,-28.)
		bearings(at,89.-j*13.,27,12.,WARM)
		draw_part("SideEscapement",null,at,["rotate_z",.106 if j else -.142],false)
	var pivot=hub+Z*17.
	for j in 48:
		var frame=Basis(Z,TAU*j/48.)
		var v=frame.x
		box(pivot+v*157.,Vector3(11.,5.,9.),BRASS,W,0.,frame)
		if j%4==0:
			beam(pivot+v*124.,pivot+v*148.,3.21,-1,WARM,.96)
			box(pivot+v*116.,Vector3(6,6,6),-1,ICE,.92,frame*Basis(Z,.75))
	hoop(pivot,152.,3.1,COPPER,.32,72,1.,0.,TAU,b)
	draw_part("RevolvingChapterRing",null,pivot,["rotate_z",-.074],false)
	for j in 2:
		var c=hub+Z*(21.+j*8.)
		var axis=Basis(Z,.621+j*1.724)*b
		hoop(c,138.,2.7,ICE if j==1 else WARM,1.32,72,.33,0.,TAU,axis)
		lathe(c+axis.x*138.-Y*5.,5.,5.,10.,8,-1,WARM,1.)
		draw_part("CelestialTrack",mat_holo,c,["rotate_z",-.104 if j else .154],false)
	glow(hub+Z*27.,123.,LILAC,.21)
	for j in 16:
		var q=p(58.+j*100.,rng.randf_range(90.,875.),rng.randf_range(-499.,-192.))
		var s=rng.randf_range(11.,27.)
		var rot=Basis(Y,j*.34)*Basis(Z,.17*sin(j*1.3))
		for sx in [-1,1]:
			for sy in [-1,1]:
				var edge=q+(rot.x*sx+rot.y*sy)*s
				beam(edge+rot.z*s,edge-rot.z*s,1.86,-1,ICE,1.17)
				var side=q+(rot.y*sx+rot.z*sy)*s
				beam(side+rot.x*s,side-rot.x*s,1.86,-1,ICE,1.17)
				var at=q+(rot.z*sx+rot.x*sy)*s
				beam(at+rot.y*s,at-rot.y*s,1.86,-1,ICE,1.17)
		draw_part("DataFragment",mat_holo,q,["float",.143,.78+j*.032,1.68*j],false)

