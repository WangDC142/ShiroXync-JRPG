extends MultiMeshInstance3D
## A headless renderer does not serialize the per-instance GPU buffer.
## Build the rows on scene entry, including in the neighbouring peninsula.
func _enter_tree():
	var levels=get_meta("params").levels
	var batch=MultiMesh.new()
	batch.transform_format=MultiMesh.TRANSFORM_3D
	batch.use_custom_data=true
	batch.mesh=multimesh.mesh
	var count=0
	for tier in levels:count+=int(tier[2])*8
	assert(count==1000)
	batch.instance_count=count
	var k=0
	for level in levels.size():
		var tier=levels[level]
		var n=int(tier[2])
		for side in 8:
			var rot=Basis(Vector3.UP,side*PI*.25)
			for row in 2:
				var r=tier[1]-(.066+.5*row)
				var per=(n+1-row)>>1
				for j in per:
					var u=(j+.5)/per
					var pos=rot*Vector3((u-.5)*.762*r,tier[0]-.135,.92388*r)
					var seed=fposmod(.61803398875*k+.173,1.)
					var len_y=.79+seed*.41+(.49 if row else 0.)
					var tr=rot*Basis(Vector3.UP,(seed-.5)*1.49)*Basis.from_scale(Vector3(.84,len_y,.84))
					batch.set_instance_transform(k,Transform3D(tr,pos))
					batch.set_instance_custom_data(k,Color(seed,float(level)*.25,float(side+u)/8.,fposmod(k*.39173,1.)))
					k+=1
	multimesh=batch
