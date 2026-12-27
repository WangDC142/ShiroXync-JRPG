extends SceneTree
## godot --headless --path . --script res://制作源/forge/town_palette.gd -- --qa --bake-town-palette
const Trial=preload("res://程序/世界/town_palette.gd")
const SCALE=Vector3(0.78,1.0,0.64)
var points: Array[Vector3]=[]
var weights: Array[float]=[]

func cluster(ids):
	var sum=Vector3.ZERO
	var sq=Vector3.ZERO
	var mass=0.0
	for i in ids:
		var p=points[i]
		var w=weights[i]
		sum+=p*w
		sq+=p*p*w
		mass+=w
	var avg=sum/mass
	var variance=sq-sum*avg
	var axis=variance.max_axis_index()
	return [ids,avg,axis,variance[axis] if ids.size()>1 else -1.0]

func nearest(p:Vector3,centers:Array[Vector3])->int:
	var best=INF
	var pick=0
	for j in centers.size():
		var dist=p.distance_squared_to(centers[j])
		if dist<best:
			best=dist
			pick=j
	return pick

func bake(tex):
	var img=tex.get_image().duplicate()
	if img.is_compressed():img.decompress()
	img.clear_mipmaps()
	img.convert(Image.FORMAT_RGBA8)
	var data=img.get_data()
	var index={}
	points.clear()
	weights.clear()
	for i in range(0,data.size(),4):
		var key=data.decode_u32(i)&0xffffff
		if not index.has(key):
			index[key]=points.size()
			points.append(Vector3(data[i],data[i+1],data[i+2])*SCALE)
			weights.append(0.0)
		weights[index[key]]+=maxf(float(data[i+3])/255.0,0.001)
	# Split the group with the largest weighted variance, then refine without dithering.
	var groups=[cluster(range(points.size()))]
	while groups.size()<mini(32,points.size()):
		var at=0
		for k in groups.size():
			if groups[k][3]>groups[at][3]:at=k
		var g=groups[at]
		var low=[]
		var high=[]
		for id in g[0]:
			if points[id][g[2]]<g[1][g[2]]:low.append(id)
			else:high.append(id)
		if low.is_empty() or high.is_empty():break
		groups[at]=cluster(low)
		groups.append(cluster(high))
	var centers:Array[Vector3]=[]
	for g in groups:centers.append(g[1])
	var mapped=[]
	mapped.resize(points.size())
	for step in 5:
		var bins=[]
		for i in centers.size():bins.append([])
		for i in points.size():
			var pick=nearest(points[i],centers)
			bins[pick].append(i)
			mapped[i]=pick
		for k in centers.size():
			if not bins[k].is_empty():centers[k]=cluster(bins[k])[1]
	var actual={}
	for i in range(0,data.size(),4):
		var id=index[data.decode_u32(i)&0xffffff]
		var rgb=Vector3i((centers[mapped[id]]/SCALE).round())
		actual[rgb]=true
		data[i]=rgb.x
		data[i+1]=rgb.y
		data[i+2]=rgb.z
	var out=Image.create_from_data(img.get_width(),img.get_height(),false,Image.FORMAT_RGBA8,data)
	if tex.get_image().has_mipmaps():out.generate_mipmaps()
	var result=ImageTexture.create_from_image(out)
	var err=ResourceSaver.save(result,Trial.target(tex),ResourceSaver.FLAG_COMPRESS)
	if err!=OK:push_error(Trial.target(tex));quit(1);return
	print(tex.resource_path.get_file()," ",img.get_size()," ",index.size()," -> ",actual.size()," mip=",out.has_mipmaps())

func _initialize():call_deferred("run")
func run():
	var j=root.get_node("Journey")
	if not j.no_disk or "--bake-town-palette" not in OS.get_cmdline_user_args():quit(2);return
	j.area="town";j.quiet=true;j.fresh=false;j.foot=Vector2(-2.19,4.61)
	var app=load("res://voyage.tscn").instantiate()
	root.add_child(app)
	app.set_process(false)
	var unique={}
	for branch in [app.scenery,app.town]:
		for node in branch.find_children("*","MeshInstance3D",true,false):
			if not node.mesh:continue
			for i in node.mesh.get_surface_count():
				for tex in Trial.sources(node.get_active_material(i)).values():unique[tex.resource_path]=tex
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(Trial.OUTPUT))
	for tex in unique.values():bake(tex)
	print("BAKED ",unique.size())
	app.music.stop_all()
	app.queue_free()
	for frame in 12:await process_frame
	quit()
