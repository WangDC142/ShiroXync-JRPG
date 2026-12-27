extends "res://程序/世界/footpaths.gd"
## Heights at a crossing are selected by the last accepted step, never by screen position.
var segments=[]
func _init(plan):
	super(plan)
	var routes=JSON.parse_string(FileAccess.get_file_as_string("res://地图/望雁古道/探索场景/古道/routes.json"))
	for i in routes.size():
		var route=routes[i]
		for j in range(route.p.size()-1):
			var a=route.p[j]
			var b=route.p[j+1]
			var start=Vector2(a[0],a[2])*1.2+Vector2(38.4,38.4)
			var delta=Vector2(b[0]-a[0],b[2]-a[2])*1.2
			segments.append([start,delta,delta.length_squared(),a[1],b[1],1.2*(route.w-.29),i])

func closest_safe(at:Vector2):
	# Saves on the retired pier can be beyond the normal recovery radius.
	if at.x>35.15 and at.x<38.8 and at.y>25.25 and at.y<30.55 and sample(at)==VOID:
		return super.closest_safe(Vector2(35.1,29.34))
	return super.closest_safe(at)

func sample(p:Vector2,visible=false,record=false):
	var best=INF
	var result=VOID
	var route=-1
	for seg in segments:
		# Stop the rounded end of the upstream path at the bank.
		if seg[6]==4 and p.y<30.55 and p.x>35.16+.36*smoothstep(28.55,29.05,p.y):continue
		var off=p-seg[0]
		var t=clampf(off.dot(seg[1])/seg[2],0.,1.)
		var dist=(off-seg[1]*t).length()
		if dist>seg[5]+.001:continue
		var height=lerpf(seg[3],seg[4],t)
		if seg[6]==10:
			var fraction=clampf(((p.x-38.4)/1.2+5.25)/11.15,0.,1.)
			height-=1.12*fraction*(1.-fraction)
		var cost=dist+(.0 if absf(height-Journey.passage_y)<.26 else 4.)
		if cost<best:
			best=cost
			result=height
			route=seg[6]
	if record:last_kind="wood" if route in [9,10] else "earth"
	return result

func walk(start:Vector2,step:Vector2,assist:bool=false):
	var pos=start
	var count=maxi(1,ceili(step.length()/.075))
	for i in count:
		pos=super.walk(pos,step/count,assist)
		Journey.passage_y=sample(pos)
	return pos
