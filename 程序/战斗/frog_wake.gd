extends Node2D
# The same birth times drive two passes: water silhouettes and surface reflections.
var reflections=false
var beads=[]
var head={}
const EDGE=Color("0b425c")
const BODY=Color("139bb9")
const LIGHT=Color("57d9d7")
const WHITE=Color("f7fff1")

func sample(particles,flight):
	beads=particles
	head=flight
	visible=not beads.is_empty() or (reflections and not head.is_empty())
	queue_redraw()

static func emit(path,age,slow):
	var result=[]
	if path.is_empty() or age>=.145:return result
	var clock=age+.20
	var delta=path.b-path.a
	for i in 32:
		if slow and i%2:continue
		var born=.015+i*.0057
		var elapsed=clock-born
		var life=.092+.048*fposmod(i*.618,1.)
		if elapsed<0. or elapsed>=life:continue
		var f=born/.20
		var u=elapsed/life
		var tangent=delta+Vector2(0.,4.*path.lift*(2.*f-1.))
		var axis=tangent.normalized()
		var side=axis.orthogonal()
		var seed=i*2.39996
		var lane=sin(seed)*(.52+.48*absf(cos(i*1.71)))
		var start=path.a+delta*f-Vector2(0.,4.*path.lift*f*(1.-f))
		var drift=tangent*elapsed*1.62
		var p=start-axis*minf(48.,delta.length()*f*.68)+drift
		p+=side*lane*(19.+u*42.)*(.65 if slow else 1.)
		p.y+=u*u*19.
		var r=(4.2+5.8*fposmod(.382*i+.43,1.))*(1.-.66*u)
		var opacity=smoothstep(0.,.10,u)*(1.-smoothstep(.46,1.,u))
		if opacity>.03:
			result.append([p,(axis+side*(lane*.24+u*.18)).angle(),r,opacity,u,seed])
	return result

func _draw():
	for bead in beads:
		var r=bead[2]
		var a=bead[3]
		var u=bead[4]
		var stretch=1.65-.62*u
		draw_set_transform(bead[0],bead[1],Vector2(stretch,1.))
		if reflections:
			var shine=.65+.35*sin(bead[5]+u*6.)
			var spot=Vector2(r*(.34-.48*u),-r*.39)
			draw_circle(spot,maxf(1.2,r*.38),Color(WHITE,a*shine))
			if r>5.:
				draw_arc(Vector2.ZERO,r*.69,.44,1.62,6,Color(LIGHT,a*.93),1.9)
		else:
			draw_colored_polygon(PackedVector2Array([Vector2(-r*1.95,0.),Vector2(0.,-r),Vector2(0.,r)]),Color(EDGE,a))
			draw_circle(Vector2.ZERO,r,Color(EDGE,a))
			draw_circle(Vector2.ZERO,r*.82,Color(BODY,a))
			draw_circle(Vector2(.16,.15)*r,r*.57,Color(LIGHT,a*.52))
	draw_set_transform(Vector2.ZERO,0.,Vector2.ONE)
	if reflections and not head.is_empty():
		var t=head.t
		var radius=40.*lerpf(.53,1.,smoothstep(0.,.15,t))
		var theta=-1.81+.97*t
		var center=head.p+Vector2.from_angle(theta)*radius*.1
		draw_arc(center,radius*.71,theta-.42,theta+.27,12,Color(WHITE,.9),3.6)
		draw_circle(center+Vector2.from_angle(theta-.65)*radius*.71,2.5,WHITE)
		draw_arc(head.p,radius*.79,.43+.56*t,1.32+.56*t,12,Color(LIGHT,.85),2.8)
