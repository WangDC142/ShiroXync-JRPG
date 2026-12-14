extends RefCounted
## Geometry compiler for snow-covered fixtures. Surfaces are anchored in
## metres. A cutout has two registered faces and returns around both outer
## silhouettes and interior holes. These surfaces enter the same depth,
## light and shadow passes as the architecture, never a screen-space decal.
const Parts=preload("res://game/fixture_parts.gd")
const ATLAS=preload("res://art/joinery.png")
var source:Image
var edges={}
var size=Vector2.ZERO
var width=0.
var height=0.
var depth=0.
var curve=0.
var lean=0.
var center=Vector3.ZERO
var basis=Basis.IDENTITY
var steps=1

func _is_painted(image:Image,p:Vector2i):
	return p.x>=0 and p.y>=0 and p.x<image.get_width() and p.y<image.get_height() and image.get_pixelv(p).a>=.5

func _outline(id,clip):
	var key=Vector3i(id,clip.position.x+clip.position.y*256,clip.size.x+clip.size.y*256)
	if edges.has(key):return edges[key]
	if not source:
		source=ATLAS.get_image()
		if source.is_compressed():source.decompress()
	var mask=source.get_region(Rect2i(Parts.origin(id)+clip.position,clip.size))
	var result=[]
	# Coalesce adjacent exposed pixel edges. The run preserves the exact
	# boundary while avoiding four walls for every internal texel.
	for norm in [Vector2i.UP,Vector2i.DOWN,Vector2i.LEFT,Vector2i.RIGHT]:
		var hor=norm.x==0
		var step=Vector2i.RIGHT if hor else Vector2i.DOWN
		var across=Vector2i.DOWN if hor else Vector2i.RIGHT
		var n=mask.get_width() if hor else mask.get_height()
		var m=mask.get_height() if hor else mask.get_width()
		var off=Vector2i(maxi(0,norm.x),maxi(0,norm.y))
		for j in m:
			var first=-1
			for i in range(n+1):
				var p=step*i+across*j
				var border=i<n and _is_painted(mask,p) and not _is_painted(mask,p+norm)
				if border and first==-1:first=i
				if not border and first!=-1:
					var a=step*first+across*j+off
					var z=p+off
					result.append([Vector2(a),Vector2(z),Vector2(norm)])
					first=-1
	edges[key]=result
	return result

func _z(u):
	if steps==1:return 0.
	var k=clampi(floori(u*steps),0,steps-1)
	var z=lerpf(sin(PI*k/steps),sin(PI*(k+1.)/steps),u*steps-k)
	return curve*z

func _point(at,edge):
	var u=at.x/size.x
	var v=1.-at.y/size.y
	return center+basis*Vector3((u-.5)*width,v*height,_z(u)+edge*depth*.5-v*lean)

func add(builder,foot,id,w,h,thickness,orient,tint,lit,bow,tilt,flip,rect):
	var clip=rect
	if not clip.has_area():clip=Rect2i(Vector2i.ZERO,Parts.SIZE[id])
	assert(Rect2i(Vector2i.ZERO,Parts.SIZE[id]).encloses(clip))
	center=foot;size=Vector2(clip.size);width=w;height=h
	basis=orient;depth=thickness;curve=bow;lean=tilt
	if flip:basis.x=-basis.x
	steps=1 if absf(bow)<.0001 else clampi(ceili(absf(bow)*27.),5,14)
	var phase=Vector2(Parts.origin(id)+clip.position)
	var k=64+id
	for i in steps:
		var a=Vector2(size.x*float(i)/steps,0.)
		var b=Vector2(size.x*float(i+1)/steps,0.)
		var c=Vector2(b.x,size.y)
		var d=Vector2(a.x,size.y)
		for side in [1,-1]:
			if thickness<=.0 and side<0:continue
			var x=_point(a,side);var y=_point(b,side);var z=_point(c,side);var v=_point(d,side)
			var n=(v-x).cross(y-x).normalized()
			if n.dot(basis.z)<0.:n=-n
			builder.quad(x,y,z,v,k,tint if side>0 else tint.darkened(.16),lit,c-a,n*side,phase+a)
	if thickness<=.0:return
	for run in _outline(id,clip):
		var a=run[0];var b=run[1];var norm=run[2]
		var n=basis*Vector3(norm.x,-norm.y,.0)
		# Keep exposed snow on the top. Recess the bottoms and the dark
		# wrought iron sides. A single sample in the original atlas gives
		# a crisp outline, even along an oblique section of railing.
		var col=tint.darkened(.213 if norm.y>=.0 else .034)
		var pieces=maxi(1,ceili(absf(b.x-a.x)/size.x*steps))
		for j in pieces:
			var start=a.lerp(b,j/float(pieces));var end=a.lerp(b,(j+1.)/pieces)
			var origin=phase+start+((end-start).normalized()-norm)*.5
			var repeat_uv=end-start-(end-start).normalized()
			var f=_point(start,1);var g=_point(end,1)
			if norm.x!=0.:
				builder.quad(f,f-basis.z*depth,g-basis.z*depth,g,k,col,.066,repeat_uv,n,origin)
			else:
				builder.quad(f,g,g-basis.z*depth,f-basis.z*depth,k,col,.066,repeat_uv,n,origin)
