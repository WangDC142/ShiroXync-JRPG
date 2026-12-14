extends "res://scripts/field/set_kit.gd"
## The Sink. Rain collects on a buckled street encircling two islands of rubble.
func surface(v):
	var x=v.x;var y=v.y
	var h=atlas.terrain_height(v)-.8
	var hollow=smoothstep(263.,318.,x)*(1.-smoothstep(439.,534.,x))*smoothstep(280.,318.,y)*(1.-smoothstep(362.,440.,y))
	var skyline=smoothstep(338.,534.,x)*(1.-smoothstep(1086.,1225.,x))*(1.-smoothstep(138.+x*.05,218.+x*.04,y))
	var gully=smoothstep(1120.,1225.,x)*(1.-smoothstep(1270.,1368.,x))*(1.-smoothstep(266.,423.,y))
	var facade=(1.-smoothstep(149.,238.,x))*maxf(0.,343.-y)*.88
	var pit=(1.-smoothstep(225.,302.,x))*smoothstep(596.,786.,y)*(1.-smoothstep(768.,865.,y))
	var fore=smoothstep(842.,1026.,y)*smoothstep(451.,606.,x)*(1.-smoothstep(1130.,1289.,x))
	return h-28.*skyline-81.*gully-97.*hollow+facade-93.*pit-116.*fore
func compose():
	prop("tenement",p(90.,274.,-52.),1.33,.23)
	tile_patch(-121.,1729.,-133.,1115.,surface,106,81)
	var road_surface=mat_grade
	draw_part("FracturedRoadAndSunkenCapital",road_surface)
	# Rooftop silhouettes, broken hoist, and the flyover far below.
	var track=p(739.,182.,-173.)
	for j in 6:
		var q=track+X*(j-2.5)*179.
		viaduct(q,179.,306.,28.,STEEL)
		for side in [-1,1]:box(q+X*side*75.-Y*457.,Vector3(32.,566.,31.),STEEL)
		rail(q-X*88.,q+X*88.,26.,4,3.,STEEL,false)
	for j in range(5):
		var pos=p(542.+j*101.,182.,-173.)
		beam(pos,pos+Y*(113.+j*11.),4.4,STEEL)
		if j!=2:wire(pos+Y*(98.+j*11.),pos+Vector3(130.,101.+j*11.,0.),19.,1.88,INK)
	draw_part("LowerThoroughfare",null,Vector3.ZERO,[],false)
	for x in [94.,1501.]:
		var base=p(x,458.)
		pipe_between(base,base+Y*245.,9.,PATINA,5)
		pipe_between(base+Y*245.,base+Y*245.+X*68.,9.,PATINA,2)
		for i in 2:
			var rack=base+X*(i*54.-29.)+Z*8.
			crate(rack,48.,true)
			turbine(rack+Y*22.+Z*22.,14.,Vector3.ZERO,-1.37 if i else .91)
	# Damaged electric advertising wraps a proper box. A second, broken circuit dangles below it.
	var bill=vertical(123.,140.,326.,48.)+Z*35.
	var turn=Basis(Y,.255)
	box(bill,Vector3(174,121,16),STEEL,W,0.,turn)
	for k in [-1,1]:beam(bill+turn.x*k*71.,bill+turn.x*k*71.-Y*138.,7.4,STEEL)
	wire(bill-Y*57.-X*70.,bill-Y*57.+X*44.,32.,2.5,INK)
	draw_part("CanopyElectrical")
	facade_panel(bill+turn.z*8.5,163.,111.,36,.255)
	draw_part("BrokenLED")
	# Ramp and access routes sit clear of all real railings.
	steps(213.,270.,326.,442.,45.,12,10.,1.)
	steps(1275.,1338.,792.,889.,39.,9,5.,-41.)
	steps(1345.,1411.,398.,460.,15.,6,4.,2.)
	draw_part("ServiceStairways",mat_grade)
	for line in [[[54,598],[178,630],[254,633],[277,693],[394,779],[502,870]],[[374,236],[495,210],[760,224],[967,266],[1086,258],[1161,305],[1214,348]],[[417,440],[457,468],[566,470],[688,469]],[[836,474],[1060,475],[1143,443]],[[567,910],[808,915],[1090,866],[1220,811]],[[1249,793],[1246,860]],[[1343,777],[1341,878]],[[1511,361],[1416,400],[1388,452]],[[1470,319],[1337,274],[1456,233],[1342,183],[1456,137]],[[1499,275],[1410,280],[1537,332]],[[1178,614],[1088,602],[879,612],[812,610]],[[206,345],[180,438]],[[278,330],[257,437]]]:
		for j in range(1,line.size()):
			var v=line[j-1];var w=line[j]
			var a=floor_at(v[0],v[1],1.);var b=floor_at(w[0],w[1],1.)
			rail(a,b,24.,maxi(2,int(a.distance_to(b)/37.)),3.42,STEEL,false)
	for pt in [[1332,183],[1509,235],[1336,281],[1522,342],[1346,405],[207,354]]:
		var q=floor_at(pt[0],pt[1])
		bollard(q,44.,WARM,10.)
	draw_part("SwitchbackAndWestSteps")
	# Tunnel is a series of heavy flanges with the last halo farthest away.
	var ax=Basis(X,PI*.5)
	var gate=vertical(1408.,98.,172.,83.)
	for span in [0,1,2]:
		var q=gate-Z*span*53.+Y*12.
		var r=146.-span*11.
		hoop(q,r,15.,COAL,.0,42,.926,-.26,-PI-.42,ax)
		hoop(q+Z*5.,r-6.,3.56,Color("b79fd6"),.77,46,.926,-.26,-PI-.42,ax)
		for j in 12:
			var ang=-.11+PI*j/11.
			var v=Vector3(cos(ang),sin(ang)*.926,0.)
			var k=Basis(Z,ang)
			box(q+v*r,Vector3(27.,11.,29.),STEEL,W,0.,k)
			box(q+v*r+Z*15.,Vector3(16.,3.,1.),-1,Color("e0bdf5"),1.,k)
	draw_part("TunnelRibs")
	var resonance=Color("c7a6dc")
	for n in 3:
		var pivot=gate-Z*15.+Y*10.
		var a=n*2.094
		hoop(pivot,116.,2.8,resonance,1.,26,.91,a,.958,ax)
		draw_part("Interference",mat_holo,pivot,["rotate_z",-.21],false)
	for j in 7:
		var at=floor_at(1344.+j*32.,158.+cos(j*2.)*21.)
		crystal(at,12.+j*.86,Color("be99d2"))
	draw_part("ThresholdFragments")
	flags_point(floor_at(1467,336),"relay",18.)
	# Shelter has a curved canopy and shattered back glazing. The occupant is on the curb.
	var shelter=p(960.,428.)
	for side in [-1,1]:
		var q=shelter+X*side*119.
		for z in [-33.,16.]:
			box(q+Z*z+Y*53.,Vector3(6.,106.,6.),STEEL)
			box(q+Z*z+Y*6.,Vector3(13.,12.,13.),BRASS)
		beam(q+Y*103.-Z*35.,q+Y*105.+Z*23.,6.,STEEL)
	bench(shelter-X*4.-Z*8.,139.,.908)
	bollard(shelter-X*147.+Z*3.,85.,WARM,13.)
	lathe(shelter+X*150.,14.,16.,36.,12,STEEL)
	lathe(shelter+X*150.+Y*36.,16.,13.,3.,12,BRASS)
	lathe(shelter+X*150.+Y*39.,12.,12.,.43,12,-1,INK)
	for j in 5:
		var ang=(j-2.)*.287
		var v=shelter+Y*(81.+cos(ang)*41.)+Z*(sin(ang)*53.-8.)
		box(v,Vector3(265.,6.,16.),PATINA,W,0.,Basis(X,ang))
		for i in 6:box(v+X*(i-2.5)*51.,Vector3(4.,7.,16.4),BRASS,W,0.,Basis(X,ang))
	draw_part("BentShelterCanopy")
	for j in 4:
		var q=shelter+X*(j-1.5)*58.-Z*33.+Y*58.
		facade_panel(q,57.,86.,28)
	draw_part("ShatteredWindow")
	for j in 5:box(shelter+X*(j-2.)*58.-Z*30.+Y*53.,Vector3(4.,107.,6.),STEEL)
	draw_part("Mullions")
	radio_mast()
	van()
func radio_mast():
	var a=p(734.,767.,2.);var b=p(1094.,658.,75.)
	var d=(b-a).normalized()
	var crossbar=d.cross(Y).normalized()
	var up=crossbar.cross(d).normalized()
	var corners=[crossbar*44.,-crossbar*44.,up*58.]
	for k in 3:
		var r=corners[k];var s=corners[(k+1)%3]
		beam(a+r,b+r*.66,7.6,WOOD)
		beam(a+r+up*3.,b+r*.66+up*3.,2.5,BRASS)
		for j in 7:
			var t=j/7.;var t2=(j+1.)/7.
			var c=a.lerp(b,t);var next=a.lerp(b,t2)
			var x0=c+r*(1.-.34*t);var x1=c+s*(1.-.34*t)
			var x2=next+(r if j%2 else s)*(1.-.34*t2)
			beam(x0,x1,5.4,STEEL)
			beam(x1 if j%2 else x0,x2,4.96,BRASS)
			box(x1,Vector3(8.,8.,8.),STEEL)
	wire(b+up*40.,b+Vector3(65.,-74.,-18.),33.,2.5,INK)
	wire(b+up*40.,b+Vector3(29.,-63.,62.),50.,1.71,INK)
	var dish=a.lerp(b,.39)+up*64.
	var rot=Basis(Y,-.72)*Basis(X,1.14)
	lathe(dish,6.,36.,17.,22,ENAMEL,W,0.,1.,0.,rot)
	lathe(dish+rot.y*17.,33.,31.,1.8,22,-1,Color("9c968c"),.08,1.,0.,rot)
	hoop(dish+rot.y*17.,34.,2.3,COPPER,.09,30,1.,0.,TAU,rot)
	for i in 3:
		var theta=i*TAU/3.
		beam(dish+rot*Vector3(30.*cos(theta),17.,30.*sin(theta)),dish+rot.y*43.,2.,BRASS)
	lathe(dish+rot.y*42.,4.,3.,5.,8,STEEL,W,0.,1.,0.,rot)
	for row in [[576.,716.],[668.,652.],[1044.,753.],[1111.,719.],[563.,409.],[628.,380.]]:
		var base=p(row[0],row[1])
		crate(base,46.,true)
		if row[0]==1044.:turbine(base+Y*19.+Z*20.,17.,Vector3.ZERO,-1.4)
		lathe(base+X*34.,13.,14.,33.,11,PATINA)
		lathe(base+X*34.+Y*31.,15.,15.,4.,11,BRASS)
	var q=p(787.,767.,10.)
	for j in 4:crystal(q+X*(j-1.5)*13.,rng.randf_range(9.,21.),Color("c5a3d7"))
	fx(q+Y*42.,Vector2(97.,115.),Color("b7a2e1"),.34,1,false,3.)
	draw_part("CollapsedSignalMast")
func van():
	var c=p(233.,861.)
	var b=Basis(Y,-.41)
	var ax=b*Basis(X,PI*.5)
	box(c+Y*51.,Vector3(194.,75.,96.),-1,Color("984838"),.086,b)
	box(c+Y*93.-b.x*14.,Vector3(163.,14.,94.),WOOD,W,0.,b)
	box(c+Y*74.+b.x*86.,Vector3(38.,28.,93.),-1,COAL,.1,b*Basis(Z,-.26))
	box(c+Y*41.+b.x*101.,Vector3(22.,43.,92.),-1,Color("a84d37"),.1,b)
	box(c+Y*18.+b.x*109.,Vector3(10.,11.,101.),STEEL,W,0.,b)
	box(c+Y*36.+b.x*113.,Vector3(3.,24.,43.),GRATE,W,0.,b)
	for side in [-1,1]:
		var light=c+b.x*113.+b.z*side*34.+Y*41.
		box(light,Vector3(4.,10.,17.),-1,WARM,.98,b)
		glow(light,26.,WARM,.49)
		for j in [-1,1]:
			var wheel=c+b.x*j*66.+b.z*side*48.+Y*18.
			lathe(wheel-b.z*5.,22.,22.,11.,16,-1,INK,0.,1.,0.,ax)
			lathe(wheel+b.z*6.7,14.,12.,6.,14,STEEL,W,0.,1.,0.,ax)
			lathe(wheel+b.z*12.,6.,5.,3.,12,BRASS,W,0.,1.,0.,ax)
		beam(c+b.x*59.+b.z*side*36.+Y*103.,c-b.x*94.+b.z*side*36.+Y*103.,5.,STEEL)
	for j in 3:
		var q=c+b.x*(j-1.)*43.+Y*110.
		box(q,Vector3(41.,18.,58.),STEEL if j!=1 else WOOD,W,0.,b)
		box(q+Y*10.,Vector3(42.,2.6,59.),BRASS,W,0.,b)
	contact(c,346.,171.,.92)
	draw_part("RescueVanChassis")
	facade_panel(c+b.z*48.8+Y*56.-b.x*3.,186.,71.,31,-.41)
	facade_panel(c+b.x*108.+Y*73.,83.,36.,28,PI*.5-.41)
	draw_part("PaintedBodywork")
	for j in 3:
		crate(p(57.+j*37.,850.+j%2*22.),34.,true)
	var shelter=p(79.,847.)
	for j in [-1,1]:
		beam(shelter+X*j*66.,shelter+X*j*66.+Y*165.,5.,STEEL)
		wire(shelter+X*j*66.+Y*155.,shelter+Y*146.+Z*77.,29.,2.1,INK)
	box(shelter+Y*168.-Z*13.,Vector3(179.,5.,102.),LINEN,W,0.,Basis(X,.265))
	lamp(shelter+X*20.,132.,WARM,13.)
	draw_part("RoadsideRelief")

