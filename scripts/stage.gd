extends Node3D
## A calibrated perspective camera projects each plate over a vertical set and a
## wet horizontal platform. Feet, shadows, reflected quads and actors live in 3D.
const Heroes=preload("res://scripts/hero_motion.gd")
const SET_SHADER=preload("res://shaders/stage.gdshader")
const FIG_SHADER=preload("res://shaders/figure.gdshader")
const SHADOW_SHADER=preload("res://shaders/contact.gdshader")
const REFLECT_SHADER=preload("res://shaders/reflection.gdshader")
const S=.3420201433
const C=.9396926208
const CAM=Vector3(0,24*S,24*C)
const UP=Vector3(0,C,-S)
const F=1800.0
const DEFAULT_FOV=28.0724869
const HERO_COLOR=[Color("79ceff"),Color("6cf0ef"),Color("c0a4ff"),Color("8de9b8")]
const ARENAS=["station","ruins","abyss","base"]
const Beasts=preload("res://scripts/beast_motion.gd")
const HEIGHTS=Beasts.HEIGHTS

const Wyrm=preload("res://scripts/dragon_motion.gd")
var duel=false
var previous_form=1
var dragon_form=1
var cinema=""
var cinema_time=.0
var plate_name=""
var wild_model=null
var wild_lens=null
var wild_material=null
var wild_veil=[]
var wild_streams=[]
var wild_rotors=[]
var wild_snow=null
var snow_enabled=true
var wild_depth=.839
const SPOTS=[Vector2(1045,526),Vector2(1236,473),Vector2(1239,638),Vector2(1428,564),Vector2(319,565),Vector2(603,453),Vector2(657,657)]
const HOME=[Vector2(920,712),Vector2(1097,748),Vector2(1245,680),Vector2(1380,745)]
var cam:Camera3D
var room:Array=[]
var actors:Array=[]
var poses:Array=[]
var mats:Array=[]
var locs:Array=[]
var heights:Array=[]
var textures={}
var area=-5
var clock=0.0
var move_amount=1.0
var still_idle=false
var haze=1.0
var shake=0.0
var travel=0.0
var pts: Array=[]
var look=Vector2.ZERO
var zoom=1.0
var dark=1.0
var blink=0.0
# Points are the feet, in the same virtual plane the camera is calibrated to.
const FRONT=Vector2(924,526)
const REAR=[Vector2(1327,417),Vector2(1440,530),Vector2(1325,659)]
const WAITING=[Vector2(1190,407),Vector2(1398,461),Vector2(1190,581),Vector2(1401,638)]
var lead=-2
var from_slots=[]
var to_slots=[]
var slots=[]
var result_clock=.0
var formation_time=0.
var formation_len=.30
var inspecting=false
var inspection_zoom=1.
var inspection_pan=Vector2.ZERO
# The archive runs the same shader, dimensions and motion as combat, with one
# live card isolated. Its pose never touches the current combat snapshot.
var archive_actor=-1
var archive_pose=0

func _arrange(who,dt,slow):
	var next=who if who>=0 and who<4 else -1
	if lead!=next or slots.is_empty():
		var initial=slots.is_empty()
		lead=next
		formation_time=0.
		from_slots=slots.duplicate()
		to_slots=[]
		var rear=0
		for j in 4:
			if lead==-1:to_slots.append(WAITING[j])
			elif j==lead:to_slots.append(FRONT)
			else:
				to_slots.append(REAR[rear])
				rear+=1
		if initial:
			slots=to_slots.duplicate()
			from_slots=slots.duplicate()
			formation_time=1.
	formation_time=minf(1.,formation_time+dt/(.09 if slow else formation_len))
	var amt=smoothstep(0.,1.,formation_time)
	for j in 4:
		var a=from_slots[j]
		var b=to_slots[j]
		slots[j]=a.lerp(b,amt)
		# Incoming and outgoing actors use different arcs when exchanging places.
		if not slow and a.distance_to(b)>150 and amt<1.:
			slots[j].y+=sin(amt*PI)*(-37. if j==lead else 22.)


func _ground(v:Vector2)->Vector3:
	var off=(v-Vector2(800,450))/F
	var ray=Vector3(off.x,-C*off.y-S,-C+off.y*S)
	return CAM+ray*(CAM.y/-ray.y)

func _depth(p):
	return 24.0-p.z*C-p.y*S

func _mesh(model:Mesh,shader:Shader,priority=0):
	var n=MeshInstance3D.new()
	n.mesh=model
	n.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var mat=ShaderMaterial.new()
	mat.shader=shader
	mat.render_priority=priority
	n.material_override=mat
	add_child(n)
	return n

func _ready():
	cam=Camera3D.new()
	add_child(cam)
	cam.position=CAM
	cam.rotation.x=-deg_to_rad(20.0)
	cam.fov=DEFAULT_FOV
	cam.near=.1
	cam.far=120
	cam.current=true
	var wall=QuadMesh.new()
	wall.size=Vector2(72,36)
	var floor_mesh=PlaneMesh.new()
	floor_mesh.size=Vector2(72,36)
	room=[_mesh(wall,SET_SHADER),_mesh(floor_mesh,SET_SHADER)]
	room[1].material_override.set_shader_parameter("floor_layer",true)
	for i in 7:
		var body=_mesh(QuadMesh.new(),FIG_SHADER,3)
		var shade=_mesh(PlaneMesh.new(),SHADOW_SHADER,1)
		var mir=_mesh(PlaneMesh.new(),REFLECT_SHADER,0)
		body.rotation.x=-deg_to_rad(20.0)
		actors.append([body,shade,mir])
		poses.append("")
		heights.append(120.0)
		locs.append(Vector2.ZERO)
		pts.append(Vector2.ZERO)
	for i in 8:
		for pose in 6:
			var key="p%d_%d"%[i,pose]
			textures[key]=load("res://art/encore/"+key+".png")
		for k in ["h","a","d","g","w","r"]:
			var code=k+str(i)
			textures[code]=load("res://art/party/"+code+".png")
	for sheet in ["twin","heavy","sidearm","volley","staff","dagger","medic"]:
		for n in (6 if sheet=="medic" else 12):
			var label="%s_%02d"%[sheet,n]
			textures[label]=load("res://art/armory/"+label+".png")
	for key in HEIGHTS:
		Beasts.load_cels(textures,key)

	Wyrm.load_forms(textures)
	set_room(-1)

func set_room(index,variant=""):
	var next_plate=ARENAS[index] if variant.is_empty() else variant
	if area==index and next_plate==plate_name:return
	plate_name=next_plate
	area=index
	slots.clear()
	lead=-2
	for n in room:n.visible=variant!="snowtrail"
	if wild_model:
		wild_model.visible=variant=="snowtrail"
		wild_snow.visible=variant=="snowtrail"
	if variant=="snowtrail":
		if not wild_model:prepare_wild()
		zoom=1.;look=Vector2.ZERO;shake=.0;dark=1.
		return
	var tex=load("res://art/env/"+plate_name+".png")
	var line={"yard":416.,"plant":443.,"canal":436.,"ice":425.}.get(plate_name,[434.,462.,420.,567.][index])
	var seam=_ground(Vector2(800,line)).z
	room[0].position=Vector3(0,17.995,seam)
	room[1].position=Vector3(0,0,seam+17.985)
	for n in room:
		n.material_override.set_shader_parameter("area",index if variant.is_empty() else {"yard":4,"canal":3,"plant":6,"ice":7}.get(variant,index))
		n.material_override.set_shader_parameter("plate",tex)
	zoom=1.0
	look=Vector2.ZERO
	shake=0.0
	dark=1.0

func _pose(i,code):
	if poses[i]==code:return
	poses[i]=code
	for j in [0,2]:
		actors[i][j].material_override.set_shader_parameter("sprite_tex",textures[code])

func height_at(i):
	return heights[i]

func at(i,part=0.0):
	return locs[i]-Vector2(0,heights[i]*part)

# Release points are registered per hand-painted pose. Record the point
# at the launch marker so a moving wrist cannot tow an airborne projectile.
const SOCKETS=[
	[Vector2(.16,.59),Vector2(.04,.05),Vector2(.213,.16),Vector2(.17,.54),Vector2(.038,.531),Vector2(.17,.83)],
	[Vector2(.071,.71),Vector2(.047,.506),Vector2(.105,.668),Vector2(.048,.214),Vector2(.045,.449),Vector2(.064,.699)],
	[Vector2(.148,.829),Vector2(.103,.166),Vector2(.139,.377),Vector2(.10,.478),Vector2(.16,.512),Vector2(.288,.089)],
	[Vector2(.08,.476),Vector2(.176,.57),Vector2(.296,.119),Vector2(.402,.653),Vector2(.052,.451),Vector2(.099,.885)]]
const HANDS={
	"twin":[Vector2(.052,.77),Vector2(.044,.31),Vector2(.055,.13),Vector2(.079,.11),Vector2(.049,.46),Vector2(.046,.59)],
	"heavy":[Vector2(.038,.937),Vector2(.97,.26),Vector2(.949,.123),Vector2(.032,.937),Vector2(.026,.545),Vector2(.13,.941)],
	"sidearm":[Vector2(.10,.71),Vector2(.061,.65),Vector2(.047,.448),Vector2(.064,.194),Vector2(.07,.71),Vector2(.08,.537)],
	"volley":[Vector2(.067,.79),Vector2(.028,.561),Vector2(.042,.546),Vector2(.055,.15),Vector2(.04,.54),Vector2(.052,.746)],
	"staff":[Vector2(.113,.381),Vector2(.864,.506),Vector2(.136,.133),Vector2(.09,.642),Vector2(.102,.823),Vector2(.107,.106)],
	"dagger":[Vector2(.057,.809),Vector2(.929,.733),Vector2(.039,.574),Vector2(.095,.216),Vector2(.079,.863),Vector2(.122,.902)]}
func emitter(i):
	var sprite=poses[i]
	var tex=textures[sprite]
	var q=Vector2(.12,.51)
	if sprite.get_slice("_",0) in HANDS:q=HANDS[sprite.get_slice("_",0)][int(sprite.right(2))%6]
	elif sprite.begins_with("p"):q=SOCKETS[i][int(sprite.right(1))]
	elif sprite.begins_with("r"):q=Vector2(.097,.844)
	elif sprite.begins_with("a") and i==2:q=Vector2(.098,.123)
	elif sprite.begins_with("w"):q=Vector2(.892,.273)
	return at(i)+(q-Vector2(.5,1.))*tex.get_size()*height_at(i)/tex.get_height()

func anchor(i):
	if area<0:return HOME[i]
	if i<4 and slots.size()==4:return slots[i]
	var p=SPOTS[i]
	if area==1 and i==5:p.y+=9.
	if area==2 and i==4:p=Wyrm.HOME if duel else Vector2(289,553)
	if area==2 and i==5:p=Vector2(652,455)
	if i==5 and plate_name=="canal":p.y=468.
	return p

func _place(i,p,h,tex,lit,accent,flash,opacity,ko,crack,cast,air):
	var nodes=actors[i]
	var body=nodes[0]
	var shadow=nodes[1]
	var refl=nodes[2]
	if opacity<.005:
		for n in nodes:n.visible=false
		return
	for n in nodes:n.visible=true
	_pose(i,tex)
	var pos=_ground(p)
	var px=_depth(pos)/F
	var size=textures[tex].get_size()
	var float_height=h*px
	var width=float_height*size.x/size.y
	var jump=air
	body.mesh.size=Vector2(width,float_height)
	body.material_override.set_shader_parameter("beast",i>=4)
	body.position=pos+UP*(float_height*.5+jump*px)
	body.rotation.z=0.
	body.material_override.render_priority=clampi(5+floori(p.y/20.)+int(i<4 and lead==i)*38,4,113)
	var mat=body.material_override
	mat.set_shader_parameter("tint",accent)
	mat.set_shader_parameter("light",lit)
	mat.set_shader_parameter("hit",flash)
	mat.set_shader_parameter("fade",opacity)
	mat.set_shader_parameter("ko",float(ko))
	mat.set_shader_parameter("crack",float(crack))
	mat.set_shader_parameter("cast",cast)
	var radius=([141.,132.,146.,135.][i]*1.07 if i<4 else width/px*1.02)
	shadow.mesh.size=Vector2(radius*px,radius*.78*px)
	shadow.position=pos+Vector3.UP*.018
	var sm=shadow.material_override
	sm.set_shader_parameter("tint",accent)
	sm.set_shader_parameter("active",0. if inspecting else lit)
	sm.set_shader_parameter("strength",opacity*(.68 if jump>10 else 1.0))
	sm.set_shader_parameter("clock_s",clock*1.6+i*.1)
	var reach=float_height*(1.36 if area!=2 else .98)
	refl.position=pos+Vector3(0,.009,reach*.5)
	refl.mesh.size=Vector2(width,reach)
	refl.visible=not ko and plate_name!="snowtrail"
	var rm=refl.material_override
	rm.set_shader_parameter("opacity",opacity*(.46 if area<0 else .33))
	rm.set_shader_parameter("clock_s",clock)
	locs[i]=cam.unproject_position(pos+UP*(jump*px))
	pts[i]=cam.unproject_position(pos)
	heights[i]=(cam.unproject_position(pos)-cam.unproject_position(pos+UP*float_height)).length()

func frame(dt,units,who,targets,ev,progress,focus,slow=false):
	clock+=dt
	shake=maxf(0.,shake-dt*4.0)
	blink=maxf(0.,blink-4.1*dt)
	var home=area<0
	duel=focus=="fight" and units.size()>4 and units[4].get("duel",false) and archive_actor<0
	var cue=cinema if duel else ""
	var tc=cinema_time
	var action=not ev.is_empty()
	dragon_form=1
	if duel or (archive_actor==4 and units[4].kind=="dragon"):
		dragon_form=units[4].phase
		# An ally can cross a threshold mid-combo. Keep the same skin until
		# the first bell blow in the transition, even during a shield break.
		if action and ev.has("phase_shift"):dragon_form=ev.before[4].phase
		elif cue=="shift" and tc<Wyrm.MOLT:dragon_form=previous_form
	var gesture=Heroes.pose(ev) if action and ev.actor<4 else {}
	var center=Vector2.ZERO
	var zoom_to=1.0
	var dim=1.0 if home else .99
	if not home and focus=="fight":_arrange(who,dt,slow)
	if focus=="dialogue":dim=.66
	if focus in ["squad","archive"]:dim=.5
	if focus=="result":result_clock+=dt;dim=.83
	else:result_clock=.0
	if focus=="title":dim=.97
	if action:
		var punch=sin(clampf(progress,0.,1.)*PI)
		var aim=anchor(ev.actor)
		if ev.hits.size()>0:aim=aim.lerp(anchor(ev.hits[0].id),.47)
		center=(aim-Vector2(800,450))*.105*punch
		zoom_to+=punch*(.105 if ev.burst else .054)
		dim-=punch*(.4 if ev.burst else .11)
		if ev.burst:
			var final=ev.track[-1]
			var gather=smoothstep(.0,.34,ev.time)*(1.-smoothstep(final.at-.58,final.at-.105,ev.time))
			var drop=smoothstep(final.at-.21,final.at+.012,ev.time)*(1.-smoothstep(final.at+.12,ev.duration,ev.time))
			zoom_to=1.+.114*gather+.092*drop
			center.x+=([47.,78.,-122.,155.][ev.actor]*gather-81.*drop)*(.52 if slow else 1.)
			center.y-=(41.+ev.actor*8.)*gather
			dim=clampf(dim-.257*gather-.13*drop,.27,1.)
			if slow:dim=lerpf(.97,dim,.54)
		if ev.element=="破防":zoom_to=1.
		# Short emphasis is locked to actual shield failure, including middle hits.
		if ev.break_time>=0.:
			var shock=1.-smoothstep(.082,.42,ev.time-ev.break_time)
			zoom_to+=.069*shock
			dim-=.23*shock
			if not slow:center.x-=33.*shock
		if ev.has("dragon_move"):
			dim-=punch*(.28 if ev.dragon_move in ["midnight","thunder"] else .09)
	if cue=="entry":
		var emphasis=smoothstep(.35,2.36,tc)*(1.-smoothstep(3.57,4.45,tc))
		dim=.48+.52*smoothstep(1.8,4.46,tc)
		zoom_to=1.+.083*emphasis
		center=Vector2(-247.,-63.)*emphasis
	elif cue in ["shift","defeat"]:
		var scale=sin(clampf(tc/(1.64 if cue=="shift" else 2.14),.0,1.)*PI)
		zoom_to=1.+.045*scale
		dim-=.29*scale
		center=Vector2(-138.,-38.)*scale
	zoom=lerpf(zoom,zoom_to,1.-exp(-dt*12.))
	look=look.lerp(center,1.-exp(-dt*11.))
	dark=lerpf(dark,dim,1.-exp(-dt*9.))
	var drift=Vector2(3.2*sin(clock*.23),1.9*cos(clock*.41)) if home and not still_idle else Vector2.ZERO
	if not action and absf(zoom-1.)<.0005:zoom=1.
	if not action and look.length_squared()<.001:look=Vector2.ZERO
	var jitter=Vector2(sin(clock*172.),cos(clock*195.))*shake*8.*move_amount
	var delta_cam=(drift*move_amount+look*move_amount+jitter)/75.
	var lens=DEFAULT_FOV/(1.014+(zoom-1.)*move_amount)
	if focus=="fight" and not inspecting and units.size()>=5:
		# Constrain the camera, never the individual sprites. At a strong break
		# the near shoulder and a recoiling wing sit at different depths.
		var leftmost=95. if duel else (47. if units[4].kind=="dragon" else 109.)
		var friendly_turn=who>=0 and who<4
		var rightmost=1502. if friendly_turn else 1487.
		var left_plane=24./_depth(_ground(anchor(4)))
		var right_plane=24./_depth(_ground(REAR[1] if friendly_turn else WAITING[3]))
		var extent=((rightmost-800.)*left_plane+(800.-leftmost)*right_plane)/(left_plane+right_plane)
		var fov_base=tan(deg_to_rad(DEFAULT_FOV)*.5)
		var half_span=maxf(extent,780.*tan(deg_to_rad(lens)*.5)/fov_base)
		lens=rad_to_deg(2.*atan(fov_base*half_span/780.))
		var min_pan=(rightmost-800.-half_span)/right_plane
		var max_pan=(leftmost-800.+half_span)/left_plane
		delta_cam.x=clampf(delta_cam.x,min_pan/75.,max_pan/75.)
	if inspecting:
		# Move the framing window on the original projection. Translating this
		# camera in world space would push the nearest floor beyond the plate.
		cam.position=CAM
		var scale=cam.near/F
		cam.set_frustum(900.*scale/(1.014*inspection_zoom),inspection_pan*Vector2(1.,-1.)*scale,cam.near,cam.far)
	else:
		cam.position=CAM+Vector3.RIGHT*delta_cam.x-UP*delta_cam.y
		if cam.projection!=Camera3D.PROJECTION_PERSPECTIVE:cam.set_perspective(lens,cam.near,cam.far)
		else:cam.fov=lens
	if plate_name=="snowtrail":update_wild()
	for n in room:
		var mat=n.material_override
		mat.set_shader_parameter("exposure",dark)
		mat.set_shader_parameter("clock_s",clock)
		mat.set_shader_parameter("pulse",blink*move_amount)
		mat.set_shader_parameter("blur_strength",haze)
	for i in 7:
		if (archive_actor>=0 and i!=archive_actor) or (home and i>=4) or (not home and i>=units.size()):
			for ob in actors[i]:ob.visible=false
			continue
		var hero=i<4
		var u={} if home else units[i]
		var ally_burst=hero and not home and u.burst>0
		var air=0.
		var flash=0.
		var fade=1.
		var cast=0.
		var is_ko=not home and u.hp<=0
		var br=not home and u.broken
		var act=action and ev.actor==i
		var turn=i==who and not action and focus=="fight" and not inspecting
		var marked=i in targets and not action and focus=="fight"
		var lit=1.0 if turn or marked else (.38 if ally_burst else 0.)
		var accent=HERO_COLOR[i] if hero else Color("ffc377")
		if turn:accent=Color("96ded6") if hero else Color("e3a879")
		if marked:accent=Color("fcdc8b") if not hero else Color("9df6c6")
		var p=anchor(i)
		var h=([149.,139.,148.,137.][i] if home else [141.,132.,146.,135.][i]) if hero else float(HEIGHTS[u.kind])
		if duel and i==4:h=411.
		if not hero and i==5 and area==2 and u.kind=="gargoyle":h=176.
		if not hero and i>=5 and u.kind in ["wolf","tortoise","mantis"]:h*=.941
		var ph=i*1.39+clock*(2.55 if hero else 2.14)
		if not hero and u.kind in Beasts.FLOATERS:
			air=(23. if u.kind=="jelly" else 7.)+(0. if still_idle else 6.0*sin(ph))
			if not still_idle:p.x+=cos(ph*.61)*4.
		elif not is_ko and not still_idle:
			air=round(maxf(0.,sin(ph))*1.6)
		if not home and hero and u.guard:air=0.
		# The halo can pulse on the floor. Keep the actual idle artwork invariant.
		if not home and hero and u.burst>0:cast=.2
		if not hero and u.enraged:accent=Color("ff725c");lit=.61
		if br:lit=.29;accent=Color("eab083")
		if not home and not hero and is_ko:fade=0.
		if act:
			if ev.burst or ev.before[i].burst>0:ally_burst=true
			if hero:
				var dest=anchor(ev.hits[0].id)
				var offset=Heroes.travel(ev,gesture,p,dest,ev.before,slow)
				p+=Vector2(offset.x,offset.y)
				air=offset.z
				cast=maxf(cast,gesture.pulse*.42)
				lit=maxf(lit,.45+gesture.pulse*.55)
				if i==1 and ally_burst:accent=Color("ff70ae")
		if action and ev.last_hit.has(i):
			var entry=ev.last_hit[i]
			var hit=entry[1]
			var age=ev.time-entry[0]
			if hit.damage!=0:
				var hold=.110 if hit.broken else .025
				var power=1.-smoothstep(hold,hold+.172,age)
				flash=power*(.206 if hit.damage<0 else (.94 if hit.broken else .79))
				if hit.damage>0:
					p.x+=power*(14. if hero else (-26. if hit.broken else -15.))*move_amount
					if not hero and not is_ko and hit.broken:air=0.
				if not hero and is_ko:fade=1.-smoothstep(.073,.392,age)
		var sprite=""
		if hero:
			var idx=i+(4 if ally_burst else 0)
			var stance="h"
			if act:stance=gesture.stance
			elif not home and (u.guard or (act and ev.element=="防御")):
				stance="g"
			if not home and action and flash>.13 and ev.actor>=4:
				stance="g" if ally_burst or u.guard or units[0].cover else "d"
			var sheet=ev.get("sheet","") if act else ""
			if archive_actor==i:
				var k=archive_pose-Heroes.GALLERY.size()
				if k<0:stance=Heroes.GALLERY[archive_pose]
				else:
					sheet=Heroes.COLLECTION[i][floori(k/6.)]
					stance=k%6
			if stance is String and stance=="h" and not home and archive_actor<0 and not act and focus=="fight":
				sheet=preload("res://scripts/arsenal.gd").CELLS[i][u.style]
				if sheet!="":stance=0
			sprite=Heroes.pose_name(i,stance,ally_burst,sheet)
			if stance is int:h*=textures[sprite].get_height()/60.
			elif stance=="g":h*=.92
			elif stance=="w":h*=[.88,.86,.92,.86,1.,.87,1.,.85][idx]
			elif stance=="r":h*=[.86,.90,.91,.91,.93,.9,.94,.90][idx]
			elif stance=="a":h*=[.94,.94,.99,.93,.94,.94,.98,.93][idx]
			if is_ko:
				sprite="d"+str(i+4)
				h*=.77
		else:
			var kind=u.kind
			sprite=kind
			if archive_actor==i:
				sprite=kind+Beasts.poses_for(kind)[archive_pose]
			elif cue=="entry" and i==4:
				var landing=Wyrm.arrival(tc,slow)
				sprite=landing[0];p+=landing[1];air=landing[2];fade=landing[3]
				cast=.37*smoothstep(2.56,2.76,tc)*(1.-smoothstep(3.13,3.57,tc))
			elif cue=="defeat" and i==4:
				sprite=kind+"_hurt" if br else kind+"_flinch"
				fade=1.-smoothstep(.28,1.42,tc)
				flash=.78*smoothstep(.0,.51,tc)
				air=.0
			elif br:
				sprite=kind+("_wind" if kind=="wolf" else "_hurt")
				air=0.
			elif cue=="shift" and i==4:
				if tc>.24 and tc<1.12:sprite=kind+"_wind"
				cast=sin(tc*PI/1.64)*.63
			elif act and ev.element!="破防":
				var dest=anchor(ev.hits[0].id) if not ev.hits.is_empty() else p
				var track=Beasts.strike(kind,ev,p,dest,slow)
				sprite=track[0]
				p+=track[1]
				air+=track[2]
			elif action and ev.last_hit.has(i) and ev.last_hit[i][1].damage>0:
				var since=ev.time-ev.last_hit[i][0]
				if kind=="dragon":
					# Keep the planted hind feet. _hurt is a collapsed, broken
					# dragon, never a generic damage or knockout animation.
					if since<.184 or is_ko:sprite="dragon_flinch"
					flash*=.51
					p.x-=8.*(1.-smoothstep(.042,.213,since))*move_amount
					if is_ko and duel:fade=1.
				elif since<.162 or is_ko:sprite=kind+"_hurt"
				elif since<.258:sprite=kind+"_step"
			elif turn and not slow and not still_idle:
				sprite=kind+"_step"
			if br and kind=="dragon" and action and ev.last_hit.has(i):
				# A broken body stays down when hit instead of hopping up.
				flash*=.47
				if is_ko and duel:fade=1.
			if archive_actor!=i and not br and not act and not is_ko and not still_idle and not slow and sprite==kind:
				if kind in Beasts.FLOATERS:
					sprite=Beasts.patrol(kind,clock+i*.43,0.,false,false,false)
				elif kind=="mantis" and fposmod(clock+i,5.7)>.0 and fposmod(clock+i,5.7)<.67:sprite=kind+"_step"
			if kind=="dragon" and i==4:
				if duel and sprite=="dragon_flinch":p.x-=5.
				sprite=Wyrm.cel(dragon_form,sprite)
				# The newer wing tips extend higher. Leave room above the horns
				# at the apex without changing the foot pivot or texel size.
				if duel and air>0.:
					var max_air=p.y-30.-h*Beasts.ratio(textures,kind,sprite)
					air=minf(air,maxf(0.,max_air))
			var initial_h=h
			h*=Beasts.ratio(textures,kind,sprite)
			if kind in Beasts.FLOATERS and not br:air+=(initial_h-h)*.55
			# Set the weight of the crushing paw onto the snow, not above it.
			if act and kind=="bear" and sprite=="bear_alt":air=0.
			if duel and i==4 and action and is_ko:fade=1.

		if is_ko:air=0.
		if archive_actor==i:
			p.x=800.+p.x-anchor(i).x
			p.y=450.+h*.5+(23. if u.kind=="jelly" else (7. if u.kind=="gargoyle" else 0.))
		if focus=="result":
			if hero:
				var resting=[Vector2(912.,561.),Vector2(1082.,505.),Vector2(1230.,591.),Vector2(1388.,536.)][i]
				p=p.lerp(resting,smoothstep(.0,.41,result_clock) if not slow else 1.)
				if not is_ko and not slow:air+=sin(PI*clampf((result_clock-.31-.082*i)/.35,.0,1.))*18.
			else:fade=0.
		if focus=="dialogue":fade=0.
		if focus in ["archive","squad"]:fade=0.
		_place(i,p,h,sprite,lit,accent,flash,fade,is_ko and hero,br,cast,air)
		if act and hero:
			for beat in ev.track:
				if beat.sent and not beat.has("origin"):beat.origin=emitter(i)
		if i==4:
			var mantle=0.
			if cue=="shift":
				mantle=smoothstep(.055,Wyrm.MOLT,tc)*(1.-smoothstep(Wyrm.MOLT,1.13,tc))
				if slow:mantle*=.56
				if u.phase==3:mantle=-mantle
			actors[4][0].material_override.set_shader_parameter("mantle",mantle)
		if not hero and act:actors[i][0].material_override.render_priority=80

func prepare_wild():
	var path="res://sets/frost_ring.scn"
	if ResourceLoader.exists(path) and "--live" not in OS.get_cmdline_user_args():wild_model=load(path).instantiate()
	else:wild_model=preload("res://game/temple.gd").new().build(4)
	add_child(wild_model)
	for prop in wild_model.get_children():
		if prop.has_meta("wheel"):wild_rotors.append(prop)
		if prop.has_meta("current"):wild_streams.append(prop.material_override)
		if prop is MeshInstance3D:
			var m=prop.material_override
			if m and m.shader==preload("res://shader/veil.gdshader"):wild_veil.append(m)
			elif m and m.shader==preload("res://shader/snowstone.gdshader"):wild_material=m
	var glass=MeshInstance3D.new();glass.mesh=QuadMesh.new()
	glass.mesh.size=Vector2(2.,2.);glass.extra_cull_margin=16384.
	glass.ignore_occlusion_culling=true;glass.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	wild_lens=ShaderMaterial.new();wild_lens.shader=preload("res://shader/focus.gdshader")
	wild_lens.render_priority=-126;glass.material_override=wild_lens
	wild_model.add_child(glass)
	glass.position=CAM* .854
	var snow_layer=CanvasLayer.new();snow_layer.layer=0;add_child(snow_layer)
	wild_snow=ColorRect.new()
	wild_snow.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	wild_snow.mouse_filter=Control.MOUSE_FILTER_IGNORE
	wild_snow.material=ShaderMaterial.new()
	wild_snow.material.shader=preload("res://shader/weather.gdshader")
	snow_layer.add_child(wild_snow)
	cam.make_current()

func update_wild():
	var focal_length=22.36
	wild_material.set_shader_parameter("hero",Vector3(1.76,.61,1.32))
	wild_material.set_shader_parameter("clock",clock)
	wild_lens.set_shader_parameter("clock",clock)
	wild_lens.set_shader_parameter("focal",focal_length)
	wild_lens.set_shader_parameter("lens",wild_depth*.619)
	wild_lens.set_shader_parameter("mount",Vector2(.5,.518))
	wild_lens.set_shader_parameter("exposure",dark)
	wild_lens.set_shader_parameter("impact",blink*move_amount)
	for m in wild_veil:
		m.set_shader_parameter("clock",clock)
		m.set_shader_parameter("focal",focal_length)
		m.set_shader_parameter("lens",wild_depth*.64)
	for rotor in wild_rotors:rotor.rotation.z=-clock*.227
	for m in wild_streams:m.set_shader_parameter("clock",clock)
	wild_snow.material.set_shader_parameter("intensity",.582 if snow_enabled else .0)
	wild_snow.material.set_shader_parameter("tick",clock)
	wild_snow.material.set_shader_parameter("offset",Vector2(clock*.027,0.))
