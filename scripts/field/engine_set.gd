extends "res://scripts/field/set_kit.gd"
## Traction machinery. The catwalk is cut around a four-storey pit.
func depth(v):
	var x=v.x;var y=v.y
	var inner=Vector2((x-793.)/561.,(y-512.)/240.)
	var pit=1.-smoothstep(.77,1.,pow(pow(absf(inner.x),3.)+pow(absf(inner.y),3.),.333))
	var base=atlas.terrain_height(v)-1.
	var back=maxf(0.,lens.facade(y,196.,.0))*(1.-smoothstep(146.,226.,y))
	var side=maxf(0.,absf(x-793.)-718.)*.38
	var front=-92.*smoothstep(869.,999.,y)*smoothstep(76.,117.,absf(x-793.))
	var alcove=smoothstep(343.,400.,x)*(1.-smoothstep(625.,683.,x))*(1.-smoothstep(134.,225.,y))
	alcove+=smoothstep(916.,965.,x)*(1.-smoothstep(1169.,1212.,x))*(1.-smoothstep(134.,225.,y))
	return base+back*(1.-alcove)+side-279.*pit-130.*alcove+front
func compose():
	tile_patch(-131,1718,-124,1128,depth,85,65)
	draw_part("DeepFurnaceVaultAndFloor",mat_grade)
	# Three rings of hand-rails pass behind the dynamo, descending into darkness.
	var pit=p(793.,533.,-113.)
	for n in 3:
		var q=pit-Y*(53.+n*117.)
		for i in 29:
			var a=PI*(i/29.+1.);var b=PI*((i+1.)/29.+1.)
			var v0=q+Vector3(cos(a)*535.,0.,sin(a)*265.)
			var v1=q+Vector3(cos(b)*535.,0.,sin(b)*265.)
			beam(v0,v1,13.,STEEL,W,0.,42.)
			beam(v0+Y*21.,v1+Y*21.,3.1,BRASS)
			beam(v0,v0+Y*21.,3.,STEEL)
			if i%3==0:
				beam(v0-Y*112.,v0,11.,BRICK)
				box(v0+Y*5.+Z*5.,Vector3(6.,22.,6.),-1,WARM,.93)
	draw_part("SubterraneanMaintenanceLevels")
	var path=[[724,770],[410,770],[355,639],[256,554],[226,494],[249,354],[292,286],[374,276],[633,277]]
	for side in [-1,1]:
		var rim=[]
		for pair in path:rim.append([793.+side*(793.-pair[0]),pair[1]])
		guard_path(rim,25.,3.2,true,WARM)
		for n in [0,1,2,4,6,7]:
			var toe=p(rim[n][0],rim[n][1])
			bollard(toe,39.,WARM,11.8)
			beam(toe-Y*15.,toe-Y*94.,13.,STEEL)
		for n in range(1,rim.size()):
			var left=rim[n-1];var right=rim[n]
			var a=p(left[0],left[1]);var b=p(right[0],right[1])
			beam(a-Y*7.,b-Y*7.,19.,STEEL,W,0.,13.)
			beam(a-Y*6.,b-Y*6.,4.2,STRIPE,W,0.,14.)
			wire(a-Y*14.,b-Y*14.,minf(39.,a.distance_to(b)*.26),2.,COPPER)
		var x=793.+side*488.
		guard_path([[793.+side*109.,218],[x,218],[x+side*86.,245]],26.,3.5,true,WARM)
		guard_path([[793.+side*109.,892],[793.+side*298.,892],[x,893],[793.+side*665.,891]],28.,3.4,true,WARM)
		guard_path([[793.+side*94.,896],[793.+side*101.,1028]],28.,3.5,true,WARM)
		var a=p(793.+side*347.,765.,-40.)
		fx(a+Y*135.,Vector2(162.,261.),Color("d6c6b3"),.41,1,false,3.+side)
		fx(a+Y*88.,Vector2(174.,249.),Color("f2ad74"),.26,1,false,7.+side)
		var stack=p(793.+side*362.,514.,-81.)
		fx(stack+Y*107.,Vector2(111.,228.),Color("d3e0e2"),.38,1,false,side)
		for k in [0,1,2]:
			var q=vertical(793.+side*(676.+k*28.),240.+k*8.,298.)
			pipe_between(q,q+Y*383.,7.8+k*1.8,BRASS,4)
			pipe_between(q,q-X*side*37.,7.8+k*1.8,PATINA,1)
		var intake=vertical(793.+side*584.,140.,214.)+Z*16.
		turbine(intake+X*side*73.+Y*35.,28.,Vector3.ZERO,side*1.17)
	draw_part("CatwalkLipsPipesAndRails")
	course(738.,850.,687.,773.,-.45,-.45)
	steps(743.,843.,168.,220.,36.,8,11.,-1.)
	draw_part("DynamoAccessAndBreakerFlight",mat_grade)
	for side in [-1,1]:
		var a=p(793.+side*57.,692.);var b=p(793.+side*76.,774.)
		guard_path([a,b],25.,3.5,true,WARM)
		beam(a-Y*23.,b-Y*23.,43.,STEEL,W,0.,10.)
		var top=p(793.+side*54.,168.,42.)
		guard_path([top,p(793.+side*61.,222.)],28.,3.7,true,WARM)
	draw_part("DynamoApproach")
	dynamo()
	breakers()
func dynamo():
	var c=p(793.,588.,-76.)
	# Anchor the housing in the well with pipe elbows and pressure collars.
	for side in [-1,1]:
		var floor=c+X*side*301.-Y*187.
		var elbow=c+X*side*301.+Y*239.
		pipe_between(floor,elbow,19.,PATINA,6)
		pipe_between(elbow,c+X*side*186.+Y*239.,19.,PATINA,3)
		for n in range(2):
			var base=c+X*side*203.+Z*(57.+n*31.)+Y*(63.-n*54.)
			pipe_between(base,base+X*side*(176.-n*32.),11.,BRASS,3)
			pipe_between(base+X*side*(176.-n*32.),base+X*side*(176.-n*32.)-Y*235.,11.,BRASS,4)
		for q in [elbow,c+X*side*254.+Y*55.]:
			lathe(q-Y*17.,22.,21.,34.,10,STEEL)
			hoop(q,22.,2.6,COPPER,.22,18)
	for row in [[-240,160,170,208,BRICK],[-32,175,234,28,STEEL],[-5,241,247,17,BRASS],[11,247,246,13,STEEL],[23,246,215,19,ENAMEL],[41,217,208,32,STEEL],[71,210,191,12,BRASS],[82,188,182,8,STEEL]]:
		lathe(c+Y*row[0],row[1],row[2],row[3],36,row[4],W,0.,.70)
	for n in 36:
		var a=TAU*n/36.
		var b=Basis(Y,-a)
		var v=Vector3(cos(a),0.,sin(a)*.70)
		box(c+v*215.+Y*53.,Vector3(10.,19.,28.),-1,COAL,.02,b)
		box(c+v*219.+Y*53.,Vector3(7.,11.,23.),-1,WARM if n%3 else RED,.95,b)
		box(c+v*245.+Y*15.,Vector3(9.,16.,13.),STEEL,W,0.,b)
		box(c+v*216.+Y*73.,Vector3(10.,6.,7.),BRASS,W,0.,b)
		if n%3==0:beam(c+v*196.+Y*74.,c+v*244.+Y*31.,7.,BRASS)
	draw_part("PressureVesselAndCrossfeed")
	var core=c+Y*87.
	lathe(core,134.,132.,12.,36,ENAMEL,W,0.,.76)
	lathe(core+Y*11.,110.,91.,24.,24,BRASS,W,0.,.76)
	lathe(core+Y*35.,74.,71.,83.,28,-1,Color("286384"),.67,.94)
	lathe(core+Y*116.,74.,91.,24.,28,STEEL)
	lathe(core+Y*140.,100.,120.,13.,24,BRASS,W,0.,.76)
	for k in 7:
		var q=core+Y*(31.+k*15.)
		lathe(q,79.,80.,5.,28,STEEL)
		hoop(q+Y*6.,79.7,2.6,ICE,.98,44)
	for k in 8:
		var a=TAU*k/8.
		var v=Vector3(cos(a),0.,sin(a)*.70)
		var base=core+v*195.-Y*43.
		lathe(base,14.,12.,225.,12,STEEL)
		for h in [0.,23.,123.,191.,222.]:
			lathe(base+Y*h,18.,17.,13.,12,BRASS)
			lathe(base+Y*(h+5.),18.,18.,6.,12,STEEL)
		beam(base+Y*33.+v*13.,base+Y*118.+v*13.,2.,-1,ICE,.88)
	draw_part("StatorRailsAndCoils")
	for k in 6:
		var a=TAU*k/6.
		var v=Vector3(cos(a),0.,sin(a))
		var b=Basis(Y,-a)
		box(core+v*98.+Y*78.,Vector3(9.,91.,17.),ENAMEL,W,0.,b)
		box(core+v*104.+Y*79.,Vector3(3.,76.,9.),-1,ICE,.99,b)
		hoop(core+Y*(44.+k*12.),112.,1.7,BLUE,1.08,20,1.,a,PI*.87)
	draw_part("OrbitingInductors",null,core,["rotate_y",.69],false)
	glass_tank(core,172.,159.,.70)
	var top=core+Y*153.
	for row in [[0,184,187,14,BRASS],[13,192,193,21,STEEL],[34,193,176,12,BRASS],[45,166,143,28,ENAMEL],[72,143,77,35,PATINA],[106,78,78,13,BRASS],[118,73,63,10,STEEL],[128,30,26,25,BRASS],[153,32,30,11,GRATE]]:
		lathe(top+Y*row[0],row[1],row[2],row[3],32,row[4],W,0.,.70)
	for i in 32:
		var a=i*TAU/32.
		var v=Vector3(cos(a),0.,sin(a)*.70)
		var b=Basis(Y,-a)
		box(top+v*188.+Y*23.,Vector3(13.,17.,26.),-1,COAL,.01,b)
		box(top+v*193.+Y*23.,Vector3(6.,8.,22.),-1,WARM,.87,b)
		beam(top+v*167.+Y*47.,top+v*143.+Y*73.,4.,BRASS)
		beam(top+v*143.+Y*73.,top+v*77.+Y*108.,3.5,BRASS)
		if i%4==0:
			beam(top+v*196.-Y*7.,top+v*191.+Y*46.,13.,STEEL)
			box(top+v*192.+Y*46.,Vector3(24.,9.,22.),BRASS,W,0.,b)
	hoop(top+Y*31.,195.,2.,WARM,.9,72,.70)
	hoop(top+Y*124.,69.,2.,WARM,.88,44,.70)
	glow(core+Z*123.+Y*81.,157.,BLUE,.3)
	draw_part("CopperCap")
	var q=top+Y*166.
	for i in 8:
		var b=Basis(Y,TAU*i/8.)
		box(q+b.x*17.,Vector3(20.,2.,6.),STEEL,W,0.,b)
	lathe(q,8.,6.,4.,10,BRASS)
	draw_part("SteamTurbine",null,q,["rotate_y",2.98],false)
	fx(q+Y*63.,Vector2(86.,132.),Color("b3cbd6"),.26,1,false,1.73)
func breakers():
	for row in [[251,238,"fuse_l"],[790,160,"fuse_m"],[1348,240,"fuse_r"]]:
		var q=floor_at(row[0],row[1])-Z*44.
		box(q+Y*24.,Vector3(73.,48.,28.),STEEL)
		box(q+Y*49.,Vector3(75.,26.,24.),BRASS)
		box(q+Y*49.+Z*13.,Vector3(67.,22.,3.),-1,INK)
		box(q+Z*18.+Y*35.,Vector3(76.,8.,32.),ENAMEL,W,0.,Basis(X,.27))
		for k in 4:box(q+X*(k-1.5)*13.+Z*21.+Y*40.,Vector3(9.,4.,8.),BRASS)
		draw_part("BreakerCabinet")
		for active in [false,true]:
			var colour=ICE if active else WARM
			for i in 5:
				var at=q+X*(i-2)*12.+Z*17.+Y*50.
				box(at,Vector3(7.,8.,5.),-1,colour,.95)
			beam(q+Y*33.+Z*24.,q+Y*(24. if active else 43.)+Z*37.,3.,STEEL)
			box(q+Y*(24. if active else 43.)+Z*37.,Vector3(18.,5.,6.),-1,colour,.92)
			draw_part("BreakerLever",null,q,["signal",row[2],active])
		flags_point(floor_at(row[0],row[1]),row[2],20.)

