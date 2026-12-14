extends "res://scripts/field/set_kit.gd"
## Seventh carriage. Curved upholstery, hand rings and baggage are independent of the windows.
const MAHOGANY=Color("803f32")
const SAFFRON=Color("efb749")
func compose():
	# Deck and station under the rolling stock.
	course(-163.,1768.,388.,716.,-.72,-.72)
	course(-161.,1768.,699.,1143.,-22.,-22.)
	draw_part("OakDeckAndWetPlatform",mat_grade)
	# Rear wall is cut into piers, transoms and windows opening onto a lower plane.
	for row in [[-142.,192.],[397.,451.],[679.,729.],[1024.,1079.],[1352.,1758.]]:
		mapped_front(row[0],row[1],88.,404.,385.)
	mapped_front(-129.,1706.,-151.,157.,385.)
	mapped_front(-133.,1726.,278.,306.,385.)
	course(-133.,1708.,302.,405.,-43.,-32.)
	draw_part("PanelledCarriage",mat_grade)
	var windows=[[192.,397.],[451.,679.],[729.,1024.],[1079.,1352.]]
	var distant=p(783.,185.,-148.)
	for j in range(9):
		var q=distant+X*(j-4)*204.
		prop("archbay",q,1.07)
		if j%2==0:prop("indicator",q+Z*98.,1.13)
	prop("tram",distant+Z*99.,.93,0.,["travel",1.29,33.,.58],false)
	for col in [163.,423.,704.,1048.,1382.]:
		var q=vertical(col,281.,385.)+Z*2.
		beam(q-Y*117.,q+Y*139.,7.,STEEL,W,0.,13.)
		box(q+Y*79.+Z*8.,Vector3(27.,69.,16.),BRASS)
		box(q+Y*79.+Z*17.,Vector3(21.,39.,5.),-1,WARM,.92)
		for k in [-1,1]:box(q+Y*79.+Z*21.+X*k*6.,Vector3(1.7,41.,1.7),-1,COAL)
		for k in [-1,1]:box(q+Y*(79.+k*18.)+Z*21.,Vector3(26.,4.,4.),BRASS)
		glow(q+Y*79.+Z*24.,74.,WARM,.31)
	for row in windows:
		var tl=vertical(row[0],154.,385.)+Z*3.
		var tr=vertical(row[1],154.,385.)+Z*3.
		var br=vertical(row[1],282.,385.)+Z*3.
		var bl=vertical(row[0],282.,385.)+Z*3.
		for pair in [[tl,tr],[tr,br],[br,bl],[bl,tl]]:
			beam(pair[0],pair[1],14.,STEEL,W,0.,18.)
			beam(pair[0]+Z*10.,pair[1]+Z*10.,3.5,BRASS)
		beam(bl.lerp(tl,.40)-Z*8.,br.lerp(tr,.40)-Z*8.,3.5,STEEL)
		box((bl+br)*.5+Z*5.,Vector3(bl.distance_to(br)+15.,6.,33.),WOOD)
	draw_part("BrassWindowFrames")
	shelves()
	for item in [[168.,412.,3],[437.,691.,3],[718.,1035.,4],[1066.,1365.,4]]:seating(item[0],item[1],item[2])
	# Individual clues can be inspected from the aisle. The yellow umbrella is
	# left on this bench for passengers who arrive without one.
	umbrella()
	var paper=p(342.,396.)+Y*51.-Z*13.
	var page=Basis(Y,.36)*Basis(X,.042)
	box(paper,Vector3(53.,2.,37.),PAPER,W,0.,page)
	for i in 6:box(paper+page.z*(i*4.-11.)+Y*1.1,Vector3(41.,.5,1.8),-1,IRON,.36,page)
	var crane=p(1250.,400.)+Y*51.-Z*19.
	for side in [-1,1]:
		_tri(crane+X*side*22.+Y*18.,crane+X*side*6.-Z*8.,crane+Z*6.,-1,PORCELAIN,.6,Y)
		_tri(crane+X*side*22.+Y*18.,crane+X*side*5.,crane-Z*8.,-1,EDGE,.36,Z)
	_tri(crane-Z*4.,crane+Z*4.,crane+Y*17.-X*7.,-1,WARM,.57,Y)
	var clue=p(832.,396.)+Z*7.
	wire(clue-X*21.+Y*17.,clue+X*23.+Y*27.,14.,2.,INK)
	box(clue+Y*16.,Vector3(16.,9.,7.),-1,COAL)
	box(clue+Y*16.+Z*4.,Vector3(7.,2.4,1.3),-1,ICE,.85)
	draw_part("CranesAndNewsprint")
	var lever=p(1491.,407.)
	box(lever+Y*121.-Z*29.,Vector3(116.,236.,55.),STEEL)
	for j in range(2):
		var q=lever+Y*181.+X*(j-.5)*53.
		var b=Basis(X,PI*.5)
		lathe(q,23.,22.,9.,20,BRASS,W,0.,1.,0.,b)
		lathe(q+Z*9.3,17.,17.,1.2,20,-1,WARM,.86,1.,0.,b)
		beam(q+Z*12.-Y*5.,q+Z*12.+X*(j-.55)*17.+Y*11.,2.5,-1,COAL)
	for k in 5:
		var q=lever+X*(k-2)*19.
		box(q+Y*43.+Z*3.,Vector3(12.,59.,8.),GRATE)
		box(q+Y*123.+Z*3.,Vector3(12.,13.,9.),BRASS)
		box(q+Y*123.+Z*8.,Vector3(6.,5.,2.),-1,WARM if k!=3 else ICE,.93)
	draw_part("ConductorInstruments")
	var notice=(lever+Y*90.+Z*17.)
	facade_panel(notice,107.,26.,CRT)
	draw_part("ProgramReader")
	for sx in [-1,1]:
		var edge=p(80.+sx*53.,407.)
		beam(edge,edge+Y*256.,8.,STEEL)
		beam(edge+Y*15.+Z*5.,edge+Y*245.+Z*5.,2.,BRASS)
	var hatch=vertical(81.,229.,387.)+Z*5.
	hoop(hatch,17.,3.,COPPER,.18,28,2.,0.,TAU,Basis(X,PI*.5))
	pipe_between(p(46.,401.)+Y*42.,p(46.,401.)+Y*136.,3.8,BRASS,2)
	draw_part("CrewDoor")
	near_wall()
func seating(x0,x1,n):
	var left=p(x0,403.);var right=p(x1,403.)
	var w=right.x-left.x
	var q=(left+right)*.5
	contact(q-Z*11.,w*1.27,128.)
	box(q-Z*26.+Y*15.,Vector3(w-7.,31.,58.),STEEL)
	box(q+Y*2.-Z*22.,Vector3(w,4.,48.),BRASS)
	for j in n:
		var c=left+X*(j+.5)*w/n
		box(c+Y*14.+Z*3.,Vector3(w/n-6.,22.,5.),GRATE)
		box(c+Y*36.-Z*24.,Vector3(w/n-1.5,24.,61.),-1,MAHOGANY,.1)
		box(c+Y*47.-Z*23.,Vector3(w/n-2.5,4.,57.),-1,Color("ac6246"),.14)
		box(c+Y*71.-Z*55.,Vector3(w/n-1.5,58.,15.),-1,MAHOGANY,.15,Basis(X,-.083))
		box(c+Y*99.-Z*58.,Vector3(w/n-1.,5.,13.),BRASS)
	for dir in [-1,1]:
		var end=q+X*dir*(w*.5+2.)
		box(end+Y*39.-Z*26.,Vector3(9.,77.,64.),STEEL)
		box(end+Y*78.-Z*25.,Vector3(11.,7.,66.),BRASS)
		box(end+Y*40.+Z*7.,Vector3(6.,73.,4.),BRASS)
		box(end+Y*6.+Z*9.,Vector3(12.,9.,10.),BRASS)
	draw_part("CopperSeatFrame")
	for j in n:
		var x=x0+(x1-x0)*(j+.5)/n
		var c=left+X*(j+.5)*w/n
		var front=c+Y*35.+Z*7.
		var back=c+Y*73.-Z*46.9
		var top=c+Y*49.5-Z*22.
		var paint_n=Rect2(768.+(j%2)*72.,294.,69.,43.)
		facade_panel(front,w/n-2.,18.,WOOD,0.,0.,Color("c58269"))
		facade_panel(back,w/n-2.,50.,LINEN,0.,-.082,Color("e99369"))
		var delta=X*(w/n*.5-1.)
		_face(top-delta-Z*25.,top+delta-Z*25.,top+delta+Z*29.,top-delta+Z*29.,WOOD,Color("e99166"))
	draw_part("EmbossedLeather")
func shelves():
	for j in range(4):
		var x=[294.,564.,876.,1216.][j]
		var width=[206.,242.,294.,282.][j]*.96
		var q=vertical(x,133.,385.)+Z*31.
		for k in range(5):
			beam(q-X*width*.5-Z*k*8.,q+X*width*.5-Z*k*8.,3.4,BRASS)
		for dir in [-1,1]:
			var end=q+X*dir*width*.5
			beam(end-Z*29.,end+Y*29.+Z*8.,4.,STEEL)
			beam(end+Y*20.+Z*3.,end+Y*66.-Z*32.,3.,BRASS)
		beam(q-X*width*.5+Y*17.+Z*6.,q+X*width*.5+Y*17.+Z*6.,4.8,BRASS)
		for k in 2:
			var b=q+X*(k-.5)*width*.39+Y*26.-Z*14.
			box(b,Vector3(width*.306,44.,29.),WOOD if (k+j)%2 else STEEL)
			box(b+Y*4.,Vector3(width*.317,4.5,32.),BRASS)
			for dir in [-1,1]:box(b+X*dir*width*.092,Vector3(5.,46.,32.),BRASS)
			box(b+Y*2.+Z*17.,Vector3(12.,7.,3.),BRASS)
		if j==0 or j==2:foliage(q-X*width*.48+Z*5.,6,81.,83.,-.31,true)
		draw_part("BaggageRack")
		var n=3 if j<2 else 4
		for k in n:
			var at=q+X*width*((k+.56)/n-.5)+Z*7.
			var h=42.+5.*sin(float(k))
			box(at-Y*h*.36,Vector3(5.,h*.72,4.),WOOD)
			box(at-Y*h*.67,Vector3(9.,8.,7.),BRASS)
			hoop(at-Y*h,10.3,3.7,COPPER,.36,16,1.,0.,TAU,Basis(X,PI*.5))
			draw_part("PassengerGrip",null,at,["sway",.135,1.47+.043*k,.67*k+j*.91],false)
func umbrella():
	var q=p(219.,415.)
	var b=Basis(Z,.157)
	lathe(q,1.5,2.,22.,9,BRASS,W,0.,1.,0.,b)
	lathe(q+b.y*13.,2.,13.,81.,10,-1,SAFFRON,.64,1.,0.,b)
	for n in 7:
		var v=Vector3(cos(n*.898),0.,sin(n*.898))
		beam(q+b.y*19.,q+b.y*95.+v*13.,1.31,-1,COPPER,.19)
	beam(q+b.y*87.,q+b.y*116.,3.4,BRASS)
	hoop(q+b.y*116.+b.x*7.,7.,3.1,SAFFRON,.48,15,1.,PI,PI,Basis(X,PI*.5))
	draw_part("BorrowedUmbrella",null,q)
func near_wall():
	for span in [[-129.,691.],[907.,1722.]]:
		var x0=span[0];var x1=span[1]
		wall(x0,x1,756.,891.,-12.)
		mapped_front(x0,x1,705.,756.,865.,-26.)
		draw_part("NearBulkhead",mat_grade)
		var a=vertical(x0,756.,891.,-12.)
		var b=vertical(x1,756.,891.,-12.)
		var n=5
		for i in n:
			var c=a.lerp(b,(i+.5)/n)
			box(c+Y*15.-Z*30.,Vector3(a.distance_to(b)/n-11.,65.,30.),WOOD,Color("ebb8b1"),.22)
			for j in [-1,1]:
				var end=c+X*j*(a.distance_to(b)/n*.5-9.)-Z*13.
				beam(end,end+Y*46.,4.,BRASS)
				box(end+Y*45.,Vector3(8.,6.,8.),BRASS)
			beam(c+Y*37.-Z*14.-X*61.,c+Y*37.-Z*14.+X*61.,3.,BRASS)
			box(c+Y*8.-Z*31.,Vector3(a.distance_to(b)/n-7.,67.,19.),STEEL)
			box(c+Y*49.-Z*29.,Vector3(a.distance_to(b)/n-4.,4.,23.),BRASS)
		beam(a,b,8.,BRASS,W,0.,12.)
		for k in range(n+1):
			var c=a.lerp(b,float(k)/n)
			box(c,Vector3(11.,17.,19.),BRASS)
		pipe_between(a-Y*62.+Z*13.,b-Y*62.+Z*13.,5.8,PATINA,7)
		draw_part("NearSeatsAndHeating")
	for side in [-1,1]:
		var q=p(797.+side*104.,886.,-14.)
		box(q+Y*95.,Vector3(26.,190.,55.),STEEL)
		box(q+Y*99.+Z*27.,Vector3(13.,68.,4.),-1,WARM,.92)
		for h in [14.,61.,135.,186.]:box(q+Y*h,Vector3(30.,8.,59.),BRASS)
		glow(q+Y*97.+Z*31.,59.,WARM,.36)
	draw_part("OpenVestibule")

