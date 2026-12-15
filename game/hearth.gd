extends "res://game/sculpture.gd"
## The camp is visible from above and from either approach. The pot, soup,
## trestle, logs, bent hoop, embers and hearth stones have independent volumes.
const BIRCH=Color("685248")
const CHAR=Color("413437")
const GRIP=Color("3a3742")
const ORE=Color("666375")
const RUST=Color("86594a")
const ENDS=Color("ba9070")

func billet(a,b,r,seed,snowy=true,burnt=false):
	var run=b-a
	var basis=spoke_basis(run)
	var length=run.length()
	var n=9
	var head=PI*seed*.12
	var bark=Color("5a4548") if not burnt else Color("30252a")
	var heart=ENDS if not burnt else Color("c56738")
	for j in n:
		var d=basis*radial(head+j*TAU/n)
		var e=basis*radial(head+(j+1)*TAU/n)
		var normal=(d+e).normalized()
		var shade=bark.lightened(.033*(posmod(j*3+seed,5)))
		var start=a+d*r;var end=b+d*r*.938
		var next=a+e*r;var tip=b+e*r*.938
		quad(start,end,tip,next,SPLIT_WOOD,shade,.012,Vector2(length,r*.69),normal)
		if j%3==0:
			var ridge=normal*(r*.896)
			strut(a+ridge+run*.056,b+ridge*.997-run*.032,.022,SPLIT_WOOD,CHAR if j%2 else shade.lightened(.18))
		if snowy and normal.y>.42:
			var shortness=(.008+.038*posmod(j+seed,3))
			var snow_start=start+run*shortness
			var snow_end=end-run*(.041+.022*posmod(j*7+seed,5))
			var offset=Y*(.032+.012*posmod(seed+j,3))
			var left=next+run*shortness
			var right=tip-run*(.041+.022*posmod(j*7+seed,5))
			quad(snow_start+offset,snow_end+offset,right+offset,left+offset,SNOW,Color("dde0f1"),.075,Vector2(length,.2),normal)
			quad(snow_start,snow_start+offset,left+offset,left,SNOW,Color("aeccdf"),.023,Vector2(.063,r),-basis.y)
			quad(snow_end,right,right+offset,snow_end+offset,SNOW,Color("b5d6df"),.037,Vector2(r,.043),basis.y)
			quad(snow_start,snow_end,snow_end+offset,snow_start+offset,SNOW,Color("b5c6e4"),.037,Vector2(length,.062),d)
			quad(left,left+offset,right+offset,right,SNOW,Color("bccee9"),.033,Vector2(.052,length),e)
	for sign_y in [-1.,1.]:
		var face=a if sign_y<.0 else b
		var local=basis if sign_y>.0 else basis*Basis(X,PI)
		turned(face,[[.0,1. if sign_y<.0 else .938,bark],[.007,.83,heart,.076],
			[.012,.648,heart.darkened(.271),.041],[.015,.567,heart,.083],
			[.022,.349,heart.darkened(.263),.04],[.024,.261,heart.lightened(.09),.053],
			[.033,.082,bark],[.036,.0]],n,r,head if sign_y>.0 else PI-head,local,CUT_STONE)
		var split=local*radial(head*2.1)
		strut(face+local.y*r*.047+split*r*.312,face+local.y*r*.047+split*r*.863,.017,CUT_STONE,CHAR)

func woodpile(q,side):
	var frame=Basis(Y,side*.214)
	for j in 3:
		var at=q+frame*Vector3([-.177,.159,-.01][j],[.166,.159,.426][j],[.084,-.083,.0][j])
		var b=frame*Basis(Y,(j-1)*.031)
		var reach=.578-.038*j
		billet(at-b.z*reach,at+b.z*reach,[.178,.164,.159][j],j+3*side,true)
	touch(q,1.16,1.806,.88)
	flush("BirchStack").set_meta("timber",3)

func cairn(p,index):
	# Thirteen irregular river stones bedded in the ash, with soot on the
	# inner edge. The outer freeze line picks up a few broken patches of ice.
	var a=index*TAU/13.
	var b=Basis(Y,a)
	var size=.206+.019*sin(index*1.9)
	var pale=[Color("746568"),Color("585262"),Color("71676b"),Color("615463")][index%4]
	var pos=p+b.z*(.701+sin(index*4.)*.033)-Y*.013
	var h=.18+(.046*cos(index*1.33))
	var shape=b*Basis(Z,.125*sin(index*2.))
	var profile=[[.0,.0,CHAR],[.0,.84,pale.darkened(.28)],[.45,1.01,pale],[.819,.854,pale.lightened(.106)],[1.,.54,pale],[1.,.0]]
	for v in profile:v[0]*=h;v[1]*=size
	turned(pos,profile,7,1.,.352*index,shape,CUT_STONE)
	if posmod(index,3)==1:
		var spot=pos+shape.y*h+shape.z*.046
		column(spot-Y*.032,.099,.059,.056,6,SNOW,Color("c4d5e6"),.039,shape)
	touch(pos+Y*.016,.561,.538,.718)

func firebed(q):
	turned(q+Y*.004,[[.0,.84,CHAR],[.018,.754,Color("46373c")],[.057,.53,Color("682e21"),.19],[.079,.417,Color("ce4821"),.52],[.086,.0]],16,1.,.12,Basis.IDENTITY,CUT_STONE)
	for j in 13:cairn(q,j)
	for i in 6:
		var b=Basis(Y,i*TAU/6.+.31)
		var start=q+b.z*.582+Y*.137
		var end=q-b.x*.096+Y*(.197+.051*(i%2))
		billet(start,end,.084+i*.003,i,false,true)
		strut(start+Y*.071-b.z*.091,end+Y*.061,.033,-1,Color("fe7632"),.818)
	for j in 16:
		var ember=q+radial(j*TAU/16.)*(.287+.126*sin(j*2.62))+Y*(.118+.036*cos(j*3.13))
		box(ember,Vector3(.112,.079,.081),-1,Color("ec5522") if j%3 else Color("ffaf41"),.76,Basis(Y,j*1.823))
	var hot=q+Y*.493+Z*.235
	effect(hot,Vector2(.829,.733),WARM,.923,1)
	effect(q+Vector3(-.247,.409,-.088),Vector2(.627,.561),WARM,.846,1)
	effect(q+Vector3(.258,.39,-.167),Vector2(.47,.538),WARM,.821,1)
	effect(hot+Y*.566,Vector2(1.23,1.464),Color("ffdc86"),.888,9)
	glow(hot+Z*.152,.881,Color("ffac53"),.411)
	glow(hot+Z*.136,2.171,Color("ff923a"),.244)
	glow(hot,3.337,Color("eb9544"),.107)
	light_patch(q+Y*.016,4.614,3.796,Color("ff9a49"),.218)
	touch(q,2.616,2.107,.902)
	flames.append(hot)
	practical(q+Vector3(-.088,.484,.341),Color("ff9d60"),3.65,1.36)
	flush("RiverstoneRing").set_meta("coals",13)

func trestle(p,side):
	var center=p+X*.977*side
	for z in [-1.,1.]:
		var foot=center+Vector3(.053*side,-.031,z*.526)
		var tip=center+Vector3(-.082*side,1.823,-z*.117)
		var vec=tip-foot
		var b=spoke_basis(vec)
		var wood=Color("735540") if z>0. else Color("57413b")
		bar(foot,tip,.087,.058,SPLIT_WOOD,wood,.009,8)
		var end=tip+vec.normalized()*.022
		bar(tip,end,.066,.057,SNOW,Color("cfdaed"),.087,7)
		for j in [0,1,2,3]:
			var t=[.112,.343,.786,.877][j]
			var band=foot+vec*t
			var r=.105-t*.039
			column(band-b.y*.026,r,r,.069,8,HAMMERED,GRIP,.037,b)
			column(band-b.y*.029,r+.005,r+.004,.016,8,HAMMERED,ORE,.079,b)
		for i in 3:
			var at=foot+vec*(.424+i*.023)
			column(at,.084,.085,.032,8,SPLIT_WOOD,Color("9c7b58"),.019,b)
		touch(foot+Y*.034,.486,.415,.811)
		box(foot+Y*.064,Vector3(.214,.173,.239),CUT_STONE,FLINT,.055,Basis(Y,z*.36))
	var pin=center-X*side*.064+Y*1.607
	for j in 4:
		column(pin+Y*(.038*(j-2)),.133,.131,.036,9,SPLIT_WOOD,Color("917057"),.019)
	var beam=center+Y*.513+X*side*.018
	bar(beam-Z*.383,beam+Z*.383,.043,.05,SPLIT_WOOD,BIRCH,.039)
	strut(center+Vector3(-.102,1.575,.14),center+Vector3(.103,1.694,.141),.047,SPLIT_WOOD,ENDS,.04)
	strut(center+Vector3(.103,1.575,.145),center+Vector3(-.102,1.694,.145),.039,SPLIT_WOOD,ENDS,.04)

func copper_stew(q):
	var bowl=q+Y*.686
	var rim=Color("915137")
	var copper=Color("804534")
	var soup=Color("a84621")
	turned(bowl,[[.0,.0,GRIP],[.016,.241,Color("4a3536")],[.067,.348,Color("674038")],
		[.172,.421,copper],[.294,.454,copper],[.414,.424,RUST],[.47,.379,GRIP],
		[.498,.38,rim,.048],[.52,.443,Color("754232")],[.556,.452,Color("ab7053"),.077],
		[.578,.431,rim,.087],[.581,.37,Color("422f37")],[.493,.357,soup,.19],
		[.49,.0]],16,1.,PI/16.,Basis.IDENTITY,HAMMERED)
	circlet(bowl+Y*.389,.444,.033,.032,rim,.066,16,PI/16.)
	circlet(bowl+Y*.123,.412,.039,.038,Color("59393a"),.013,16,PI/16.)
	for j in 10:
		var dir=radial(j*TAU/10.)
		var at=bowl+Y*.348+dir*.441
		bar(at,at+dir*.028,.024,.021,HAMMERED,BRASS,.091,6)
	for j in 7:
		var at=bowl+Y*.496+radial(j*2.7)*(.196+.068*sin(j))
		box(at,Vector3(.065,.013,.047),-1,[Color("e7b056"),Color("ede1ac"),Color("8f9e57")][j%3],.243,Basis(Y,j*.391))
	var axis=Basis(Y,-.235)
	for side in [-1.,1.]:
		var anchor=bowl+Y*.431+axis.x*side*.392
		var link=anchor+axis.x*.084*side
		bar(anchor-axis.x*side*.045,link,.068,.048,HAMMERED,GRIP,.036)
		var knot=bowl+Y*.91
		stitch(link,link+Y*.498,knot,.043,GRIP,HAMMERED,.061,9)
		circlet(link+Y*.042,.068,.032,.048,ORE,.061,8,.0,axis*Basis(X,PI*.5))
	var center=q+Y*1.669
	circlet(center-X*.036,.094,.034,.072,GRIP,.035,10,.0,Basis(Z,-PI*.5))
	circlet(center-Y*.088-Z*.019,.069,.024,.038,ORE,.113,8,.0,Basis(X,PI*.5))
	mist(bowl+Vector3(.063,.881,-.079),.592,1.056,.252)
	mist(bowl+Vector3(-.139,.993,.019),.363,1.115,.153)
	flush("SuspendedKettle").set_meta("pot_bottom",bowl)

func firepit(q):
	# Keep all unrelated seeded pine and ice placements stable.
	for j in 11:rng.randf()
	flush("CampGround")
	firebed(q)
	for side in [-1.,1.]:trestle(q,side)
	var pole=q+Y*1.694
	bar(pole-X*1.137,pole+X*1.137,.056,.061,HAMMERED,Color("494855"),.034,10)
	for side in [-1.,1.]:
		var p=pole+X*side*1.116
		bar(p-X*.031,p+X*.031,.083,.083,HAMMERED,ORE,.091,8)
		for j in 3:
			var start=pole+X*(.68+.054*j)*side
			bar(start,start+X*.038*side,.073,.073,HAMMERED,TRIM,.043,8)
	flush("CampTrestles").set_meta("supports",4)
	copper_stew(q)
	for side in [-1.,1.]:
		woodpile(q+X*side*1.548+Z*.144,side)
