extends "res://scripts/field/set_mesh.gd"
## Reusable model kit. Feet are true ground points; dimension values are centimetres.
func rail(a,b,h=46.,panels=4,width=5.,material=STEEL,lit=true,shade=WARM):
	var d=(b-a).normalized()
	var centre=(b+a)*.5
	var side=Y.cross(d).normalized()
	for j in range(panels+1):
		var q=a.lerp(b,float(j)/panels)
		if j==0 or j==panels:
			box(q+Y*(h*.5),Vector3(width*2.04,h,width*2.04),material)
			box(q+Y*4.,Vector3(width*2.75,8.,width*2.75),-1,IRON)
			box(q+Y*(h-3.),Vector3(width*2.4,7.,width*2.4),BRASS)
			if lit:box(q+Y*(h+1.5),Vector3(width*1.63,2.4,width*1.63),-1,shade,1.)
		else:
			beam(q,q+Y*h,width,material)
			box(q+Y*4.,Vector3(width*1.71,7.,width*1.71),-1,IRON)
		if j==panels:continue
		var next=a.lerp(b,float(j+1)/panels)
		if material==STONE:
			var toe=2 if h<36 else 3
			for k in range(toe):
				var at=q.lerp(next,(float(k)+.5)/toe)
				beam(at+Y*6.,at+Y*(h-5.),width*.84,material)
		else:
			var cap=width*.48
			beam(q+Y*h*.46,next+Y*h*.46,cap,-1,IRON)
			if lit and j%3==1:
				var cm=q.lerp(next,.5)+Y*(h-.28*width)+side*width*.5
				beam(cm-d*8.,cm+d*8.,width*.27,-1,shade,.92)
	beam(a+Y*h,b+Y*h,width*1.04,material,W,0.,width*1.22)
	beam(a+Y*(h+width*.53),b+Y*(h+width*.53),width*.13,-1,COPPER,.15,width*.85)
	beam(a+Y*6.,b+Y*6.,width*.78,material)
func bollard(q,h,clr=WARM,width=16.):
	box(q+Y*.43*h,Vector3(width,h*.86,width),STEEL)
	box(q+Y*4.,Vector3(width*1.28,8.,width*1.28),-1,COAL)
	box(q+Y*h*.61,Vector3(width*1.05,h*.13,width*1.05),BRASS)
	box(q+Y*h*.89,Vector3(width*.82,h*.21,width*.82),-1,clr,1.)
	box(q+Y*h,Vector3(width,3.,width),-1,IRON)
	box(q+Y*h*.30+Z*width*.506,Vector3(width*.28,h*.32,1.),-1,clr,.84)
	glow(q+Y*(h*.9),width*2.8,clr,.33)
func lamp(q,h=104.,colour=WARM,r=12.,cap=true):
	lathe(q,r*.92,r*.76,h*.109,8,STEEL)
	lathe(q+Y*h*.1,r*.44,r*.23,h*.715,8,-1,IRON)
	for k in [.11,.19,.71]:
		lathe(q+Y*h*k,r*.53,r*.53,h*.028,8,BRASS)
	var foot=q+Y*h*.765
	lathe(foot,r*.68,r*1.08,h*.048,8,BRASS)
	lathe(foot+Y*h*.047,r*.82,r,h*.177,6,-1,colour,1.)
	if cap:
		for sign_x in [-1,1]:
			for sign_z in [-1,1]:
				var v=X*sign_x+Z*sign_z
				beam(foot+Y*h*.036+v*r*.58,foot+Y*h*.218+v*r*.72,r*.14,-1,DARKWOOD)
		lathe(foot+Y*h*.218,r*1.31,r*.43,h*.054,8,STEEL)
		lathe(foot+Y*h*.272,r*.24,.6,h*.055,8,BRASS)
	glow(foot+Y*h*.135,r*4.71,colour,.50)
	fx(q+Y*1.25,Vector2(h*1.07,h*.90),colour,.118,2,true,r)
func lantern(q,r=15.,tint=Color("eb885c")):
	lathe(q-Y*r*1.36,r*.64,r*.64,2.72*r,10,-1,COAL)
	lathe(q-Y*r*1.14,r*.59,r,.54*r,12,-1,tint,.89)
	lathe(q-Y*r*.60,r,r,1.22*r,12,-1,tint,.93)
	lathe(q+Y*r*.62,r,r*.57,.51*r,12,-1,tint,.83)
	for off in [-.68,-.38,0.,.38,.68]:
		lathe(q+Y*r*off,r*1.016,r*1.016,r*.044,12,-1,Color("b36144"),.57)
	lathe(q-Y*r*1.83,r*.11,r*.046,r*.55,6,-1,COPPER)
	lathe(q-Y*r*1.35,r*.31,r*.31,r*.14,8,-1,WARM,1.)
	glow(q,r*2.86,tint,.36)
func screen_panel(q,w,h,rot=0.,on=true):
	var basis=Basis(Y,rot)
	box(q,Vector3(w+5,h+5,5.3),STEEL,W,0.,basis)
	box(q+basis.z*3.,Vector3(w+1,h+1,1.85),-1,BLACK,0.,basis)
	box(q+basis.z*4.1,Vector3(w,h,.6),CRT,W,1.44 if on else .29,basis)
	box(q+basis.z*4.04-Y*(h*.5+1.4)+basis.x*w*.35,Vector3(w*.12,1.1,.5),-1,ICE,.99,basis)
func terminal(q,s=1.):
	box(q+Y*4.*s,Vector3(36,8,25)*s,STEEL)
	box(q+Y*29.*s,Vector3(24,48,18)*s,ENAMEL)
	box(q+Y*35.*s+Z*9.*s,Vector3(13,26,2)*s,FAN)
	box(q+Y*20.*s-Z*1.*s,Vector3(26,3,21)*s,BRASS)
	screen_panel(q+Y*60.*s,41.*s,28.*s)
	box(q+Y*44.*s+Z*10.*s,Vector3(42,4,22)*s,STEEL,W,0.,Basis(X,.20))
	box(q+Y*46.*s+Z*11.*s,Vector3(25,1,13)*s,CRT,W,1.,Basis(X,.20))
	contact(q,65*s,36*s)
func crate(q,s=41.,cargo=false):
	var h=s*.77
	box(q+Y*h*.49,Vector3(.98*s,h*.97,s*.83),STEEL)
	box(q+Y*h*.81,Vector3(s*1.035,h*.16,s*.86),STRIPE if cargo else BRASS)
	for side in [-1,1]:
		box(q+Y*h*.52+X*s*.37*side,Vector3(s*.095,h*1.015,.86*s),-1,COAL)
		box(q+Y*h*.84+X*s*.37*side+Z*s*.438,Vector3(s*.104,h*.174,.04*s),-1,COPPER)
	box(q+Y*h*.52+Z*s*.425,Vector3(.445*s,h*.27,.026*s),LAMP,W,.73)
	contact(q,s*1.72,s*1.37)
func pipe_between(a,b,r=8.,mat=PATINA,rings=3):
	var length=a.distance_to(b)
	if length<.1:return
	var v=(b-a)/length
	var side=v.cross(Y if absf(v.y)<.95 else X).normalized()
	var ax=Basis(side,v,side.cross(v))
	lathe(a,r,r,length,10,mat,W,0.,1.,.12,ax)
	for j in rings:
		var q=a.lerp(b,(j+.5)/rings)
		lathe(q-v*r*.26,r*1.27,r*1.27,r*.52,10,STEEL,W,0.,1.,.12,ax)
		lathe(q-v*.65,r*1.29,r*1.29,1.3,10,-1,COPPER,.07,1.,.12,ax)
func turbine(q,r=43.,tilt=Vector3.ZERO,spin=1.):
	var ax=Basis(X,PI*.5)
	lathe(q-Z*6.,r*1.05,r*1.05,8.,20,STEEL,W,0.,1.,0.,ax)
	lathe(q+Z*2.1,r*.89,r*.89,1.4,24,-1,BLACK,0.,1.,0.,ax)
	hoop(q+Z*4.,r*.94,2.4,COPPER,0.,32,1.,0.,TAU,ax)
	draw_part("IntakeFrame")
	for k in 7:
		var a=TAU*k/7.
		var side=Basis(Z,a)*X;var up=Basis(Z,a)*Y
		var c=q+Z*4.1
		_face(c+side*r*.09,c+side*r*.42+up*r*.695,c+side*r*.19+up*r*.832,c-side*r*.088+up*r*.28,STEEL,W,0.,Z)
	lathe(q+Z*4.4,r*.22,r*.135,r*.11,12,BRASS,W,0.,1.,0.,ax)
	draw_part("ExtractorBlades",null,q,["rotate_z",spin],false)
	hoop(q+Z*10.,r*.76,1.45,IRON,0.,24,1.,0.,TAU,ax)
	for i in 3:
		var d=Basis(Z,i*PI/3.)*X
		beam(q-d*.915*r+Z*10.,q+d*.915*r+Z*10.,1.7,-1,IRON)
func crystal(q,s,col):
	var h=s*rng.randf_range(1.61,2.8)
	var head=q+Y*h+X*s*rng.randf_range(-.63,.63)
	var ang=rng.randf_range(0.,TAU)
	for j in 5:
		var a=ang+TAU*j*.2;var b=ang+TAU*(j+1)*.2
		var v0=Vector3(cos(a),0.,sin(a))*s;var v1=Vector3(cos(b),0.,sin(b))*s
		var base=q-Y*s*.04;var mid=q.lerp(head,.58)
		var hue=col.lerp(Color("283256"),.18+.12*(j%4))
		_face(mid+v0*.32,mid+v1*.32,base+v1*.2,base+v0*.2,-1,hue,.73,v0.normalized())
		_tri(head,mid+v0*.32,mid+v1*.32,-1,hue.lightened(.14),.87,v0.normalized())
		if j==1:beam(head,mid+v0*.32,s*.039,-1,col,1.)
func shrub(q,r=28.,leaf=Color("7e9c79"),flowers=false):
	lathe(q,.61*r,.83*r,r*1.22,10,ENAMEL)
	lathe(q+Y*r*1.04,.87*r,.88*r,r*.18,10,BRASS)
	lathe(q+Y*r*1.215,.78*r,.78*r,r*.035,10,-1,DARKWOOD)
	var base=q+Y*r*1.19
	for i in 17:
		var a=i*2.399
		var v=Vector3(cos(a),0.,sin(a));var side=v.cross(Y)
		var wide=rng.randf_range(.10,.26)*r
		var len=r*rng.randf_range(.32,.90)
		var tip=base+v*len+Y*rng.randf_range(.25,1.47)*r
		var bend=tip.lerp(base,.47)+Y*rng.randf_range(.23,.62)*r
		var pigment=leaf.darkened(rng.randf_range(.01,.52))
		_tri(base,bend-side*wide,bend+side*wide,-1,pigment.darkened(.14),0.,Y)
		_tri(tip,bend+side*wide,bend-side*wide,-1,pigment,.08,(Y+v).normalized())
		if flowers and i%3==1:
			for j in 4:
				var pt=tip+side*sin(j*1.61)*wide+Y*cos(j*1.61)*wide
				box(pt,Vector3.ONE*r*.115,-1,PINK.lerp(W,.23*j),.33,Basis(Z,.82))
	foliage(base-Y*r*.14,2 if flowers else 1,r*2.47,r*1.96,.15)
	foliage(base+Z*.516*r-Y*r*.12,0 if not flowers else 4,r*1.86,r*1.12,-.32)
	contact(q,2.36*r,1.8*r)
func flight(q,width,colour=ICE):
	# Small suspended tram on an independent guideway.
	for j in 4:
		var car=q+X*j*width*1.073
		box(car,Vector3(width,width*.21,width*.26),ENAMEL)
		box(car+Y*width*.117,Vector3(width*.937,width*.05,width*.23),-1,IRON)
		box(car+Z*width*.14,Vector3(width*.953,width*.046,2.),-1,colour,.9)
		for k in 7:
			box(car+Z*width*.149+X*(k-3)*width*.129+Y*.042*width,Vector3(width*.085,width*.073,1.9),-1,WARM if (j+k)%3 else BLUE,.83)
		lathe(car+X*width*.369-Y*width*.158,4.,4.,5.,6,-1,COAL)
		box(car-Y*width*.129,Vector3(width*.83,3.,.19*width),-1,INK)


func bench(base,w=170.,s=1.,turn=0.):
	var b=Basis(Y,turn)
	var span=b.x*w*.47
	for side in [-1,1]:
		var end=base+span*side
		for dz in [-13.,15.]:
			box(end+b.z*dz*s+Y*14.*s,Vector3(6,28,7)*s,STEEL,W,0.,b)
		box(end+Y*30.*s,Vector3(7,6,41)*s,BRASS,W,0.,b)
		box(end+Y*41.*s-b.z*14.*s,Vector3(5,43,7)*s,STEEL,W,0.,b)
		box(end+Y*60.*s-b.z*14.*s,Vector3(7,4,10)*s,BRASS,W,0.,b)
	for j in 4:
		box(base+b.z*(j*8.5-11.)*s+Y*25.*s,Vector3(w,4.6*s,8.*s),WOOD,W,0.,b)
	for j in 3:
		box(base-b.z*(14.+j*1.2)*s+Y*(35.+j*9.5)*s,Vector3(w*.976,9.*s,4.*s),WOOD,W,0.,b)
	contact(base,w*1.46,64.*s)
func viaduct(q,w,h,d,mat=BRICK):
	# Masonry spandrels and a clear span beneath the deck.
	for side in [-1,1]:
		var toe=q+X*side*(w*.5-14.)
		box(toe-Y*h*.5,Vector3(31.,h,d),mat)
		box(toe-Y*16.,Vector3(40.,14,d+7.),STONE)
		box(toe-Y*(h-9.),Vector3(38.,18.,d+6.),STONE)
	var cap=q-Y*13.
	for j in 18:
		var a=PI*j/18.;var b=PI*(j+1)/18.
		var v1=cap+Vector3(cos(a)*(w*.5-24.),(sin(a)-1.)*h*.43,0.)
		var v2=cap+Vector3(cos(b)*(w*.5-24.),(sin(b)-1.)*h*.43,0.)
		beam(v1,v2,10.,mat,W,0.,d)
		for k in [-1,1]:
			var offset=Z*k*d*.5
			_face(v1+offset,v2+offset,Vector3(v2.x,q.y,v2.z)+offset,Vector3(v1.x,q.y,v1.z)+offset,mat,W,0.,Z*k)
			beam(v1+offset,v2+offset,5.,STONE,W,0.,4.)
	box(q-Y*4.,Vector3(w+10.,10.,d+4.),STONE)
func sign_post(base,h=93.,panel_w=40.,direction=1.):
	lathe(base,9.,7.,12.,8,STEEL)
	lathe(base,3.,3.,h,8,STEEL)
	var q=base+Y*(h-22.)
	box(q,Vector3(panel_w,36.,7.),ENAMEL)
	for j in [-1,1]:
		beam(q+X*direction*11.+Z*4.,q-X*direction*2.+Z*4.+Y*11.*j,2.8,-1,WARM,.97)
	beam(q-X*9.+Z*4.,q+X*9.+Z*4.,2.,-1,WARM,.98)
	lathe(base+Y*h,5.,4.,4.,8,BRASS)
	glow(q,38.,WARM,.19)
func crown_lamp(base,height,r=13.):
	var body=base+Y*(height-r*1.8)
	lathe(base,r*.7,r*.64,9.,8,BRASS)
	lathe(base+Y*7.,r*.37,r*.16,height-2.5*r,10,STEEL)
	lathe(body-Y*r*.12,r*.76,r*1.27,r*.27,8,BRASS)
	lathe(body+Y*r*.15,r*.83,r*1.14,r*1.55,8,-1,WARM,.93)
	for i in 6:
		var a=TAU*i/6.
		var v=Vector3(cos(a),0.,sin(a))
		beam(body+v*r*.88,body+v*r*1.16+Y*r*1.72,r*.119,-1,COAL)
	lathe(body+Y*r*1.65,r*1.55,r*.27,r*.75,8,STEEL)
	lathe(body+Y*r*2.4,r*.22,r*.06,r*.51,8,BRASS)
	glow(body+Y*r*.64,r*5.,WARM,.49)
func bearings(at,rad,n=12,depth=5.,light_tint=WARM):
	# Front-facing gears have sockets, hubs, teeth and counterweights.
	var ax=Basis(X,PI*.5)
	hoop(at,rad,rad*.087,COPPER,.11,48,1.,0.,TAU,ax)
	hoop(at,rad*.857,rad*.054,IRON,.13,44,1.,0.,TAU,ax)
	for j in n:
		var a=j*TAU/n
		var b=Basis(Z,a);var v=b.x
		box(at+v*rad*1.055,Vector3(rad*.153,rad*.108,depth),BRASS,W,0.,b)
		if j%3==0:
			beam(at,at+v*rad,rad*.066,BRASS,W,.05,depth)
			box(at+v*rad*.758+Z*depth*.55,Vector3(rad*.132,1.9,1.6),-1,light_tint,.74,b)
	lathe(at,rad*.23,rad*.18,depth,12,STEEL,W,0.,1.,0.,ax)
	lathe(at+Z*depth,rad*.105,rad*.095,depth*.3,10,BRASS,W,0.,1.,0.,ax)
func plant_bed(q,w=310.,d=84.):
	box(q+Y*21.,Vector3(w,42,d),STONE)
	box(q+Y*4.,Vector3(w+5,9,d+4),ENAMEL)
	box(q+Y*41.,Vector3(w+5,6,d+5),-1,IRON)
	box(q+Y*44.,Vector3(w-9,2,d-9),-1,DARKWOOD)
	for k in 2:
		var v=q+X*(w*.5-5.)*(-1 if k==0 else 1.)
		box(v+Y*26.,Vector3(14,52,d+7),STEEL)
		box(v+Y*54.,Vector3(15,4.,d+9),BRASS)
		box(v+Y*27.+Z*(d*.5+4.),Vector3(5.,29.,2),-1,WARM,1.)
	for j in int(w*.62):
		var t=rng.randf_range(-.456,.456)
		var toe=q+X*t*w+Z*rng.randf_range(-.38,.38)*d+Y*45.
		var len=rng.randf_range(11.,48.)
		var phi=rng.randf_range(0.,TAU)
		var side=Vector3(cos(phi),0.,sin(phi))*rng.randf_range(3.,7.)
		var tip=toe+Y*len+Z*rng.randf_range(-12.,12.)+X*rng.randf_range(-14.,14.)
		var c=Color("668255").lerp(Color("30584d"),rng.randf())
		_tri(toe-side,tip,toe+side,-1,c,.07,Y)
		if j%3==0:
			var col=[Color("df907b"),Color("ddbce2"),Color("d2c4ac"),Color("e5b970")][j%4]
			for k in 4:
				var angle=k*1.571
				var delta=Vector3(sin(angle)*3.5,cos(angle)*2.65,cos(angle)*-1.4)
				_tri(tip,tip+delta+side*.32,tip+delta-side*.6,-1,col,.33,Y)
			box(tip,Vector3.ONE*2.,-1,WARM,.7)
	contact(q,w*1.32,d*1.65,.64)
func noodle_stool(q,h=56.,r=23.):
	for k in 4:
		var a=TAU*(k+.5)/4.
		var v=Vector3(cos(a),0.,sin(a))
		beam(q+v*r*.86,q+Y*h+v*r*.65,2.8,BRASS)
	hoop(q+Y*h*.29,r*.818,2.44,COPPER,.16,14)
	lathe(q+Y*(h-5.),r*.9,r,6.,16,BRASS)
	lathe(q+Y*h,r,r*.94,8.,16,-1,Color("a23d36"),.16)
	hoop(q+Y*h+Y*7.9,r*.89,1.25,COPPER,.28,24)
	lathe(q+Y*(h+8.),r*.81,r*.76,1.47,16,-1,Color("b9503c"),.17)
	for j in range(7):
		var angle=j*TAU/7.
		var v=Vector3(cos(angle),0.,sin(angle))
		beam(q+Y*(h+9.44)+v*r*.3,q+Y*(h+9.44)+v*r*.751,.85,-1,Color("d08a6e"),.36)
	contact(q,3.*r,r*2.2)
func bowl(q,r=18.):
	lathe(q,r*.45,r,14.,14,-1,Color("dad7c7"),.13)
	lathe(q+Y*10.,r*.88,r*.94,1.7,14,-1,Color("415778"))
	lathe(q+Y*14.1,r*.93,r*.93,.85,14,-1,Color("9f643b"))
	for k in 7:
		var a=k*2.3
		box(q+Y*15.+X*cos(a)*r*.58+Z*sin(a)*r*.56,Vector3(4.,1.,3.),-1,Color("87a276") if k%2==0 else Color("efc68d"),.19,Basis(Y,a))
	for j in 2:beam(q+Y*16.+Vector3(6.,0.,j*3.),q+Vector3(32.,20.,-11.+j*4.),1.42,-1,COPPER)


func accessories():
	for row in Atlas.DRESS[district]:
		var q=floor_at(row[1],row[2])
		var h=row[3]
		match row[0]:
			5:lamp(q,h,WARM,h*.098)
			7:crate(q,h*1.17,district in [2,4,6])
			9:
				for k in 5:
					crystal(q+Vector3(rng.randf_range(-.22,.22),0.,rng.randf_range(-.19,.19))*h,h*rng.randf_range(.18,.415),Color("cea6eb"))
				glow(q+Y*h*.51,h*.69,Color("ae9cff"),.28)
			8:shrub(q,h*.42,Color("83a579"),district in [0,1])
	draw_part("DistrictFurniture")


func bridge_lamp(q,h=57.,r=11.,light_col=WARM):
	box(q+Y*h*.31,Vector3(r*1.9,h*.62,r*1.9),STONE)
	box(q+Y*4.,Vector3(r*2.23,8.,r*2.23),BRICK)
	box(q+Y*h*.61,Vector3(r*2.2,5.,r*2.2),BRASS)
	box(q+Y*h*.78,Vector3(r*1.34,h*.31,r*1.34),-1,light_col,1.)
	for a in [-1,1]:
		for b in [-1,1]:
			var c=q+(X*a+Z*b)*r*.695
			beam(c+Y*h*.63,c+Y*h*.94,r*.20,STEEL)
	box(q+Y*h*.94,Vector3(r*1.94,h*.064,r*1.94),BRASS)
	box(q+Y*h*.99,Vector3(r*1.37,h*.06,r*1.37),STONE)
	glow(q+Y*h*.8,r*4.5,light_col,.41)
func living_vine(q,h,w=8.,tint=Color("799456")):
	var last=q
	var seed_phase=rng.randf_range(0.,4.3)
	var count=maxi(3,int(h/6.))
	for j in range(1,count+1):
		var t=float(j)/count
		var v=q+Vector3(sin(t*5.+seed_phase)*w*.49,-t*h,cos(t*4.+seed_phase)*w*.36)
		beam(last,v,1.19,-1,tint.darkened(.61))
		var dx=(1.-absf(t)*.42)*w*(1. if j%2 else -1.)
		var tip=v+Vector3(dx,-w*.9,rng.randf_range(-.5,.5)*w)
		var middle=v.lerp(tip,.45)
		var b=Vector3(w*.29,w*.23,w*.39)
		var c=tint.lerp(Color("c0af54"),rng.randf_range(.0,.52)).darkened(rng.randf_range(.01,.27))
		_tri(v,middle+b,tip,-1,c,.12,Z)
		_tri(v,tip,middle-b,-1,c.darkened(.19),.12,Y)
		last=v
func flags_point(at,id,r=20.,colour=ICE):
	for active in [false,true]:
		var tint=colour if active else Color("edb77b")
		hoop(at+Y*1.25,r,2.2,tint,.94,24)
		for i in 4:
			var angle=PI*.5*i
			var dir=Vector3(cos(angle),0.,sin(angle))
			beam(at+dir*(r-4.)+Y*1.5,at+dir*(r+3.)+Y*1.5,2.,-1,tint,.98,4.)
		if active:
			hoop(at+Y*2.,r*1.23,1.25,tint,.89,28)
			for i in 4:
				var a=i*1.57+.77
				var tip=at+Vector3(cos(a),0.,sin(a))*r
				beam(tip,tip+Y*17.,1.7,-1,tint,.94)
		draw_part(id.capitalize().replace(" ","")+("On" if active else "Off"),null,at,["signal",id,active],false)


func foliage(root_point,index,w,h,rot=0.,hang=false):
	# Folded, overlapping tufts at different pitches form a crown with real depth.
	# Lower roots embed in the soil. Trailing vines anchor from the opposite edge.
	var basis=Basis(Y,rot)*Basis(X,-.54 if not hang else -.14)
	var half=basis.x*w*.5
	var high=basis.y*h
	var shoulder=root_point+high if not hang else root_point
	var foot=root_point if not hang else root_point-high
	var front=basis.z*w*.121
	var light_dir=(Z*.68+Y*.63).normalized()
	var hue=Color.WHITE.lerp(Color("cee1c9"),rng.randf_range(0.,.46))
	var a=16+index
	_face(shoulder-half,shoulder+front,foot+front,foot-half,a,hue,.25,(light_dir-basis.x*.24).normalized(),Rect2(0,0,.5,1))
	_face(shoulder+front,shoulder+half,foot+half,foot+front,a,hue,.25,(light_dir+basis.x*.24).normalized(),Rect2(.5,0,.5,1))
func garden_strip(q,w,d,count=16):
	for row in 3:
		for j in count:
			var shift=Vector3((j+rng.randf_range(.19,.86))/count-.5,0.,row*.35-.35)
			var pos=q+shift*Vector3(w,0.,d)
			var size=rng.randf_range(.84,1.38)*w/count*2.11
			var id=[0,1,3,0,4,0,1,2,1,4][(j+row*3)%10]
			if row==0:id=[0,1,7,2][j%4]
			foliage(pos,id,size*(1.19 if row==0 else 1.),size*(1.27-.257*row),rng.randf_range(-.67,.67))


func platform_outline(curve,h,drop,stone=BRICK,lip=BRASS,step=4,rail_mask=null):
	# Round slab built as independent top sectors with a closed side, string course,
	# buttresses and a balustrade. A callback cuts openings to meet the bridges.
	var level=[]
	var avg=Vector2.ZERO
	for xy in curve:avg+=xy
	avg/=curve.size()
	for j in curve.size():
		var xy=curve[j]
		var next=curve[(j+1)%curve.size()]
		var a=Vector3(xy.x,xy.y,h);var b=Vector3(next.x,next.y,h)
		project([Vector3(avg.x,avg.y,h),a,b])
		level.append(p(xy.x,xy.y,h))
	draw_part("PavedCourt",mat_grade)
	var mid=p(avg.x,avg.y,h)
	for j in level.size():
		var a=level[j];var b=level[(j+1)%level.size()]
		var edge=(a+b)*.5-mid
		edge.y=0.
		var n=edge.normalized()
		var dir=(b-a).normalized()
		var A=a+n*.15;var B=b+n*.15
		var z=drop*(1.07+.077*cos(j*1.97))
		_face(A,B,B-Y*drop,A-Y*drop,stone,W,0.,n)
		beam(A-Y*5.,B-Y*5.,10.,STONE,W,0.,8.)
		beam(A-Y*1.5+n*4.,B-Y*1.5+n*4.,2.3,lip,W,.10,6.)
		beam(A-Y*22.,B-Y*22.,5.,STEEL,W,0.,6.)
		if j%step==0:
			lathe(A-Y*z,4.,12.,z,7,STEEL)
			lathe(A-Y*35.,15.,13.,10.,8,lip)
			lathe(A-Y*54.,8.,10.,17.,8,STONE)
		if rail_mask!=null and rail_mask.call(curve[j].lerp(curve[(j+1)%curve.size()],.5)):
			beam(a+Y*29.,b+Y*29.,4.,BRASS)
			beam(a+Y*8.,b+Y*8.,5.,STEEL)
			beam(a+Y*27.,b+Y*27.,1.6,-1,WARM,.84)
			beam(a,a+Y*30.,6. if j%3==0 else 3.3,STEEL)
	draw_part("TerraCottaAndSpandrels")


func glass_tank(at,radius,high,ratio=1.,cold=false,segments=48):
	for i in segments:
		var a=TAU*i/segments;var b=TAU*(i+1.)/segments
		var d0=Vector3(cos(a),0.,sin(a)*ratio)
		var d1=Vector3(cos(b),0.,sin(b)*ratio)
		var q0=at+d0*radius;var q1=at+d1*radius
		_face(q0+Y*high,q1+Y*high,q1,q0,-1,W,0.,(d0+d1).normalized(),Rect2(float(i)/segments,0.,1./segments,1.))
	var shader=ShaderMaterial.new()
	shader.shader=preload("res://shaders/reactor_glass.gdshader")
	shader.set_shader_parameter("chilled",cold)
	shader.render_priority=-101
	draw_part("CoolantGlass" if cold else "ArcChamber",shader,at,[],false)
func guard_path(points,h=27.,width=3.5,lit=true,col=ICE):
	for j in range(1,points.size()):
		var a=points[j-1];var b=points[j]
		if not a is Vector3:a=floor_at(a[0],a[1],1.)
		if not b is Vector3:b=floor_at(b[0],b[1],1.)
		var n=maxi(1,roundi(a.distance_to(b)/48.))
		for i in range(n+1):
			if i==n and j+1<points.size():continue
			var foot=a.lerp(b,float(i)/n)
			beam(foot,foot+Y*h,width if i>0 else width*1.34,STEEL)
			box(foot+Y*2.,Vector3(width*1.71,4.,width*1.71),BRASS)
			if lit and not i:
				box(foot+Y*h,Vector3(width*1.9,4.,width*1.9),-1,col,.93)
		beam(a+Y*h,b+Y*h,width,STEEL)
		beam(a+Y*(h+width*.5),b+Y*(h+width*.5),width*.22,-1,COPPER,.27,width*.91)
		beam(a+Y*h*.48,b+Y*h*.48,width*.62,-1,IRON)
		beam(a+Y*2.,b+Y*2.,width*1.25,ENAMEL)


# The city is a set of nested elevations. The lowest level closes sightlines at
# every camera angle; no sky card, panorama, or pre-rendered street is involved.
func undercity():
	var cx=bounds.x*.5
	var seed_at=rng.seed
	rng.seed=100611+district*331
	var tint=[Color("607b9d"),Color("414968"),Color("334363"),Color("416a70"),Color("465369"),Color("48476e"),Color("4b4051"),Color("3d5c79"),Color("4b5f76"),Color("685465")][district]
	var bottom=Vector3(cx,-1280.,-1950.)
	box(bottom,Vector3(12500.,32.,10400.),-1,tint,.48)
	box(Vector3(cx,-760.,-6760.),Vector3(12500.,4800.,39.),-1,tint,.65)
	for row in 3:
		var x=-2140.
		var depth=-1580.-row*660.
		while x<3950.:
			var w=rng.randf_range(145.,365.)
			var d=rng.randf_range(143.,423.)
			var h=rng.randf_range(-477.,398.)+row*146.
			if district in [3,4]:h-=167.
			if district==0:h+=142.
			var at=Vector3(x,h,depth-rng.randf_range(0.,225.))
			var c=tint.lerp(COAL,rng.randf_range(.13,.87))
			box(at-Y*(h+1263.)*.5,Vector3(w,h+1263.,d),-1,c,.29)
			box(at,Vector3(w+13,13,d+14),-1,IRON,.18)
			box(at+Y*23.,Vector3(w*.66,44,d*.68),-1,c)
			var cols=rng.randi_range(3,6)
			var color=[WARM,BLUE,ICE,Color("c9918e"),Color("bbd3fa")][rng.randi_range(0,4)]
			for j in range(16):
				var floor_top=at-Y*(32+j*52)+Z*(d*.5+2.)
				if floor_top.y< -1080.:break
				for k in cols:
					if rng.randf()<.405:continue
					var a=floor_top+X*((k+.5)/cols-.5)*w*.86
					var length=w*.56/cols
					var high=rng.randf_range(5.,21.)
					var ink=color.lerp(c,rng.randf_range(.0,.72))
					_face(a-X*length*.5+Y*high,a+X*length*.5+Y*high,a+X*length*.5,a-X*length*.5,-1,ink,.87,Z)
				if j%4==0:box(floor_top,Vector3(w+6.,6.,5.),-1,tint)
			if rng.randf()>.3:
				var start=at+Y*36.+X*w*.2
				var cap=start+Y*rng.randf_range(74.,191.)
				beam(start,cap,5.,-1,COAL)
				box(cap,Vector3(9.,12.,9.),-1,RED,.98)
				box(at-X*w*.326+Z*(d*.5+3.)-Y*196.,Vector3(8.,357.,5.),-1,color,.68)
			x+=w+rng.randf_range(31.,157.)
		draw_part("Horizon"+str(row),null,Vector3.ZERO,[],false)
	# Crisscross transit decks in the gap, able to pass behind the outer buildings.
	for row in 3:
		var q=Vector3(cx,-455.-row*209.,-1190.+row*615.)
		var delta=Vector3(2313.,0.,(-1. if row%2 else 1.)*296.)
		beam(q-delta,q+delta,39.,-1,tint,.25,131.)
		beam(q-delta+Y*17.+Z*67.,q+delta+Y*17.+Z*67.,5.,-1,WARM if row==1 else ICE,.86)
		for j in 12:
			var base=q+delta*((j-5.5)/6.)
			box(base-Y*351.,Vector3(61.,693.,79.),-1,tint)
			beam(base-Y*122.,base+X*131.,21.,-1,COAL)
		draw_part("CrosstownViaduct",null,Vector3.ZERO,[],false)
	rng.seed=seed_at
func inlay(a,b,w=3.,clr=COPPER,gloss=.13):
	beam(a+Y*.51,b+Y*.51,1.25,-1,clr,gloss,w)
func road_edge(a,b,tiles=14,w=24.,h=9.,tile=STONE):
	var n=(b-a).normalized()
	var length=a.distance_to(b)/tiles
	var horizontal=Basis(Y,atan2(-n.z,n.x))
	for j in tiles:
		var c=a.lerp(b,(j+.5)/tiles)
		box(c-Y*h*.42,Vector3(length-1.1,h,w),tile,W.lerp(EDGE,rng.randf()*.33),0.,horizontal)
func twin_lamp(x,y,h=1.,clr=WARM):
	var at=floor_at(x,y)
	prop("indicator",at,h)
	for side in [-1,1]:
		glow(at+(X*side*38.+Y*121.+Z*4.)*h,79.*h,clr,.48)
	pool(at+Y*(105.*h)+Z*18.,clr,269.*h,1.76*h)
	contact(at,77.*h,69.*h)
func foliage_tree(at,h=233.,autumn=false,bloom=false):
	var s=h/225.
	lathe(at,14.*s,7.*s,146.*s,9,WOOD,Color("918479"))
	for j in 10:
		var phi=float(j)*2.4
		var side=Vector3(cos(phi),0.,sin(phi))
		var q=at+Y*(86.+j*7.)*s
		var branch=q+side*rng.randf_range(39.,73.)*s+Y*(20.+j*2.)*s
		beam(q,branch,6.*s,WOOD,Color("927b75"))
		beam(branch,branch+Y*26.*s,4.*s,WOOD)
		var index=(2 if j%3 else 0) if bloom else (7 if autumn else (0 if j%3 else 1))
		foliage(branch-Y*17.*s,index,(86.+rng.randf()*56.)*s,(61.+rng.randf()*39.)*s,(rng.randf()-.5)*1.43)
		if j%2==0:foliage(branch+Z*8.*s-Y*31.*s,5 if bloom else 6,49.*s,51.*s,.16,true)
	for k in 4:
		foliage(at+Y*(144.+k*11.)*s+X*(k-1.5)*21.*s,2 if bloom else (7 if autumn else 0),93.*s,66.*s,.33*k)
	contact(at,129.*s,99.*s,.69)
func district_lights():
	var amber=Color("ffb471");var aqua=Color("79cfe3")
	var lamps=[
		[[794,507,ICE],[310,488,amber],[1177,409,aqua],[1450,460,amber],[405,747,amber],[1168,754,amber],[808,830,BLUE]],
		[[332,515,aqua],[171,509,ICE],[551,433,amber],[890,334,aqua],[1089,323,aqua],[1307,462,amber],[1528,496,amber],[1471,710,amber],[552,759,amber],[88,691,amber]],
		[[473,380,amber],[1143,374,amber],[250,506,aqua],[845,531,amber],[1220,696,aqua],[367,776,amber],[1036,798,amber],[615,691,amber]],
		[[191,531,amber],[493,467,aqua],[792,312,amber],[1204,544,amber],[1376,246,ICE],[438,758,aqua],[1149,168,amber]],
		[[198,509,amber],[465,344,BLUE],[802,512,Color("b19dfb")],[1275,516,amber],[1405,207,aqua],[255,921,amber],[848,846,BLUE],[1220,801,RED]],
		[[797,472,Color("aca6f7")],[799,646,BLUE],[776,856,amber],[213,418,amber],[1393,420,amber],[798,316,ICE]],
		[[327,763,amber],[789,781,aqua],[1291,761,amber],[199,457,amber],[1399,457,amber],[793,284,BLUE],[881,456,aqua]],
		[[789,327,BLUE],[310,417,aqua],[1319,428,aqua],[424,641,BLUE],[1162,626,BLUE],[797,575,ICE],[797,860,ICE],[134,580,BLUE],[1412,568,BLUE]],
		[[169,469,amber],[438,425,amber],[714,434,amber],[1043,424,amber],[1382,474,amber],[789,702,amber]],
		[[318,450,amber],[703,437,amber],[1057,431,amber],[1435,463,amber],[416,704,amber],[1174,700,amber],[796,731,amber]]]
	for pair in lamps[district]:
		var x=pair[0];var y=pair[1];var q=floor_at(x,y)
		pool(q+Y*116.,pair[2],359.,1.63 if district in [0,3,6,9] else 1.34)
		if district in [1,2,4,7]:fx(q+Y*1.15,Vector2(104.,224.),pair[2],.08,2,true,x*.004)
	light_map()
