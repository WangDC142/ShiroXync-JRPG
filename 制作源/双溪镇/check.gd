extends SceneTree
## Actual movement replay. No campaign transitions or writes. Use -- --qa.
var town
var nav
var errors=0
var steps=0
var routes=0
var entered=0
var levels=0
var graph=AStarGrid2D.new()

func _initialize():call_deferred("run")

func check(ok,label):
	if not ok:
		print("FAIL  ",label,"  at ",nav.p," indoor=",nav.inside," floor=",nav.floor_index)
		errors+=1
	return ok

func xy(v):return Vector2(v.x,v.z)
func goto(q):
	nav.walk(q-xy(nav.p))
	return xy(nav.p).distance_to(q)<.045

func floormap():
	graph.region=Rect2i(-248,-190,497,397)
	graph.cell_size=Vector2(.2,.2)
	graph.diagonal_mode=AStarGrid2D.DIAGONAL_MODE_NEVER
	graph.default_compute_heuristic=AStarGrid2D.HEURISTIC_MANHATTAN
	graph.default_estimate_heuristic=AStarGrid2D.HEURISTIC_MANHATTAN
	graph.update()
	for x in range(-248,249):
		for z in range(-190,207):
			var q=Vector2(x,z)*.2
			var h=nav.grid.decode_s16(((z*2+440)*1121+x*2+560)*2)*.01
			if h<0. or not nav.clear_walk(q,h):graph.set_point_solid(Vector2i(x,z))

func approach(i,j):
	var start=Vector2i(3,53)
	var g=nav.gate(i,j,1.52)
	var dest=Vector2i((xy(g)*5.).round())
	var route=graph.get_point_path(start,dest)
	if not check(route.size()>0,"street network "+str([i,j])):return
	nav.reset(Vector3(.6,3.03,10.6))
	for pt in route:
		steps+=1
		if not goto(pt):
			check(false,"cross-town "+str([i,j])+" wanted "+str(pt))
			return
	if check(goto(xy(g)) and nav.inside==-1 and absf(g.y-nav.p.y)<.32,"approach "+str([i,j])):routes+=1

func run_gate():
	town.interact()
	for f in 120:
		if town.gate_walk.is_empty():break
		town.step_gate(1./60.)
	town.snap()

func check_porch(i,j):
	# These three kits use a continuous, raised platform outside the door.
	var l=nav.lots[i]
	if int(l.building) not in [5,6,7]:return
	var start=nav.gate(i,j,1.52)
	check(is_equal_approx(start.y,l.origin3.y),"porch arrival "+str(i))
	nav.reset(start)
	for step in 10:
		nav.walk(Vector2(0.,-.15))
		check(nav.inside==-1 and absf(nav.p.y-l.origin3.y)<.005,"porch height "+str([i,step]))
	check(absf(nav.p.z-(start.z-1.50))<.005,"porch length "+str(i))

func stair(i):
	var org=nav.lots[i].origin3
	var type=int(nav.lots[i].building)
	var route=[]
	if type==1:route=[[1.46,1.35],[1.46,.12+1.]]
	elif type==2:route=[[-1.43,.26],[-3.88,.26],[-3.88,.07]]
	elif type==3:route=[[-.73,.65],[-.11,.16],[-.11,-.89],[-.55,-.89]]
	for wp in route:
		if not check(goto(xy(org)+Vector2(wp[0],wp[1])),"stair approach "+str(i)+" "+str(wp)):return
	if not check(nav.stair_near(),"bottom "+str(i)):return
	nav.begin_stair()
	var highest=.0
	var jumps=0
	for f in 300:
		if not nav.moving_stairs:break
		var old=nav.p
		nav.advance_stair(1./60.)
		if nav.p.distance_to(old)>.052:jumps+=1
		highest=maxf(highest,nav.p.y-org.y)
	town.snap()
	if not check(nav.floor_index==1 and absf(highest-3.74)<.02 and jumps==0,"up "+str(i)):return
	var f=nav.lots[i].stair.flights[1]
	var v=Vector2(f[2],f[3])*.41
	var top=xy(nav.p)
	check(goto(top+v) and goto(top),"upper landing "+str(i))
	if type==3:
		for rel in [[.01,-1.89],[.01,.04],[-3.20,.04],[-3.20,2.53],[-3.20,.04],[2.65,.04],[2.65,6.23],[2.65,.04],[.01,.04],[.01,-1.89],[-.50,-1.89]]:
			check(goto(xy(org)+Vector2(rel[0],rel[1])),"balcony "+str(rel))
	nav.begin_stair()
	for k in 300:
		if not nav.moving_stairs:break
		nav.advance_stair(1./60.)
	town.snap()
	if check(nav.floor_index==0 and absf(nav.p.y-org.y)<.02,"down "+str(i)):levels+=1

func check_square():
	var square=nav.plan.plaza
	var point=Vector2(square.center[0],square.center[2])
	var street=town.get_node("Street/Furnishings")
	var counters=0
	var fountain=0
	for item in street.get_children():
		if item.name.begins_with("条篷果摊"):
			counters+=1
			check(absf(item.position.x)>9.,"no island stalls")
		if item.get_meta("landmark",false):
			fountain+=1
			check(xy(item.position).distance_to(point)<.001 and absf(item.scale.x-1.41)<.001,"fountain")
	check(counters==5 and fountain==1 and not town.has_node("Houses/P10"),"plaza objects")
	check(not nav.clear_walk(point,3.03),"basin blocks walking")
	for k in 32:
		var dir=Vector2.from_angle(k*TAU/32.)
		check(not nav.clear_walk(point+dir*2.22,3.03),"basin at "+str(k))
		var q=point+dir*3.38
		if k==0:nav.reset(Vector3(q.x,3.03,q.y))
		check(goto(q),"ring "+str(k))
	for route in [[Vector2(3.48,3.2),Vector2(3.48,-5.7)],[Vector2(-4.7,10.6),Vector2(-4.7,3.)]]:
		nav.reset(Vector3(route[0].x,3.03,route[0].y))
		check(goto(route[1]) and nav.inside<0,"removed shop and stalls")
	var idx=nav.lots.find_custom(func(l):return l.id=="P09")
	var lot=nav.lots[idx]
	var gate=town.get_node("Houses/P09/House/Accessories/L0_Front_Door")
	var a=gate.get_node("AnimationPlayer")
	var left=gate.get_node("Left")
	var right=gate.get_node("Right")
	check(lot.id=="P09" and is_equal_approx(lot.scale,1.22) and lot.aperture>2.6,"tower and door span")
	nav.reset(nav.gate(idx,0,1.52))
	nav.update_doors()
	a.advance(.75)
	check(left.rotation.y>1.54 and right.rotation.y< -1.54,"both arch leaves open")
	var center=nav.gate(idx,0,0.)
	for x in [-.76,-.53,0.,.53,.76]:
		nav.reset(nav.gate(idx,0,1.52)+Vector3.RIGHT*x)
		nav.walk(Vector2(0,-3.64))
		check(nav.inside==idx and absf(nav.p.x-center.x-x)<.005,"open gate in "+str(x))
		nav.walk(Vector2(0,3.64))
		check(nav.inside==-1 and absf(nav.p.z-center.z-1.52)<.012,"open gate out "+str(x))
	for x in [-1.49,1.49]:
		nav.reset(nav.gate(idx,0,1.52)+Vector3.RIGHT*x)
		nav.walk(Vector2(0,-2.))
		check(nav.inside==-1 and nav.p.z>center.z,"arch jamb collision")
	nav.reset(nav.gate(idx,0,4.))
	nav.update_doors()
	a.advance(.75)
	check(absf(left.rotation.y)<.002 and absf(right.rotation.y)<.002,"two leaves close")
	print("CLOCK SQUARE 32 rim samples, 2 vacated paths, double door open/close, 5 crossing lines")

func check_clearings():
	for part in ["B3_Market","Academy_Ramp"]:
		check(not town.has_node("Crossings/"+part),"removed mesh "+part)
		for link in nav.plan.links:check(link.id!=part,"removed link "+part)
	check(not town.has_node("Houses/P07") and town.has_node("Houses/P05") and town.has_node("Houses/P08"),"tailor only")
	for part in ["B1_Orchard","B2_Scholars","B4_Lake","Academy_Stairs"]:
		check(town.has_node("Crossings/"+part),"retained crossing "+part)
	# Cover both height sheets at native grid spacing, including the old bridge lips.
	var invalid_cells=0
	for iz in range(73,128):
		for ix in range(-174,-71):
			var q=Vector2(ix,iz)*.1
			var expected=.53 if ix>=-171 and ix<=-143 else nav.VOID
			if absf(nav.sample(q,3.5)-expected)>.001 or absf(nav.sample(q,.53)-expected)>.001:invalid_cells+=1
	check(invalid_cells==0,"former bridge and water cells "+str(invalid_cells))
	for z in [7.55,8.2,10.,11.8,12.45]:
		nav.reset(Vector3(-18.2,3.03,z))
		nav.walk(Vector2(3.,0))
		check(nav.p.x< -17.66,"west quay boundary")
		nav.reset(Vector3(-6.25,3.03,z))
		nav.walk(Vector2(-3.,0))
		check(nav.p.x> -6.98,"island quay boundary")
	for x in [38.1,40.,41.9]:
		nav.reset(Vector3(x,3.03,-8.2))
		check(goto(Vector2(x,-17.4)) and absf(nav.p.y-3.)<.22,"former ramp level")
		nav.walk(Vector2(0,-2.))
		check(nav.p.z> -17.7 and nav.p.y<3.25,"closed terrace bottom")
		nav.reset(Vector3(x,5.03,-19.))
		nav.walk(Vector2(0,2.))
		check(nav.p.z< -18.2 and nav.p.y>4.95,"closed terrace top")
	# The old shop ended at z=6.947. The adjacent luggage still blocks z>=7.519.
	var blocked=0
	for iz in range(7,74):
		for ix in range(-463,-406):
			var q=Vector2(ix,iz)*.1
			if absf(nav.sample(q,3.03)-3.03)>.001 or not nav.clear_walk(q,3.03):blocked+=1
	check(blocked==0,"old shop and wall margin "+str(blocked))
	for x in [-46.1,-45.,-43.5,-42.52,-41.]:
		nav.reset(Vector3(x,3.03,.6))
		check(goto(Vector2(x,7.4)) and nav.inside<0 and nav.nearest_gate(2.25).is_empty(),"tailor ground "+str(x))
		if x==-45.:
			nav.walk(Vector2(0,1.))
			check(absf(nav.p.z-7.519)<.045 and not nav.clear_walk(Vector2(-44.7,8.21),3.03),"luggage collision")
			check(goto(Vector2(-43.4,7.4)) and goto(Vector2(-43.4,9.2)) and goto(Vector2(-45.,9.2)),"walk around luggage")
		if x==-42.52:
			check(goto(Vector2(x,8.7)) and goto(Vector2(x,.6)) and nav.inside<0,"old door in both directions")
	for z in [1.,4.,6.96]:
		nav.reset(Vector3(-46.5,3.03,z))
		check(goto(Vector2(-40.5,z)) and goto(Vector2(-46.5,z)) and nav.inside<0,"tailor east-west "+str(z))
	nav.reset(Vector3(-16.659,3.03,-2.))
	check(goto(Vector2(-16.659,-.442)) and goto(Vector2(-16.659,.9)),"north stair fir removed")
	check(not nav.clear_walk(Vector2(-16.285,-6.418),3.03),"orchard bridge fir retained")
	print("CLEARINGS 2 quay edges, lower walk both ways, academy wall, tailor plot, both fir anchors")

func run():
	town=load("res://地图/风铃渡/双溪镇/双溪镇.tscn").instantiate()
	root.add_child(town)
	town.test_mode=true
	nav=town.nav
	await process_frame
	check(town.get_node("Terrain3D").data.get_region_count()==16,"regions")
	check_square()
	floormap()
	for i in nav.lots.size():
		var l=nav.lots[i]
		for j in l.doors.size():
			approach(i,j)
			check_porch(i,j)
			nav.reset(nav.gate(i,j,1.52))
			run_gate()
			if not check(nav.inside==i,"entry "+str([i,j])):continue
			var g=xy(nav.p)
			run_gate()
			if check(nav.inside==-1 and absf(nav.p.z-nav.gate(i,j,1.46).z)<.05,"exit "+str([i,j])):entered+=1
			nav.reset(nav.gate(i,j,1.52))
			nav.walk(Vector2(0,-2.71))
			check(nav.inside==i,"walk in "+str([i,j]))
			if i==0:
				var a=xy(l.origin3)
				for r in [[0.,.456],[-5.7,.456],[0.,.456],[4.38,.456],[0.,.456]]:
					check(goto(a+Vector2(r[0],r[1])),"academy "+str(r))
				goto(g)
			if j==0 and not l.stair.is_empty():stair(i)
			else:
				nav.walk(Vector2(0,2.71))
				check(nav.inside==-1,"walk out "+str([i,j]))
	for link in nav.plan.links:
		for rev in [false,true]:
			var st=link.end if rev else link.start
			var en=link.start if rev else link.end
			var v=Vector2(en[0]-st[0],en[2]-st[2])
			var a=Vector2(st[0],st[2])-v.normalized()*.48
			nav.reset(Vector3(a.x,nav.sample(a,st[1]),a.y))
			check(goto(Vector2(en[0],en[2])+v.normalized()*.48) and absf(nav.p.y-en[1])<.2,link.id+" "+str(rev))
	# At the north landing the grass is higher than the nominal 3.03 m grid.
	var north=Vector3(-15.7,0.,-.5)
	north.y=town.get_node("Terrain3D").data.get_height(north)+.018
	check(is_finite(north.y) and absf(north.y-3.03)<.2,"north bank ground")
	nav.reset(north)
	check(goto(Vector2(-15.7,10.)) and absf(nav.p.y-.53)<.1,"lower path")
	var low=nav.p.y
	check(goto(Vector2(-15.7,20.5)) and absf(nav.p.y-3.03)<.1,"return to bank")
	check(absf(nav.sample(Vector2(-15.7,10),3.3)-low)<.01,"no phantom upper deck")
	check(goto(xy(north)) and absf(nav.p.y-north.y)<.01,"waterfront reverse")
	print("WATERFRONT north target ",north.y," returned ",nav.p.y," lane ",low)
	check_clearings()
	for stop in 8:
		nav.locate(stop)
		check(nav.clear_walk(xy(nav.p),nav.p.y) and nav.sample(xy(nav.p),nav.p.y)>0.,"stop "+str(stop))
	var links=nav.plan.links.size()*2
	check(routes==16 and entered==16 and levels==6 and links==20,"route coverage")
	print("STREETS ",routes,"/16  SAMPLES ",steps,"  DOORS ",entered,"/16  STAIRS ",levels,"/6  LINKS ",links,"  FAILURES ",errors)
	quit(errors)
