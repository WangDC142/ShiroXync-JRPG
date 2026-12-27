extends RefCounted
## Times are seconds on the same action clock as the combat resolver.
## Positional animation only. Wings, open jaws, swipes and recoil are
## individually drawn cels registered by chest, hind feet and shoulder.
const Flight=["_soar","_flap","_land","_raise","_claw","_flinch"]
const HOME=Vector2(401.,577.)
const TOUCHDOWN=2.05
const ROAR=2.64
const MOLT=.56
const FORM=["dragon","dragon2","dragon3"]

static func cel(phase,pose):
	return FORM[clampi(phase-1,0,2)]+pose.trim_prefix("dragon")

static func load_forms(textures):
	for phase in [2,3]:
		for suffix in ["","_step","_wind","_alt","_stride","_hurt"]+Flight:
			var key=FORM[phase-1]+suffix
			textures[key]=load(preload("res://程序/系统/资源路径.gd").enemy(key))

static func motion(pose,shift,air,slow=false):
	return ["dragon"+pose,shift*(.18 if slow else 1.),air*(.17 if slow else 1.)]

static func wing(t):
	# The bottom of the downstroke hangs below the body. Lower only the
	# pivot of this cel so the neck continues along its original trajectory.
	var index=posmod(floori(t*8.25),5)
	return [["_soar","_stride","_flap","_flap","_stride"][index],[0.,7.,-98.,-98.,7.][index]]

static func arrival(t,slow):
	var landing=smoothstep(1.46,TOUCHDOWN,t)
	var at=Vector2.ZERO
	var air=.0
	var cel=""
	var fade=smoothstep(.39,1.15,t)
	if t<1.86:
		var step=wing(t-.34)
		cel=step[0]
		var distance=smoothstep(.32,2.07,t)
		at.x=lerpf(-568.,26.,distance)
		air=(211.+sin(t*6.)*13.)*(1.-landing)+step[1]
	elif t<2.21:
		cel="_land"
		air=211.*(1.-landing)
		at.x=26.-16.*smoothstep(1.86,2.21,t)
	elif t<2.43:
		cel="_step";at.x=10.*(1.-smoothstep(2.21,2.43,t))
	elif t<2.63:cel=""
	elif t<3.44:cel="_wind"
	elif t<3.74:cel="_flinch"
	var m=motion(cel,at,air,slow)
	m.append(fade)
	return m

static func strike(e,home,dest,slow):
	var mode=e.dragon_move
	var t=e.time
	var last=e.track[-1].at
	var recovery=smoothstep(last+.18,e.duration-.08,t)
	var release=1.-recovery
	var cel=""
	var shift=Vector2.ZERO
	var air=.0
	match mode:
		"talon":
			var dash=smoothstep(.43,1.07,t)
			var first=smoothstep(.93,1.126,t)*(1.-smoothstep(1.24,1.53,t))
			var second=smoothstep(1.65,1.885,t)*(1.-smoothstep(2.02,2.32,t)) if e.track.size()>1 else .0
			var ret=smoothstep(last+.21,e.duration-.11,t)
			var hit=first+second
			var lateral=(dest.x-home.x-308.)*dash*(1.-ret)
			shift.x=lateral+hit*65.-30.*smoothstep(.04,.35,t)*(1.-dash)
			shift.y=(dest.y-home.y+77.)*dash*(1.-ret)
			air=71.*sin(dash*PI)+55.*sin(ret*PI)
			if t<.17:cel="_step"
			elif t<.55:cel="_raise"
			elif t<.92:cel="_stride"
			elif t<1.055:cel="_raise"
			elif t<1.345:cel="_claw"
			elif t<1.51:cel="_land"
			elif t<1.80:cel="_raise"
			elif t<2.12:cel="_claw"
			if ret>.05:cel="_land" if ret<.36 else ("_step" if ret<.83 else "")
		"breath":
			if t<.21:cel="_step"
			elif t<.86:cel="_wind"
			elif t<1.016:cel="_land"
			elif t<2.54:cel="_alt"
			elif t<2.82:cel="_land"
			elif t<2.99:cel="_step"
			shift.x=(-26.*smoothstep(.03,.45,t)+76.*smoothstep(.83,1.22,t))*release
			if cel=="_alt":shift.x-=8.*sin((t-1.)*9.)
		"prism":
			var spread=smoothstep(.16,.91,t)*release
			shift.x=32.*spread
			air=133.*spread
			if t<.18:cel="_step"
			elif t<.42:cel="_land"
			elif t<.84:cel="_soar"
			elif t<2.39:
				var flap=wing(t-.84)
				cel=flap[0];air=133.+flap[1]+sin(t*10.)*9.
			elif t<2.81:cel="_land";air=133.*(1.-smoothstep(2.39,2.77,t))
			elif t<3.:cel="_step"
		"thunder":
			if t<.25:cel="_step"
			elif t<.49:cel="_flinch"
			elif t<1.71:cel="_wind"
			elif t<1.9:cel="_raise"
			elif t<2.27:cel="_land"
			elif t<2.72:cel="_step"
			shift.x=38.*smoothstep(1.64,1.91,t)*release
		"quake":
			var lift=smoothstep(.27,.86,t)*(1.-smoothstep(.91,1.33,t))
			var stamp=smoothstep(1.51,1.89,t)*(1.-smoothstep(1.9,2.12,t))
			air=139.*lift+61.*stamp
			shift.x=70.*smoothstep(.39,1.39,t)*release
			if t<.28:cel="_step"
			elif t<.49:cel="_soar"
			elif t<.84:cel="_stride"
			elif t<1.12:cel="_raise"
			elif t<1.53:cel="_land"
			elif t<1.96:cel="_raise"
			elif t<2.45:cel="_land"
			elif t<2.81:cel="_step"
		"midnight":
			if t<.27:cel="_step"
			elif t<.53:cel="_raise"
			elif t<1.26:
				var up=wing(t-.53)
				cel=up[0];air=maxf(0.,(141.+up[1])*smoothstep(.36,.89,t))
			elif t<3.15:
				var pulse=sin(PI*clampf((t-1.73)/.38,.0,1.))+sin(PI*clampf((t-2.26)/.37,.0,1.))
				cel="_wind";air=81.+sin(t*5.)*8.-pulse*17.
				shift.x+=pulse*13.
			elif t<3.33:cel="_stride";air=79.*(1.-smoothstep(3.15,3.33,t))
			elif t<3.84:cel="_land"
			elif t<4.21:cel="_step"
			shift.x+=45.*smoothstep(.32,1.39,t)*release
	return motion(cel,shift,air,slow)
