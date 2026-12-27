extends SceneTree
var game
var nav
var report={"interiors":[],"tours":[],"street":[],"stairs":[],"angles":[],"errors":[]}
var samples=0
var folder
func _initialize():call_deferred("run")
func expect(ok,msg):
	if not ok:
		report.errors.append(str(msg))
		print("FAILED ",msg)
func along(q,speed=.027):
	var dist=nav.flat(nav.p).distance_to(q)
	var limit=ceili(dist/speed)+18
	var moved=true
	for k in limit:
		var a=nav.flat(nav.p)
		if a.distance_to(q)<.008:return true
		var previous=nav.p
		nav.walk(a.direction_to(q)*minf(a.distance_to(q),speed))
		samples+=1
		if absf(previous.y-nav.p.y)>.268:
			print("bad change ",previous," -> ",nav.p)
			return false
		if nav.p.distance_to(previous)<.0001:return false
	return nav.flat(nav.p).distance_to(q)<.028
func test_walk(line,caption):
	for item in line:
		var q=Vector2(item[0],item[1])
		if not along(q):
			expect(false,"%s 卡在 %s 至 %s"%[caption,str(nav.p),str(q)])
			return false
	return true
func entrance(i):
	game.visit(i)
	var d=nav.gate(i)
	var l=nav.lots[i]
	var good=along(nav.flat(d)-Vector2(0,1.27))
	expect(good and nav.inside==i,"入口 "+l.title+" "+str(nav.p))
	nav.update(1.0,true)
	var opened=false
	for door in nav.doors:
		if door.lot==i and door.at.distance_to(d)<.16:opened=door.amount>.95
	expect(opened,"开门 "+l.title)
	var ok=along(nav.flat(d)+Vector2(0,l.porch+.51))
	expect(ok and nav.inside==-1,"出门 "+l.title+" "+str(nav.p))
	game.visit(i)
	nav.cross_gate()
	for tick in 190:nav.follow(1./60.)
	var auto=nav.inside==i
	expect(auto,"交互进门 "+l.title+" "+str(nav.p))
	nav.cross_gate()
	for tick in 190:nav.follow(1./60.)
	expect(nav.inside<0,"交互出门 "+l.title+" "+str(nav.p))
	report.street.append({"title":l.title,"walkIn":good,"walkOut":ok,"hinge":opened,"auto":auto and nav.inside<0})
func interior(i):
	var l=nav.lots[i]
	var org=l.org
	for row in l.model.passages:
		var f=int(row.floor)
		var a=row.points[0]
		nav.reset(org)
		nav.inside=i
		nav.floor_index=f
		nav.p=org+Vector3(a[0],f*3.74,a[1])
		if a[1]>l.door.z-org.z+.3 and f==0:
			nav.inside=-1
			nav.p.y=nav.sample(nav.flat(nav.p),org.y)
		var line=[]
		for dot in row.points:line.append([org.x+dot[0],org.z+dot[1]])
		var passed=test_walk(line,l.title+" "+row.name)
		if passed:
			line.reverse()
			passed=test_walk(line,"原路 "+l.title+" "+row.name)
		report.interiors.append({"title":l.title,"floor":f,"name":row.name,"bothWays":passed})
	if l.stair.is_empty():return
	nav.inside=i
	nav.floor_index=0
	nav.p=nav.stair_end(false)
	for dir in [1,-1]:
		expect(nav.stairs_near(),"楼梯提示 "+l.title)
		nav.begin_stairs()
		var count=0
		var back=false
		while nav.moving and count<720:
			nav.advance(.01667)
			if count==61:nav.begin_stairs()
			if count==82:
				nav.begin_stairs()
				back=true
			count+=1
		var ok=(nav.floor_index==1 if dir==1 else nav.floor_index==0) and not nav.moving and nav.clear(i,nav.floor_index,nav.flat(nav.p))
		expect(ok,"楼梯 "+l.title+" "+str(nav.p))
		report.stairs.append({"title":l.title,"direction":dir,"frames":count,"turnBack":back,"passed":ok})
func run():
	folder=OS.get_cmdline_user_args()[-1]
	game=load("res://地图/雪钟镇/永冬山城/雪钟镇.tscn").instantiate()
	root.add_child(game)
	game.test=true
	nav=game.nav
	await process_frame
	expect(nav.lots.size()==14,"门牌数")
	expect(nav.doors.size()==31,"活动门数")
	expect(game.get_node("Terrain3D").data.get_region_count()==16,"地形区域")
	for row in nav.plan.routes:
		for rev in [false,true]:
			var line=row[1].duplicate(true)
			if rev:line.reverse()
			var q=Vector2(line[0][0],line[0][1])
			var y=nav.sample(q,3.6)
			nav.reset(Vector3(q.x,y,q.y))
			var n=samples
			var ok=test_walk(line,row[0])
			report.tours.append({"name":row[0],"reverse":rev,"samples":samples-n,"passed":ok})
	for i in nav.lots.size():entrance(i)
	for i in 7:interior(i)
	for i in nav.plan.stops.size():
		game.locate(i)
		expect(abs(nav.sample(nav.flat(nav.p),nav.p.y)-nav.p.y)<.021,"落点 "+str(i))
	var q=Vector2(-10.68,8.4)
	var below=nav.sample(q,.66)
	var above=nav.sample(q,3.7)
	expect(above>3.7 and absf(below-.66)<.01,"桥层")
	report["crossing"]={"x":q.x,"z":q.y,"deck":above,"low":below}
	game.start()
	game.toggle_map()
	for j in 3:
		game.change_layer(j)
		expect(game.get_node("Houses").visible==(j<2),"分层 "+str(j))
		expect(game.get_node("Village").visible==(j==0),"配景 "+str(j))
	game.toggle_map()
	for angle in [15.,20.,35.]:
		game.pitch=angle
		var at=[]
		for i in 12:
			game.locate(i)
			var pixel=game.lens.unproject_position(nav.p)
			var valid=root.get_visible_rect().has_point(pixel)
			expect(valid,"镜头 "+str(angle)+" "+str(i)+" pos "+str(pixel))
			at.append([i,roundi(pixel.x),roundi(pixel.y)])
		report.angles.append({"pitch":angle,"positions":at})
	nav.ring()
	nav.update(.24)
	expect(nav.pendulum!=null and absf(nav.pendulum.rotation.x)>.16 and nav.hands.size()==6,"钟摆与指针")
	nav.update(5.)
	expect(absf(nav.pendulum.rotation.x)<.001,"钟摆复位")
	report["samples"]=samples
	report["passed"]=report.errors.is_empty()
	var f=FileAccess.open(folder+"/实机路线.json",FileAccess.WRITE)
	f.store_string(JSON.stringify(report,"  ",false,true))
	f.close()
	print("FINAL tours ",report.tours.size()," doors ",report.street.size()," rooms ",report.interiors.size()," stairs ",report.stairs.size()," samples ",samples," failures ",report.errors.size())
	quit(0 if report.passed else 1)
