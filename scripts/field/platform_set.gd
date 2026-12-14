extends "res://scripts/field/set_kit.gd"
## Old Loop 07. The train, passenger concourse and maintenance line sit at three depths.
func compose():
	var roof=174.
	for x in [-62.,393.,848.,1303.,1758.]:
		var at=p(x,84.,-126.)
		prop("archbay",at,Vector3(2.37,1.74,2.))
		prop("control",at+X*171.+Z*45.,1.05)
	prop("tram",p(803.,119.,-89.),.86,0.,["travel",-1.62,37.,.43],false)
	# Concrete apron and fascia, cut out both stair wells.
	course(-136,1726,333,541,-.38,-.38)
	ribbon([[-139,1730,540,-.38],[105,1564,556,-.38],[225,1299,704,-.38],[253,1234,738,-.38],[292,1243,878,-.38]])
	course(-151,1734,878,946,-.38,-84.)
	course(-144,1734,945,1145,-84.2,-84.2)
	draw_part("MainPlatformAndTrackBed",mat_grade)
	course(-175,1733,497,881,-122.,-115.)
	draw_part("Underpass",mat_grade)
	for j in [-1,0,1]:
		var at=p(810.+j*757.,343.)-Z*101.
		prop("tram",at-Y*12.,Vector3(1.075,1.23,1.27))
		box(at-Y*24.,Vector3(753.,32.,175.),GRATE)
	for x in [212.,719.,978.,1366.]:
		var q=p(x,338.)
		box(q+Y*85.,Vector3(15.,183.,27.),STEEL)
		box(q+Y*123.+Z*15.,Vector3(4.,72.,4.),-1,WARM,.83)
	for x in [466.,1141.]:
		var q=p(x,335.)
		box(q+Y*84.+Z*13.,Vector3(117.,173.,8.),-1,BLACK)
		facade_panel(q+Y*90.+Z*18.,98.,152.,28,0.,0.,IRON,.38)
		box(q+Y*32.+Z*24.,Vector3(105.,63.,7.),WOOD)
	prop("rail07",p(799.,335.)+Y*195.+Z*11.,.9)
	draw_part("SeventhCarShellAndDoorReveals")
	for side in [0,1]:
		var x=475. if side==0 else 1154.
		var base=p(x,337)
		for k in [-1,1]:
			var jamb=base+X*k*53.
			box(jamb+Y*88.+Z*5.,Vector3(9.,176.,11.),STEEL)
			box(jamb+Y*87.+Z*10.7,Vector3(2.,158.,2.),BRASS)
			box(jamb+Y*178.+Z*8.,Vector3(11.,6.,15.),-1,WARM,.97)
		box(base+Y*181.+Z*4.,Vector3(130.,12.,15.),ENAMEL)
		box(base+Y*181.+Z*12.,Vector3(45.,5.,2.),-1,WARM,.98)
		box(base+Z*6.,Vector3(129.,5.,15.),GRATE)
		fx(base+Y*1.6+Z*63.,Vector2(132.,232.),WARM,.225,2,true,float(side))
		draw_part("DoorFrame")
		for k in [-1,1]:
			var c=base+Y*87.+X*k*29.-Z*3.
			box(c,Vector3(56.,173.,6.),PATINA)
			box(c+Z*4.,Vector3(45.,158.,3.),ENAMEL)
			box(c+Y*23.+Z*5.8,Vector3(37.,74.,2.5),BRASS)
			box(c+Y*23.+Z*7.4,Vector3(33.,70.,1.3),-1,Color("244351"),.62)
			box(c+Y*12.+Z*8.3,Vector3(23.,3.,.64),-1,WARM,.73)
			box(c-X*k*23.+Z*7.,Vector3(2.2,161.,1.),-1,WARM,.59)
			box(c-Y*46.+Z*6.,Vector3(33.,17.,1.4),GRATE)
			draw_part("SlidingLeaf",null,c,["door",x,352.,float(k),.527])
	for x in [122.,310.,654.,968.,1302.,1500.]:
		var c=p(x,150,roof+9.)
		box(c+Y*8.,Vector3(96.,17.,31.),STEEL)
		box(c+Y*8.+Z*16.,Vector3(80.,12.,2.),GRATE)
		beam(c+Y*18.-X*42.,c+Y*18.+X*42.,2.,-1,EDGE)
	draw_part("RoofVentilation")
	# The original lettering is carried on riveted, solid uprights.
	for x in [208.,760.,1384.]:
		var stand=p(x,380)
		for row in [[0,18,58,STEEL],[18,9,61,BRASS],[27,200,39,STEEL],[226,14,58,BRASS],[240,146,42,STEEL]]:
			box(stand+Y*(row[0]+row[1]*.5),Vector3(row[2],row[1],35.),row[3])
		for sign_x in [-1,1]:
			beam(stand+X*sign_x*17.+Y*22.+Z*19.,stand+X*sign_x*17.+Y*378.+Z*19.,3.1,BRASS)
			beam(stand+Y*236.,stand+Y*356.+X*sign_x*118.,14.,STEEL)
		contact(stand,131.,93.)
		var tag=stand+Y*(173. if x==208. else 130.)+Z*20.
		var wh=Vector2(68.,83.) if x==208. else Vector2(37.,72.)
		box(tag,Vector3(wh.x+4.,wh.y+5.,5.),BRASS)
		draw_part("RivetedUpright")
		facade_panel(tag+Z*2.9,wh.x,wh.y,36)
		draw_part("LineNumber" if x==208. else "Timetable")
		if x==760.:
			foliage(stand+Y*317.+Z*29.,6,89.,137.,-.29,true)
			for j in 4:living_vine(stand+Y*330.+X*(10.+j*6.),rng.randf_range(59.,147.),9.)
		for i in 2:
			var q=stand+X*(49.+i*37.)*(1 if x<900 else -1)+Z*i*5.
			var h=40.+i*11.
			box(q+Y*h*.5,Vector3(32.,h,28.),WOOD)
			for d in [-1,1]:box(q+Y*h*.5+X*11.*d,Vector3(3.3,h+2.,29.),BRASS)
			box(q+Y*h+Y*1.4,Vector3(13.,3.,6.),-1,COAL)
			box(q+Z*14.+Y*(h-10.),Vector3(9.,6.,3.),BRASS)
			contact(q,66.,57.)
	draw_part("LeftLuggage")
	for x in [619.,976.]:
		var q=vertical(x,112.,335.,0.)+Z*47.
		box(q,Vector3(108.,11.,12.),STEEL)
		box(q-Y*6.,Vector3(95.,3.4,10.),-1,WARM,1.)
		for d in [-1,1]:wire(q+X*d*32.,q+X*d*46.+Y*85.,4.,2.,COAL)
		glow(q-Y*6.,87.,WARM,.24)
	draw_part("SuspendedLuminaries")
	# Flower island with independent seat slats, cast iron ends and fluted lamp.
	var center=p(609,566)
	plant_bed(center,354.,155.)
	garden_strip(center+Y*44.,342.,143.,15)
	for j in [0,1,4,7,8]:
		foliage(center+X*(j-4.)*31.+Y*49.+Z*75.,6 if j%2==0 else 5,67.,45.,.15*j-.6,true)
	crown_lamp(center+Y*44.+X*11.,179.,20.)
	bench(p(615,637),199.,1.1)
	bench(p(402,567),119.,.95,-PI*.5)
	bench(p(817,562),119.,.95,PI*.5)
	draw_part("WaitingGarden")
	# Original enamel ads are wrapped onto vending cabinets at the eastern end.
	for j in 3:
		var rot=-.96
		var b=Basis(Y,rot)
		var q=p(1473+j*43.,415.+j*52.)
		box(q+Y*83.,Vector3(80.,166.,42.),ENAMEL if j!=1 else WOOD,W,0.,b)
		box(q+Y*164.,Vector3(82.,6.,46.),BRASS,W,0.,b)
		box(q+Y*6.,Vector3(82.,12.,45.),STEEL,W,0.,b)
		box(q+Y*108.+b.z*22.,Vector3(68.,81.,3.),-1,ICE,.86,b)
		box(q+Y*36.+b.z*22.,Vector3(49.,16.,4.),GRATE,W,0.,b)
		box(q+Y*62.+b.z*22.,Vector3(35.,4.,3.),-1,WARM,.97,b)
		contact(q,145.,126.)
		draw_part("VendingCabinet")
		facade_panel(q+Y*108.+b.z*23.77,62.,76.,[37,30,26][j],rot)
		draw_part("VendingPanel")
	for side in [-1,1]:
		var a=p(789.+side*442.,871.)
		var b=p(789.+side*559.,871.)
		rail(a,b,36.,2,4.3,STEEL,true)
		bollard(a,48.,WARM,13.)
		for k in 4:living_vine(a+X*side*k*9.,rng.randf_range(24.,65.))
		var c=p(789.+side*536.,742.)
		rail(c,b,36.,2,4.4,STEEL)
		bollard(c,56.,WARM,14.)
		var end=p(789.+side*688.,574.)
		rail(c,end,42.,5,4.65,STEEL)
		for i in 9:
			var t=(i+.5)/9.
			var step=c.lerp(b,t)-Y*(i*6.+3.)+X*side*76.
			box(step,Vector3(148.,7.,24.),STONE)
			box(step-Y*2.-Z*12.,Vector3(141.,6.,2.),BRASS)
	for z in [952.,1018.]:
		var q=p(793,z,-78.)
		beam(q-X*1050.,q+X*1050.,10.,STEEL,W,0.,11.)
		for j in range(-23,24):
			box(q+X*j*39.-Y*7.,Vector3(17.,9.,72.),WOOD)
			box(q+X*j*39.+Y*4.,Vector3(8.,3.,6.),BRASS)
	draw_part("MaintenanceTrackAndTreads")
