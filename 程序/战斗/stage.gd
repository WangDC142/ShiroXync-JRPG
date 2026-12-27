extends Node3D
const Heroes=preload("res://程序/战斗/hero_motion.gd")
const FIG_SHADER=preload("res://特效/战斗特效/figure.gdshader")
const SHADOW_SHADER=preload("res://特效/战斗特效/contact.gdshader")
const S=.3420201433
const C=.9396926208
const CAM=Vector3(0,24*S,24*C)
const UP=Vector3(0,C,-S)
const F=1800.0
const DEFAULT_FOV=28.0724869
const HERO_COLOR=[Color("79ceff"),Color("6cf0ef"),Color("c0a4ff"),Color("8de9b8")]
const Beasts=preload("res://程序/战斗/beast_motion.gd")
const HEIGHTS=Beasts.HEIGHTS
var water=preload("res://程序/战斗/frog_water.gd").new()
var field_motion=preload("res://程序/战斗/field_motion.gd").new()

const Bear=preload("res://程序/战斗/white_bear.gd")
const QuarrySet=preload("res://程序/战斗/quarry_props.gd")
var quarry=false
var ice_set=null
var bear_phase=1
const Wyrm=preload("res://程序/战斗/dragon_motion.gd")
var duel=false
var previous_form=1
var dragon_form=1
var cinema=""
var cinema_time=.0
var wild_model=null
var valley=null
var valley_time=0.
var snow_enabled=false
var wild_depth=.839
const SPOTS=[Vector2(1045,526),Vector2(1236,473),Vector2(1239,638),Vector2(1428,564),Vector2(319,565),Vector2(603,453),Vector2(657,657)]
var cam:Camera3D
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
# Leave a full cursor's clearance beyond the widest ready pose. The
# command column and its pointer targets keep their existing coordinates.
const FRONT=Vector2(882,526)
const REAR=[Vector2(1327,417),Vector2(1440,530),Vector2(1325,659)]
const WAITING=[Vector2(1190,407),Vector2(1398,461),Vector2(1190,581),Vector2(1401,638)]
var team=[0,1,2,3]
var enemy_count=1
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

func _arrange(who,dt,slow):
	var next=who if who>=0 and who<4 else -1
	if lead!=next or slots.is_empty():
		var initial=slots.is_empty()
		lead=next
		formation_time=0.
		from_slots=slots.duplicate()
		to_slots=[]
		var rear=team.duplicate()
		rear.erase(lead)
		for j in 4:
			var slot=Vector2(-800.,-800.)
			if j in team:
				var n=team.find(j)
				if lead==-1:
					match team.size():
						1:slot=Vector2(1157,542)
						2:slot=[Vector2(1157,461),Vector2(1322,603)][n]
						3:slot=[Vector2(1186,426),Vector2(1382,523),Vector2(1176,628)][n]
						_:slot=WAITING[j]
				elif j==lead:slot=FRONT
				elif rear.size()==1:slot=Vector2(1356,537)
				elif rear.size()==2:slot=[Vector2(1347,448),Vector2(1380,614)][rear.find(j)]
				else:slot=REAR[rear.find(j)]
			to_slots.append(slot)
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
	water.setup(self)
	cam=Camera3D.new()
	add_child(cam)
	cam.position=CAM
	cam.rotation.x=-deg_to_rad(20.0)
	cam.fov=DEFAULT_FOV
	cam.near=.1
	cam.far=120
	cam.current=true
	for i in 7:
		var body=_mesh(QuadMesh.new(),FIG_SHADER,3)
		var shade=_mesh(PlaneMesh.new(),SHADOW_SHADER,1)
		body.rotation.x=-deg_to_rad(20.0)
		actors.append([body,shade])
		poses.append("")
		heights.append(120.0)
		locs.append(Vector2.ZERO)
		pts.append(Vector2.ZERO)
	# 普通和同步形态共用动作编号。律的其余攻击帧由武器图集提供。
	for i in 8:
		var actor=i%4
		for pose in ([0,3,5] if actor==0 else range(6)):
			var key="p%d_%d"%[i,pose]
			textures[key]=load(preload("res://程序/系统/资源路径.gd").hero(i)+"战斗/"+key+".png")
		for k in ["h","a","d","g","w","r"]:
			if k=="r" and actor<2:continue
			var code=k+str(i)
			textures[code]=load(preload("res://程序/系统/资源路径.gd").hero(i)+"战斗/"+code+".png")
	for sheet in ["twin","heavy","sidearm","volley","staff","dagger","medic"]:
		for n in (6 if sheet=="medic" else 12):
			var label="%s_%02d"%[sheet,n]
			textures[label]=load(preload("res://程序/系统/资源路径.gd").hero(preload("res://程序/系统/资源路径.gd").WEAPONS[sheet])+"武器/"+label+".png")
	for key in HEIGHTS:
		if field_motion.CLIPS.has(key):field_motion.load_kind(textures,key)
		else:Beasts.load_cels(textures,key)

	Wyrm.load_forms(textures)

func preview():
	water.clear()
	# The selector and the battle share the same stage, shaders and textures.
	# Returning to selection also clears cinematic residue and any KO poses.
	quarry=false
	duel=false
	cinema=""
	cinema_time=0.
	if ice_set:ice_set.hide()
	for pair in actors:
		for node in pair:node.hide()
	set_room(0)
	cam.set_perspective(DEFAULT_FOV,.1,120.)
	cam.position=CAM
	blink=.0
	dark=.82
	update_wild()

func set_room(index):
	area=index
	slots.clear()
	lead=-2
	if not wild_model:prepare_wild()
	zoom=1.;look=Vector2.ZERO;shake=.0;dark=1.

# 6.4 mixes full-resolution standing drawings with 60-texel attack cels.
# The padded variants share the standing scale, horizontal pivot and feet.
const CORE={"twin_00":"heavy_00","twin_06":"heavy_06","sidearm_00":"volley_00","sidearm_06":"volley_06",
	"staff_00":"h2","staff_06":"h6","dagger_00":"h3","dagger_06":"h7"}
# Upper and lower left contours, the brim transition and the bottom of
# the cheek, in source texels. All four profiles are above the moving arm.
const PROFILE={
	"heavy_00":Vector4(12,12,0,27),"heavy_06":Vector4(12,12,0,27),
	"volley_00":Vector4(3,3,0,26),"volley_06":Vector4(3,3,0,26),
	"h2":Vector4(12,54,94,127),"h6":Vector4(58,76,30,108),
	"h3":Vector4(5,5,0,122),"h7":Vector4(5,5,0,114)}
func hero_scale(code):
	var base=CORE.get(code,code)
	if base.length()==2 and base.begins_with("h"):return 1.
	return textures[base].get_height()/60.

func _pose(i,code):
	if poses[i]==code:return
	poses[i]=code
	var width_ratio=1.
	if CORE.has(code):
		var ref_tex=textures[CORE[code]]
		var size=ref_tex.get_size()
		width_ratio=size.x/textures[code].get_width()
		var cut=PROFILE[CORE[code]]/Vector4(size.x,size.x,size.y,size.y)
		actors[i][0].material_override.set_shader_parameter("pose_source",ref_tex)
		actors[i][0].material_override.set_shader_parameter("portrait_bounds",cut)
	actors[i][0].material_override.set_shader_parameter("core_fraction",width_ratio)
	actors[i][0].material_override.set_shader_parameter("sprite_tex",textures[code])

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
	"twin":[Vector2(.089,.207),Vector2(.044,.31),Vector2(.055,.13),Vector2(.079,.11),Vector2(.049,.46),Vector2(.046,.59)],
	"heavy":[Vector2(.089,.937),Vector2(.97,.26),Vector2(.949,.123),Vector2(.032,.937),Vector2(.026,.545),Vector2(.13,.941)],
	"sidearm":[Vector2(.082,.59),Vector2(.061,.65),Vector2(.047,.448),Vector2(.064,.194),Vector2(.07,.71),Vector2(.08,.537)],
	"volley":[Vector2(.126,.795),Vector2(.028,.561),Vector2(.042,.546),Vector2(.055,.15),Vector2(.04,.54),Vector2(.052,.746)],
	"staff":[Vector2(.167,.426),Vector2(.864,.506),Vector2(.136,.133),Vector2(.09,.642),Vector2(.102,.823),Vector2(.107,.106)],
	"dagger":[Vector2(.073,.426),Vector2(.929,.733),Vector2(.039,.574),Vector2(.095,.216),Vector2(.079,.863),Vector2(.122,.902)]}
func emitter(i):
	var sprite=poses[i]
	var tex=textures[sprite]
	var q=Vector2(.12,.51)
	if sprite=="staff_06":q=Vector2(.152,.337)
	elif sprite.get_slice("_",0) in HANDS:q=HANDS[sprite.get_slice("_",0)][int(sprite.right(2))%6]
	elif sprite.begins_with("p"):q=SOCKETS[i][int(sprite.right(1))]
	elif sprite.begins_with("h") and i==2:q=Vector2(.18,.22) if sprite=="h6" else Vector2(.12,.48)
	elif sprite.begins_with("h") and i==3:q=Vector2(.223,.487)
	elif sprite.begins_with("r"):q=Vector2(.097,.844)
	elif sprite.begins_with("a") and i==2:q=Vector2(.098,.123)
	elif sprite.begins_with("w"):q=Vector2(.892,.273)
	return at(i)+(q-Vector2(.5,1.))*tex.get_size()*height_at(i)/tex.get_height()

func anchor(i):
	if quarry and i==4:return Bear.HOME
	if i<4 and slots.size()==4:return slots[i]
	var p=SPOTS[i]
	if area!=2:
		if enemy_count==1 and i==4:return Vector2(422,560)
		if enemy_count==2 and i in [4,5]:return [Vector2(293,491),Vector2(612,635)][i-4]
		if enemy_count==3 and i>=4:return [Vector2(264,557),Vector2(543,393),Vector2(621,685)][i-4]
	if area==1 and i==5:p.y+=9.
	if area==2 and i==4:p=Wyrm.HOME if duel else Vector2(289,553)
	if area==2 and i==5:p=Vector2(652,455)
	return p

func _place(i,p,h,tex,lit,accent,flash,opacity,ko,crack,cast,air):
	var nodes=actors[i]
	var body=nodes[0]
	var shadow=nodes[1]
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
	locs[i]=cam.unproject_position(pos+UP*(jump*px))
	pts[i]=cam.unproject_position(pos)
	heights[i]=(cam.unproject_position(pos)-cam.unproject_position(pos+UP*float_height)).length()

func frame(dt,units,who,targets,ev,progress,focus,slow=false):
	clock+=dt
	shake=maxf(0.,shake-dt*4.0)
	blink=maxf(0.,blink-4.1*dt)
	duel=focus=="fight" and units.size()>4 and units[4].get("duel",false)
	quarry=focus=="fight" and units.size()>4 and units[4].get("quarry",false)
	var event=cinema if quarry else ""
	var cue=cinema if duel else ""
	var tc=cinema_time
	var action=not ev.is_empty()
	dragon_form=1
	if quarry:
		if not ice_set:
			ice_set=QuarrySet.new()
			add_child(ice_set)
			ice_set.build(self)
		ice_set.show()
		bear_phase=units[4].phase
		if action:bear_phase=ev.before[4].phase
		elif event=="bear_grass":bear_phase=previous_form
		elif event=="bear_ice" and tc<.62:bear_phase=1
		elif event=="bear_core" and tc<.75:bear_phase=previous_form
		ice_set.animate(clock,ev.before[4] if action else units[4],event,tc)
	elif ice_set:ice_set.hide()
	if duel:
		dragon_form=units[4].phase
		# An ally can cross a threshold mid-combo. Keep the same skin until
		# the first bell blow in the transition, even during a shield break.
		if action and ev.has("phase_shift"):dragon_form=ev.before[4].phase
		elif cue=="shift" and tc<Wyrm.MOLT:dragon_form=previous_form
	var gesture=Heroes.pose(ev) if action and ev.actor<4 else {}
	var center=Vector2.ZERO
	var zoom_to=1.0
	var dim=.99
	if focus=="fight":_arrange(who,dt,slow)
	if focus=="result":result_clock+=dt;dim=.83
	else:result_clock=.0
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
	if event!="":
		var emphasis=smoothstep(.0,.54,tc)*(1.-smoothstep(Bear.CUES[event]-.62,Bear.CUES[event],tc))
		var close=.22 if event=="bear_grass" else (.18 if event=="bear_core" else .11)
		dim-=(.13 if event in ["bear_grass","bear_free"] else .32)*emphasis
		center=Vector2(-245.,36. if event=="bear_grass" else -23.)*emphasis
		zoom_to+=close*emphasis
	elif cue=="entry":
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
	if not action and absf(zoom-1.)<.0005:zoom=1.
	if not action and look.length_squared()<.001:look=Vector2.ZERO
	var jitter=Vector2(sin(clock*172.),cos(clock*195.))*shake*8.*move_amount
	var delta_cam=(look*move_amount+jitter)/75.
	var lens=DEFAULT_FOV/(1.014+(zoom-1.)*move_amount)
	if focus=="fight" and not inspecting and units.size()>=5 and event=="":
		# Constrain the camera, never the individual sprites. At a strong break
		# the near shoulder and a recoiling wing sit at different depths.
		var leftmost=95. if duel else (47. if units[4].kind=="dragon" else 109.)
		var friendly_turn=who>=0 and who<4
		# Allow for the full width of the second rear member including a
		# low staff, long hair or twin blades at peak impact zoom.
		var rightmost=1526. if friendly_turn else 1496.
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
		# camera in world space would push the nearest trees outside the frame.
		cam.position=CAM
		var scale=cam.near/F
		cam.set_frustum(900.*scale/(1.014*inspection_zoom),inspection_pan*Vector2(1.,-1.)*scale,cam.near,cam.far)
	else:
		cam.position=CAM+Vector3.RIGHT*delta_cam.x-UP*delta_cam.y
		if cam.projection!=Camera3D.PROJECTION_PERSPECTIVE:cam.set_perspective(lens,cam.near,cam.far)
		else:cam.fov=lens
	update_wild()
	for i in 7:
		if i>=units.size() or (i<4 and i not in team):
			for ob in actors[i]:ob.visible=false
			continue
		var hero=i<4
		var u=units[i]
		var ally_burst=hero and u.burst>0
		var air=0.
		var flash=0.
		var fade=1.
		var cast=0.
		var is_ko=u.hp<=0
		var br=u.broken
		var act=action and ev.actor==i
		var turn=i==who and not action and focus=="fight" and not inspecting
		var marked=i in targets and not action and focus=="fight"
		var lit=1.0 if turn or marked else (.38 if ally_burst else 0.)
		var accent=HERO_COLOR[i] if hero else Color("ffc377")
		if turn:accent=Color("96ded6") if hero else Color("e3a879")
		if marked:accent=Color("fcdc8b") if not hero else Color("9df6c6")
		var p=anchor(i)
		var h=[141.,132.,146.,135.][i] if hero else float(HEIGHTS[u.kind])
		if duel and i==4:h=411.
		if not hero and i==5 and area==2 and u.kind=="gargoyle":h=176.
		if not hero and i>=5 and u.kind in ["wolf","tortoise","mantis"]:h*=.941
		if not hero and enemy_count==3:
			var shape_size=textures[u.kind].get_size()
			h=minf(h,minf([246.,218.,193.][i-4],264.*shape_size.y/shape_size.x))
		var ph=i*1.39+clock*(2.55 if hero else 2.14)
		if not hero and br:
			air=0.
		elif not hero and u.kind in Beasts.FLOATERS:
			air=(23. if u.kind=="jelly" else 7.)+(0. if still_idle else 6.0*sin(ph))
			if not still_idle:p.x+=cos(ph*.61)*4.
		elif not is_ko and not still_idle:
			air=round(maxf(0.,sin(ph))*1.6)
		if hero and u.guard:air=0.
		# The halo can pulse on the floor. Keep the actual idle artwork invariant.
		if hero and u.burst>0:cast=.2
		if not hero and u.enraged:accent=Color("ff725c");lit=.61
		if br:lit=.29;accent=Color("eab083")
		if not hero and is_ko:fade=0.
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
					if hero or (not br and (is_ko or not field_motion.CLIPS.has(u.kind))):
						p.x+=power*(14. if hero else (-15. if is_ko else -6.))*move_amount
					if not hero and not is_ko and hit.broken:air=0.
				if not hero and is_ko:fade=1.-smoothstep(.073,.392,age)
		var sprite=""
		if hero:
			var stance="h"
			if act:stance=gesture.stance
			elif (u.guard or (act and ev.element=="防御")):
				stance="g"
			if action and flash>.13 and ev.actor>=4:
				stance="g" if ally_burst or u.guard or units[0].cover else "d"
			var sheet=ev.get("sheet","") if act else ""
			if stance is String and stance=="h" and focus=="fight":
				# A guard or item can pass through a neutral pose. Keep the
				# selected weapon visible during that bridge and the return.
				if sheet=="":sheet=preload("res://程序/战斗/arsenal.gd").CELLS[i][u.style]
				if sheet!="":stance=0
			sprite=Heroes.pose_name(i,stance,ally_burst,sheet)
			if is_ko:sprite="d"+str(i+4)
			h*=hero_scale(sprite)
		else:
			var kind=u.kind
			sprite=kind
			if field_motion.CLIPS.has(kind):
				var dest=anchor(ev.hits[0].id) if act and not ev.hits.is_empty() else p
				var pose=field_motion.motion(u,ev,p,dest,slow)
				sprite=pose[0]
				var scale_px=h/textures[kind].get_height()
				p+=pose[1]
				p.x+=pose[2].x*scale_px
				if act or br or sprite!=kind:air=pose[2].y*scale_px
				if not br and not is_ko:flash*=.6
			elif event=="bear_enter" and i==4:
				var step=smoothstep(.03,1.66,tc)
				p+=Vector2(-390.,-128.)*(1.-step)*(.37 if slow else 1.)
				h*=.83+.17*step
				fade=smoothstep(.0,.54,tc)
				air=.0
				if tc<1.41:sprite="bear_walk"+str(posmod(floori(tc*10.2),6))
				elif tc<1.66:sprite="bear_stride"
				elif tc<1.91:sprite="bear_alt"
				elif tc<2.78:sprite="bear_wind"
				elif tc<3.09:sprite="bear_step"
			elif event=="bear_free" and i==4:
				air=.0;lit=.0;br=false
				fade=1.-smoothstep(4.05,5.18,tc)
				flash=.54*smoothstep(.5,.67,tc)*(1.-smoothstep(.67,.93,tc))
				if tc<.68:sprite="bear_hurt" if u.broken else "bear_step"
				elif tc<1.21:sprite="bear_stride"
				elif tc<1.57:sprite="bear_step"
				elif tc>=2.25:
					var step=clampf((tc-2.25)/2.94,0.,1.)
					p+=Vector2(-476.,-221.)*step
					h*=1.-.58*step
					sprite="bear_walk"+str(posmod(floori(step*23.),6))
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
				# A light hit keeps the feet planted. Break and knockout have separate poses.
				if is_ko:
					sprite="dragon_flinch" if kind=="dragon" else ("bear_step" if quarry and i==4 else kind+"_hurt")
					if duel:fade=1.
				else:
					flash*=.60
					if kind not in Beasts.FLOATERS:air=0.
			elif turn and not slow and not still_idle:
				sprite=kind+"_step"
			if br and kind=="dragon" and action and ev.last_hit.has(i):
				# A broken body stays down when hit instead of hopping up.
				flash*=.47
				if is_ko and duel:fade=1.
			if not br and not act and not is_ko and not still_idle and not slow and sprite==kind:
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
			if (duel or quarry) and i==4 and action and is_ko:fade=1.

		if is_ko:air=0.
		if focus=="result":
			if hero:
				var resting=Vector2(1163.+(team.find(i)-(team.size()-1)*.5)*158.,547.+(1. if team.find(i)%2==0 else -1.)*31.)
				p=p.lerp(resting,smoothstep(.0,.41,result_clock) if not slow else 1.)
				if not is_ko and not slow:air+=sin(PI*clampf((result_clock-.31-.082*i)/.35,.0,1.))*18.
			else:fade=0.
		_place(i,p,h,sprite,lit,accent,flash,fade,is_ko and hero,br,cast,air)
		if act and hero:
			for beat in ev.track:
				if beat.sent and not beat.has("origin"):beat.origin=emitter(i)
		if i==4:
			actors[4][0].material_override.set_shader_parameter("turn_away",event=="bear_free" and tc>=2.25)
			var mantle=0.
			if cue=="shift":
				mantle=smoothstep(.055,Wyrm.MOLT,tc)*(1.-smoothstep(Wyrm.MOLT,1.13,tc))
				if slow:mantle*=.56
				if u.phase==3:mantle=-mantle
			actors[4][0].material_override.set_shader_parameter("mantle",mantle)
		if not hero and act:actors[i][0].material_override.render_priority=80
	water.frame(self,ev,slow)

func prepare_wild():
	# Stage projection and figure pivots stay in the user's authored 1600 x 900 coordinate system.
	var key="arena"
	if not Journey.pending.get("free",true) and Journey.area in ["fen","estuary","mist","col","levee","downs","root"]:
		key="fight_"+Journey.area
	var scene_path=preload("res://程序/系统/资源路径.gd").scene(key)
	wild_model=load(scene_path+".tscn").instantiate()
	add_child(wild_model)
	var plan=JSON.parse_string(FileAccess.get_file_as_string(scene_path+".json"))
	valley=preload("res://程序/世界/valley_light.gd").new()
	add_child(valley)
	valley.install(wild_model,cam,plan,Journey.dusk,true,Journey.lite)
	valley.focus_ratio=Journey.lens
	cam.make_current()

func update_wild():
	if not valley:return
	var dt=clampf(clock-valley_time,.0,.1)
	valley_time=clock
	valley.step(dt,Vector3(.0,.0,.2),23.44,dark,blink*move_amount)
