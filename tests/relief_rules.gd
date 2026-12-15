extends SceneTree
## Inspect the shipped meshes, not the inputs to the scene builder. The
## walk graph must still admit the same interactions as the visible floor.
const Streets=preload("res://game/streets.gd")
const Session=preload("res://game/session.gd")
var checked=0
var failed=0

func verify(ok,issue):
	checked+=1
	if not ok:
		printerr("RELIEF FAIL ",issue)
		failed+=1

func collect(root,key,expected):
	var nodes=root.get_children().filter(func(p):return p.has_meta(key))
	verify(nodes.size()==expected,key+" count "+str(nodes.size()))
	return nodes

func solid(node,thickness):
	verify(node is MeshInstance3D and node.mesh is ArrayMesh,str(node.name)+" solid mesh")
	var dim=node.get_aabb().size
	verify(dim.x>thickness.x and dim.y>thickness.y and dim.z>thickness.z,str(node.name)+" extent "+str(dim))
	# A textured quad with a large box still fails this test. The cut
	# profile needs separate faces with outward normals on all four sides.
	var normals=node.mesh.surface_get_arrays(0)[Mesh.ARRAY_NORMAL]
	for d in [Vector3.RIGHT,Vector3.LEFT,Vector3.FORWARD,Vector3.BACK,Vector3.UP]:
		var n=0
		for normal in normals:
			if normal.dot(d)>.73:n+=1
			if n>=8:break
		verify(n>=8,str(node.name)+" independent surface "+str(d))

func nav_for(root,room,keys):
	var streets=Streets.new()
	streets.bind(root.get_meta("ground"),root.get_meta("walls"))
	streets.survey=root.get_meta("survey")
	verify(streets.can_unpack(),"cached survey "+str(room))
	streets.scan()
	verify(root.get_meta("lights")<=40,"shader practical light limit")
	for key in keys:
		var list=root.get_meta("prompts").filter(func(p):return p[0]==key)
		verify(list.size()==1,key+" prompt")
		if list.is_empty():continue
		var target=list[0]
		var prev=Session.START[room]
		var route=streets.path(prev,target[1],target[4])
		for step in route:
			verify(streets.straight(prev,step),key+" passage "+str(step))
			prev=step
		verify(prev.distance_to(target[1])<=target[4],key+" approachable")
	return streets

func flat(p):return Vector2(p.x,p.z)

func nave():
	var model=load("res://sets/nave.scn").instantiate()
	var nav=nav_for(model,2,["blue_flame","outside","ledger","votive"])
	var hanging=collect(model,"lamp_center",6)
	var centers=[]
	var minimum=INF
	for crown in hanging:
		solid(crown,Vector3(2.,1.7,1.68))
		var p=crown.get_meta("lamp_center")
		var r=crown.get_meta("lamp_radius")
		verify(p.y>4.3 and p.y<4.8 and r>.89,"hoop height and ivory cups")
		for other in centers:verify(flat(p).distance_to(flat(other))>2.*r,"distinct crowns")
		centers.append(p)
		for sign_x in [-1.,1.]:
			for index in 5:
				var pier=Vector2(sign_x*6.882,10.1-5.218*index)
				var clearance=flat(p).distance_to(pier)-1.105-r
				minimum=minf(minimum,clearance)
				verify(clearance>.95,"physical clearance from capital "+str([p,pier]))
	var tapers=0
	for lamp in collect(model,"wicks",7):
		var count=lamp.get_meta("wicks")
		var pos=lamp.get_meta("pedestal")
		tapers+=count
		if count==5:
			solid(lamp,Vector3(1.4,2.,.785))
			verify(nav.elevation(flat(pos))< -50.,"feet block walkers")
			var restored=nav.clear_footing(pos)
			verify(restored.distance_to(pos)<.59 and nav.can_step(restored,flat(restored)),"recover save under candle")
			verify(nav.clear_footing(restored)==restored,"restoring twice is stable")
			verify(absf(lamp.get_aabb().position.y-.742)<.01,"feet on choir surface")
		else:
			verify(count==3 and pos.y>1.,"three wicks on the chapel desk")
			solid(lamp,Vector3(.61,1.36,.56))
	verify(tapers==33,"independent candle locations")
	var feet=[]
	for pier in collect(model,"foot",4):
		var p=pier.get_meta("foot")
		solid(pier,Vector3(.58,2.58,.58))
		for q in feet:verify(flat(q).distance_to(flat(p))>1.45,"distinct roof supports")
		feet.append(p)
		verify(nav.elevation(flat(p))< -50.,"no walking through pier "+str(p))
	for basin in collect(model,"hollow",1):
		solid(basin,Vector3(1.5,1.21,1.5))
		verify(basin.get_aabb().get_center().distance_to(Vector3(0.,1.805,-16.338))<.01,"font centered under roof")
	for roof in collect(model,"hipped",1):solid(roof,Vector3(3.68,2.76,2.97))
	# The risers lead to the lip of the plinth, without a jump up from the tile.
	var z=-13.42
	var point=Vector3(0.,nav.elevation(Vector2(0.,z)),z)
	for j in 58:
		z-=.02
		verify(nav.can_step(point,Vector2(0.,z)),"stair at z="+str(z))
		point=Vector3(.0,nav.elevation(Vector2(.0,z)),z)
	verify(point.y>1.03,"stair reaches the top")
	print("NAVE ",centers.size()," crowns, nearest clearance=",snappedf(minimum,.001)," m, wicks=",tapers," piers=",feet.size())
	model.free()

func trail():
	var model=load("res://sets/snowtrail.scn").instantiate()
	var nav=nav_for(model,3,["quarter","rest","from_trail"])
	for bed in collect(model,"coals",1):
		solid(bed,Vector3(1.69,.28,1.69))
		verify(bed.get_meta("coals")==13,"stone hearth ring")
	for rack in collect(model,"supports",1):
		solid(rack,Vector3(2.23,1.83,1.25))
		verify(rack.get_meta("supports")==4,"two trestles")
	for pot in collect(model,"pot_bottom",1):
		solid(pot,Vector3(1.,1.,.89))
		var location=pot.get_meta("pot_bottom")
		verify(nav.elevation(flat(location))< -50.,"pot cannot be walked through")
		verify(absf(location.y-.709)<.02,"hanging pot clears the coals")
	for old in [Vector3(-18.234,.022,4.888),Vector3(-16.352,.022,4.52),Vector3(-20.164,.022,4.4)]:
		var newplace=nav.clear_footing(old)
		verify(nav.elevation(flat(old))< -50. and newplace.distance_to(old)<.39 and nav.can_step(newplace,flat(newplace)),"recover old campsite "+str(old))
		verify(nav.clear_footing(newplace)==newplace,"camp spawn stable")
	verify(nav.clear_footing(Vector3(101.,0.,101.))==Vector3.INF,"invalid location still uses safe entrance")
	var piles=collect(model,"timber",2)
	for pile in piles:
		solid(pile,Vector3(.78,.58,1.2))
		verify(pile.get_meta("timber")==3,"pyramid of three logs")
		verify(nav.elevation(flat(pile.get_aabb().get_center()))< -50.,"woodpile collision")
	for j in 70:
		var pt=Vector2(-21.005+.073*j,5.556)
		verify(nav.elevation(pt)> -1.,"camp approach "+str(pt))
	model.free()

func _initialize():
	nave()
	trail()
	print("RELIEF RULES checks=",checked," failures=",failed)
	quit(int(failed>0))
