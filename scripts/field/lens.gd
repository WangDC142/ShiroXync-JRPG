extends RefCounted
## Rectilinear world. The same unit of east-west travel is one cm at every
## depth. Heights are independent of the projection. North-south distances
## are specified on a 31 degree survey grid, with no perspective compensation.
const F=2400.
const ANGLE=.541052068118
const S=.51503807491
const C=.85716730070
const BACK=Vector3(0,S,C)
const UP=Vector3(0,C,-S)
const PX=.01
var mid=Vector2.ZERO
var eye=Vector3.ZERO
var pan=Vector2.ZERO
var scale=1.
var atlas
func _init(data):
	atlas=data
	mid=atlas.bounds*.5
	pan=mid
	eye=ray(mid,0.)+BACK*F
func ray(q,h):
	return Vector3(q.x,h,(q.y-mid.y+h*C)/S)
func foot(q):
	return ray(q,atlas.terrain_height(q))
func facade(y,base,level=0.):
	return (base-y)/C+level
func depth(q):
	return (eye-q).dot(BACK)/F
func axis(q):
	return Vector2(q.x,q.z*S-q.y*C+mid.y)
func camera_to(camera,look,width):
	scale=1600./width
	pan=look
	eye=ray(look,0.)+BACK*F
	camera.position=eye*PX
	camera.fov=rad_to_deg(2.*atan(width/(2.*F)))
func screen(q):
	return (q-pan)/maxf(.05,depth(foot(q)))*scale+Vector2(800,450)
func pick(q):
	var offset=(q-Vector2(800,450))/scale
	var line=offset/maxf(100.,F*S+offset.y*C)
	var guess=pan+line*F*S
	for j in 14:
		var solved=pan+line*(F*S-atlas.terrain_height(guess))
		if solved.distance_squared_to(guess)<.000001:return solved
		guess=solved
	return guess
func keep_visible(look,width,focus,body_height):
	var pos=look
	var h=atlas.terrain_height(focus)
	var near=width*.182
	var far=width*.256-body_height*1.05
	pos.y=clampf(pos.y,focus.y-near*(F*S-h)/(F*S+near*C),focus.y+far*(F*S-h)/(F*S-far*C))
	var side=width*.418*(1.-((focus.y-pos.y)*C+h)/(F*S))
	pos.x=clampf(pos.x,focus.x-side,focus.x+side)
	return pos
