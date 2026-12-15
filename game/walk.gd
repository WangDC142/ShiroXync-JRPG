extends "res://game/session.gd"
## Keyboard, click-to-walk and controller sticks all use the same walk surfaces.
const StreetGraph=preload("res://game/streets.gd")
const PACE=3.11
const DASH=5.49
const PARTY=["律","悠","露娜","绘茉"]
const LOOK=[Vector2.DOWN,Vector2.LEFT,Vector2.RIGHT,Vector2.UP]
var nav
var maps={}
var builders={}
var awaiting=""
var deferred_target=Vector3.INF
var route_end=Vector3.INF
var pointer_hold=false
var press_time=0.
var auto_dash=false
var hero_step=0
var travelled=0.
var footmarks=[]
var old_roof=-1
var panel=""
var hud_off=false
var guided=true
var pad=false
var grace=.0
var last_route=Vector3.ZERO
var auto_gate=true
var handled=0

func load_district(which,where,face=3):
	footmarks.clear()
	old_roof=-1
	cancel_walk()
	super(which,where,face)
	# Only the rebuilt chancel and the cooking fire have changed footprints.
	var in_choir=room==2 and Rect2(-9.9,-18.6,19.8,5.99).has_point(flat(hero))
	var by_hearth=room==3 and Rect2(-20.55,3.199,4.44,2.129).has_point(flat(hero))
	if in_choir or by_hearth:
		var spot=StreetGraph.new()
		spot.bind(floors,stops)
		var restored=spot.clear_footing(hero)
		if restored.is_finite():hero=restored
	var ground_y=ground(flat(hero))
	if ground_y< -50.:
		hero=START[room];ground_y=ground(flat(hero))
	hero.y=ground_y
	reset_party()
	if not maps.has(which):
		nav=StreetGraph.new()
		nav.bind(floors.duplicate(true),stops.duplicate(true))
		if environment.has_meta("survey") and "--resurvey" not in OS.get_cmdline_user_args():nav.survey=environment.get_meta("survey")
		maps[which]=nav
		if proof and "--background" not in OS.get_cmdline_user_args():
			nav.scan()
		else:
			var worker=Thread.new()
			if worker.start(nav.scan,Thread.PRIORITY_LOW)==OK:
				builders[which]=worker
			else:nav.scan()
	else:nav=maps[which]
	grace=.52
	old_roof=roof
	footmarks=[]
	update_near()
	redraw(0.)

func join_graphs(wait=false):
	for k in builders.keys():
		if wait or not builders[k].is_alive():
			builders[k].wait_to_finish()
			builders.erase(k)
	if not wait and not builders.has(room) and deferred_target!=Vector3.INF:
		var dest=deferred_target;var event=awaiting
		deferred_target=Vector3.INF;awaiting=""
		go_to(dest,event,auto_dash)

func _exit_tree():
	join_graphs(true)

func face_at(v,old):
	if v.length_squared()<.0000001:return old
	if absf(v.x)>absf(v.y)*1.03:return 1 if v.x<0 else 2
	return 3 if v.y<0 else 0

func formation(distance,rush,dt):
	var still=distance<.00001
	moving=not still;running=rush and moving
	var p=travellers[0]
	p.pos=hero;p.dir=direction
	if still:
		for u in travellers:u.walk=false;u.run=false
		return
	travelled+=distance
	stride+=distance
	if position_log.size()<2 or hero.distance_to(position_log[0][0])>.027:
		position_log.push_front([hero,stride,direction])
	while position_log.size()>2 and stride-position_log[-2][1]>4.78:position_log.pop_back()
	animate_gait(p,distance,rush,0)
	var j=1
	for i in range(1,4):
		var member=travellers[i]
		var lag=1.112*i
		var at=stride-lag
		while j<position_log.size() and position_log[j][1]>at:j+=1
		var idx=mini(j,position_log.size()-1)
		var first=position_log[idx-1]
		var second=position_log[idx]
		var t=clampf((at-second[1])/maxf(.00001,first[1]-second[1]),.0,1.)
		var goal=second[0].lerp(first[0],t)
		var delta=position_log[maxi(0,idx-4)][0]-position_log[mini(position_log.size()-1,idx+4)][0]
		var extent=absf(flat(delta).normalized().y)
		var tilt=clampf(abs(delta.y)/maxf(.01,delta.length())*1.6,.0,1.)
		var offset=[0.,-.368,.324,-.39][i]*smoothstep(.54,.98,extent)*(1.-.65*tilt)
		if roof>=0:offset*=.45
		member.side=lerpf(member.side,offset,1.-exp(-dt*12.8))
		var dx=member.side
		for n in 6:
			var y=ground(flat(goal)+Vector2(dx,0.))
			if absf(y-goal.y)<.13 and absf(ground(flat(goal)+Vector2(dx*.5,.0))-goal.y)<.11:
				goal.x+=dx;goal.y=y;break
			dx*=.51
		var dist=goal.distance_to(member.pos)
		member.pos=goal
		if dist>.001:member.dir=face_at(flat(delta),second[2])
		var overlap=1.
		for k in i:
			var gap=(screen(goal)-screen(travellers[k].pos)).length()
			overlap=minf(overlap,smoothstep(4.,29.,gap))
		member.opacity=lerpf(member.opacity,lerpf(.24,1.,overlap),1.-exp(-dt*19.))
		animate_gait(member,minf(dist,distance*1.43),rush,i)

func animate_gait(u,dist,rush,i):
	var walk=dist>.0005
	if not walk:
		u.walk=false;u.run=false;return
	if u.run!=rush or not u.walk:u.step=[.01,.285,.64,.19][i]
	u.run=rush;u.walk=walk
	var planting=floori(u.step*2.)
	u.step+=dist/(1.816 if rush else 1.454)
	if i==0 and floori(u.step*2.)!=planting:
		hero_step+=1
		if ambient:ambient.step(room,roof,rush,hero_step)
		if room!=2 and roof<0 and snow:mark_snow(u.pos,u.dir,hero_step)

func mark_snow(at,face,foot):
	var normal=LOOK[face].orthogonal()
	var where=flat(at)+normal*(.098 if foot%2==1 else -.098)
	var y=ground(where)
	if absf(y-at.y)>.06 or absf(ground(where+Vector2(.0,.17))-y)>.033:return
	var m
	if footmarks.size()>=22:
		m=footmarks.pop_front()
	else:
		var f=MeshInstance3D.new();f.mesh=PlaneMesh.new()
		f.mesh.size=Vector2(.127,.245);f.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		f.material_override=ShaderMaterial.new();f.material_override.shader=SHADOW
		f.material_override.render_priority=-71
		scene.add_child(f);m=[f,clock]
	m[1]=clock
	m[0].position=Vector3(where.x,y+.027,where.y)
	m[0].rotation.y=LOOK[face].angle_to(Vector2.DOWN)+(.13 if foot%2 else -.13)
	m[0].visible=true;footmarks.append(m)

func melt_snow():
	for m in footmarks:
		var age=clock-m[1]
		m[0].visible=snow and age<5.6
		if m[0].visible:m[0].material_override.set_shader_parameter("fade",.47*(1.-smoothstep(1.,5.6,age)))

func advance(vec:Vector2,slide:bool):
	# Short increments keep the player's feet on each tread at low frame rates.
	if vec.length_squared()<.0000000001:return false
	var n=maxi(1,ceili(vec.length()/.051))
	var piece=vec/n
	var entered=false
	for j in n:
		var old=flat(hero)
		var test=old+piece
		if nav.can_step(hero,test):
			hero=at_xy(test);entered=true
		elif slide:
			var p_x=old+Vector2(piece.x,.0)
			var p_z=old+Vector2(.0,piece.y)
			if absf(piece.x)>.0001 and nav.can_step(hero,p_x):
				hero=at_xy(p_x);entered=true
			elif absf(piece.y)>.0001 and nav.can_step(hero,p_z):
				hero=at_xy(p_z);entered=true
			else:break
		else:break
	return entered

func cancel_walk():
	click_path.clear();click_after="";deferred_target=Vector3.INF;awaiting=""
	route_end=Vector3.INF;auto_dash=false;pointer_hold=false

func go_to(destination,action="",dash=false):
	if destination==Vector3.INF:return false
	cancel_walk()
	if builders.has(room):
		awaiting=action;deferred_target=destination;auto_dash=dash;return true
	var row=prompt_by_id(action)
	var reach=row[4] if not row.is_empty() else 0.
	var route=nav.path(hero,destination,reach)
	if route.is_empty() and (reach<=0. or hero.distance_to(destination)>reach):return false
	if not row.is_empty():
		# Leave a conversational gap in front of a person or a doorway.
		var gap=.903 if row[3]=="talk" else (.20 if row[3]=="enter" else .681)
		gap=minf(gap,reach*.81)
		var prev=hero
		var shortened=[]
		for p in route:
			if p.distance_to(destination)<gap:
				var low=prev;var high=p
				for n in 10:
					var test=low.lerp(high,.5)
					if test.distance_to(destination)>gap:low=test
					else:high=test
				if high.distance_to(prev)>.018:shortened.append(high)
				break
			shortened.append(p);prev=p
		route=shortened
	click_path=route;click_after=action
	route_end=route[-1] if not route.is_empty() else hero
	auto_dash=dash
	return true

func prompt_by_id(id):
	for row in options:
		if row[0]==id:return row
	return []

func eligible(row):
	var id=row[0]
	if id.begins_with("baker"):return int(id.substr(5))==roof
	if id.begins_with("cabin"):return roof<0
	if roof>=0:return false
	return true

func update_near():
	var best=INF
	closest=[]
	for row in options:
		if not eligible(row):continue
		var d=hero.distance_to(row[1])
		if d>row[4]:continue
		var gap=flat(row[1])-flat(hero)
		var value=d-LOOK[direction].dot(gap.normalized())*.131
		if row[0]=="enter_church" and absf(hero.x)<.68:value-=.316
		if value<best:
			closest=row;best=value

func halt():
	cancel_walk()
	velocity=Vector2.ZERO
	formation(0.,false,0.)

func stride_tick(dt,manual,rush):
	var old=hero;var done=""
	if manual.length_squared()>.001:
		cancel_walk()
		direction=face_at(manual,direction)
		var speed=DASH if rush else PACE
		velocity=manual.limit_length()*speed
		advance(velocity*dt,true)
	elif not click_path.is_empty() or click_after!="":
		rush=rush or auto_dash
		var left=dt*(DASH if rush else PACE)
		while left>.0005 and not click_path.is_empty():
			var diff=flat(click_path[0])-flat(hero)
			if diff.length()<.004:click_path.pop_front();continue
			var m=diff.limit_length(left)
			direction=face_at(diff,direction)
			if not advance(m,false):
				cancel_walk();break
			left-=m.length()
			if flat(hero).distance_to(flat(click_path[0]))<.004:click_path.pop_front()
		if click_path.is_empty():
			done=click_after;cancel_walk()
	else:velocity=Vector2.ZERO
	if hero.distance_squared_to(old)>.0000001:direction=face_at(flat(hero-old),direction)
	formation(flat(hero).distance_to(flat(old)),rush,dt)
	find_roof()
	if roof!=old_roof:
		if ambient:ambient.cue("door",.78)
		arrival=2.918 if roof>=0 else 0.
		old_roof=roof
	update_near()
	if done!="":
		var item=prompt_by_id(done)
		if not item.is_empty() and eligible(item) and hero.distance_to(item[1])<=item[4]+.02:return item
	if auto_gate and grace<=0. and (moving or manual.length_squared()>.01) and done=="":
		if room==1 and hero.z>15.62 and direction==0:return prompt_by_id("to_lane")
		if room==0 and hero.x>15.94 and direction==2:return prompt_by_id("to_trail")
		if room==3 and hero.x< -26.82 and direction==1:return prompt_by_id("from_trail")
		if room==0 and hero.z< -9.017 and direction==3:return prompt_by_id("to_hill")
		if room==2 and hero.z>16.374 and direction==0:return prompt_by_id("outside")
		if room==1 and hero.z< -11.06 and absf(hero.x)<.73 and direction==3:return prompt_by_id("enter_church")
	return []

func rotate_leader(i):
	lead=posmod(i,4)
	for k in 4:travellers[k].member=posmod(lead+k,4)
	if ambient:ambient.cue("page",.69)

func actor_pick(pos):
	var best=[]
	var score=INF
	for row in options:
		if not eligible(row):continue
		var v=screen(row[1])
		var size=absf(v.y-screen(row[1]+lens_up*1.0).y)
		var h=.61
		if row[3]=="enter" or row[3]=="gate":h=1.09
		if row[0]=="blue_flame":v=screen(Vector3(.0,2.59,-16.338));h=0.
		if row[0]=="votive":v=screen(row[1]+Vector3(.0,1.23,-.807));h=0.
		var delta=(v-pos-Vector2.DOWN*size*h)*Vector2(1.,.68)
		var radius=clampf(size*.54,29.,74.)
		if row[3]=="enter" or row[3]=="gate":radius*=1.37
		if row[3]=="talk" and (v-pos-Vector2.DOWN*size*1.29).length()<20.:return row
		if delta.length()<radius and delta.length()<score:
			score=delta.length();best=row
	return best
