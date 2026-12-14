extends "res://scripts/field/set_kit.gd"
## Tideway. Sunken channel, paired crossings, three elevations and a stranded tram.
func bed_height(v):
	var x=v.x; var y=v.y
	var h=atlas.terrain_height(v)-.96
	var distant=(1.-smoothstep(93.,286.,y))*smoothstep(256.,368.,x)*(1.-smoothstep(512.,637.,x))
	var side_depth=smoothstep(3.,116.,y-655.)
	if x<334. and y<245.:
		h+=maxf(0.,lens.facade(y,219.,73.)-73.)*.86
	if x>1022. and y<121.:
		h+=95.*(1.-smoothstep(11.,121.,y))
	var channel=smoothstep(303.,394.,x)*(1.-smoothstep(524.,667.,x))
	var rear_bank=(1.-smoothstep(370.,435.,y))*smoothstep(500.,590.,x)*(1.-smoothstep(584.,640.,x))
	var cut=1.-smoothstep(363.,417.,y)+smoothstep(514.,595.,y)
	var depths=maxf(channel*cut,rear_bank)
	var drop=smoothstep(804.,924.,x)*(1.-smoothstep(1030.,1176.,x))*(1.-smoothstep(315.,437.,y))
	var landing=smoothstep(243.,316.,x)*(1.-smoothstep(708.,790.,x))*smoothstep(654.,738.,y)
	return h-196.*depths-68.*drop-304.*distant-192.*side_depth*(1.-landing)
func compose():
	tile_patch(-155.,1740.,-108.,1128.,bed_height,105,84)
	draw_part("ChannelFloorAndCutBanks",mat_grade)
	# Northern arcade. The sunlit mist is on the far side of these spans.
	for j in 4:
		var q=p(405.+j*114.,35.,-310.)
		viaduct(q,151.,268.,43.,STONE)
		rail(q-X*78.,q+X*78.,16.,4,2.5,STONE,false)
		for k in 3:living_vine(q+X*(k*11.-61.)+Z*21.,rng.randf_range(24.,57.),7.)
	draw_part("AqueductOverTheSpillway")
	for j in 4:
		var q=p(474.,331.+j*215.,-192.)
		fx(q+Y*5.,Vector2(169,253),Color("a2ded6"),.34,3,true,1.2*j)
	var q=p(472.,465.)
	viaduct(q,269.,178.,158.,BRICK)
	draw_part("ChannelBridgeArch")
	# Leave the original mottled stone as the top course of the actual span.
	var bank0=p(472.,465.)-Z*82.+Y*1.35
	var bank1=bank0+Z*163.
	_face(bank0-X*135.,bank0+X*135.,bank1+X*135.,bank1-X*135.,PAVER,W,0.,Y)
	draw_part("WornBridgePaving")
	for sign_z in [-1,1]:
		var a=q+Z*sign_z*81.-X*134.;var b=q+Z*sign_z*81.+X*134.
		rail(a,b,36.,5,5.6,STONE,true)
		for pt in [a,b]:bridge_lamp(pt,70.,14.)
		if sign_z==1:
			for j in [0,2,3,7]:
				living_vine(a.lerp(b,(j+.52)/8.)+Z*7.,rng.randf_range(25.,78.))
	for span in [[-34,305],[654,808],[861,1160],[1215,1478]]:
		var a=p(span[0],657.);var b=p(span[1],657.)
		rail(a,b,36.,maxi(3,int((span[1]-span[0])/61.)),5.,STONE,false)
		for j in 8:
			var t=rng.randf_range(.02,.98)
			living_vine(a.lerp(b,t)+Z*7.,rng.randf_range(21.,94.),rng.randf_range(6.,12.))
	for x in [693.,854.,1005.]:
		var at=p(x,695.,-22.)
		viaduct(at,154.,337.,43.,STONE)
		for side in [-1,1]:box(at+X*side*63.-Y*603.,Vector3(33.,550.,46.),BRICK)
		for j in 4:
			foliage(at+Z*24.+X*(-77.+j*41.)+Y*17.,6 if j%3 else 5,64.,rng.randf_range(56.,130.),.17*j-.3,true)
	for x in [1109.,1163.]:
		var at=vertical(x,727.,667.)+Z*19.
		box(at-Z*12.,Vector3(54.,46.,18.),ENAMEL)
		turbine(at,17.,Vector3.ZERO,.76)
	draw_part("CanalWalkAndMasonry")
	# Independent chain suspension assembly. Every board has a top, edge and underside.
	var a=p(336,763,1.5);var b=p(611,763,1.5)
	for end in [a,b]:
		lathe(end-Y*109.,42.,52.,106.,9,BRICK,W,0.,1.14)
		lathe(end-Y*6.,54.,54.,6.,10,STONE,W,0.,1.19)
		foliage(end+Z*45.,6,88.,76.,.38,true)
	for i in 19:
		var t=(i+.5)/19.
		var at=a.lerp(b,t)
		box(at+Y*rng.randf_range(-.65,.65),Vector3((b.x-a.x)/19.-.57,7.,77.+rng.randf_range(-5.,6.)),WOOD,Color("e4d1b5").lightened(rng.randf()*.12),0.,Basis(X,rng.randf_range(-.026,.026)))
		for side in [-1,1]:
			box(at+Y*4.+Z*side*27.,Vector3(2.4,1.8,2.4),-1,IRON)
	for side in [-1,1]:
		var start=a+Z*side*39.;var end=b+Z*side*39.
		beam(start-Y*6.,end-Y*6.,8.,WOOD)
		for o in [start,end]:
			lathe(o-Y*24.,7.,6.,91.,8,WOOD)
			lathe(o+Y*51.,7.6,7.6,6.,8,BRASS)
			beam(o-Y*63.,o.lerp((start+end)*.5,.5)-Y*5.,8.4,WOOD)
		wire(start+Y*59.,end+Y*59.,22.,2.6,COPPER)
		wire(start+Y*34.,end+Y*34.,13.,2.3,DARKWOOD)
		for k in range(1,7):
			var t=k/7.;var toe=start.lerp(end,t)
			beam(toe,toe+Y*(59.-88.*t*(1.-t)),2.51,BRASS)
	draw_part("SuspendedServiceFootbridge")
	# North lookout. The three flights have individually faced treads.
	for data in [[768.,839.,344.,435.,70.,11],[171.,227.,272.,382.,73.,12],[1452.,1522.,317.,413.,44.,9]]:
		steps(data[0],data[1],data[2],data[3],data[4],data[5],7.,.6)
	draw_part("UpstreamStairs",mat_grade)
	for row in [[765,346,70,762,435,0],[842,346,70,846,435,0],[169,276,73,197,378,5],[225,276,73,250,378,6],[1456,318,47,1406,415,1],[1526,318,47,1480,415,1]]:
		var top=p(row[0],row[1],row[2]);var foot=p(row[3],row[4],row[5])
		rail(top,foot,27.,4,3.7,STONE,false)
		bridge_lamp(foot,47.,8.3)
	for line in [[[727,515],[735,458],[758,423]],[[820,514],[813,472],[843,429]],[[608,283],[621,248],[688,223],[761,214],[860,213],[935,240],[953,281],[920,312],[842,351]],[[337,413],[317,388],[290,380]],[[1211,126],[1333,179],[1392,222],[1450,252],[1461,310]],[[1353,515],[1339,460],[1365,417],[1420,383]]]:
		for j in range(1,line.size()):
			var v=line[j-1];var w=line[j]
			var first=floor_at(v[0],v[1]);var second=floor_at(w[0],w[1])
			rail(first,second,24.,2,3.4,STEEL,false)
	bench(p(804,229,71.),92.,.67)
	for row in [[725.,274.],[875.,249.],[280.,599.],[1285.,628.]]:
		shrub(floor_at(row[0],row[1]),16.,Color("608655"),true)
	draw_part("RaisedPromenades")
	# Lean-to shelter. Curved roof ribs and a real bench stand off the stone wall.
	var shelter=p(154,528)
	for side in [-1,1]:
		box(shelter+X*side*71.+Y*44.,Vector3(6,88,7),STEEL)
		beam(shelter+X*side*71.+Y*86.,shelter+X*side*71.+Y*94.-Z*33.,7.,BRASS)
		box(shelter+X*side*71.+Y*78.+Z*4.,Vector3(3.,8.,3.),-1,WARM,.92)
	bench(shelter-Z*5.,102.,.83)
	for j in 4:
		var c=shelter+Y*(85.+sin(j*.86)*9.)+Z*(j*13.-33.)
		box(c,Vector3(161.,5.,15.),PATINA,W,0.,Basis(X,(j-1.5)*.32))
		for side in [-1,1]:box(c+X*75.*side,Vector3(5.,7.,15.),BRASS,W,0.,Basis(X,(j-1.5)*.32))
	sign_post(p(266,528),81.,23.,1.)
	draw_part("WestShelter")
	# Model the abandoned trolley tapered to the old track. Its window frames and
	# side panels follow the receding carriage axis, with the tree in a nearer plane.
	var nose=p(1002.,440.,3.)
	var tail=p(1204.,365.,5.)
	var a0=nose-X*29.+Z*9.;var a1=nose+X*31.+Z*9.
	var b1=tail+X*18.;var b0=tail-X*40.
	var lift=Y*96.
	_face(a0+lift,a1+lift,a1,a0,31)
	_face(a1+lift,b1+lift,b1,a1,28)
	_face(b0+lift,b1+lift,a1+lift,a0+lift,PATINA)
	draw_part("OvergrownTramEnamel")
	for pos in [a0,a1,b0,b1]:beam(pos,pos+lift,5.,BRASS)
	for i in range(1,9):
		var t=i/9.
		var at=a1.lerp(b1,t)
		beam(at+Y*4.,at+Y*96.,3.,STEEL)
		if i%2==0:living_vine(at+Y*98.+Z*3.,rng.randf_range(33.,82.))
		beam(at+Y*98.,a0.lerp(b0,t)+Y*98.,4.,PATINA)
	for pair in [[a0,a1],[a1,b1],[a0,b0]]:
		for h in [2.,46.,94.]:beam(pair[0]+Y*h,pair[1]+Y*h,4.5,BRASS)
	for s in [-1,1]:
		var at=nose+X*16.*s+Z*13.+Y*28.
		lathe(at,6.,5.,3.,10,-1,WARM,.63,1.,0.,Basis(X,PI*.5))
		beam(nose+Z*14.,nose+Z*14.+X*32.*s,5.,STEEL)
	for order in [0,1,2,5,7]:
		var at=a1.lerp(b1,order/8.)+Y*96.+Z*5.
		foliage(at,6 if order%3 else 5,48.,rng.randf_range(30.,76.),-.34,true)
		foliage(at-Y*9.-Z*18.,0,56.,39.,.28)
	for pos in [[353,528],[574,526],[319,667],[571,757],[765,339],[843,336],[199,380],[1446,326],[1254,445],[1132,414],[1065,446]]:
		foliage(floor_at(pos[0],pos[1],2.),[0,1,3,4][rng.randi_range(0,3)],42.,35.,rng.randf_range(-.61,.61))
	var gate=vertical(1426.,114.,177.,80.)+Z*2.
	bearings(gate,68.,18,7.,WARM)
	draw_part("TramIronworkAndFloodgate")
	for slot in [[807,279,"post_a"],[1429,220,"post_b"]]:
		flags_point(floor_at(slot[0],slot[1]),slot[2],19.)

