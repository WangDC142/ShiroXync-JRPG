extends RefCounted
## Use the closest occupied height sheet. Door sills, porches and rooms
## are measured in each lot's space.
const DATA = preload("res://地图/风铃渡/双溪镇/地形/双层通行.res")
const R = .286
const RISE = 3.74
const VOID = -100.
var plan: Dictionary = DATA.get_meta("valley")
var grid: PackedByteArray = DATA.get_meta("grid")
var world
var lots=[]
var street={}
var rooms=[]
var door_nodes=[]
var p=Vector3.ZERO
var inside=-1
var floor_index=0
var stair_line=[]
var stair_t=.0
var stair_dir=1.
var stair_length=.0
var moving_stairs=false
var changed=false
var last_land=Vector3.ZERO

func _init(scene):
	world=scene
	lots=plan.lots
	for item in world.get_node("Street/Furnishings").get_children():
		var s=item.get_meta("footprint")
		if s.x>0.:_block(item.position,s,item.get_meta("landmark",false))
	for prop in preload("res://地图/风铃渡/双溪镇/街区/植被.tres").get_meta("cards"):
		if prop[4]>3.5 and abs(prop[1])<49.5 and prop[3]>-37.5:
			_block(Vector3(prop[1],prop[2],prop[3]),Vector2(.41,.41),true)
	for i in lots.size():
		var l=lots[i]
		var house=world.get_node("Houses/"+l.id)
		var anchor=house.position
		l["origin3"]=anchor
		l["title"]=house.get_meta("title")
		var walls=[[],[]]
		for fl in 2:
			for obj in house.get_node("Room"+str(fl)).get_children():
				var size=obj.get_meta("footprint")
				walls[fl].append(Rect2(Vector2(obj.position.x,obj.position.z)-size*.5,size).grow(R))
		for part in house.get_node("House/Accessories").get_children():
			var kind=part.get_meta("kit")
			var a=part.get_node_or_null("AnimationPlayer")
			match kind:
				"Shutter":
					if a:
						a.play("Open")
						a.advance(a.current_animation_length)
				"Door","InteriorDoor":
					door_nodes.append({"lot":i,"pos":part.global_position,"anim":a,"open":false,"kind":kind,"double":int(l.building)==8})
				"OfficeDesk","LessonDesk","Lectern","MagicBench":
					var dims={"OfficeDesk":Vector2(1.72,.89),"LessonDesk":Vector2(1.43,1.17),"Lectern":Vector2(1.62,.77),"MagicBench":Vector2(2.08,.99)}[kind]
					var at=Vector2(part.position.x,part.position.z+(.245 if kind=="LessonDesk" else 0.))
					walls[0].append(Rect2(at-dims*.5,dims).grow(R))
		rooms.append(walls)
		var posts=[]
		match int(l.building):
			2:posts=[[-4.87,3.72,.72],[0.,3.72,.72],[4.87,3.72,.72]]
			5:posts=[[-5.,4.94,.4],[-1.68,4.94,.4],[1.68,4.94,.4],[5.,4.94,.4]]
			6:posts=[[-5.02,2.89,.36],[-2.13,2.89,.36],[.76,2.89,.36]]
			7:posts=[[-1.5,6.17,.44],[1.5,6.17,.44]]
		for k in posts:_block(anchor+Vector3(k[0],0,k[1]),Vector2.ONE*k[2],false)
		for child in house.get_node("Front").get_children():
			if child.name.begins_with("花槽"):_block(anchor+child.position,Vector2(1.27,.37),false)

func _block(at:Vector3,size:Vector2,circle:bool):
	var center=Vector2(at.x,at.z)
	var rect=Rect2(center-size*.5,size).grow(R)
	for x in range(floori(rect.position.x/4.),floori(rect.end.x/4.)+1):
		for z in range(floori(rect.position.y/4.),floori(rect.end.y/4.)+1):
			var id=Vector2i(x,z)
			if not street.has(id):street[id]=[]
			street[id].append([rect,at.y,center,rect.size.x*.5 if circle else .0])

func clear_walk(q:Vector2,h:float):
	for ob in street.get(Vector2i(floori(q.x/4.),floori(q.y/4.)),[]):
		if absf(ob[1]-h)<1.74 and ob[0].has_point(q):
			if ob[3]==0. or q.distance_to(ob[2])<ob[3]:return false
	return true

func sample(q:Vector2,h:float):
	var ix=roundi((q.x-plan.origin[0])/plan.cell)
	var iz=roundi((q.y-plan.origin[1])/plan.cell)
	if ix<0 or iz<0 or ix>=plan.width or iz>=plan.height:return VOID
	var k=int(iz*plan.width+ix)*2
	var a=grid.decode_s16(k)*.01
	var b=grid.decode_s16(k+(grid.size()>>1))*.01
	return a if absf(h-a)<=absf(h-b) else b

func land_height(q:Vector2,previous:float):
	var h=sample(q,previous)
	if h<-.1:return h
	# Only pick up the small sculpted lawn relief on level, solid ground.
	# Bridge and staircase elevations continue to come from the circulation grid.
	if roundi(h*100.) in [303,453,503] and (absf(q.x-last_land.x)>.025 or absf(q.y-last_land.z)>.025):
		var terrain_y=world.get_node("Terrain3D").data.get_height(Vector3(q.x,0,q.y))
		if is_finite(terrain_y) and absf(terrain_y-h)<.23:h=maxf(terrain_y+.018,h-.022)
		last_land=Vector3(q.x,h,q.y)
	elif absf(h-last_land.y)<.185 and absf(q.x-last_land.x)<=.025 and absf(q.y-last_land.z)<=.025:
		h=last_land.y
	return h

func locate(index):
	var s=plan.stops[index]
	reset(Vector3(s[1],s[3],s[2]))

# Door positions in the valley manifest sit 15 mm in front of the wall.
# The apron, the broad level porches and the two-step entries have different profiles.
func clear_half_width(l):
	# Door sweep plus avatar margin. A double door admits two distinct walking lines.
	return float(l.aperture)*.5-R-.14 if l.has("aperture") else .315

func _entry_height(l,x:float,z:float):
	var y=l.origin3.y
	match int(l.building):
		8:
			var span=l.scale
			var v=z-l.slabs[0][3]
			if v<0. or v>1.08*span or absf(x)>1.61*span:return VOID
			if v<.315 and absf(x)>=clear_half_width(l):return VOID
			var drop=.118*smoothstep(.65,.82,v/span)+.112*smoothstep(.92,1.08,v/span)
			return y-lerpf(drop,.23,smoothstep(1.43,1.61,absf(x)/span))
		5:
			if absf(x)<5.43 and z>=2.62 and z<5.75:
				return y-.23*smoothstep(5.32,5.75,z)
		6:
			if x>=-5.39 and x<=1.09 and z>=1.31 and z<6.31:
				return y-.23*smoothstep(5.90,6.31,z)
		7:
			if absf(x)<2. and z>=4.68 and z<7.05:
				return y-.23*smoothstep(6.67,7.05,z)
		_:
			for d in l.doors:
				var u=absf(x+l.origin3.x-d[0])
				var v=z+l.origin3.z-d[2]+.015
				if v<0. or v>1.07 or u>=.97 or (v<.32 and u>=.315):continue
				var drop=.23*smoothstep(.78,1.07,v) if int(l.building)==4 else .17*smoothstep(.49,.73,v)+.06*smoothstep(.83,1.04,v)
				return y-lerpf(drop,.23,smoothstep(.78,.97,u))
	return VOID

func gate(i,door=0,distance=1.43):
	var lot=lots[i]
	var a=lot.doors[door]
	var z=a[2]-.015+distance
	var h=lot.origin3.y if distance<=0. else _entry_height(lot,a[0]-lot.origin3.x,z-lot.origin3.z)
	return Vector3(a[0],h if h>VOID else a[1]+.03,z)

func reset(v:Vector3):
	inside=-1
	floor_index=0
	moving_stairs=false
	p=v
	changed=true

func nearest_gate(limit=1.82):
	var best=limit
	var found=[]
	for i in lots.size():
		if inside>=0 and i!=inside:continue
		for j in lots[i].doors.size():
			var at=gate(i,j,0.)
			if absf(p.y-at.y)>.55:continue
			var gap=Vector2(at.x-p.x,at.z-p.z)
			if absf(gap.x)>maxf(.97,clear_half_width(lots[i])+.35) or gap.length()>=best:continue
			if inside<0 and gap.y>.08:continue
			best=gap.length()
			found=[i,j]
	return found

func update_doors():
	for entry in door_nodes:
		var d=entry.pos-p
		var trigger=(2.05 if entry.open else 1.73)
		if entry.double:trigger=3.10 if entry.open else 2.69
		var want=absf(d.y)<1.7 and Vector2(d.x,d.z).length()<trigger
		if entry.open==want:continue
		entry.open=want
		if entry.anim:entry.anim.play("Open" if want else "Close",.13,2.18 if entry.double and want else 1.55)

func _landing(q:Vector2,h:float):
	for i in lots.size():
		var l=lots[i]
		var org=l.origin3
		if absf(q.x-org.x)>9. or absf(q.y-org.z)>7.3 or absf(h-org.y)>.54:continue
		var x=q.x-org.x
		var z=q.y-org.z
		for d in l.doors:
			var u=q.x-d[0]
			var v=q.y-d[2]+.015
			if absf(u)<clear_half_width(l) and v>=-.055 and v<.001:
				inside=i
				changed=true
				return org.y
		var surface=_entry_height(l,x,z)
		if surface>VOID:return surface
	return VOID

func _outside(q:Vector2):
	if not clear_walk(q,p.y):return false
	var sill=_landing(q,p.y)
	if sill>VOID:
		p=Vector3(q.x,sill,q.y)
		return true
	var h=land_height(q,p.y)
	if absf(h-p.y)>.262:return false
	p=Vector3(q.x,h,q.y)
	return true

func _in_slab(q:Vector2,l,upper):
	var k=int(l.building)
	for r in l.slabs:
		var end=4.10 if k==2 and upper else r[3]
		if q.x>=r[0]+.603 and q.x<=r[2]-.603 and q.y>=r[1]+.603 and q.y<=end-.603:return true
	if k in [3,6]:
		var wing=l.slabs[1]
		if q.x>=wing[0]+.603 and q.x<=wing[2]-.603 and absf(q.y-wing[1])<.72:return true
	return false

func _inside(q:Vector2):
	var l=lots[inside]
	var org=l.origin3
	var v=q-Vector2(org.x,org.z)
	var upper=floor_index==1
	var allowed=_in_slab(v,l,upper)
	if not upper:
		for d in l.doors:
			var front=q.y-d[2]+.015
			if l.has("aperture"):
				# Both panels fold back inside the foyer. Keep the aisle open between them.
				var jamb=absf(q.x-d[0])
				if front<-.18 and front> -2.04 and jamb>=clear_half_width(l) and jamb<1.68:return false
			if absf(q.x-d[0])<clear_half_width(l) and front>-.83 and front<.1:
				if front>0.:
					inside=-1
					changed=true
				p=Vector3(q.x,org.y,q.y)
				return true
	elif int(l.building)==3:
		for op in l.openings:
			if op.floor!=1:continue
			var b=op.centerBottom
			if absf(v.x-b[0])<.305 and v.y>=b[2]-.79 and v.y<=b[2]+.59:allowed=true
		if v.x>=-4.28 and v.x<=.09 and v.y>=2.37 and v.y<3.04:allowed=true
		if v.x>=.99 and v.x<=4.31 and v.y>=6.07 and v.y<6.53:allowed=true
	if not allowed:return false
	if int(l.building)==7 and absf(absf(v.x)-3.114)<.39 and absf(v.y-.456)>.308:return false
	for rect in rooms[inside][floor_index]:
		if rect.has_point(v):return false
	if not l.stair.is_empty():
		var s=l.stair
		if upper:
			for b in s.wellRects:
				var cut=Rect2(b[0],b[1],b[2]-b[0],b[3]-b[1]).grow(.19)
				if cut.has_point(v):return false
		else:
			var a=s.flights[0]
			var rel=v-Vector2(a[0],a[1])
			var step=Vector2(a[2],a[3])
			var t=rel.dot(step)
			if t>-.12 and t<(a[4]-1)*s.going+.97 and absf(rel.cross(step))<.733:return false
			var b=s.landing
			if Rect2(b[0],b[1],b[2]-b[0],b[3]-b[1]).grow(.22).has_point(v):return false
			var u=s.flights[1]
			var rel2=v-Vector2(u[0],u[1])
			var dir2=Vector2(u[2],u[3])
			if rel2.dot(dir2)>-.11 and rel2.dot(dir2)<.49 and absf(rel2.cross(dir2))<.61:return false
	p=Vector3(q.x,org.y+floor_index*RISE,q.y)
	return true

func walk(delta:Vector2):
	if moving_stairs:return
	var n=maxi(1,ceili(delta.length()/.043))
	for _step in n:
		for d in [Vector2(delta.x/n,0.),Vector2(0.,delta.y/n)]:
			if d.is_zero_approx():continue
			var q=Vector2(p.x,p.z)+d
			if inside<0:_outside(q)
			else:_inside(q)

func stair_end(at_top):
	if inside<0 or lots[inside].stair.is_empty():return Vector3(999,999,999)
	var l=lots[inside]
	var f=l.stair.flights[1 if at_top else 0]
	var dist=(f[4]-1)*l.stair.going+.64 if at_top else -.56
	return l.origin3+Vector3(f[0]+dist*f[2],RISE if at_top else 0.,f[1]+dist*f[3])

func stair_near():
	if inside<0 or lots[inside].stair.is_empty():return false
	var end=stair_end(floor_index==1)
	var f=lots[inside].stair.flights[floor_index]
	var r=Vector2(p.x-end.x,p.z-end.z)
	return r.length()<(.79 if floor_index==0 else 1.16) and absf(r.cross(Vector2(f[2],f[3])))<.85

func begin_stair():
	if moving_stairs:
		stair_dir=-stair_dir
		return
	if not stair_near():return
	var l=lots[inside]
	var s=l.stair
	var a=s.flights[0]
	var b=s.flights[1]
	stair_line=[stair_end(false)]
	var before=l.origin3+Vector3(a[0],0,a[1])
	var after=l.origin3+Vector3(b[0],s.landingHeight,b[1])
	stair_line.append(before)
	# The last riser in each flight is the platform / destination floor.
	for t in s.treads.slice(0,int(a[4])-1):
		stair_line.append(l.origin3+Vector3(t[0],t[1],t[2]))
	var edge=before+Vector3(a[2]*(a[4]-1)*s.going,s.landingHeight,a[3]*(a[4]-1)*s.going)
	stair_line.append(edge+Vector3(a[2],0,a[3])*.44)
	stair_line.append(after-Vector3(b[2],0,b[3])*.44)
	stair_line.append(after)
	for t in s.treads.slice(int(a[4])-1):
		stair_line.append(l.origin3+Vector3(t[0],t[1],t[2]))
	stair_line.append(stair_end(true)-Vector3(b[2],0,b[3])*.64)
	stair_line.append(stair_end(true))
	if floor_index==0:stair_line[0]=p
	else:stair_line[-1]=p
	stair_length=.0
	for j in range(1,stair_line.size()):
		stair_length+=stair_line[j].distance_to(stair_line[j-1])
	stair_t=0. if floor_index==0 else stair_length
	stair_dir=1. if floor_index==0 else -1.
	moving_stairs=true

func advance_stair(dt):
	stair_t=clampf(stair_t+stair_dir*dt*2.89,0.,stair_length)
	var rest=stair_t
	for j in range(1,stair_line.size()):
		var length=stair_line[j].distance_to(stair_line[j-1])
		if length<.0001:continue
		if rest<=length or j==stair_line.size()-1:
			p=stair_line[j-1].lerp(stair_line[j],clampf(rest/length,0.,1.))
			break
		rest-=length
	var new_level=1 if p.y-lots[inside].origin3.y>2.63 else 0
	if new_level!=floor_index:
		floor_index=new_level
		changed=true
	if stair_t>=stair_length or stair_t<=0.:
		moving_stairs=false
		p=stair_line[-1] if stair_t>=stair_length else stair_line[0]