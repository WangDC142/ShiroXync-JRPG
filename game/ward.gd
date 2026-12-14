extends "res://game/masonry.gd"
## The hill and lower ward are continuous pieces of urban fabric. Standard
## dimensions: door 1 x 1.85 m, floor steps 0.15 m, posts on a 0.24 m pitch.
const PINE=Color("b4d1e2")
const THATCH=Color("898c9d")
const TOAST=Color("f2c9a3")
# Narrow posts and cut iron rails are sculpted on the same scale as the
# travellers. Snow sits on their top edges and the lamp flame remains live.
func fingerpost(q,side=1,paired=true,emblem=0):
	var dir=side<0
	if paired:
		fixture(q-Y*.018,P.FINGER,1.225,1.837,.089,Basis.IDENTITY,Color("e1ded6"),.094,.036,.0,dir)
	else:
		# Use just the upper pointer on the eastern road into the forest.
		fixture(q-Y*.02,P.FINGER,1.19,1.013,.097,Basis.IDENTITY,WHITE,.081,.026,.0,dir,Rect2i(0,34,38,29))
		fixture(q+Y*.923,P.FINGER,1.19,.704,.109,Basis.IDENTITY,WHITE,.079,.026,.0,dir,Rect2i(0,0,38,22))
	var stud=q+Vector3((-.109 if not dir else .109),1.33 if paired else 1.095,.101)
	if emblem==2:
		strut(stud-X*.083,stud+X*.083,.038,-1,BRONZE,.122)
	ao(q,.918,.665,.768)

func torchiere(at,size=1.,small=false,light=true):
	var s=float(size)
	if small:
		fixture(at-Y*.014*s,P.CAGE,.545*s,1.526*s,.085*s,Basis.IDENTITY,Color("dedbe2"),.109,.048*s)
		ao(at,.84*s,.73*s)
	else:
		fixture(at-Y*.024*s,P.BRAZIER,1.084*s,1.862*s,.285*s,Basis.IDENTITY,Color("d4d4df"),.081,.157*s)
		ao(at,1.73*s,1.59*s)
	var d=(1.011 if not small else .578)*s
	var c=at+(Y*(1.798 if not small else 1.318)+Z*(.268 if not small else .106))*s
	effect(c+Y*d*.463,Vector2(.862,1.082)*d,Color("ffd38a"),1.,1)
	glow(c+Y*d*.196,d*1.38,Color("ff8644"),.283)
	glow(c+Y*d*.31,d*2.11,Color("ffb570"),.109)
	effect(c+Y*d*.974,Vector2(.804,1.01)*d,Color("ffdda1"),.89,9)
	glow(c+Y*d*.193,d*.54,Color("ffdb9d"),.22)
	if light:practical(c+Y*d*.104,Color("ffa35b"),s*3.97,1.884 if not small else 1.242)
	flames.append(c)
	light_patch(at,3.1*s,3.1*s,Color("eca368"),.103)

func fir(q,h=4.,kind=0,dark=.0):
	var w=h*[.864,.75,.917,.77][kind]
	var base=q-Y*.049*h
	var rib=Vector3(0.,.985,-.174)
	var crown=base+rib*h
	var c=PINE.lerp(Color("476484"),dark)
	var bend=Z*w*.103
	var half=X*w*.50
	quad(crown-half,crown+bend,base+bend,base-half,32+kind,c,.03,Vector2(.5,1.),Vector3(-.19,.52,.84))
	quad(crown+bend,crown+half,base+half,base+bend,32+kind,c,.03,Vector2(.5,1.),Vector3(.19,.52,.84),Vector2(.5,0.))
	if h>2.:
		column(q,.12*h/3.,.076*h/3.,h*.43,7,7)
	if dark<.3:ao(q,h*.64,h*.39,.72)
func drift(q,rw,rd,h,clr=WHITE):
	var v0=[];var v1=[];var v2=[]
	var n=12
	var tip=q+Y*h+Vector3(rw*.07,0.,rd*.091)
	for j in n:
		var t=float(j)*TAU/n
		var leg=Vector3(cos(t)*rw,0.,sin(t)*rd)
		v0.append(q+leg*rng.randf_range(.79,1.)-Y*.045)
		v1.append(q+leg*rng.randf_range(.6,.78)+Y*h*rng.randf_range(.33,.57))
		v2.append(q+leg*rng.randf_range(.22,.43)+Y*h*rng.randf_range(.76,.93))
	for j in n:
		var k=(j+1)%n
		quad(v0[j],v0[k],v1[k],v1[j],3,clr,0.,Vector2(.46,.48))
		quad(v1[j],v1[k],v2[k],v2[j],3,clr,0.,Vector2(.43,.43))
		tri(tip,v2[j],v2[k],3,clr,0.,Y,Vector2(.4,.3))
func dust(at,radius=1.,amount=43):
	for j in amount:
		var t=rng.randf()*TAU
		var p=at+Vector3(cos(t),0.,sin(t)*.74)*sqrt(rng.randf())*radius
		var a=rng.randf_range(.035,.15)
		var b=rng.randf_range(.032,.118)
		floor_tile(p.x-a,p.x+a,p.z-b,p.z+b,p.y+.009+rng.randf()*.008,3,MILK,.77)
func cliff(center,rx,rz,h,drop=3.1):
	var n=12
	var pts=[]
	for i in n:
		var a=TAU*(i+.5)/n
		var v=Vector3(sign(cos(a))*pow(absf(cos(a)),.58)*rx,0.,sign(sin(a))*pow(absf(sin(a)),.58)*rz)
		pts.append(center+v*rng.randf_range(.92,1.09)+Y*h)
	var saved=rng.state
	# Let powder and occasional rock outcrops cross the edge of the shelf.
	# Leave the walk surfaces and the surrounding forest seed untouched.
	if maxf(rx,rz)>.72 and absf(center.x)<32. and center.z> -22.:
		var pick=posmod(roundi(center.x*8.72+center.z*7.17),5)
		var top=center+Y*(h+.033)
		for k in 3:
			var v=Vector3(cos(k*2.13+pick)*rx*.638,.0,sin(k*2.13+pick)*rz*.651)
			drift(top+v,rx*(.354+.097*k),rz*(.411+.071*k),minf(.093*rx+.082,.438),Color("b8cbdd"))
		var area=minf(rx,rz)
		if pick!=3:
			var fringe=top+X*(pick-1.7)*rx*.189+Z*.768*rz
			winter_detail(fringe,3 if pick%2 else 4,area*1.091,area*(.447 if pick%2 else .558),pick<2,.18*sin(center.x),Color("b8c8d6"),.092)
	rng.state=saved
	for i in n:
		var a=pts[i];var b=pts[(i+1)%n]
		wall(a,b,drop,8,Color("bacad8"),2.09)
		strut(a-Y*.03,b-Y*.03,.11,3,MILK,0.,.112)
		tri(center+Y*(h+.075),a,b,3,Color("b1c0d4"),0.,Y)
		if i%3==1:
			var q=(a+b)*.5-Y*rng.randf_range(.18,.69)
			strut(q,q-Y*.27,.064,-1,ROCK)
			var step=Vector3(.11,.036,.105)
			box(q+Y*.04,step,3,WHITE)
func crate(q,w=.66):
	fixture(q-Z*w*.014,P.CRATE,w*1.061,w*1.162,w*.411,Basis.IDENTITY,Color("cdccd1"),.067,.029*w,.215*w,q.x<0.)
	ao(q,w*1.633,w*1.327,.65)
func cask(q,s=1.):
	fixture(q-Y*.012,P.CASK,.791*s,.982*s,.247*s,Basis.IDENTITY,Color("d1ccd0"),.053,.147*s,.121*s,q.x>0.)
	ao(q,1.232*s,1.105*s,.713)
func lantern(at,s=1.,lit=true):
	fixture(at-Y*.253*s,P.LAMP,.401*s,.714*s,.089*s,Basis.IDENTITY,WHITE,.104 if lit else -.121,.043*s)
	glow(at+Z*.107*s,.721*s,WARM if lit else BLUE,.329)
func mullion(q,w,h,k=10,shutters=true,yaw=0.,night=false):
	var b=Basis(Y,yaw);var face=b.z;var right=b.x
	box(q,Vector3(w+.115,h+.12,.115),7,Color("cccec9"),0.,b)
	front(q+face*.063,w-.033,h-.023,k,Color("647888") if night else WHITE,.03 if night else .36,b)
	for side in [-1,1]:
		var rail=q+right*w*.52*side+face*.083
		box(rail,Vector3(.08,h+.19,.075),7,WHITE,0.,b)
		if shutters:
			var slat=rail+right*side*w*.237
			box(slat,Vector3(w*.305,h*.95,.076),7,MILK,0.,b)
			for dy in [-.34,.0,.34]:
				box(slat+face*.045+Y*dy*h,Vector3(w*.347,.045,.037),-1,ROCK,0.,b)
			for dy in [-.33,.05]:
				strut(slat+face*.053+Y*dy*h-right*side*w*.11,slat+face*.053+Y*(dy+.273)*h+right*side*w*.11,.037,-1,ROCK)
	for hh in [-1,1]:
		var edge=q+Y*hh*(h*.5+.064)+face*.059
		box(edge,Vector3(w+.256,.102,.23),7,WHITE,0.,b)
		if hh==1:box(edge+Y*.068,Vector3(w+.292,.043,.25),3,WHITE,0.,b)
	if not night:glow(q+face*.133,w*1.67,WARM,.136)
func pitched(q,w,d,rise,crosswise=false,snow=false,barge=true):
	var b=Basis(Y,PI*.5 if crosswise else .0)
	var a=b.x;var v=b.z
	var peak=q+Y*rise
	var slope=Vector2(w*.5,rise).length()
	var g=5 if snow else 4
	for s in [-1,1]:
		var eave=q+a*s*w*.5
		var n=(a*s*rise+Y*w*.5).normalized()
		var reps=Vector2(maxf(1.,roundf(d/.955)),maxf(1.,roundf(slope/.97)))
		quad(peak-v*d*.5,peak+v*d*.5,eave+v*d*.5,eave-v*d*.5,g,WHITE,0.,reps,n)
		quad(peak-v*d*.5-Y*.096,peak+v*d*.5-Y*.096,eave+v*d*.5-Y*.096,eave-v*d*.5-Y*.096,7,WOOD_DARK)
		strut(eave-v*(d*.5+.04),eave+v*(d*.5+.04),.142,7,Color("a0b4c2"),0.,.139)
		strut(eave-v*d*.5+Y*.062,eave+v*d*.5+Y*.062,.041,-1,MILK,.03,.125)
		# Uneven wind-packed ridges interrupt the straight eave and reflect
		# the same cold light as the neighbouring stone sill.
		var cuts=maxi(4,ceili(d/.231))
		for u in cuts:
			var r=.5+.5*sin(q.x*8.71+q.z*1.11+u*.62+s*3.19)
			var k=.5+.5*sin(q.x*1.436+u*2.82)
			var dx=(u+.5)/cuts-.5
			if r+k>.86 or snow:
				var drop=.037+.039*k+.034*r
				var top=eave+v*dx*d+Y*(.053+drop*.39)
				box(top,Vector3(.143+.054*r,drop,d/cuts+.003),3,Color("dae4ee"),.0,b)
				if k>.809:
					var outer=top+a*s*.068-Y*.048
					column(outer-Y*(.086+.167*r),.008,.033,.093+.177*r,5,42,Color("bbcddb"),.065)
		var end=q+v*s*(d*.5-.208)
		tri(end+Y*rise,end-a*w*.5,end+a*w*.5,7,MILK,0.,v*s,Vector2(2.,2.))
		var faceq=end+v*s*.053
		strut(faceq-a*w*.475,faceq+a*w*.475,.134,7)
		strut(faceq,faceq+Y*rise,.15,7)
		for side in [-1,1]:
			strut(faceq+Y*.093+a*side*w*.36,faceq+Y*rise*.79,.115,7)
			if barge:
				var front_end=end+v*s*.226-Y*.028
				strut(front_end+Y*(rise+.082),front_end+a*side*(w*.51),.139,7,Color("d4dfda"),0.,.164)
				strut(front_end+Y*(rise+.16),front_end+a*side*(w*.51)+Y*.08,.061,-1,MILK,.02,.117)
		if w>2.65:
			var top=faceq+Y*rise*.375+v*s*.036
			box(top,Vector3(.51,.74,.081),7,WHITE,0.,b)
			for j in 5:
				box(top+Y*((j-2.)*.126)+v*s*.055,Vector3(.394,.055,.061),-1,IRON,.03,b)
			strut(top-Y*.36+v*s*.08,top+Y*.38+v*s*.08,.041,-1,ROCK)
	strut(peak-v*(d*.5+.115),peak+v*(d*.5+.115),.153,1,WHITE,0.,.189)
	var count=maxi(1,ceili(d/.258))
	for k in count:
		var cap=peak+v*((k+.5)/count-.5)*d+Y*.104
		box(cap,Vector3(.177,rng.randf_range(.074,.112),d/count-.016),3,MILK,0.,b)
func cottage(q,width=3.4,height=1,depth=3.25,side=1,hip=false,snow=false,enter=false,number=0):
	# q is the midpoint of the ground-floor facade. Sill, shutters, chimney,
	# shop sign, dormers and porch are modelled on both returns.
	var b=q+Y*.35
	var base=b-Z*depth*.5
	var dx=width*.5
	var body=height*1.87+.25
	var door=b+X*side*width*.215
	var idx=sections.size()
	if enter:
		flush("Street")
		sections.append([Rect2(q.x-dx+.1,q.z-depth+.08,width-.2,depth),door,number])
		walk(q.x-dx+.245,q.x+dx-.245,q.z-depth+.34,q.z+.102,b.y)
		prompt("cabin"+str(number),door+Z*.42,"进屋","enter",1.05)
		cabin_inside(b,width,depth,idx)
		flush("Hearth")
	elif width>1.9:barrier(q-Z*depth*.5,width+.12,depth+.31)
	box(base-Y*.656,Vector3(width+.073,1.298,depth+.073),0,WHITE,0.,Basis.IDENTITY,1.49)
	var door_pos=door+Z*.053
	stairs(door.x-.586,door.x+.586,q.z+.04,q.z+.91,b.y,q.y,3,0.,0,false,enter)
	if enter:
		# Permanent walls either side of the doorway keep the street boundary solid.
		block(q.x-dx,door.x-.488,q.z-.155,q.z+.095)
		block(door.x+.488,q.x+dx,q.z-.155,q.z+.095)
		block(q.x-dx-.15,q.x+dx+.15,q.z-depth-.135,q.z-depth+.197)
		block(q.x-dx-.097,q.x-dx+.194,q.z-depth,q.z)
		block(q.x+dx-.194,q.x+dx+.097,q.z-depth,q.z)
		flush("Steps")
	else:box(base+Y*(body*.5),Vector3(width,body,depth),6,WHITE,0.,Basis.IDENTITY,1.94)
	if enter:
		box(base+Y*(body+.028),Vector3(width+.055,.109,depth+.11),7,WOOD_DARK)
		for signx in [-1,1]:
			box(base+X*signx*(dx-.051)+Y*body*.5,Vector3(.133,body,depth),6,WHITE,0.,Basis.IDENTITY,1.6)
		box(b+Y*body*.5,Vector3(width,body,.09),6,WHITE,0.,Basis.IDENTITY,1.7)
	if enter:
		box(base+Y*(body+.16),Vector3(width+.17,.171,depth+.17),7)
		for side_b in [-1,1]:
			box(base+X*side_b*(dx-.118)+Y*(body+.079),Vector3(.334,.331,depth+.128),7)
	if height>1:box(base+Y*(1.96+(body-1.96)*.5),Vector3(width+.132,body-1.96,depth+.15),7,MILK,0.,Basis.IDENTITY,1.76)
	for j in range(height+1):
		var y=j*1.87+.083
		var end=base+Y*y
		box(end,Vector3(width+.16,.151,depth+.139),7,Color("a9b2b3"))
		box(end+Y*.079,Vector3(width+.18,.024,depth+.181),-1,ROCK)
		if j>0:box(end+Y*.167,Vector3(width+.246,.151,depth+.172),7)
	for k in [-1,1]:
		var x=k*(dx-.065)
		for z in [.02,-depth*.5,-depth+.074]:
			var post=b+X*x+Z*z
			box(post+Y*body*.5,Vector3(.142,body,.19),7,WHITE,0.,Basis.IDENTITY,1.72)
			box(post+Y*.146,Vector3(.231,.26,.225),1)
		for j in height:
			var start=base+X*k*(dx+.076)+Y*(j*1.87+1.08)
			mullion(start+Z*depth*.218,.619,.94,10,false,PI*.5*k,number%3==0 and j>0)
			if depth>2.7:mullion(start-Z*depth*.225,.605,.967,10,false,PI*.5*k,number%3==2)
	for level in height:
		var z=.144 if level>0 else .076
		if level>0:
			for j in range(-3,4):
				var p=b+Y*(1.87*level+1.02)+X*width*j/7.1+Z*.098
				box(p,Vector3(.069,1.63,.061),7,MILK)
		for k in [-1,1]:
			if k==side and level==0:continue
			var at=b+X*k*width*.217+Y*(level*1.87+1.04)+Z*z
			mullion(at,minf(1.,width*.231),.985,10,width>3.1,0.,(number+level*5+k)%5==1 and level>0)
			if level==0 and width>3.01 and number in [0,1,3,4,8]:
				box(at+Y*(-.551)+Z*.122,Vector3(width*.275,.146,.223),7,WOOD_DARK)
				winter_detail(at-Y*.619+Z*.224,10,width*.31,.444,k<0,.0,Color("e3d8c9"),.047)
		for k in [-1,1]:
			var start=b+X*k*(dx-.113)+Y*(level*1.87+1.78)+Z*(z+.016)
			strut(start-X*k*.369,start-Y*.357,.088,7)
	box(door_pos+Y*.856,Vector3(.91,1.708,.124),7)
	front(door_pos+Y*.85+Z*.071,.84,1.66,11,MILK,.07)
	for k in [-1,1]:
		box(door_pos+X*k*.494+Y*.897,Vector3(.105,1.78,.185),7)
		box(door_pos+X*k*.499+Y*1.704,Vector3(.156,.155,.207),-1,WOOD_DARK)
	box(door_pos+Y*1.791,Vector3(1.14,.135,.19),7)
	column(door_pos+Y*.812+X*.305+Z*.087,.045,.045,.041,6,-1,GOLD,.42,Basis(X,PI*.5))
	var roof_origin=base+Y*(body+.09)
	if hip:
		pitched(roof_origin,depth+.51,width+.52,1.58,true,snow)
		for k in [-1.,1.]:
			var dormer=b+Y*(body+.57)+X*width*k*.22-Z*.205
			box(dormer,Vector3(.929,.818,.999),7)
			mullion(dormer+Z*.521,.62,.596,10,false,0.,number%2==0)
			pitched(dormer+Y*.447,.967,1.371,.44,false,snow,false)
	else:
		pitched(roof_origin,width+.521,depth+.53,width*.567,false,snow)
	var stack=base+X*width*.293-Z*depth*.218+Y*(body+1.27)
	box(stack,Vector3(.544,2.13,.58),1,WHITE,0.,Basis.IDENTITY,1.24)
	box(stack+Y*1.061,Vector3(.64,.169,.685),0)
	box(stack+Y*1.182,Vector3(.695,.089,.704),3)
	if number%2==0:
		var a=b+X*side*dx+Y*1.868+Z*.135
		strut(a,a+X*side*.869,.067,-1,IRON)
		strut(a-Y*.395,a+X*side*.52,.048,-1,IRON)
		var center=a+X*side*.618-Y*.418
		strut(center,center+Y*.412,.051,-1,IRON)
		column(center,.353,.353,.095,12,-1,WOOD_DARK,.06,Basis(X,PI*.5))
		front(center+Z*.104,.48,.48,12,MILK,.33)
		ring(center+Z*.075,.326,.044,BRONZE,.09)
	if enter:flush("RemovableCottage",idx)
	else:flush("Cottage")
	ao(q+Z*.16,width*1.25,1.62)
	light_patch(q+Z*.53,2.74,2.4,WARM,.143)
	if not enter and number>=0 and number<13:practical(q-X*side*width*.222+Y*1.25+Z*.74,WARM,3.3,.964)
func cabin_inside(b,w,d,idx):
	var x=b.x;var y=b.y;var z=b.z
	var left=x-w*.5;var right=x+w*.5;var back=z-d
	floor_tile(left,right,back,z+.032,y+.024,22,Color("d8bd9e"),1.54)
	var job=2 if room==1 else idx
	floor_tile(left+.38,right-.39,back+1.001,z-.257,y+.033,18 if job==1 else 28,[Color("924138"),Color("849ab9"),Color("94642d")][job],2.16)
	box(Vector3(x,y+1.259,back),Vector3(w,2.518,.19),22,Color("ad8977"),0.,Basis.IDENTITY,1.76)
	# Timber half-wall and brass studs around three different little rooms.
	for j in 12:
		var at=Vector3(left+(j+.5)*w/12.,y+1.242,back+.103)
		box(at,Vector3(w/12.-.014,2.338,.046),7,Color("bea286") if j%3 else Color("987563"),.052,Basis.IDENTITY,1.17)
	for j in [0,1]:
		var at=Vector3(x,y+.85+1.412*j,back+.148)
		box(at,Vector3(w,.083,.092),22,WOOD_DARK)
		box(at+Y*.034+Z*.043,Vector3(w,.017,.032),-1,BRONZE)
	var carpet=[Color("af4c40"),Color("586fa4"),Color("b58553")][job]
	var trim=Color("d4a064")
	for s in [-1,1]:
		var end=Vector3(x+s*(w*.5-.448),y+.048,(z+back)*.5+.379)
		var len=d-1.292
		box(end,Vector3(.076,.014,len),-1,trim,.084)
		box(end-X*s*.063,Vector3(.038,.015,len),-1,carpet,.045)
		# Short wool fringe along the front edge.
		for k in range(8):
			var t=Vector3(x+s*(.075+k*(w-.934)/16.),y+.047,z-.226)
			box(t,Vector3(.052,.018,.113 if k%2 else .077),-1,trim)
		var brace=Vector3(x+s*(w*.5-.108),y,back+.133)
		strut(brace+Y*1.446,brace+Y*2.441-X*s*.716,.1,22,Color("a58067"))
	for s in [-1,1]:
		box(Vector3(x+s*(w*.5-.067),y+1.256,z-d*.5),Vector3(.144,2.516,d),6,Color("a8825d"))
		for k in [0.,2.51]:
			strut(Vector3(x+s*w*.5,y+k,back),Vector3(x+s*w*.5,y+k,z),.109,22)
		strut(Vector3(x+s*w*.5,y,back),Vector3(x+s*w*.5,y+2.51,back),.152,22)
	for j in [0.,2.51]:
		box(Vector3(x,y+j,back+.101),Vector3(w,.12,.106),22)
	for i in [-1,1]:
		var win=Vector3(x+i*.349,y+1.475,back+.149)
		box(win,Vector3(.644,1.049,.132),22,Color("a58063"))
		front(win+Z*.077,.551,.891,10,Color("efd4a8"),.29)
		box(win-Y*.511+Z*.094,Vector3(.694,.068,.138),22)
		var edge=win+X*i*.271+Z*.092
		var velvet=[Color("9a4837"),Color("345073"),Color("456764")][job]
		for fold in 4:
			var start=edge+X*i*(.016+fold*.029)+Y*.562+Z*(.016 if fold%2 else .04)
			var knot=edge+X*i*(.061+fold*.012)-Y*.115
			var hem=edge+X*i*(.055+fold*.028)-Y*(.463+.043*sin(fold))
			var dye=velvet.lightened(.11) if fold%2 else velvet
			strut(knot,start,.041,-1,dye,.062)
			strut(knot,hem,.043,-1,dye,.062)
			box(hem,Vector3(.045,.025,.04),-1,trim)
		box(edge+X*i*.091-Y*.113,Vector3(.118,.049,.067),-1,GOLD)
	# A soot-stained band behind the hearth stops the wall from blooming.
	strut(Vector3(x-.874,y+2.085,back+.297),Vector3(x+.874,y+2.085,back+.297),.064,-1,BRONZE)
	var fireplace=Vector3(right-.625,y,back+.36)
	box(fireplace+Y*1.254,Vector3(.84,2.512,.56),20,WHITE,0.,Basis.IDENTITY,1.47)
	box(fireplace+Y*.69,Vector3(1.11,1.38,.69),20,Color("ccad97"))
	front(fireplace+Y*.516+Z*.355,.866,.899,29,WOOD_DARK)
	box(fireplace+Y*1.38,Vector3(1.158,.127,.84),22)
	for side in [-1,1]:
		var stick=fireplace+Vector3(side*.356,1.446,.29)
		column(stick,.063,.055,.062,7,-1,BRONZE)
		column(stick+Y*.061,.038,.041,.14+(side+1.)*.049,7,-1,BONE,.22)
		var ember=stick+Y*(.22+(side+1.)*.049)
		effect(ember,Vector2(.124,.22),WARM,.98,1)
		glow(ember,.241,Color("ffbe66"),.242)
	box(fireplace+Y*.101+Z*.447,Vector3(1.164,.171,.572),20,Color("b4977f"))
	box(fireplace+Y*.188+Z*.646,Vector3(.99,.057,.145),-1,IRON)
	for j in 4:strut(fireplace+Z*.53+X*(j-2)*.138,fireplace+Z*.562+X*(j-1)*.14+Y*.28,.133,22)
	var hearth=fireplace+Y*.357+Z*.57
	effect(hearth,Vector2(.74,.8),WARM,1.,1)
	glow(hearth,.776,Color("ff872c"),.471)
	practical(hearth+Y*.39+Z*.23,Color("ffb573"),3.09,1.22)
	practical(Vector3(x,y+1.87,z-1.56),Color("ffcf92"),3.82,.986)
	var shelf=Vector3(left+.535,y,back+.365)
	box(shelf+Y*1.014,Vector3(.95,2.02,.591),22)
	for j in 4:
		var at=shelf+Y*(.16+j*.556)
		box(at+Z*.25,Vector3(.942,.067,.349),22)
		for i in 3:
			var c=at+X*(i-1)*.253+Z*.33+Y*.033
			var colour=[Color("e8c28c"),Color("acd9e6"),Color("cf9783"),Color("9fd4ac")][(j*3+i+job)%4]
			if (i+j+job)%3==0:
				fixture(c,P.BOOKS,.296,.268+.032*(j%3),.131,Basis(Y,.053*(i-1)),WHITE,.094,.009,.0,j%2==0)
			elif (j+2*i+job)%4==2:
				fixture(c,P.CANISTER,.211,.271,.085,Basis.IDENTITY,Color("dcc4b8"),.06,.037)
			else:
				fixture(c,P.BOTTLE,.203,.289+.034*((i+j)%3),.059,Basis.IDENTITY,colour,.105,.042)
	box(Vector3(x,y+.59,back+.546),Vector3(1.63,.113,.768),22)
	box(Vector3(x,y+.371,back+.873),Vector3(1.384,.48,.076),7,Color("c0a68a"))
	for j in [-1,1]:
		var lip=Vector3(x+.573*j,y+.413,back+.925)
		box(lip,Vector3(.061,.214,.044),-1,BRONZE)
		box(lip+Y*.042,Vector3(.084,.069,.061),-1,GOLD)
	var cloth=Vector3(x,y+.428,back+.949)
	box(cloth,Vector3(.604,.432,.046),-1,carpet)
	for j in [-1,1]:
		box(cloth+Y*.158*j+Z*.028,Vector3(.586,.019,.017),-1,trim)
		box(cloth+X*.253*j+Z*.028,Vector3(.017,.427,.017),-1,trim)
	box(cloth+Z*.034,Vector3(.121,.121,.021),-1,trim,.092,Basis(Z,PI*.25))
	for s in [-1.,1.]:
		box(Vector3(x+s*.713,y+.299,back+.713),Vector3(.119,.585,.119),7)
		if job!=2:
			var wick=Vector3(x+s*.693,y+.656,back+.54)
			fixture(wick,P.LAMP,.247,.487,.056,Basis.IDENTITY,Color("e7c69c"),.093,.021)
			glow(wick+Y*.161+Z*.06,.326,WARM,.311)
	block(left+.03,right-.02,back-.2,back+1.09)
	var table=Vector3(x,y+.652,back+.741)
	if job==2:
		# Oil, spare wicks and the keeper's copper lamp.
		for side in [-1.,1.]:
			var at=table+X*side*.31
			lantern(at+Y*.206,.739)
		for j in 3:
			var at=Vector3(x+.048*(j-1),y+2.339,back+.477+j*.091)
			strut(at,at-Y*.364,.018,-1,BRONZE)
			column(at-Y*.443,.036,.048,.18,8,-1,[GOLD,BONE,IRON][j])
	elif job==0:
		# Loaves, tray and drying herbs.
		box(table+Y*.031,Vector3(1.015,.067,.437),22)
		for j in 4:
			var at=table+X*(j-1.5)*.236+Y*.067+Z*.07
			fixture(at,P.LOAF,.263,.163,.092,Basis(Y,.193*sin(j*2.11)),Color("fac895"),.126,.018,.102,j%2==1)
		for j in 5:
			var q=Vector3(x-.55+j*.216,y+2.451,back+.36)
			strut(q,q-Y*.245,.018,-1,BRONZE)
			var tint=Color("dc8276") if j%2 else Color("a0bf91")
			var stem=q-Y*.188
			for k in 6:
				var offset=Vector3((k%3-1)*.056,.0,.026*(k/3.))
				var tip=stem+offset-Y*(.136+.119*absf(sin(3.427*k+j)))
				strut(stem,tip,.017,7,Color("cd9d75"))
				for t in 3:
					var edge=Vector3(.038*(-1. if (k+t)%2==0 else 1.),-.047,.017)
					var node=stem.lerp(tip,.36+t*.311)
					quad(node,node+X*.019+Z*.009,node+edge,node-X*.016-Y*.031,-1,tint.darkened(.064*(t+k%3)),.089,Vector2.ONE,Z)
			box(stem,Vector3(.094,.038,.063),-1,BRONZE,.09)
	else:
		# The inn stores a guestbook and room keys above the counter.
		fixture(table+Z*.229,P.VISITOR,.674,.212,.057,Basis.IDENTITY,Color("f0d3b5"),.112,.016,.334)
		for j in 5:
			var q=Vector3(x-.436+j*.207,y+2.352,back+.146)
			box(q,Vector3(.167,.177,.089),22)
			fixture(q+Z*.079-Y*(.213+.036*(j%2)),P.KEY,.136,.302,.016,Basis(Z,.13*sin(1.4*j)),Color("ffe3b7"),.166,.003,.0,j%2==1)
	# Dark posts hide the cut edges as the facade lifts out of view.
	for s in [-1.,1.]:
		var end=Vector3(x+s*(w*.5-.068),y,z+.013)
		box(end+Y*1.247,Vector3(.165,2.542,.142),22,WOOD_DARK)
		box(end+Y*.158,Vector3(.212,.314,.185),20)
	person("baker"+str(idx),Vector3(x-.703,y+.04,z-1.56),[1,2,6][job],["烤饼师 · 安妮","旅店掌柜","守灯人"][job],1.,false)
