extends RefCounted
## Height fields and oriented rectangles exported by the same builder as the mesh.
## Areas are deliberately ordered. Ramp, bridge, pier, then the flat terrain.
const VOID=-900.
const BODY=.242
# Extra clearance at the two cloth stalls, belfry stairs, clock towers and farm awning.
# Keys are building origins in the exported plan, rounded to centimetres.
const FRONT_CLEARANCE={
	"lake":{Vector2i(-89,-652):1.12},
	"chimes":{Vector2i(-2191,-738):1.24,Vector2i(26,-2284):.94},
	"snow":{Vector2i(2732,-11):.94,Vector2i(1384,-1622):.94},
	"gold":{Vector2i(469,-157):.94}
}
var surfaces=[]
var thresholds=[]
var cells={}
var persons=[]
var spawn=Vector2.ZERO
var bounds=Rect2()
var area=""
var north=0.
var last_kind="ground"

func _init(plan):
	area=plan.key
	spawn=Vector2(plan.spawn[0],plan.spawn[1])
	bounds=Rect2(plan.bounds[0],plan.bounds[1],plan.bounds[2]-plan.bounds[0],plan.bounds[3]-plan.bounds[1])
	surfaces=plan.floors
	for t in plan.get("thresholds",[]):
		thresholds.append([t[0],t[1],t[2],t[3],cos(t[4]),sin(t[4]),t[5]])
	for block in plan.blocks:
		var x=block[0];var z=block[1]
		# Only extend the front face of a building with a matching doorstep.
		# Measure along its local normal, using the innermost step on staircases.
		var c=cos(block[4]);var sn=sin(block[4])
		var front=INF
		for t in thresholds:
			if absf(t[4]-c)>.001 or absf(t[5]-sn)>.001:continue
			var dx=t[0]-x;var dz=t[1]-z
			var offset=dx*sn+dz*c-block[3]
			if absf(dx*c-dz*sn)<=block[2] and offset>=-.16 and offset<1.:
				front=minf(front,offset)
		var extra=0.
		if front<INF:
			var origin=Vector2i(roundi(x*100.),roundi(z*100.))
			var clearance=FRONT_CLEARANCE.get(area,{}).get(origin,.68)
			extra=maxf(clearance,front+.35)-BODY
			x+=sn*extra*.5
			z+=c*extra*.5
		var depth=block[3]+extra*.5
		var d=block[2]+depth+.41
		var b=[x,z,block[2],depth,c,sn]
		for i in range(floori((x-d)/3.),floori((x+d)/3.)+1):
			for j in range(floori((z-d)/3.),floori((z+d)/3.)+1):
				var key=Vector2i(i,j)
				if not cells.has(key):cells[key]=[]
				cells[key].append(b)

func sample(p:Vector2,visible=false,record=false):
	for f in surfaces:
		if p.x<f[0] or p.y<f[1] or p.x>f[2] or p.y>f[3]:continue
		if f[8].has("banks"):
			var rows=f[8].banks
			var i=1
			while i<rows.size()-1 and p.y>rows[i][0]:i+=1
			var a=rows[i-1]
			var b=rows[i]
			var u=(p.y-a[0])/(b[0]-a[0])
			if p.x<lerpf(a[1],b[1],u) or p.x>lerpf(a[2],b[2],u):continue
		if record:last_kind="wood" if f[7]=="stairs" and f[8].get("wood",false) else f[7]
		var t:float=clampf((p.x-f[0])/(f[2]-f[0]) if f[6]=="x" else (p.y-f[1])/(f[3]-f[1]),0.,1.)
		var h:float=lerpf(f[4],f[5],t)
		match f[7]:
			"arch":h+=sin(t*PI)*f[8].rise
			"sling":h-=4.*t*(1.-t)*f[8].sag
			"stairs":
				if visible:
					var n:float=f[8].n
					h=lerpf(f[4],f[5],clampf(floorf(t*n)/n,0.,1.))
		if visible and f[7] in ["ground","earth","pier"]:
			for b in thresholds:
				var dx=p.x-b[0]
				var dz=p.y-b[1]
				if absf(dx*b[4]-dz*b[5])<=b[2]+.035 and absf(dx*b[5]+dz*b[4])<=b[3]+.045:
					h=maxf(h,b[6])
		return h
	return VOID

func free_at(p:Vector2,h:float,with_people=true):
	if h<VOID+.5:return false
	var index=Vector2i(floori(p.x/3.),floori(p.y/3.))
	if cells.has(index):
		for b in cells[index]:
			var dx=p.x-b[0];var dz=p.y-b[1]
			var x=maxf(0.,absf(dx*b[4]-dz*b[5])-b[2])
			var z=maxf(0.,absf(dx*b[5]+dz*b[4])-b[3])
			if x*x+z*z<BODY*BODY:return false
	if with_people:
		for a in persons:
			if not a.visible or absf(a.position.y-h)>1.02:continue
			var r=.46 if not a.monster else .71
			if Vector2(a.position.x,a.position.z).distance_squared_to(p)<r*r:return false
	return true

func safe(p:Vector2,origin:float):
	var h:float=sample(p)
	return absf(h-origin)<.235 and free_at(p,h)

func walk(start:Vector2,step:Vector2):
	if step.length_squared()<.0000001:return start
	var p=start
	var count=maxi(1,ceili(step.length()/.079))
	var shift=step/float(count)
	for i in count:
		var h=sample(p)
		var q=p+shift
		if safe(q,h):p=q;continue
		var right=p+Vector2(shift.x,0.)
		var along=p+Vector2(0.,shift.y)
		var xok=absf(shift.x)>.0001 and safe(right,h)
		var zok=absf(shift.y)>.0001 and safe(along,h)
		if xok and (not zok or absf(shift.x)>absf(shift.y)):p=right
		elif zok:p=along
		else:
			# A glancing touch against a rotated corner should slide, not trap the feet.
			var passed=false
			for angle in [.42,-.42,.83,-.83,1.17,-1.17]:
				var side=p+shift.rotated(angle)*cos(angle)
				if safe(side,h):
					p=side;passed=true;break
			if not passed:break
	return p

func closest_safe(at:Vector2):
	var h=sample(at)
	if free_at(at,h):return at
	for j in range(1,23):
		for i in 16:
			var p=at+Vector2.RIGHT.rotated(i*PI/8.)*j*.132
			var y=sample(p)
			if free_at(p,y) and (h==VOID or absf(y-h)<.421):return p
	return spawn

func location(p:Vector2):
	return Vector3(p.x,sample(p,true,true)+.024,p.y)
