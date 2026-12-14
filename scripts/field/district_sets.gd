extends "res://scripts/field/set_kit.gd"
## All ten districts share a surveyed, fully modelled skyline and local materials.
const BLOCKS={
	9:preload("res://scripts/field/diner_set.gd"),
	8:preload("res://scripts/field/coach_set.gd"),
	7:preload("res://scripts/field/archive_set.gd"),
	6:preload("res://scripts/field/engine_set.gd"),
	5:preload("res://scripts/field/echo_set.gd"),
	4:preload("res://scripts/field/sink_set.gd"),
	3:preload("res://scripts/field/canal_set.gd"),
	2:preload("res://scripts/field/platform_set.gd")
}
func build(data):
	var model=BLOCKS[data.area].new() if BLOCKS.has(data.area) else self
	model.bind(data)
	model.undercity()
	if model!=self:model.compose()
	else:
		match district:
			0:precinct()
			1:market()
			_:assert(false,"No scene for district")
	model.accessories()
	model.district_lights()
	model.stage_light()
	model.root.set_meta("triangles",model.cnt)
	return model.root

func precinct():
	# Octagonal marble nave. The window bays are open to the elevated railway.
	course(-360.,1927.,298.,1194.,-.52,-.52)
	draw_part("PorcelainFloor",mat_grade)
	var center=p(793.,433.)
	var spin=PI*.5
	for r in [216.,221.,274.,278.]:
		hoop(center+Y*.67,r,2.2 if r!=221. else 5.,COPPER,.27,56,.925)
	for n in 24:
		var phi=n*TAU/24.
		var v=Vector3(cos(phi),0.,sin(phi)*.925)
		inlay(center+v*224.,center+v*(271. if n%3==0 else 238.),3.,EDGE if n%3 else COPPER)
	for side in [-1,1]:
		for gap in [230.,237.,244.]:
			var a=p(793.+side*gap,518.);var b=p(793.+side*gap,986.)
			inlay(a,b,3.7 if gap==237. else 1.6,Color("bc9263"))
		for y in [573.,587.,880.,887.]:
			inlay(p(793.+side*238.,y),p(793.+side*764.,y),4. if y==587. else 2.)
		var a=p(793.+side*137.,970.)
		var b=p(793.+side*640.,970.)
		rail(a,b,44.,7,4.,STEEL,true)
		for j in 3:
			var at=a.lerp(b,float(j)/2.)
			box(at+Y*22.,Vector3(27.,54.,27.),STONE)
			bollard(at+Y*46.,47.,WARM,16.)
			box(at-Y*75.,Vector3(33.,150.,33.),STEEL)
		var q=p(793.+side*486.,975.)
		# Terraced foreground pilasters and copper capstone, behind the cutaway.
		for row in [[0.,49.,46.,91.],[91.,42.,33.,92.],[183.,33.,48.,13.]]:
			lathe(q+Y*row[0],row[1],row[2],row[3],8,STONE)
		lathe(q+Y*198.,49.,54.,9.,8,BRASS)
		lathe(q+Y*207.,47.,34.,15.,8,STEEL)
		bollard(q+Y*223.,76.,WARM,18.)
	draw_part("InlaidMarbleAndCutaway")
	for j in range(-2,3):
		var q=p(793.+j*202.,300.)
		prop("archbay",q,Vector3(1.035,1.24,1.))
		if j in [-2,2]:prop("control",q+Z*19.,.93)
	for side in [-1,1]:
		var x=793.+side*656.
		var q=p(x,342.)
		box(q+Y*224.-Z*71.,Vector3(481.,452.,131.),BRICK,Color("afb5bc"))
		for j in 3:
			var start=q+X*((j-1)*156.)
			prop("control",start,Vector3(1.09,1.49,1.))
		for j in range(3):
			var at=q+Y*(41.+j*128.)
			box(at,Vector3(477.,17.,12.),STEEL)
			box(at+Y*5.+Z*8.,Vector3(474.,2.3,2.),-1,COPPER,.36)
		var rear=p(793.+side*823.,342.)
		var fore=p(793.+side*823.,993.)
		for j in 6:
			var piece=rear.lerp(fore,(j+.5)/6.)
			prop("archbay",piece,Vector3(1.095,1.11,1.),-side*PI*.5)
		for j in [0,2,4]:
			var at=rear.lerp(fore,float(j)/6.)-X*side*25.
			for a in [[0,49,42,30],[30,38,30,27],[57,30,28,268],[325,31,42,24]]:
				lathe(at+Y*a[0],a[1],a[2],a[3],10,STONE)
			bollard(at-X*side*32.+Y*165.,74.,WARM,18.)
		prop("bureau",p(793.+side*559.,734.),1.21,-side*.1)
		prop("bureau",p(793.+side*418.,748.),.86,side*.18)
		contact(p(793.+side*514.,746.),371.,174.,.9)
		prop("ticket",p(793.+side*680.,808.),1.12,side*-.25)
		foliage_tree(p(793.+side*701.,679.),159.,false,true)
	# Overhung pharmacy, cold lift and first floor archive balcony.
	prop("bureau",p(178.,455.),1.15,.16)
	prop("control",p(179.,406.),1.16)
	prop("bureau07",p(792.,309.)+Y*300.+Z*8.,1.48)
	prop("archives",p(545.,349.)+Y*146.,.73)
	prop("ticket",p(536.,345.),.83)
	for x in [380.,1197.,1320.]:
		var q=p(x,364.)
		bollard(q,116.,WARM,17.)
		lamp(q+Y*96.,96.,WARM,16.)
		contact(q,117.,72.)
	var track=p(805.,120.,-221.)
	for k in [-1,1]:beam(track-X*1480.+Z*k*23.,track+X*1480.+Z*k*23.,8.,STEEL)
	prop("tram",track+Y*3.,.62,0.,["travel",1.72,38.,.39],false)
	draw_part("ServiceBalconies")
	var lift=p(1463,445)
	for k in [-1,1]:
		var a=lift+X*76.*k
		box(a+Y*125.,Vector3(12,250,14),STEEL)
		box(a+Y*125.+Z*8.,Vector3(3.4,194,1.9),-1,COPPER)
	for j in 2:
		var q=lift+X*(-33. if j==0 else 33.)+Y*110.+Z*9.
		box(q,Vector3(66.,220.,6.),PATINA,Color("8b9da4"))
		box(q+Z*3.6+Y*4.,Vector3(50.,162.,4.),ENAMEL)
		box(q+Z*6.+Y*54.,Vector3(6.,34.,1.7),-1,ICE,1.)
		box(q+Z*6.+Y*33.,Vector3(6.,3.,1.7),-1,ICE,1.)
		draw_part("LiftDoor"+str(j),null,q,["door",1460.,474.,-1. if j==0 else 1.,.634])
	var qlift=lift-Y*7.-Z*4.
	box(qlift+Y*120.-Z*45.,Vector3(228.,256.,75.),STEEL)
	prop("rail07",qlift+Y*251.+Z*3.,.84)
	for j in [-1,1]:
		var pillar=qlift+X*88.*j
		box(pillar+Y*116.,Vector3(29.,242.,45.),BRICK)
		box(pillar+Y*113.+Z*25.,Vector3(4.,189.,5.),-1,ICE,.75)
	draw_part("LiftHousing")
	plotter()
func plotter():
	var q=p(793,433,0.)
	var ellipse=.622
	contact(q,468.,337.,.85)
	for row in [[0,170,176,9,STEEL],[8,176,167,8,BRASS],[15,167,171,40,ENAMEL],[54,178,182,8,STEEL],[61,182,166,18,STEEL],[78,166,154,6,BRASS],[83,154,144,3,ENAMEL]]:
		lathe(q+Y*row[0],row[1],row[2],row[3],20,row[4],W,0.,ellipse,PI*.05)
	for n in 20:
		var a=TAU*(n+.5)/20
		var b=TAU*(n+1.5)/20
		var va=Vector3(cos(a),0.,sin(a)*ellipse)
		var vb=Vector3(cos(b),0.,sin(b)*ellipse)
		var bottom=q+va*173.
		var next=q+vb*173.
		beam(bottom+Y*16.,bottom+Y*60.,4.5,BRASS)
		beam(bottom.lerp(next,.17)+Y*19.,bottom.lerp(next,.83)+Y*19.,2.7,-1,WARM,.86)
		if n in [0,2,4,6,8,10,14,18]:
			var a0=q+va*198.+Y*63.;var a1=q+va*146.+Y*93.
			var b0=q+vb*198.+Y*63.;var b1=q+vb*146.+Y*93.
			_face(a1,b1,b0,a0,CRT,W,1.32,Y)
			for line in [[a0,b0],[b0,b1],[b1,a1],[a1,a0]]:beam(line[0],line[1],3.3,BRASS)
			_face(bottom+Y*15.,next+Y*15.,b0,a0,STEEL)
	hoop(q+Y*88.,138.,2.7,ICE,1.,56,ellipse)
	hoop(q+Y*88.,131.,1.1,BLUE,.87,56,ellipse)
	lathe(q+Y*86.,128.,128.,1.1,48,-1,Color("194359"),.82,ellipse)
	for i in 12:
		var rad=TAU*i/12.
		beam(q+Y*88.,q+Y*88.+Vector3(cos(rad)*126.,0,sin(rad)*126.*ellipse),1.26,-1,Color("427282"),.75)
	draw_part("TacticalDais",null,q)
	var pivot=q+Y*90.
	for i in 31:
		var rad=i*2.399
		var radius=18.+sqrt(float(i)/31.)*64.
		var at=pivot+Vector3(cos(rad),0.,sin(rad))*radius
		var high=rng.randf_range(22.,108.)*(1.12-radius*.006)
		var w=rng.randf_range(5.,14.)
		var hue=Color("6fcee1").lerp(Color("c7f1f4"),i%4*.14)
		box(at+Y*high*.5,Vector3(w,high,w*.85),-1,hue,.8)
		box(at+Y*high,Vector3(w+1.,1.4,w*.85+1.),-1,hue,1.73)
		if i%3==0:beam(at+Y*high,at+Y*(high+9.),.94,-1,ICE,1.7)
	for row in [[0,19,20,70],[70,13,13,51],[121,7,5,25],[144,1.1,1.1,26]]:
		lathe(pivot+Y*row[0],row[1],row[2],row[3],6,-1,ICE,.95)
	for a in [11,39,70,109]:
		hoop(pivot+Y*a,[109.,94.,83.,50.][[11,39,70,109].find(a)],1.28,ICE,1.61,44,1.,.37*a,PI*1.68)
	draw_part("CityProjection",mat_holo,pivot,["rotate_y",.24],false)
	glow(pivot+Y*55.,147.,Color("71dfe4"),.24)
	fx(q+Z*132.+Y*1.,Vector2(224,190),BLUE,.103,2,true)

func market():
	# The lantern district is built on two reclaimed viaducts. Their open edges
	# look over a service lane and the railway, six floors below.
	course(-198.,1875.,384.,791.,-.76,-.76)
	draw_part("RainPolishedSquare",mat_grade)
	deck=6
	course(-341.,1972.,239.,1406.,-268.,-268.)
	draw_part("Subgrade",mat_grade)
	deck=1
	course(647.,1302.,-76.,302.,101.69,101.69)
	wall_kind=17
	mapped_front(647.,1302.,302.,393.,390.,0.)
	steps(851.,1110.,300.,465.,102.,16,51.)
	draw_part("UpperPromenadeAndStoneStairs",mat_grade)
	var gate=p(988.,145.,102.)
	prop("clockgate",gate,.991)
	prop("rail07",gate+Y*119.-Z*86.,.64)
	var stone_top=p(982.,301.,102.)
	var stone_low=p(982.,465.)
	for side in [-1,1]:
		var top=stone_top+X*side*129.
		var toe=stone_low+X*side*180.
		var out=p(982.+side*329.,301.,102.)
		beam(top-Y*15.,toe-Y*15.,32.,BRICK,W,0.,26.)
		beam(top+Y*2.,toe+Y*2.,8.,STONE,W,0.,26.)
		rail(top,toe,48.,8,4.6,STEEL,true,ICE)
		rail(top,out,39.,4,4.3,STEEL,true,WARM)
		for j in range(4):
			var a=top.lerp(out,j/3.)
			box(a-Y*61.,Vector3(23.,125.,31.),BRICK)
			box(a-Y*9.,Vector3(31.,13.,39.),STONE)
		for cc in [top,toe]:
			lathe(cc,18.,15.,33.,8,STONE)
			bollard(cc+Y*29.,42.,WARM,18.)
			glow(cc+Y*71.,70.,WARM,.4)
		for j in range(2):
			var x=982.+side*(173.-j*56.)
			var a=p(x,471.);var b=p(x,785.)
			inlay(a,b,3.,GOLD if j else EDGE)
			inlay(a+X*6.,b+X*6.,1.2)
		for row in [520.,528.,702.,709.]:
			inlay(p(982.+side*179.,row),p(982.+side*904.,row),2.8,EDGE)
		for j in range(6):
			var x=982.+side*(199.+j*103.)
			var at=p(x,714.)
			box(at+Y*.42,Vector3(81.,1.1,14.),GRATE)
		var q=p(982.+side*230.,215.,102.)
		prop("ticket",q,.75,side*-.24)
		contact(q,98.,103.)
		q=p(982.+side*280.,181.,102.)
		foliage_tree(q,208.,false,true)
		q=p(982.+side*306.,273.,102.)
		prop("indicator",q,.78)
		glow(q+Y*94.,71.,WARM,.29)
		var cap=gate+X*side*155.+Y*205.+Z*24.
		glow(cap,113.,WARM,.29)
	for j in 16:
		var t=(j+1.)/16.
		var rise=stone_top.lerp(stone_low,t)+Y*6.6
		var width=lerpf(126.,176.,t)
		beam(rise-X*width,rise+X*width,2.3,STONE,W,0.,4.)
		for side in [-1,1]:
			box(rise+X*side*(width-13.)+Z*2.,Vector3(17.,2.9,4.),-1,WARM if j%3 else ICE,.95)
	draw_part("StationStairAndPromenade")
	# Shopfronts turn with the plan. The upper dwellings and the next row
	# stand on independent foundations behind the service alley.
	for row in [["repair",219.,474.,1.08,.12],["pharmacy",529.,416.,.982,-.095],["tenement",1286.,395.,.76,.18],["ramen",1517.,440.,1.17,-.115]]:
		var q=p(row[1],row[2])
		prop(row[0],q,row[3],row[4])
		contact(q+Z*15.,336.*row[3],119.,.85)
		box(q-Z*103.-Y*107.,Vector3(277.*row[3],212.,239.*row[3]),BRICK)
		glow(q+Y*(120.*row[3])+Z*69.,114.,WARM if row[0]!="repair" else ICE,.19)
	for row in [[-99.,476.,1.3,.49],[412.,243.,1.37,-.18],[1400.,169.,1.32,.12],[1797.,410.,1.1,-.49],[52.,180.,1.4,.02]]:
		var q=p(row[0],row[1],-53.)
		box(q-Y*251.-Z*137.,Vector3(305.,511.,284.),BRICK)
		prop("tenement",q,row[2],row[3])
	var deck_front=p(820.,790.)
	road_edge(deck_front-X*1047.,deck_front+X*1047.,38,28.,19.)
	for j in range(19):
		var q=deck_front+X*(j-9)*109.
		box(q-Y*103.,Vector3(109.,206.,31.),BRICK)
		box(q-Y*221.,Vector3(108.,33.,40.),STEEL)
		if j%3==0:box(q-Y*120.+Z*18.,Vector3(37.,230.,40.),STONE)
	for j in range(3):
		var q=p(115.+j*636.,1094.+j%2*49.,-143.)
		prop("tenement",q,1.22 if j!=1 else .998,.063*(1-j))
	for q in [p(73.,519.),p(420.,455.),p(645.,416.),p(1298.,430.),p(1640.,467.)]:
		foliage_tree(q,192. if q.x<700. else 219.,false,true)
	for x in [123.,796.,1128.,1621.]:
		twin_lamp(x,739. if x<532. or x>1129. else 784.,.91)
	for i in [-1,1]:
		var q=p(987.+i*313.,292.,102.)
		box(q-Z*299.-Y*115.,Vector3(45.,229.,663.),BRICK)
		rail(q,q-Z*494.,45.,8,5.,STEEL,true)
		var rack=p(984.+i*61.,173.,102.)
		beam(rack-Y*2.,rack+Y*49.,8.,STEEL)
		box(rack+Y*49.,Vector3(14.,6.,11.),-1,ICE,.86)
	draw_part("ArcadesPlantersAndStoneApron")
	var dial=gate+Y*191.+Z*50.
	beam(dial,dial+Vector3(0.,24.,0.),1.31,-1,RED)
	draw_part("MinuteHand",null,dial,["rotate_z",-.112],false)
	# High tram passes behind the gate. Lower traffic passes behind the guard rail.
	var tram=p(827,47,-321.)
	beam(tram-X*1180.-Y*11.,tram+X*1180.-Y*11.,5.,-1,IRON)
	beam(tram-X*1180.-Y*7.,tram+X*1180.-Y*7.,1.6,-1,ICE,.82)
	for j in range(10):
		var q=tram+X*(j-4.5)*163.-Y*13.
		beam(q,q-Y*286.,7.,STEEL)
		for side in [-1,1]:beam(q-Y*43.,q+X*side*53.,5.,STEEL)
		box(q-Y*9.,Vector3(23.,9.,8.),BRASS)
	draw_part("UpperTramway",null,Vector3.ZERO,[],false)
	prop("tram",tram,.54,0.,["travel",1.53,36.,.58],false)
	for row in [[130.,1486.,874.],[132.,1490.,808.]]:
		var top=p(row[0],row[2],-59.)
		var bottom=p(row[1],row[2],-59.)
		beam(top,bottom,7.,STEEL,W,0.,14.)
		beam(top+Y*3.8,bottom+Y*3.8,1.7,-1,ICE,.72)
	for i in 13:
		var at=p(132.+i*113.,877.,-58.)
		box(at+Y*43.,Vector3(9.,91.,15.),STEEL)
		box(at+Y*40.+Z*8.,Vector3(3.,43.,1.),-1,WARM,.83)
	draw_part("LowerPromenade")
	for side in [-1,1]:
		var start=p(840.+side*43.,790.)
		var end=p(840.+side*572.,790.)
		rail(start,end,47.,6,4.3,STEEL,true,ICE)
		var q=p(840.+side*601.,788.)
		bollard(q,62.,WARM,16.)
		rail(q,p(840.+side*731.,784.),47.,2,4.4,STEEL)
		shrub(p(840.+side*721.,796.),31.,Color("71855f"),true)
	draw_part("RainGardenParapet")
	for j in range(7):
		var hook=p(1416.+j*36.,476.)+Y*(121.+j%2*4.)
		var at=hook-Y*26.
		beam(hook,at,2.,-1,COAL)
		lantern(at,10.8,Color("f4a06c"))
		draw_part("PaperLantern"+str(j),null,hook,["sway",.058,1.03+.05*j,.54*j])
	var counter=p(1517,482)
	box(counter+Y*18.,Vector3(263.,42.,35.),WOOD)
	box(counter+Y*39.,Vector3(277.,6.,47.),WOOD)
	box(counter+Y*42.+Z*23.,Vector3(276.,1.8,4.),BRASS)
	for n in 5:
		var q=counter+X*((n-2)*52.)+Z*40.
		lathe(q,15.,13.,3.,12,STEEL);lathe(q+Y*3.,3.,3.,25.,8,BRASS)
		hoop(q+Y*10.,10.,1.95,COPPER,.15,12)
		lathe(q+Y*26.,16.,16.,4.,12,BRASS)
		lathe(q+Y*30.,17.,15.,5.,12,-1,Color("a55247"))
		contact(q,53.,36.)
	for j in 3:
		var q=counter+X*(44+j*34)+Y*43.
		bowl(q,14.)
		fx(q+Y*46.,Vector2(53.,82.),PORCELAIN,.41,1,false,j*1.72)
	for x in [137.,201.,299.]:
		var q=p(x,494.)
		crate(q,56.,true)
		screen_panel(q+Y*71.,54.,39.,.12 if x<199. else -.13)
	draw_part("NoodleBarAndTools")
	for row in [[216.,526.,BLUE],[1401.,527.,WARM],[999.,458.,ICE],[532.,474.,PINK]]:
		var pool=p(row[0],row[1],.34)
		fx(pool,Vector2(210.,302.),row[2],.099,2,true,.17*row[0])
	# A foreground cable hangs on a nearer depth plane. It never crosses the walk lane.
	for j in 2:
		var side=1. if j==0 else -1.
		var q=p(840.+side*781.,805.)
		lamp(q,184.,WARM,18.)
		var q2=p(840.+side*552.,825.)
		beam(q2,q2+Y*162.,7.,STEEL)
		wire(q+Y*166.,q2+Y*157.,27.,2.5,COAL)
		wire(q+Y*159.,q2+Y*148.,32.,1.65,COAL)
		for k in 4:
			var t=(k+.6)/4.
			var hook=q.lerp(q2,t)+Y*(155.-5.*t-105.*t*(1.-t))
			lantern(hook-Y*14.,10.5,WARM if k%2 else Color("faad79"))
	draw_part("StreetLights")

