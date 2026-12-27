extends RefCounted
## All heights are in metres. Indoor sheets come from the vertices of each furnished house.
const DATA=preload("res://地图/雪钟镇/永冬山城/地形/分层通行.res")
var plan:Dictionary=DATA.get_meta("blocks")
var types:Array=DATA.get_meta("models")
var grid:PackedByteArray=DATA.get_meta("grid")
var world
var lots=[]
var doors=[]
var inside=-1
var floor_index=0
var p=Vector3.ZERO
var steps=[]
var moving=false
var progress=0.
var length=0.
var sense=1.
var way=[]
var hands=[]
var pendulum
var clock_time=0.
var bell_time=-1.
var pitch_time=0.
var now=0.
var changed=true
var rings=0

func _init(host):
	world=host
	lots=plan.lots
	for i in lots.size():
		var lot=lots[i]
		var model=types[int(lot.building)-1]
		var obj=world.get_node("Houses/"+lot.id)
		var o=obj.position
		lot["org"]=o
		lot["model"]=model
		lot["door"]=o+Vector3(lot.front[0]-lot.x,0.,lot.front[1]-lot.z)
		lot["stair"]=model.stair
		var nodes={}
		for sub in obj.find_children("*","Node3D",true,false):
			nodes[str(sub.name)]=sub
		for a in model.parts:
			if a.type=="ClockFace":
				for tag in ["Minutes","Hours"]:
					var ptr=nodes.get(a.id+"_"+tag)
					if ptr:hands.append([ptr,1. if tag=="Minutes" else 1./12.])
			if a.type=="SnowBell":pendulum=nodes.get("NightBell_BellAxle")
			if a.pivots.is_empty():continue
			var pivots=[]
			for j in a.pivots.size():
				var hinge=nodes.get(a.pivots[j])
				if hinge==null:
					push_error("Missing pivot "+a.pivots[j])
					continue
				pivots.append([hinge,a.angles[j]])
				if a.type=="Shutter":hinge.rotation.y=a.angles[j]
			if a.type in ["Door","InteriorDoor"]:
				var at=o+Vector3(a.position[0],a.position[1],a.position[2])
				doors.append({"obj":nodes.get(a.id),"lot":i,"at":at,"sashes":pivots,"amount":0.,"open":false})
			elif int(lot.building)==7 and a.type=="Window" and a.position[0]<-.5 and a.position[2]<-1.:
				for s in pivots:s[0].rotation.y=s[1]*.54
func update(dt,snap=false):
	now+=dt
	for row in doors:
		var v=p-row.at
		var active=not world.overview and abs(v.y)<1.03 and Vector2(v.x,v.z).length()<(2.28 if row.open else 1.99)
		row.open=active
		var target=1. if active else 0.
		var next=target if snap else move_toward(row.amount,target,dt*3.52)
		if next==row.amount:continue
		row.amount=next
		for pair in row.sashes:pair[0].rotation.y=pair[1]*smoothstep(0.,1.,next)
	if bell_time>=0.:
		bell_time+=dt
		if pendulum:pendulum.rotation.x=.35*sin(bell_time*TAU*1.18)*smoothstep(0.,.24,bell_time)*(1.-smoothstep(2.55,4.2,bell_time))
		if bell_time>4.2:bell_time=-1.
	clock_time+=dt
	var t=((clock_time/60.)+rings*.083333)*TAU
	for pair in hands:
		pair[0].rotation.z=-t*pair[1]
func ring():
	bell_time=0.
	rings+=1
func gate(i,d=0.):return lots[i].door+Vector3(0.,0.,d)
func flat(v):return Vector2(v.x,v.z)
func sample(q,old):
	var x=roundi((q.x-plan.origin[0])/plan.cell)
	var z=roundi((q.y-plan.origin[1])/plan.cell)
	if x<0 or z<0 or x>=plan.width or z>=plan.height:return -100.
	var idx=2*(z*int(plan.width)+x)
	var a=grid.decode_s16(idx)*.01
	var b=grid.decode_s16(idx+(grid.size()>>1))*.01
	return a if absf(old-a)<absf(old-b) else b
func reset(pt):
	inside=-1
	floor_index=0
	moving=false
	way.clear()
	changed=true
	p=pt
	var y=sample(flat(p),p.y)
	if absf(y-p.y)<.92:p.y=y
func locate(j):
	var stop=plan.stops[j]
	reset(Vector3(stop[1],stop[2],stop[3]))
func visit(i):
	reset(gate(i,minf(2.94,lots[i].porch+.53)))
func nearest(radius=2.73):
	if inside>=0:
		if floor_index==0 and flat(gate(inside)-p).length()<radius:return inside
		return -1
	for i in lots.size():
		var d=p-gate(i)
		if absf(d.y)<.58 and d.z>=-.1 and d.z<radius and absf(d.x)<minf(lots[i].gateWidth*.5+.52,1.49):return i
	return -1
func cross_gate():
	if moving:return
	var i=nearest(3.34)
	if i<0:return
	var a=gate(i)
	var s=1. if inside<0 else -1.
	var r=lots[i].gateWidth*.5-.307
	way.clear()
	if absf(p.x-a.x)>r:way.append(Vector2(a.x,p.z))
	way.append(Vector2(a.x,a.z+(-1.48 if s>0. else lots[i].porch+.43)))
func follow(dt):
	if way.is_empty():return
	var here=flat(p)
	var dest=way[0]
	walk(here.direction_to(dest)*minf(here.distance_to(dest),3.76*dt))
	if flat(p).distance_to(dest)<.028:way.pop_front()
	elif here.distance_to(flat(p))<.00001:way.clear()
func clear(i,f,q):
	var c=lots[i].model.floors[f]
	var local=q-flat(lots[i].org)
	var x=roundi((local.x-c.x)/c.cell)
	var z=roundi((local.y-c.z)/c.cell)
	if x<0 or z<0 or x>=c.w or z>=c.h:return false
	return c.cells[z*int(c.w)+x]!=0
func step(q):
	if inside>=0:
		var l=lots[inside]
		if floor_index==0 and q.y>=l.door.z+.03 and absf(q.x-l.door.x)<l.gateWidth*.5-.286:
			inside=-1
			changed=true
			p=Vector3(q.x,l.org.y,q.y)
			return
		if clear(inside,floor_index,q):p=Vector3(q.x,l.org.y+3.74*floor_index,q.y)
		return
	var y=sample(q,p.y)
	if absf(y-p.y)>.269:return
	if absf(y-p.y)<.251:
		for i in lots.size():
			var l=lots[i]
			var dz=q.y-l.door.z
			if dz<0 and dz>-.25 and absf(q.x-l.door.x)<l.gateWidth*.5-.286 and absf(y-l.org.y)<.08:
				if not clear(i,0,q):return
				inside=i
				floor_index=0
				changed=true
				y=l.org.y
				break
	p=Vector3(q.x,y,q.y)
func walk(delta):
	if moving:return
	var n=maxi(1,ceili(delta.length()/.034))
	var v=delta/n
	for j in n:
		if v.x!=0.:step(flat(p)+Vector2(v.x,0))
		if v.y!=0.:step(flat(p)+Vector2(0,v.y))
func stair_end(upper):
	var l=lots[inside]
	var f=l.stair.flights[1 if upper else 0]
	var dist=(f[4]-1)*l.stair.going+.54 if upper else -.54
	return l.org+Vector3(f[0]+dist*f[2],3.74 if upper else 0.,f[1]+dist*f[3])
func stairs_near():
	if inside<0 or lots[inside].stair.is_empty():return false
	return flat(p-stair_end(floor_index==1)).length()<(1.14 if floor_index==1 else 1.02)
func begin_stairs():
	if moving:
		sense=-sense
		return
	if not stairs_near():return
	way.clear()
	var l=lots[inside]
	var s=l.stair
	var a=s.flights[0]
	var b=s.flights[1]
	steps=[stair_end(false)]
	var before=l.org+Vector3(a[0],0,a[1])
	var after=l.org+Vector3(b[0],s.landingHeight,b[1])
	steps.append(before)
	for v in s.treads.slice(0,int(a[4])-1):steps.append(l.org+Vector3(v[0],v[1],v[2]))
	var edge=before+Vector3(a[2]*(a[4]-1)*s.going,s.landingHeight,a[3]*(a[4]-1)*s.going)
	steps.append(edge+Vector3(a[2],0,a[3])*.44)
	steps.append(after-Vector3(b[2],0,b[3])*.44)
	steps.append(after)
	for v in s.treads.slice(int(a[4])-1):steps.append(l.org+Vector3(v[0],v[1],v[2]))
	steps.append(stair_end(true)-Vector3(b[2],0,b[3])*.54)
	steps.append(stair_end(true))
	if floor_index==0:steps[0]=p
	else:steps[-1]=p
	length=0.
	for j in range(1,steps.size()):length+=steps[j-1].distance_to(steps[j])
	progress=0. if floor_index==0 else length
	sense=1. if floor_index==0 else -1.
	moving=true
func advance(dt):
	progress=clampf(progress+sense*dt*2.96,0.,length)
	var remain=progress
	for j in range(1,steps.size()):
		var seg=steps[j].distance_to(steps[j-1])
		if seg<.00001:continue
		if remain<=seg or j==steps.size()-1:
			p=steps[j-1].lerp(steps[j],clampf(remain/seg,0.,1.))
			break
		remain-=seg
	var f=1 if p.y-lots[inside].org.y>2.58 else 0
	if f!=floor_index:
		floor_index=f
		changed=true
	if progress>=length or progress<=0.:
		moving=false
		p=steps[-1] if sense>0 else steps[0]
		changed=true
