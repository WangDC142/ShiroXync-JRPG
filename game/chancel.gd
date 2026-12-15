extends "res://game/hollow.gd"
## Cast brass and limestone in the apse. The lamps hang BETWEEN the arcade
## piers. No part of the shade or of the counterweights touches a shaft.
const CHAIN=Color("664442")
const TARNISH=Color("846049")
const SMOKE=Color("4f4240")
const HONEY=Color("f3c681")
const MICA=Color("8eb6c6")

func taper_socket(p,s,lit=true):
	turned(p,[[.0,.0,DARK_BRASS],[.0,.043,OILED],[.045,.058,BRASS,.065],
		[.086,.114,DARK_BRASS],[.105,.116,OLD_GOLD,.127],[.121,.106,SMOKE],[.112,.0]],8,s,PI/8.)
	var at=p+Y*.115*s
	var h=.183*s
	column(at,.055*s,.052*s,h,8,-1,Color("f4d9ad"),.37)
	column(at+Y*(h-.014*s),.054*s,.048*s,.016*s,8,-1,HONEY,.44)
	for i in 2:
		var a=1.1+i*2.57+p.x
		column(at+radial(a)*.052*s+Y*(.123+i*.018)*s,.009*s,.016*s,(.049-i*.018)*s,5,-1,Color("ffe5b7"),.46)
	if not lit:return
	var top=at+Y*h
	column(top,.009*s,.007*s,.031*s,5,-1,Color("51362d"))
	# Solid cores stay anchored to the wax in a side view. A small warm
	# halo supplies the flicker, without washing out the separate candles.
	turned(top,[[-.005,.0,HONEY,.97,-1],[.031,.029,Color("ffd482"),.96,-1],[.074,.033,LIT,1.,-1],[.148,.0]],6,s)
	glow(top+Y*.066*s,.243*s,Color("ffb550"),.683)
	glow(top+Y*.053*s,.46*s,Color("ff933a"),.157)

func candlestand(q,s=1.,tier=3,enabled=true):
	flush("ChoirRail")
	var big=tier==5
	var v=Basis(Y,(.1 if q.x>.0 else -.13)+(.056 if q.z< -16. else .0))
	var base=q+Y*.003
	var stem=base+Y*.02*s
	var metal=Color("8c6951")
	for j in (4 if big else 3):
		var dir=v*radial(j*TAU/(4. if big else 3.)+(.675 if big else .22))
		var foot=base+dir*.309*s
		var bend=base+(dir*.214+Y*.166)*s
		stitch(base+Y*.248*s,base+dir*.158*s+Y*.116*s,bend,.077*s,OILED,PATINA,.0,4)
		stitch(bend,foot+Y*.165*s,foot+Y*.032*s,.066*s,metal,PATINA,.02,4)
		turned(foot,[[.0,.0,OILED],[.0,.058,OILED],[.039,.061,BRASS,.09],[.062,.045,DARK_BRASS],[.085,.018]],6,s)
		touch(foot,.247*s,.196*s,.85)
	touch(q,.926*s,.73*s,.74)
	turned(stem,[[.081,.0,OILED],[.105,.054,metal],[.17,.104,DARK_BRASS],
		[.192,.115,BRASS,.082],[.221,.128,HONEY,.098],[.239,.098,OILED],
		[.268,.061,metal],[.361,.043,DARK_BRASS],[.395,.072,BRASS,.082],
		[.425,.088,TARNISH],[.527,.053,OLD_GOLD,.105],[.548,.046,DARK_BRASS],
		[.707,.046,TRIM],[.725,.072,OILED],[.764,.091,BRASS,.13],
		[.818,.098,TARNISH],[.867,.052,OILED],[1.033,.044,TRIM],[1.065,.061,OLD_GOLD,.151],[1.088,.033]],8,s,PI/8.)
	var branch_start=stem+Y*.769*s
	for j in (4 if big else 2):
		var sign_x=-1. if j%2==0 else 1.
		var outer=j<2
		var offset=X*(.463 if big and outer else .234)*sign_x
		offset+=Z*((-.135 if outer else .204) if big else .018)
		var dir=(v*offset).normalized()
		var at=stem+(v*offset+Y*(.894 if outer else .974))*s
		var knee=at-(dir*.094+Y*.111)*s
		stitch(branch_start,branch_start+dir*.152*s-Y*.087*s,knee,s*.044,DARK_BRASS,PATINA,.025,5)
		stitch(knee,at-Y*.125*s,at,s*.046,BRASS,PATINA,.041,5)
		if big:
			var tip=knee+Y*.039*s-dir*.068*s
			stitch(knee,tip-Y*.158*s,tip,.026*s,TRIM,PATINA,.071,5)
			rosette(tip,v,.029*s,.044*s,OLD_GOLD,.16)
		taper_socket(at,s*.855)
	taper_socket(stem+Y*1.054*s,s)
	light_patch(q+Y*.008,1.62*s,1.29*s,Color("ffaf69"),.187)
	if enabled:practical(q+Y*1.315*s,WARM,3.13,1.157)
	if big:barrier(q,.708*s,.588*s)
	var node=flush("FiveLights" if big else "VotiveLamp")
	node.set_meta("pedestal",q)
	node.set_meta("wicks",tier)

func pendant_lantern(p,s):
	turned(p,[[.0,.0,DARK_BRASS],[.0,.086,TARNISH],[.042,.122,OLD_GOLD,.115],
		[.062,.113,Color("ffe6a3"),.92,-1],[.258,.126,OILED],[.275,.154,BRASS,.127],
		[.304,.152,SMOKE],[.35,.087,DARK_BRASS],[.382,.036,OLD_GOLD,.156],[.414,.0]],6,s)
	for i in 6:
		var d=radial(i*TAU/6.)
		strut(p+(d*.117+Y*.049)*s,p+(d*.132+Y*.273)*s,.022*s,PATINA,CHAIN)
	glow(p+Y*.165*s,.413*s,Color("ffaf55"),.386)

func hanging_crown(post,side,k):
	flush("ColumnBay")
	var frame=post+Z*(-2.609 if k==0 else 2.609)
	var q=frame-X*side*2.244+Y*4.515
	var top=q+Y*1.831
	var r=.844
	var outline=r+.154
	for pillar in 5:
		var center=Vector2(6.882*side,10.1-5.218*pillar)
		assert(center.distance_to(Vector2(q.x,q.z))>outline+1.105)
	# The wrought-iron arm is fixed to the masonry above the row of banners.
	var anchor=frame+Y*5.124
	strut(anchor,anchor+Y*1.298,.115,22,Color("aba096"))
	strut(anchor+Y*1.238,top+X*side*.012,.12,22,Color("dec9a8"),.017,.123)
	stitch(anchor+Y*.49,anchor+Y*1.189,top+X*side*.075-Y*.024,.073,TRIM,PATINA,.068,8)
	turned(top-Y*.131,[[.0,.029,BRASS,.09],[.055,.11,OILED],[.128,.075,OLD_GOLD,.095],[.168,.056,DARK_BRASS],[.219,.0]],8)
	bar(top-Y*.112,q+Y*1.248,.026,.032,HAMMERED,SMOKE)
	circlet(q-Y*.037,r,.085,.11,DARK_BRASS,.027,16)
	circlet(q-Y*.042,r+.013,.114,.03,OLD_GOLD,.127,16)
	circlet(q+Y*.07,r+.006,.109,.022,TRIM,.107,16)
	for j in 8:
		var a=j*TAU/8.
		var d=radial(a)
		var at=q+d*(r-.043)
		if j%2==1:
			bar(at+Y*.096,q+Y*1.289,.019,.018,PATINA,BRASS,.097,5)
			pendant_lantern(at+Y*.084,.887)
		else:
			taper_socket(at+Y*.071,.983)
		bar(at-Y*.04,at-Y*.145,.014,.021,PATINA,BRASS,.127,5)
		rosette(at-Y*.172,Basis(Y,a),.043,.079,HONEY,.247)
	glow(q+Y*.35,r*1.51,Color("ff943e"),.203)
	practical(q+Y*.222,Color("ffac64"),5.528,2.461)
	var hoop=flush("HangingCrown")
	hoop.set_meta("lamp_center",q)
	hoop.set_meta("lamp_radius",outline)


func reliquary_pier(p):
	var pale=Color("a39083")
	var ash=Color("65575c")
	var shaft=Color("776056")
	var band=Color("956f52")
	turned(p,[[.0,.0,OILED],[.0,.287,ash],[.102,.278,pale],[.14,.257,OILED],
		[.18,.258,band],[.228,.223,shaft],[.432,.218,BRASS,.061],[.468,.232,OILED],
		[.5,.207,OLD_GOLD,.116],[.533,.18,shaft],[.627,.147,LACQUER,.006,SPLIT_WOOD],
		[1.428,.138,TRIM],[1.462,.153,CHAIN],[1.567,.155,OLD_GOLD,.079],[1.6,.144,LACQUER,.006,SPLIT_WOOD],
		[2.187,.139,TRIM],[2.223,.182,DARK_BRASS],[2.266,.191,OLD_GOLD,.13],
		[2.303,.162,shaft],[2.479,.294,BRASS,.069],[2.505,.298,OILED],
		[2.577,.28,OLD_GOLD,.079],[2.618,.29,DARK_BRASS],[2.677,.29,SMOKE],[2.677,.0]],8,1.,PI/8.)
	for j in 8:
		var b=Basis(Y,j*PI*.25)
		var axis=b.z
		box(p+axis*.129+Y*1.407,Vector3(.041,1.551,.043),PATINA,TRIM.darkened(.12 if j%2 else .0),.01,b)
		stitch(p+axis*.16+Y*2.235,p+axis*.167+Y*2.374,p+axis*.326+Y*2.481,.058,BRASS,PATINA,.044,4)
		if j%2==0:
			var gem=p+axis*.154+Y*1.521
			rosette(gem,b,.061,.122,OLD_GOLD,.115)
			rosette(gem+axis*.019,b,.038,.081,MICA,.267)
			box(p+axis*.207+Y*.331,Vector3(.108,.167,.025),HAMMERED,CHAIN,.026,b)
			rosette(p+axis*.226+Y*.335,b,.03,.063,BRASS,.093)
	touch(p,.91,.763,.83)
	flush("ChancelColumn").set_meta("foot",p)

func pointed_rib(at,b,w,h,bars=3):
	# Double shell, cut-through arches with pendant lancets. All four
	# elevations meet the column capitals, including both shorter sides.
	var reach=w*2./float(bars)
	for i in bars:
		var center=at+b.x*(-w+reach*(i+.5))
		var left=center-b.x*reach*.493;var right=center+b.x*reach*.493
		var tip=center+Y*h
		var shadow=OILED.darkened(.18)
		for end in [left,right]:
			var bend=end.lerp(tip,.05)+Y*h*.684
			stitch(end,bend,tip,.103,shadow,SPLIT_WOOD,.0,6)
			stitch(end+b.z*.068,bend+b.z*.068,tip+b.z*.068,.037,BRASS,PATINA,.09,7)
			stitch(end+b.z*.062-Y*.069,bend+b.z*.062-Y*.072,tip+b.z*.062-Y*.096,.021,TRIM,PATINA,.087,6)
		if i>0:
			turned(left-Y*.189,[[.0,.0,OLD_GOLD,.086],[.077,.049,BRASS],[.127,.023,DARK_BRASS],[.212,.057,TRIM],[.383,.044,OILED],[h+.345,.04]],6)
			rosette(left+b.z*.066,b,.046,.096,HONEY,.158)

func sanctuary_basin(p):
	# The raised rim folds back down into the hollow. At a high camera
	# angle the inner glaze and the recessed fire bed are both visible.
	var rock=Color("998379")
	var soot=Color("57474c")
	var radius=.686
	turned(p,[[.0,.0,OILED],[.0,.653,soot],[.076,.655,BRASS,.073],[.112,.642,rock],
		[.184,.582,soot],[.226,.568,TRIM,.055],[.256,.581,rock,.012,CUT_STONE],
		[.524,.56,BRASS,.069],[.556,.604,CHAIN],[.628,.586,OLD_GOLD,.148],
		[.662,.573,rock],[.722,.51,soot],[.746,.389,DARK_BRASS],[.809,.366,TRIM,.049],
		[.838,.371,soot],[.994,.606,rock,.026,HAMMERED],[1.093,radius,BRASS,.088],
		[1.13,.716,DARK_BRASS],[1.194,.737,OLD_GOLD,.137],[1.226,.714,Color("deb98b"),.066],
		[1.215,.595,Color("6a727c"),.088],[1.093,.53,Color("4f6a93"),.152],[1.024,.37,Color("5e9fe7"),.514],[1.024,.0]],12,1.,PI/12.)
	for j in 12:
		var b=Basis(Y,j*PI/6.)
		var d=b.z
		var medallion=p+d*.578+Y*.595
		var gold=OLD_GOLD if j%3==0 else BRASS
		rosette(medallion+d*.019,b,.11,.171,CHAIN,.024)
		rosette(medallion+d*.057,b,.084,.124,gold,.118)
		rosette(medallion+d*.093,b,.046,.076,GLAZE,.5 if j%3==0 else .305)
		var slope=p+d*.402+Y*.852
		stitch(slope,slope+d*.199+Y*.073,slope+d*.298+Y*.274,.036,TRIM,PATINA,.088,5)
		var foot=p+radial((j+.5)*PI/6.)*.554
		bar(foot+Y*.218,foot+Y*.525,.028,.036,PATINA,TRIM,.07,5)
		if j%3==0:
			var claw=p+d*.681+Y*1.023
			turned(claw,[[.0,.029,CHAIN],[.102,.086,BRASS,.112],[.171,.054,OLD_GOLD,.11],[.251,.0]],6)
	touch(p,1.916,1.724,.783)
	circlet(p+Y*.015,.802,.032,.021,TRIM,.146,16)
	var node=flush("Basin")
	node.set_meta("hollow",true)
	var fire=p+Y*1.597
	effect(fire+Z*.062,Vector2(1.193,1.353),Color("779fff"),.974,5)
	effect(fire+Y*.492,Vector2(1.16,1.614),Color("b3dfff"),.81,9)
	glow(fire+Z*.23,2.437,Color("456fff"),.337)
	glow(fire,.963,Color("a9edff"),.608)
	practical(fire+Z*.14,Color("80b0ff"),4.24,2.128)
	light_patch(p+Y*.01,3.42,3.041,Color("638df8"),.25)
	flames.append(fire)

func crown_point(origin,b,w,d,u,t):
	# The concave hip rises into an octagonal lantern. Raised corners cast
	# recognisable stepped shadows on the beams below the tiled courses.
	var size=1.-t*.901
	var flared=pow(absf(u),3.5)*.204
	var brow=(1.-absf(u))*(.356 if w>d else .164)
	var up=3.333+1.314*(.282*t+.718*t*t)+(flared+brow)*(1.-t)
	return origin+b.z*d*size+b.x*w*size*u+Y*up

func shrine_roof(p):
	var tiles=[Color("554e5b"),Color("595462"),Color("696071"),Color("645864")]
	for side in 4:
		var b=Basis(Y,side*PI*.5)
		var w=1.827 if side%2==0 else 1.341
		var d=1.341 if side%2==0 else 1.827
		var count=16 if side%2==0 else 12
		for j in count:
			var left=2.*j/count-1.;var right=2.*(j+1)/count-1.
			var a=crown_point(p,b,w,d,left,.0)
			var e=crown_point(p,b,w,d,right,.0)
			var l=a;var r=e
			for step in range(1,8):
				var t=step/7.
				var u=crown_point(p,b,w,d,left,t)
				var v=crown_point(p,b,w,d,right,t)
				var n=(u-l).cross(r-l).normalized()
				if n.y<.0:n=-n
				var colour=tiles[(j*7+step*3+side)%4]
				var size=Vector2(w*2./count,.252)
				quad(l,r,v,u,LAPPED,colour,.013,size,n,Vector2(j*size.x,(step-1)*size.y))
				quad(l-Y*.089,u-Y*.089,v-Y*.089,r-Y*.089,SPLIT_WOOD,Color("423138"),.0,size,-n)
				if step<7:
					strut(u+Y*.002,v+Y*.002,.019,HAMMERED,Color("776764"),.018)
				if j%4==0:
					strut(l+Y*.017,u+Y*.017,.064 if j==0 else .047,PATINA,TRIM,.058)
					if j==0:strut(l+Y*.053,u+Y*.053,.023,PATINA,OLD_GOLD,.138)
				l=u;r=v
			strut(a-Y*.075,e-Y*.075,.142,SPLIT_WOOD,LACQUER)
			strut(a+b.z*.058-Y*.115,e+b.z*.058-Y*.115,.048,PATINA,BRASS,.092)
			strut(a+b.z*.041-Y*.018,e+b.z*.041-Y*.018,.052,PATINA,OLD_GOLD,.06)
			if j%2==0:
				var post=a-Y*.118+b.z*.061
				bar(post,post-Y*.141,.032,.013,PATINA,TRIM,.027,5)
				rosette(post-Y*.159,b,.037,.082,OLD_GOLD,.087)
		# Carved tie beams leave daylight between each successive rib.
		var support=1.154 if side%2==0 else .851
		var span=.851 if side%2==0 else 1.154
		var tie=p+b.z*span+Y*3.017
		strut(tie-b.x*(support+.168),tie+b.x*(support+.168),.192,SPLIT_WOOD,LACQUER,.021,.207)
		strut(tie-b.x*(support+.213)+Y*.039+b.z*.109,tie+b.x*(support+.213)+Y*.039+b.z*.109,.036,PATINA,BRASS,.141)
		pointed_rib(tie-Y*.393,b,support,.453,3 if side%2==0 else 2)
		for k in [-1.,1.]:
			var leg=tie+b.x*support*k
			var corner=p+(b.x*w*k+b.z*d)*.985+Y*3.456
			stitch(leg-Y*.122,leg+Y*.18+b.z*.311,corner,.135,LACQUER,SPLIT_WOOD,.025,5)
			var center=crown_point(p,b,w,d,.0,.0)
			stitch(leg,leg+b.z*.074+Y*.245,center-Y*.139,.097,TRIM,PATINA,.052,6)
		if side%2==0:
			var peak=p+b.z*1.045+Y*4.196
			var gable=p+b.z*1.411+Y*3.407
			for sign_x in [-1.,1.]:
				var wing=gable+b.x*.769*sign_x-Y*.113
				var ridge=gable+b.x*.495*sign_x+Y*.037-b.z*.014
				var peak_face=peak+b.z*.319
				var beyond=peak-b.z*.342-Y*.109
				var rail=wing-b.z*.519+Y*.258
				quad(wing,peak_face,beyond,rail,LAPPED,Color("554758"),.034,Vector2(1.05,.62), (b.x*sign_x*.6+Y).normalized())
				stitch(wing,ridge,peak_face,.087,OILED,SPLIT_WOOD,.024,9)
				stitch(wing+b.z*.042,ridge+b.z*.063,peak_face+b.z*.053,.044,OLD_GOLD,PATINA,.134,9)
				stitch(wing-Y*.061,ridge-Y*.082,peak_face-Y*.154,.04,TRIM,PATINA,.105,9)
				strut(peak_face,beyond,.062,PATINA,BRASS,.113)
				for k in 4:
					var u=(k+.51)/4.
					var toe=gable+b.x*sign_x*(.143+.136*k)-Y*(.154+.012*k)
					var tip=toe+Y*(.122+.578*pow(1.-u,1.63))-b.z*.03
					bar(toe,tip,.024,.032,PATINA,TRIM,.106,5)
					rosette(toe,b,.026,.064,OLD_GOLD,.16)
			var roundel=gable+Y*.276
			circlet(roundel,.171,.035,.069,OILED,.04,12,.0,b*Basis(X,PI*.5))
			circlet(roundel+b.z*.069,.15,.029,.018,OLD_GOLD,.177,12,.0,b*Basis(X,PI*.5))
			for i in 8:
				var ray=b.x*sin(i*PI*.25)+Y*cos(i*PI*.25)
				bar(roundel+b.z*.061,roundel+b.z*.061+ray*(.149 if i%2 else .204),.026,.011,PATINA,BRASS,.133,5)
			rosette(roundel+b.z*.097,b,.054,.085,Color("93bccf"),.258)
			var seal=crown_point(p,b,w,d,.0,.0)+b.z*.096-Y*.413
			for j in 8:
				var norm=b.x*cos(j*PI*.25)+Y*sin(j*PI*.25)
				strut(seal+norm*.07,seal+norm*(.313 if j%2==0 else .239),.042,PATINA,BRASS,.092)
			circlet(seal,.163,.036,.045,OLD_GOLD,.083,12,.0,b*Basis(X,PI*.5))
			rosette(seal+b.z*.058,b,.069,.112,Color("82c4e0"),.307)
		var eave=crown_point(p,b,w,d,1.,.0)
		turned(eave-Y*.091,[[.0,.0,CHAIN],[.039,.095,TRIM],[.119,.084,BRASS,.116],[.167,.066,OLD_GOLD,.184],[.289,.0]],8)
	turned(p+Y*4.599,[[.0,.19,DARK_BRASS],[.075,.247,BRASS,.087],[.131,.215,CHAIN],
		[.225,.133,OLD_GOLD,.115],[.279,.141,SMOKE],[.329,.052,BRASS,.182],[.394,.031,DARK_BRASS],[.485,.0]],8)
	var crest=p+Y*5.138
	circlet(crest-Z*.019,.174,.036,.038,TRIM,.097,12,.0,Basis(X,PI*.5))
	for j in 8:
		var d=X*cos(j*PI*.25)+Y*sin(j*PI*.25)
		var r=.276 if j%2==0 else .151
		bar(crest,crest+d*r,.048,.013,PATINA,OLD_GOLD,.137,5)
	rosette(crest+Z*.036,Basis.IDENTITY,.074,.113,GLAZE,.47)
	var crown=flush("HippedRoof")
	crown.set_meta("hipped",true)
