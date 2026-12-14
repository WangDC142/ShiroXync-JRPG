extends "res://scripts/field/set_kit.gd"
## Cold Storage. Two service rings and their inner vitrines are independent assemblies.
func surface(v):
	var x=v.x;var y=v.y
	var h=atlas.terrain_height(v)-.67
	var far=smoothstep(230.,314.,x)*(1.-smoothstep(496.,563.,x)) + smoothstep(1023.,1090.,x)*(1.-smoothstep(1272.,1356.,x))
	var drum=Vector2((absf(x-793.)-374.)/275.,(y-570.)/185.)
	var hollow=1.-smoothstep(.835,1.,drum.length())
	var ring=smoothstep(.39,.63,drum.length())
	var gap=hollow*ring*(1.-smoothstep(514.,557.,y)+smoothstep(654.,691.,y))
	var deep=1.-smoothstep(210.,363.,y)
	var wall_height=maxf(0.,lens.facade(y,312.,16.))
	var dock=102.*smoothstep(786.,824.,y)*(1.-smoothstep(837.,880.,y))*smoothstep(107.,154.,absf(x-792.))*(1.-smoothstep(505.,619.,absf(x-792.)))
	return h-76.*gap+deep*((1.-far)*wall_height-far*209.)-dock
func compose():
	tile_patch(-141.,1749.,-144.,1132.,surface,104,76)
	draw_part("BasementVault",mat_grade)
	# Northern bulkhead, seal, iris and an array of front-facing locking bars.
	var door=vertical(793.,179.,278.,54.)
	var ax=Basis(X,PI*.5)
	lathe(door-Z*9.,139.,138.,16.,48,STEEL,W,0.,1.,0.,ax)
	hoop(door+Z*15.,138.,6.5,IRON,.24,64,1.,0.,TAU,ax)
	hoop(door+Z*16.,112.,4.8,EDGE,.15,64,1.,0.,TAU,ax)
	for n in range(8):
		var b=Basis(Z,n*PI/4.)
		var u=b.x
		var base=door+u*105.+Z*18.
		box(base,Vector3(52.,19.,14.),ENAMEL,W,0.,b)
		box(base+Z*7.3,Vector3(43.,12.,1.8),STEEL,W,0.,b)
		for sign_x in [-1,1]:
			var c=base+u*sign_x*15.+Z*9.
			lathe(c,4.,3.,2.,8,BRASS,W,0.,1.,0.,ax)
	lathe(door+Z*18.,48.,42.,4.,24,ENAMEL,W,0.,1.,0.,ax)
	for n in range(6):
		var b=Basis(Z,n*PI/3.)
		var q=door+Z*23.
		beam(q,q+b.x*34.,3.,-1,Color("e4fafe"),.98)
		for sign_y in [-1,1]:beam(q+b.x*18.,q+b.x*27.+b.y*sign_y*9.,2.7,-1,ICE,.96)
	for side in [-1,1]:
		var post=p(793.+side*185.,290.,51.)
		box(post+Y*181.,Vector3(39.,367.,43.),STONE)
		for h in [12.,56.,161.,224.,297.]:
			box(post+Y*h,Vector3(48.,15.,51.),STEEL)
			box(post+Y*(h+8.),Vector3(49.,4.,53.),-1,Color("c4e2e6"),.22)
			icicles(post+Y*(h+8.)+Z*26.,49.,9.,6)
		box(post+Y*116.+Z*23.,Vector3(9.,73.,9.),-1,WARM,.89)
		for j in 2:
			var start=post+X*side*(46.+j*21.)
			pipe_between(start,start+Y*(176.+j*82.),8.4,PATINA,4)
			pipe_between(start+Y*(176.+j*82.),start+Y*(176.+j*82.)+X*side*88.,8.4,PATINA,2)
	draw_part("FrostCladGate")
	facade_panel(door+Z*9.,203.,144.,29)
	draw_part("SealEnamel")
	for state in [false,true]:
		var colour=ICE if state else Color("e88a9c")
		hoop(door+Z*18.,136.,2.46,colour,.93,64,1.,0.,TAU,ax)
		var at=door+Y*151.+Z*15.
		lathe(at-Y*10.,11.,10.,24.,10,-1,colour,.96)
		for j in [-1,1]:lathe(at+Y*12.*j,13.,13.,4.,10,STEEL)
		draw_part("SecurityLight",null,door,["circuit",["spool_l","spool_r"],state],false)
	# The room's two glazed walls bend around the curve of the basin.
	steps(739.,845.,276.,355.,55.,11,6.,-.86)
	course(730.,853.,349.,843.,-.36,-.36)
	draw_part("MainAccessBridge",mat_grade)
	for side in [-1,1]:
		var shift=793.+side*373.
		var paths=[]
		var rim=[]
		var mid=[]
		for j in range(29):
			var a=-PI*.749+PI*1.49*j/28.
			var v=Vector2(cos(a)*side,sin(a))
			var xy=Vector2(shift,570.)+Vector2(326.,224.)*v
			var center=Vector2(shift,570.)+Vector2(264.,171.)*v
			rim.append(p(xy.x,xy.y))
			mid.append(p(center.x,center.y))
			if j>0:
				var prev=paths[-1]
				project([Vector3(prev[0].x,prev[0].y,-.33),Vector3(xy.x,xy.y,-.33),Vector3(center.x,center.y,-.33),Vector3(prev[1].x,prev[1].y,-.33)])
			paths.append([xy,center])
		draw_part("GalleryOfIce",mat_grade)
		for j in range(1,29):
			var a=rim[j-1];var b=rim[j]
			var inner=mid[j-1];var next=mid[j]
			for pr in [[a,b],[inner,next]]:
				beam(pr[0]-Y*8.,pr[1]-Y*8.,17.,ENAMEL,W,0.,6.)
				beam(pr[0]+Y*.62,pr[1]+Y*.62,2.35,-1,Color("b8ebf5"),.74)
				beam(pr[0]-Y*9.,pr[1]-Y*9.,2.22,-1,ICE,.78,8.)
			if j%2==1:
				beam(a+Y*1.,inner+Y*1.,1.22,-1,EDGE,.42)
				beam(a-Y*6.,inner-Y*6.,9.,STEEL)
			if j in [1,5,10,13,17,19,24,28] or j%3==0:
				box(a+Y*14.,Vector3(5.,28.,5.),BRASS)
				box(a+Y*27.,Vector3(5.,6.,5.),-1,WARM,.82)
			# Open the exterior rail at each exit, and the middle passage onto the central door.
			if j not in [5,6,7,8,9,19,20,21,22,23]:
				beam(a+Y*21.,b+Y*21.,2.75,STEEL)
			if j not in [13,14,15,16] and absf(inner.x-793.)>114.:
				beam(inner+Y*16.,next+Y*16.,2.26,ENAMEL)
				beam(inner,inner+Y*17.,2.62,STEEL)
		for k in [0,4,9,18,23,28]:
			var pt=rim[k]
			bollard(pt,29.,ICE,6.4)
		for k in [0,12,16,28]:
			var pt=mid[k]
			beam(pt,pt+Y*18.,3.,STEEL)
		guard_path([[793.+side*58.,282.],[793.+side*66.,355.]],29.,3.5,true,WARM)
		guard_path([[793.+side*62.,355.],[793.+side*62.,541.],[793.+side*203.,541.]],22.,3.25)
		guard_path([[793.+side*66.,620.],[793.+side*66.,832.]],18.,3.4)
		guard_path([[793.+side*108.,853.],[793.+side*256.,853.],[793.+side*333.,888.],[793.+side*437.,888.]],24.,3.55)
		for k in [0,1]:
			var c=p(shift+side*(k-.5)*104.,810.,-51.)
			pipe_between(c-Y*66.,c+Y*15.,9.,ENAMEL,2)
		for row in [[791.+side*319.,792.,117.],[792.+side*371.,653.,121.],[792.+side*364.,278.,174.]]:
			icicles(p(row[0],row[1],-7.),row[2],22.,17)
		draw_part("GlassBeamsAndSteelGuards")
		var center=p(shift,521.,-1.)
		var basin=[]
		for k in range(16):
			var a=TAU*(k+.5)/16.
			basin.append(Vector2(shift+166.*cos(a),521.+80.*sin(a)))
		platform_outline(basin,-.47,101.,STEEL,ENAMEL,4)
		for pair in [[-67.,-52.,37.,149.],[6.,-65.,42.,174.],[82.,-34.,29.,118.],[100.,29.,25.,97.],[-82.,39.,28.,93.],[-18.,46.,36.,147.]]:
			var at=center+X*pair[0]*side+Z*pair[1]+Y*1.26
			pod(at,pair[2],pair[3],side)
		var id="spool_l" if side==-1 else "spool_r"
		flags_point(floor_at(188 if side==-1 else 1394,345.),id,24.,ICE)
		var sign_at=p(shift,522.)+Y*119.
		for k in 3:
			hoop(sign_at+Y*k*21.,115.-k*21.,1.98,ICE,1.62,44,.65,.52*k,1.7*PI)
		draw_part("ChannelUnlocked",mat_holo,sign_at,["signal",id,true],false)
	draw_part("ArchiveEquipment")
func icicles(at,width,high,count):
	for j in range(count):
		var x=width*((j+rng.randf())/count-.5)
		var h=rng.randf_range(.34,1.8)*high
		var r=rng.randf_range(1.4,3.7)
		lathe(at+X*x-Y*h,.01,r,h,5,-1,Color("9bc3d9"),.57)
func pod(q,r,h,side):
	var cold=Color("abdde8")
	for datum in [[0,1.13,1.12,.12,STEEL],[.11,1.086,.982,.09,ENAMEL],[.2,.98,.85,.027,BRASS],[.785,.99,1.085,.113,STEEL],[.89,1.07,.92,.048,ENAMEL],[.932,.94,.49,.046,STEEL],[.975,.42,.34,.034,BRASS]]:
		lathe(q+Y*h*datum[0],r*datum[1],r*datum[2],h*datum[3],16,datum[4])
	hoop(q+Y*h*.956,r*.78,2.,Color("82b8d7"),.77,24)
	lathe(q+Y*h*1.012,r*.31,r*.294,2.7,14,-1,Color("a1c5d7"),.61)
	for j in 5:
		var a=TAU*(j+.61)/5.
		var v=Vector3(cos(a),0.,sin(a))
		var base=q+v*r*.902
		beam(base+Y*.173*h,base+Y*.856*h,4.7,ENAMEL)
		beam(base+v*2.69+Y*.25*h,base+v*2.69+Y*.75*h,1.4,-1,cold,.97)
	var panel=q+Y*h*.845+Z*r*1.04
	box(panel,Vector3(r*.86,h*.126,5.),STEEL)
	for j in [-1,0,1]:box(panel+X*r*j*.197+Z*3.,Vector3(r*.106,4.,2.),-1,PINK,.94)
	hoop(q+Y*h*.249,r*.865,2.1,ICE,.97,24)
	hoop(q+Y*h*.79,r*.929,2.32,ICE,.9,24)
	pipe_between(q+X*side*r*.75+Y*15.,q+X*side*(r+21.)+Y*15.,5.,PATINA,2)
	icicles(q+Z*r*.73+Y*h*.961,r*1.21,8.,6)
	contact(q,r*3.8,r*2.8)
	draw_part("PodShell")
	var core=q+Y*h*.496
	var axis=Basis(Y,side*.34)*Basis(Z,.73)
	box(core,Vector3(r*.72,r*.72,r*.72),-1,Color("559da9"),.73,axis)
	for k in range(3):
		hoop(core+Y*(k-1.)*h*.113,r*.59,1.5,ICE,.97,20,1.,k*1.723,PI*1.65)
	crystal(core-Y*h*.23,r*.79,Color("a0daf7"))
	draw_part("SuspendedMemory",null,core,["float",h*.00045,1.42+r*.01,h*.17],false)
	glass_tank(q+Y*h*.20,r*.88,h*.60,1.,true,24)
	glow(core+Z*r,r*1.6,Color("6ecde8"),.19)

