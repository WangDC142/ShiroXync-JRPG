extends "res://game/landmarks.gd"
## 雾松林道 / an inhabited west bank, low viaduct, raised cable walk,
## abandoned east bank and lookout. x increases east, z increases south.
func forest():
	mat.set_shader_parameter("sky_power",.924)
	distant_valley()
	stream_course()
	west_shore()
	east_shore()
	stone_bridge(8.56,.0)
	hanging_bridge(-9.26,HEIGHT)
	summit()
	forest_air()
	return_viaduct()

func distant_valley():
	floor_tile(-94.,94.,-126.,87.,-11.37,3,Color("40577a"),16.)
	box(Vector3(0,10.,-97.),Vector3(224.,97.,1.),-1,Color("627da2"),.827)
	for layer in 3:
		var z=-33.-layer*8.23
		for j in range(-9,10):
			var x=j*4.15+rng.randf_range(-.71,.79)
			var h=rng.randf_range(5.4,11.28)+layer*3.
			var p=Vector3(x,-6.,z+rng.randf_range(-1.51,1.51))
			column(p,6.15,1.248,h+7.3,6,GRANITE,Color("567697").darkened(0.1*layer))
			if j%3==0:
				var high=p+Y*(h+7.185)
				column(high,1.441,.044,2.87,6,3,Color("93b5ca"))
				if layer==0:fir(high,4.98,j%4 if j>0 else 1,.48)
		flush("FarPeaks",-1,false)
	for k in [-1,1]:
		for j in 12:
			var q=Vector3(k*(29.5+rng.randf_range(.174,2.41)),-3.71,-27.+j*4.16)
			var h=rng.randf_range(6.279,10.02)
			if k<0 and q.z>1.923:q.x-=9.8;q.y-=12.98
			crag(q,3.02,3.6,h,TAINT)
			fir(q+Y*(h-.23),rng.randf_range(4.81,8.72),j%4,.51)
		flush("DuskWall",-1,false)
	for j in 19:
		var q=Vector3(j*2.94-27.,-8.356,21.806+rng.randf_range(-2.2,2.8))
		var h=rng.randf_range(4.481,8.18)
		crag(q,2.342,2.662,h,Color("6f8198"))
		fir(q+Y*(h-.241),rng.randf_range(4.771,7.426),j%4,.461)
	flush("CloserForest",-1,false)

func stream_course():
	river_plane(Vector3(.0,CURRENT,4.16),16.88,60.42,false,5.59,.059)
	waterfall(Vector3(-.628,CURRENT,-18.43),6.119,9.092)
	for sign_side in [-1,1]:
		for j in range(10):
			var vz=-17.31+j*3.654
			var p=Vector3(sign_side*(5.97+rng.randf_range(-.133,.381)),CURRENT-.276,vz)
			var s=1.241+rng.randf()*.499
			var h=rng.randf_range(3.34,4.457) if vz< -3.6 else rng.randf_range(1.257,2.246)
			if absf(vz-8.56)<1.91 or absf(vz+9.26)<1.82:h*=.74
			crag(p,1.529,s*1.47,h,Color("93a3b8"))
			var v=p+Y*.352-X*sign_side*1.269
			shelf_ice(v,.724+rng.randf()*.639,1.246+rng.randf()*.61,.54)
			if j%3!=2:
				var q=v+Vector3(-sign_side*1.128,-.044,rng.randf_range(.51,1.787))
				shelf_ice(q,.28+rng.randf()*.56,.636,.245)
		for j in 3:
			var p=Vector3(sign_side*(2.85-.645*j),CURRENT-.47,1.41+j*5.92)
			crag(p,.659,.553,rng.randf_range(.796,1.612))
	flush("IceShelf")
	mill(Vector3(-5.392,.69,-14.129))
	for k in range(5):
		var p=Vector3(-.076+1.051*k,CURRENT-.721,-15.+k*.751)
		crag(p,.463,.968,1.41+.39*k)
	mist(Vector3(.4,-.55,-5.19),11.831,4.061,.431)
	mist(Vector3(-.89,-.806,2.98),12.18,3.446,.439)
	mist(Vector3(-.28,-1.751,11.739),13.33,3.179,.446)
	mist(Vector3(1.71,-.164,-11.612),11.28,4.85,.39)
	flush("MillRace")

func stretch(x0,x1,z0,z1,y,depth=5.4):
	floor_tile(x0,x1,z0,z1,y,3,Color("dae1e9"),2.762)
	for edge in [[x0,z1,x1,z1],[x1,z1,x1,z0],[x1,z0,x0,z0],[x0,z0,x0,z1]]:
		var a=Vector3(edge[0],y,edge[1]);var b=Vector3(edge[2],y,edge[3])
		wall(a,b,depth,GRANITE,Color("a4b3c9"),1.914)
		strut(a-Y*.043,b-Y*.043,.112,3,Color("adc1d4"),.0,.089)

func hillside(side,x0,x1):
	var left=minf(side*5.913,side*27.941);var right=maxf(side*5.913,side*27.941)
	stretch(left,right,-16.882,-5.146,HEIGHT,8.039)
	stretch(left,right,-.903,15.996,.0,6.28)
	walk(left+.459,right-.437,-.274,15.063,.022)
	walk(left+.47,right-.438,-15.97,-5.449,HEIGHT+.022)
	var ridge_a=-5.149;var ridge_b=-.698
	stairs(x0,x1,ridge_a,ridge_b,HEIGHT+.016,.021,16,.193,0,true)
	walk(x0+.194,x1-.194,-5.688,-5.148,HEIGHT+.018)
	walk(x0+.153,x1-.153,-.698,.163,.025)
	for v in [x0-.437,x1+.437]:
		torchiere(Vector3(v,HEIGHT+.037,-5.518),.734,true)
		guiding_light(Vector3(v,.012,-.523),2.146,.876)
	for piece in [[left,x0-.07],[x1+.07,right]]:
		var a=piece[0];var b=piece[1]
		var n=ceili((b-a)/1.815)
		for j in n:
			var x=lerpf(a,b,(j+.5)/n)
			var p=Vector3(x,-1.634,-3.197)
			var h=3.816+rng.randf_range(-.579,.452)
			crag(p,(b-a)/n*.722,2.581,h,Color("98a9bf"))
			var v=Vector3(x,.011,-.894-rng.randf()*.33)
			drift(v,1.291,.981,.661)
			if j%2==1:fir(p+Y*(h-.271),rng.randf_range(2.547,3.917),j%4,.127)
			if j%2==0:crag(v,rng.randf_range(.39,.896),.648,rng.randf_range(.359,.738))
			else:berry(v+Z*.576,.817,true)
		drift_line(Vector3(a+.423,HEIGHT,-5.372),Vector3(b-.48,HEIGHT,-5.372),.717,maxi(2,n))
	# Joining strips at the abutments leave unobstructed walking clearance.
	walk(minf(side*5.881,side*6.909),maxf(side*5.881,side*6.909),7.263,9.857,.025)
	walk(minf(side*5.901,side*6.901),maxf(side*5.901,side*6.901),-10.27,-8.25,HEIGHT+.024)
	for y in [.0,HEIGHT]:
		var p=Vector3(side*6.334,y,0.)
		var spans=[[-.718,6.452],[10.73,15.769]] if y==.0 else [[-16.34,-11.047],[-7.548,-5.168]]
		for row in spans:
			drift_line(p+Z*row[0],p+Z*row[1],.916,ceili((row[1]-row[0])*.935))
			for end in row:
				var q=p+Z*end
				box(q+Y*.317,Vector3(.161,.671,.147),7)
				box(q+Y*.695,Vector3(.191,.081,.182),3)
			woven_rope(p+Z*row[0]+Y*.547,p+Z*row[1]+Y*.547,.193,.038,-1,WOOD_DARK)
	flush("TieredShore")

func west_shore():
	hillside(-1,-14.529,-10.619)
	track([[-27.9,8.47],[-24.3,8.42],[-21.16,8.974],[-17.74,9.763],[-14.475,9.388],[-11.46,8.614],[-8.996,8.366],[-5.928,8.554]],.0,3.442)
	track([[-20.78,8.446],[-21.164,6.42],[-21.013,3.611]],.0,2.14,.005)
	track([[-16.026,9.334],[-14.299,7.916],[-13.328,5.341],[-12.538,2.671],[-12.562,-.726]],.0,2.959,.008)
	track([[-20.239,5.972],[-17.735,5.766],[-15.633,5.19],[-13.867,3.928]],.0,1.928,.003)
	cabin_camp(Vector3(-21.676,.028,3.041))
	winter_detail(Vector3(-24.422,.027,4.153),11,1.901,1.19,false,.219)
	winter_detail(Vector3(-15.777,.027,3.293),5,1.928,1.14,false,.173,Color("c4c8cf"))
	winter_detail(Vector3(-16.059,.02,3.726),4,1.172,.795,true,.048)
	firepit(Vector3(-18.267,.023,4.154))
	barrier(Vector3(-21.626,.0,1.224),5.072,4.14)
	# Packed snow between the lodge wall, the firs and the cooking rack.
	# The sealed recess cannot be selected from the path in front of the fire.
	block(-19.14,-17.11,-.43,3.36)
	barrier(Vector3(-18.269,.0,4.027),2.028,1.441)
	barrier(Vector3(-16.716,.0,4.318),.535,1.331)
	barrier(Vector3(-19.786,.0,4.318),.464,1.338)
	person("quarter",Vector3(-21.935,.04,3.969),2,"巡林商贩",1.087,true)
	prompt("rest",Vector3(-18.234,.025,4.888),"篝火休整","camp",1.723)
	prompt("from_trail",Vector3(-26.69,.023,8.449),"钟楼下街","gate",1.777)
	waymark(Vector3(-23.906,.017,6.651),1)
	guiding_light(Vector3(-25.766,.0,10.629),2.482,.986)
	guiding_light(Vector3(-25.725,.0,6.442),2.192,1.)
	woven_rope(Vector3(-25.725,2.064,6.442),Vector3(-24.171,2.076,3.286),.444,.028,-1,LARCH,true)
	wild_edge(Vector3(-27.129,.0,-.008),Vector3(-26.577,.0,5.986),5,4.913)
	wild_edge(Vector3(-27.37,.0,11.87),Vector3(-21.32,.0,14.741),5,4.147)
	pine_group(Vector3(-24.817,.0,2.891),.935)
	pine_group(Vector3(-15.687,.0,1.482),.843)
	pine_group(Vector3(-8.504,.0,2.098),.793)
	bare(Vector3(-7.071,.0,4.06),3.612)
	berry(Vector3(-9.673,.0,3.706),1.562,true)
	crag(Vector3(-8.464,-.233,3.758),1.387,.913,1.401)
	waymark(Vector3(-10.116,.0,6.187))
	barrier(Vector3(-8.418,.0,1.705),3.264,4.671)
	barrier(Vector3(-8.51,.0,3.606),2.741,1.764)
	barrier(Vector3(-15.986,.0,1.586),2.355,3.775)
	barrier(Vector3(-24.936,.0,1.985),2.434,5.216)
	block(-27.72,-25.981,-.358,6.373)
	block(-27.72,-25.081,10.872,15.743)
	# South trail bends behind an island of low brush toward a supply chest.
	track([[-23.199,9.265],[-21.543,11.07],[-18.461,12.84],[-15.12,13.611],[-11.568,13.15],[-8.388,11.597],[-7.931,9.62]],.0,1.679,.012)
	cache(Vector3(-8.23,.023,13.247),"cache_w")
	guiding_light(Vector3(-7.105,.01,13.86),1.718,.791,false)
	for pt in [Vector3(-15.47,.0,11.557),Vector3(-10.213,.0,11.102),Vector3(-22.072,.0,11.831)]:
		crag(pt,.76,.55,.511)
		berry(pt+X*.51,.944)
		drift(pt-X*.383,.87,.644,.295)
		barrier(pt,1.264,.911)
	drift_line(Vector3(-26.,.013,15.276),Vector3(-6.471,.0,15.552),1.329,16)
	wild_edge(Vector3(-28.719,-2.072,16.497),Vector3(-5.738,-2.172,17.68),13,4.739,.386)
	flush("LowerWood")
	track([[-12.554,-5.14],[-12.423,-7.734],[-10.614,-8.988],[-8.161,-9.271],[-5.981,-9.284]],HEIGHT,2.947)
	track([[-12.619,-7.739],[-15.163,-8.638],[-17.953,-9.68],[-20.642,-10.026],[-22.432,-11.946]],HEIGHT,2.687,.005)
	track([[-18.913,-9.731],[-18.139,-11.284],[-16.646,-12.455],[-12.249,-13.42],[-8.821,-12.096],[-8.311,-9.886]],HEIGHT,1.91,.01)
	relay(Vector3(-21.127,HEIGHT+.012,-12.676),"relay_w")
	cache(Vector3(-10.811,HEIGHT+.021,-14.853),"cache_ridge")
	pine_group(Vector3(-24.872,HEIGHT,-11.915),1.137)
	bare(Vector3(-23.321,HEIGHT,-14.539),4.702)
	wild_edge(Vector3(-27.02,HEIGHT,-16.45),Vector3(-5.894,HEIGHT,-16.261),13,5.172)
	wild_edge(Vector3(-27.009,HEIGHT,-16.62),Vector3(-27.118,HEIGHT,-5.584),6,4.91)
	barrier(Vector3(-24.792,HEIGHT,-12.737),3.271,4.269)
	block(-27.8,-26.486,-17.,-5.)
	for p in [Vector3(-17.948,HEIGHT,-13.712),Vector3(-14.745,HEIGHT,-10.668),Vector3(-22.83,HEIGHT,-7.065)]:
		crag(p,1.303,.816,1.238)
		berry(p+X*.947+Z*.679,.979,true)
		fir(p+Y*.649,2.531,2,.27)
		barrier(p,2.283,1.639)
	guiding_light(Vector3(-18.461,HEIGHT,-7.436),1.928,1.,false)
	log_stack(Vector3(-23.819,HEIGHT,-6.672),1.143)
	waymark(Vector3(-10.026,HEIGHT,-7.686))
	flush("RidgeWalk")


func east_shore():
	hillside(1,13.139,16.974)
	track([[5.997,8.566],[8.27,8.594],[11.46,9.175],[14.482,9.579],[17.277,8.54],[20.589,7.537],[23.567,7.34]],.0,3.572)
	track([[11.191,8.716],[12.351,6.43],[14.577,3.152],[15.044,-.716]],.0,3.16,.006)
	track([[18.393,8.04],[19.711,5.742],[19.488,3.633],[17.95,1.72],[15.99,.739]],.0,1.878,.011)
	track([[10.812,9.046],[10.066,11.763],[13.299,13.469],[16.412,13.624],[19.189,12.978],[22.465,11.471],[23.949,8.671]],.0,2.028,.013)
	relay(Vector3(22.313,.02,5.488),"relay_e")
	cache(Vector3(23.945,.024,12.019),"cache_e")
	guiding_light(Vector3(17.418,.0,9.897),2.37,.864)
	guiding_light(Vector3(25.126,.0,11.274),1.978,.834,false)
	waymark(Vector3(10.128,.011,6.366),1)
	pine_group(Vector3(8.399,.0,1.038),.876)
	pine_group(Vector3(21.173,.0,1.387),.923)
	pine_group(Vector3(25.715,.0,5.241),1.183)
	bare(Vector3(11.291,.0,2.254),4.27)
	bare(Vector3(18.337,.0,4.226),3.281)
	for p in [Vector3(11.273,.0,2.129),Vector3(17.579,.0,4.399),Vector3(13.382,.0,11.388),Vector3(8.291,.0,12.014),Vector3(22.129,.0,10.101)]:
		crag(p,.964,.729,.854)
		drift(p+X*.642,.617,.711,.469)
		sedge(p+Z*.503,1.31)
		berry(p+Z*.468-X*.433,.929,true)
		barrier(p,1.542,1.211)
	barrier(Vector3(8.25,.0,1.211),3.34,3.266)
	barrier(Vector3(21.44,.0,1.429),3.1,3.82)
	barrier(Vector3(25.667,.0,5.274),3.113,2.473)
	drift_line(Vector3(6.06,.0,15.467),Vector3(26.67,.0,15.183),1.22,14)
	wild_edge(Vector3(6.088,-1.728,17.31),Vector3(27.406,-1.593,16.57),14,4.17,.381)
	wild_edge(Vector3(27.433,.0,15.46),Vector3(27.212,.0,-.09),10,4.531,.257)
	block(26.632,28.241,-.78,15.636)
	var old=Vector3(17.27,.0,11.129)
	log_stack(old,1.161)
	barrier(old,2.118,1.156)
	# Short abandoned railway spur. Its sleepers are half buried.
	for k in range(13):
		var p=Vector3(24.874,.041,.191)+Vector3(.081,0.,.418)*k
		box(p,Vector3(1.991,.077,.211),7,Color("a1a4ac"),.0,Basis(Y,.166))
		if k%2==0:drift(p+X*.526,.913,.647,.156)
		for s in [-1,1]:
			var v=p+X*s*.602+Y*.062
			strut(v,v+Vector3(.081,.0,.418),.061,-1,IRON)
	flush("LostSpur")
	track([[5.948,-9.246],[8.462,-9.227],[11.668,-9.914],[14.896,-9.93],[18.015,-10.247],[21.19,-10.914],[24.643,-10.994]],HEIGHT,3.223)
	track([[15.06,-5.194],[15.277,-7.348],[16.456,-10.281],[16.649,-13.918],[16.669,-16.851]],HEIGHT,3.271,.006)
	track([[16.641,-14.226],[13.532,-14.315],[10.594,-13.731],[8.736,-12.033],[7.949,-9.701]],HEIGHT,1.948,.012)
	track([[18.467,-10.577],[20.223,-12.573],[21.471,-14.636]],HEIGHT,1.72,.013)
	var ruin=Vector3(23.461,HEIGHT,-14.579)
	for j in range(5):
		var q=ruin+X*(j-2)*1.043
		var rise=[1.38,2.637,3.547,2.663,1.403][j]
		box(q+Y*rise*.5,Vector3(1.061,rise,.724),0,Color("a2aec3"),.0,Basis.IDENTITY,1.541)
		box(q+Y*rise,Vector3(1.161,.154,.889),3)
		for k in [-1,1]:icicle(q+Y*rise+Z*.412+X*k*.339,.454+j*.085)
		if j==2:
			front(q+Y*1.643+Z*.38,1.024,2.513,13,Color("919998"),.15)
			glow(q+Y*1.777+Z*.41,2.19,JADE,.19)
		if j%2==1:box(q+Y*.911+Z*.423,Vector3(.371,1.783,.429),1)
	prompt("logbook",ruin+Z*.828,"残缺的值班簿","record",1.747)
	barrier(ruin,5.13,1.175)
	guiding_light(ruin-X*2.146+Z*.941,2.276,.95,false)
	wild_edge(Vector3(26.919,HEIGHT,-15.349),Vector3(27.17,HEIGHT,-5.641),6,5.584)
	pine_group(Vector3(24.476,HEIGHT,-6.781),.714)
	pine_group(Vector3(8.93,HEIGHT,-15.366),.904)
	for p in [Vector3(12.728,HEIGHT,-12.134),Vector3(21.64,HEIGHT,-7.988),Vector3(9.736,HEIGHT,-6.841)]:
		crag(p,1.086,.813,.878)
		berry(p+X*.724+Z*.369,.979)
		barrier(p,1.84,1.24)
	barrier(Vector3(24.433,HEIGHT,-6.453),2.692,1.932)
	barrier(Vector3(8.817,HEIGHT,-15.622),2.813,2.441)
	block(26.517,28.12,-16.68,-5.064)
	guiding_light(Vector3(11.637,HEIGHT,-7.596),2.496,.878)
	bare(Vector3(20.881,HEIGHT,-7.395),3.458)
	flush("WatchmansWall")

func summit():
	var x0=14.461;var x1=18.941
	stretch(8.16,25.787,-28.6,-20.281,CRAG,9.47)
	walk(8.84,25.091,-27.297,-20.598,CRAG+.022)
	walk(x0+.14,x1-.14,-16.917,-15.474,HEIGHT+.023)
	walk(x0+.14,x1-.14,-20.77,-20.189,CRAG+.011)
	stairs(x0,x1,-20.297,-16.822,CRAG+.017,HEIGHT+.017,13,.216,0,true)
	track([[16.664,-20.276],[16.661,-21.965],[16.554,-23.613]],CRAG,3.761)
	signal_tower(Vector3(16.673,CRAG+.013,-26.272))
	for k in [-1,1]:
		var x=16.668+k*2.584
		guiding_light(Vector3(x,HEIGHT,-16.211),2.63,.913,false)
		torchiere(Vector3(x,CRAG,-20.684),.855,true)
		var sign_side=signf(k)
		for j in range(7):
			var p=Vector3(x+sign_side*(1.127+1.759*j),-.652,-18.581-rng.randf()*.43)
			var h=5.461+rng.randf_range(-.934,.851)
			crag(p,1.39,1.986,h)
			fir(p+Y*(h-.17),rng.randf_range(4.101,6.267),j%4,.219)
			var v=p+Vector3(.132,HEIGHT+.642,2.566)
			drift(v,1.43,.697,.613)
			if j%3==0:bare(v,3.114)
		var start=Vector3(16.68+k*4.59,CRAG,-27.346)
		wild_edge(start,start+X*k*5.04,4,5.328)
		wild_edge(start+X*k*3.381,start+Vector3(k*3.311,0.,6.412),5,4.371)
		for j in 4:
			var p=Vector3(16.668+k*(3.191+j*1.391),CRAG,-20.887)
			if j>=1:drift(p,.972,.761,.665)
			if j%2:berry(p,1.238,true)
			if j%2==0:crag(p,.972,.531,.794)
		block(8.3 if k<0 else 23.481,10.072 if k<0 else 25.83,-28.,-20.33)
	prompt("vista",Vector3(11.251,CRAG+.03,-21.739),"眺望雪钟镇","record",1.377)
	cache(Vector3(21.811,CRAG+.031,-25.097),"cache_summit")
	mist(Vector3(17.13,CRAG+1.426,-26.376),16.421,4.391,.214)
	flush("Lookout")

func forest_air():
	for p in [[-22.6,1.894,-.722,10.79,.299],[-14.796,3.74,-8.83,9.31,.227],[12.141,4.771,-12.946,12.617,.279],[21.217,1.71,1.03,10.108,.28],[18.61,1.62,14.711,11.36,.114],[-16.681,-.017,16.37,16.37,.307],[.0,2.13,-16.827,21.748,.243],[.0,1.956,-22.377,46.72,.427]]:
		mist(Vector3(p[0],p[1],p[2]),p[3],4.777,p[4])
	for i in 34:
		var q=Vector3(rng.randf_range(-28.3,28.1),rng.randf_range(1.33,9.72),rng.randf_range(-27.,-21.))
		effect(q,Vector2.ONE*rng.randf_range(.186,.576),WARM if i%3==1 else ICE,.726,8)
	flush("WinterAir")

func arena():
	mat.set_shader_parameter("sky_power",.871)
	floor_tile(-80.,80.,-83.,37.,-8.55,3,TAINT,9.)
	box(Vector3(0.,7.,-52.),Vector3(167.,82.,1.),-1,Color("4e719d"),.804)
	for j in 21:
		var p=Vector3(-28.1+j*2.72,-3.316,rng.randf_range(-24.,-19.4))
		var h=rng.randf_range(5.426,11.278)
		crag(p,2.152,2.371,h,Color("6e869d"))
		fir(p+Y*(h-.291),rng.randf_range(3.671,7.74),j%4,.392)
	flush("RearValley",-1,false)
	river_plane(Vector3(.0,-1.349,-9.61),58.74,16.618,false,28.,-.024)
	waterfall(Vector3(-2.641,-1.374,-14.061),6.316,7.329)
	mill(Vector3(3.528,-.137,-10.941))
	for k in [-1,1]:
		var p=Vector3(k*11.674,-2.671,-10.469)
		crag(p,5.117,3.958,5.861,Color("8293a8"))
		pine_group(p+Y*5.164,1.493)
		pine_group(p+Vector3(-.841*k,2.461,3.676),1.146)
		crag(p+Vector3(-1.811*k,.0,2.581),2.746,2.222,3.093)
		bare(p+Vector3(-2.279*k,2.471,2.974),4.12)
		var u=Vector3(k*6.929,.0,-5.37)
		crag(u-Y*1.725,1.943,1.36,2.149)
		guiding_light(u+X*.36,2.946,.968)
		pine_group(u+Vector3(k*3.168,-.184,-.69),.912)
	for j in range(10):
		var p=Vector3(-9.2+2.048*j,-1.298,-6.6+rng.randf_range(-.981,.971))
		shelf_ice(p,rng.randf_range(.361,.821),.674,.306)
	woven_rope(Vector3(-6.468,2.583,-5.311),Vector3(7.259,2.583,-5.311),.919,.046,-1,IRON,true)
	stretch(-16.792,16.792,-3.784,13.88,-.016,5.5)
	track([[-16.,2.5],[-9.87,2.611],[-4.551,1.235],[-.08,1.767],[4.317,2.076],[10.842,1.28],[15.,1.17]],-.016,6.724)
	for j in range(24):
		var q=Vector3(rng.randf_range(-11.,11.),.013,rng.randf_range(-2.431,8.897))
		dust(q,rng.randf_range(.217,.849),rng.randi_range(5,21))
	for k in [-1,1]:
		var q=Vector3(k*8.48,.0,-2.623)
		torchiere(q,.979,true)
		pine_group(q+X*k*1.824,.98)
		drift_line(q,q-X*k*7.661,.629,7)
		for j in 7:
			var p=Vector3((9.416+.282*j)*k,.0,j*1.723-1.175)
			crag(p,1.17,1.064,.43+rng.randf()*.921)
			if j%3==0:fir(p,3.57+rng.randf()*.735,j%4,.246)
			if j%2==1:berry(p-X*k*.641,1.13,true)
		drift_line(Vector3(13.*k,.0,8.851),Vector3(4.879*k,.0,9.671),1.294,8)
		fir(Vector3(8.872*k,-1.788,9.151),4.379,2,.4)
		berry(Vector3(6.672*k,.0,8.758),1.35)
		# A dark, close edge at both sides of the clearing. The heroes stay
		# inside the lit stage and the far parapet catches just a little snow.
		winter_detail(Vector3(k*5.97,-.152,8.248),4,3.411,1.964,k<.0,-.104*k,Color("697d90"))
		winter_detail(Vector3(k*5.966,.0,-2.906),3,2.486,1.309,k>0.,.16*k,Color("aabacb"))
		winter_detail(Vector3(k*4.607,.014,-2.784),4,1.302,.845,k<0.,.15,Color("98a8bd"))
		winter_detail(Vector3(k*7.997,.02,-3.122),1 if k>0 else 0,3.329,4.431,k<0.,.107,Color("b2c1d6"))
		winter_detail(Vector3(k*2.74,-.021,-3.03),5,1.921,.776,k<0.,.124,Color("99aebe"))
		winter_detail(Vector3(k*8.712,.013,3.957),3,2.211,1.122,k>0.,.133,Color("869bb9"))
	light_patch(Vector3(1.22,.024,.662),17.91,9.22,Color("bdd6ed"),.093)
	mist(Vector3(-1.17,.194,-7.712),18.54,3.215,.183)
	mist(Vector3(7.439,.891,-12.63),13.65,4.28,.137)
	mist(Vector3(-11.635,1.486,-11.61),12.415,5.755,.23)
	flush("BattleClearing")
	# Layered islands place the mill on a shelf rather than floating in fog.
	for k in [-1,1]:
		for j in range(6):
			var p=Vector3(k*(3.47+j*1.529),-1.84,-13.7+rng.randf_range(-1.07,.54))
			if k<0 and j<2:continue
			crag(p,1.733,1.721,2.124+rng.randf_range(-.341,.244),Color("aab8c9"))
			var tree=p+Vector3(k*.47,1.993,-1.294)
			if k<0 or j>2:fir(tree,rng.randf_range(3.528,6.512),j%4,.26)
		var p=Vector3(k*6.336,-1.972,-8.765)
		crag(p,1.64,1.172,2.544,Color("9aacbd"))
		fir(p+Y*.807+X*.76*k,4.33,2,.22)
		berry(p+Y*2.443-Z*.207,.95,true)
		for j in 4:
			var rock=Vector3(k*(1.418+j*1.553),-.344,-3.713+rng.randf_range(-.322,.1))
			crag(rock,.861,.741,.538+rng.randf_range(.046,.319))
			sedge(rock+Y*.411+Z*.367,.81,true)
	flush("MillShore")

func return_viaduct():
	# Continuation of the lower street, seen over the leader's shoulder.
	# The passage back is at the first pair of lamps before the paving.
	terrace(-46.4,-27.826,6.892,10.102,.013,7.418,2,1.38,false)
	for side in [-1,1]:
		var z=8.498+side*1.537
		fence(Vector3(-41.,.028,z),Vector3(-27.78,.028,z),.718)
		for j in 14:
			var x=-28.195-j*.874
			var p=Vector3(x,-.206,z)
			box(p,Vector3(.837,.397,.419),0,Color("94a8c4"))
			box(p+Y*.223,Vector3(.852,.084,.432),3)
			if j%5==0:
				var q=Vector3(x-.07,.04,z)
				box(q+Y*.474,Vector3(.451,.952,.439),1)
				box(q+Y*.973,Vector3(.557,.136,.55),3)
				torchiere(q+Y*1.035,.688,true,j<8)
		for j in range(6):
			var p=Vector3(-29.031-1.693*j,-3.622,z+side*(1.242+rng.randf_range(.0,1.23)))
			crag(p,1.44,1.369,3.979 if side<0 else 1.521)
			if side<0:
				fir(p+Y*3.739,rng.randf_range(3.985,5.671),j%4,.219)
			elif j%2==0:fir(p+Y*.512,3.914,j%4,.489)
		for j in range(3):
			var p=Vector3(-27.645-.547*j,.042,z-side*.228)
			drift(p,.587,.416,.187)
	mist(Vector3(-35.647,.996,8.491),10.327,4.69,.432)
	flush("TownApproach")
