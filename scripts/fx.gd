extends "res://scripts/dragon_fx.gd"

func _bolt(a:Vector2,b:Vector2,col,amount,seed_id):
	var vec=b-a
	var perp=vec.normalized().orthogonal()
	var path=PackedVector2Array()
	for j in 19:
		var k=j/18.
		var offset=sin(j*75.133+seed_id*27.53)*sin(k*PI)*amount
		path.append(a+vec*k+perp*offset)
	draw_polyline(path,alpha(col,.21),12.,true)
	draw_polyline(path,alpha(col,.85),4.,true)
	draw_polyline(path,Color("f1fcff"),1.65,true)

func _ellipse(p,rad,scale_y,col,w=2.1,start=0.,stop=TAU):
	draw_set_transform(p,0.,Vector2(1.,scale_y))
	draw_arc(Vector2.ZERO,rad,start,stop,56,col,w,true)
	draw_set_transform(Vector2.ZERO,0,Vector2.ONE)

func _ring(p,r,col,t):
	var q=clampf(t,0.,1.)
	if q<.004 or q>.996:return
	var a=sin(q*PI)
	var rot=time*2.
	var rad=r*(.76+q*.35)
	for j in 2:
		_ellipse(p,rad+j*9.,.39,alpha(col,a*(.85-j*.37)),2.4)
	for k in 8:
		var off=TAU*k/8.+rot
		var v=p+Vector2(cos(off),sin(off)*.39)*(rad+3)
		diamond(v.x,v.y,5.*a,alpha(WHITE,a))
		_ellipse(p,rad-9.,.39,alpha(col,.62*a),4.,off,off+.37)

func _sparkburst(p,col,t,scale_factor=1.,index=0):
	if t<=.004 or t>=.996:return
	var alpha_v=sin(pow(t,.6)*PI)
	if alpha_v<.035:return
	var eased=1.-pow(1.-t,3.)
	for j in 17:
		var angle=j*2.399+index*.533
		var dir=Vector2(cos(angle),sin(angle)*.84)
		var dist=(60.+fposmod(j*9.41,97.))*scale_factor
		var target=p+dir*dist*eased+Vector2(0,48.*t*t)
		var lead=p.lerp(target,.53+.38*t)
		var perp=dir.orthogonal()
		var color=WHITE if j%3==1 else col
		tri(lead-perp*2.5*alpha_v,lead+perp*2.5*alpha_v,target,alpha(color,alpha_v))
		if j%3==0:diamond(target.x,target.y,3.8*alpha_v,alpha(color,alpha_v))
	if t<.49:
		star(p.x,p.y,66.*(1.-t*2.)*scale_factor,alpha(WHITE,1.-t*2.))
		draw_circle(p,31.*(1.-t*2.),alpha(col,.38*(1.-t*2.)))
	draw_arc(p,72.*eased*scale_factor,0,TAU,54,alpha(col,.73*(1.-t)),3.4*(1.-t)+.5,true)

func _slash(p,angle,t,r,col):
	if t<=.004 or t>=.996:return
	var amp=sin(pow(t,.68)*PI)
	var off=angle-.5+t*.65
	var dir=Vector2.from_angle(off)
	var normal=dir.orthogonal()
	var poly=[]
	for j in 15:
		var k=j/14.
		var pos=p+r*dir*(k*2.-1.)+normal*r*(.68*pow(2.*k-1.,2.)-.23)
		poly.append(pos)
	for j in 15:
		var k=j/14.
		var pos=p+r*dir*(1.-2.*k)+normal*r*(.68*pow(2.*k-1.,2.)-.23)+normal*(11.*amp*sin(k*PI))
		poly.append(pos)
	shape(poly,alpha(col,amp*.87))
	var edge=poly.slice(0,15)
	polyline(edge,alpha(WHITE,amp),2.4)

# The opening and closing shutter crop the picture at a fixed scale. A one-
# texel guard band at each edge keeps adjacent portraits out of the frame.
const SIGNAL=preload("res://art/signal_cutins.png")
func _cut_in(i,t):
	var d=smoothstep(.0,.163,t)*(1.-smoothstep(.794,1.,t))
	if d<=.012:return
	var accent=[Color("88d7ff"),Color("ffa7d5"),Color("d0b2fa"),Color("8df3e8")][i]
	var slide=(1.-smoothstep(.0,.22,t))*101.-smoothstep(.785,1.,t)*112.
	if app.reduce_motion:slide=.0
	var mid=443.
	var half=roundf(49.*d)*4.
	if half<1.:return
	var y=mid-half
	var height=half*2.
	var sheet=SIGNAL.get_size()
	var strip=sheet.y*.25
	var sw=sheet.x*.91
	var sh=(strip-5.)*half/196.
	var sx=(sheet.x-sw)*.5-slide*.47
	var src=Rect2(maxf(1.,sx),strip*(i+.5)-sh*.5,sw,sh)
	box(0.,0.,1600.,900.,alpha(Color("020712"),.718*d))
	crop_tex(SIGNAL,Rect2(0.,y,1600.,height),src,Color("f1eef4"))
	gradient(Rect2(-1.,y,701.,height),Color("060919f7"),Color("070d1c00"),true)
	for j in 2:
		var line_y=y+j*height
		var side=1.-2.*j
		box(0.,line_y-2.,1600.,4.,Color("10172c"))
		box(0.,line_y,1600.,2.,accent)
		for n in 12:
			var base_x=posmod(int(157.*n+side*t*341.),1680)-56.
			box(base_x,line_y+side*5.,9.+(n%4)*7.,3.,alpha(accent,.71))
	if d>.78:
		var xx=99.-roundf(slide*.38)
		var yy=mid+15.
		var hue=Color("080f22")
		_fade_strip(xx-57.,mid-101.,419.,36.,alpha(hue,.45),.22)
		symbol(["斩击","脉冲","星光","治疗"][i],Vector2(xx+12.,mid-84.),11.,accent)
		txt(Rules.NAMES[i],xx+40.,mid-75.,26.,accent,112.,0,strong,true)
		var width=dimension(Rules.UT[i],heavy,68.)
		txt(Rules.UT[i],xx-3.,yy+7.,68.,Color("080611"),-1,0,heavy)
		txt(Rules.UT[i],xx-5.,yy+3.,68.,FROST,-1,0,heavy,true)
		box(xx,yy+34.,width+24.,3.,accent)
		_pip(Vector2(xx+width+27.,yy+35.),6.,FROST)
		for n in 3:box(xx+width+37.+n*10.,yy+34.,6.-n,3.,alpha(accent,.9-.19*n))
		for n in 8:
			var p=Vector2(xx+13.+n*34.,yy+63.)
			_pip(p,3. if n%3 else 5.,alpha(accent,.57+d*.37))
			if n<7:box(p.x+7.,p.y-1.,20.,2.,alpha(accent,.28))

# Segmented projected shield. The vertices on either side of a crack are shared
# until the contact hold ends. Each facet then has its own spin and parabola.
const RIM=[Vector2(0.,-.99),Vector2(.44,-.83),Vector2(.81,-.69),Vector2(.77,-.13),Vector2(.68,.31),Vector2(.42,.67),Vector2(0.,.97),Vector2(-.42,.67),Vector2(-.68,.31),Vector2(-.77,-.13),Vector2(-.81,-.69),Vector2(-.44,-.83)]
func _fracture(p,age,scale_factor,seed_id):
	if age<-.088 or age>.78:return
	var acc=Color("ffc978")
	var rim=Color("a4f2ff")
	var slow=app.reduce_motion
	var size=89.*scale_factor
	var arrive=smoothstep(-.09,.0,age)
	var t=clampf((age-.065)/.51,0.,1.)
	var fly=1.-pow(1.-t,2.8)
	var fade=arrive*(1.-smoothstep(.35,1.,t))
	var punch=1.-smoothstep(.0,.156,maxf(age,0.))
	var root=p+Vector2(.025,-.01)*size
	if fade>.006:
		draw_circle(root,size*(1.04+fly*.81),alpha(Color("ffb465"),.085*fade))
		for j in RIM.size():
			var a=RIM[j]*size
			var b=RIM[(j+1)%RIM.size()]*size
			var mid=(a+b)/3.
			var seed=j*22.73+seed_id*.91
			var dir=mid.normalized()
			var offset=dir*fly*size*(.77+.96*absf(sin(seed)))+Vector2(0,t*t*size*.94)
			if slow:offset*=.49
			var ang=t*(.61+absf(sin(seed))*3.86)*(-1. if j%2==0 else 1.)
			var pivot=root+mid+offset
			var fork=mid*.89+dir.orthogonal()*(4.5+2.*sin(seed))
			var v0=pivot+(a-mid).rotated(ang)
			var v1=pivot+(b-mid).rotated(ang)
			var tip=pivot+(-mid+fork*.28).rotated(ang)
			var edge=acc if j%3==0 else rim
			var body=Color("b4f0fa") if j%2==0 else Color("5888bf")
			tri(tip,v0,v1,alpha(body.lerp(acc,fly*.85),(.17+punch*.35)*fade))
			polyline([tip,v0,v1,tip],alpha(edge,.8*fade),1.55)
			draw_line(v0,v1,alpha(WHITE,.95*fade),4.2,true)
			draw_line(v0.lerp(tip,.08),v1.lerp(tip,.08),alpha(acc,.93*fade),1.8,true)
		if age>=0.:
			for n in 22:
				var r=Vector2.from_angle(n*2.399+.21*seed_id)
				var point=p+r*size*(.24+fly*(1.06+.91*absf(cos(n*2.31))))+Vector2(0.,t*t*size*.62)
				var v=r.rotated(t*(3.+n%5))*size*(.043+.071*absf(cos(n*1.41)))*(1.01-t*.51)
				tri(point-v,point+v,point+v.orthogonal()*.59,alpha(acc if n%3==1 else WHITE,fade))
			var wave=size*(.31+1.78*fly)
			draw_arc(root,wave,0,TAU,88,alpha(acc,.87*fade),1.+4.7*fade,true)
			draw_arc(root,wave+10.,0,TAU,88,alpha(WHITE,.57*fade),1.47,true)
			_ellipse(root+Vector2(0,9),wave*1.32,.32,alpha(rim,.84*fade),2.2)
			if not slow and punch>.01:
				star(root.x,root.y,size*.92*punch,alpha(WHITE,punch))
				var edge=Vector2(174.*scale_factor*punch,-11.*punch)
				tri(root-edge,root+edge,root+Vector2(0,9.*punch),alpha(WHITE,punch))
	if age<.042:return
	var opacity=smoothstep(.042,.122,age)*(1.-smoothstep(.485,.746,age))
	var slide=1.-smoothstep(.04,.18,age)
	var tag=p+Vector2(-22.*slide,13.-17.*smoothstep(.10,.56,age))
	if opacity>.006:
		# A single seal against the flying shield fragments. Do not stack a
		# second panel or English subtitle over the creature.
		var length=86.*minf(1.,opacity*3.)
		_fade_strip(tag.x-length,tag.y-25.,length*2.,47.,alpha(Color("1c1d27"),opacity*.85),.29)
		center("破 盾",tag.x-68.,tag.y+11.,136.,30.,alpha(Color("ffe3a3"),opacity),strong,true)
		for side in [-1,1]:
			var k=tag+Vector2(side*(57.-slide*12.),0.)
			_pip(k,4.,alpha(acc,opacity))
			ln(k.x+side*8.,k.y,k.x+side*32.,k.y,alpha(acc,.82*opacity),1.46)

func _impact_number(hit,age,dest,beat,group,heal):
	if age<0. or age>.56:return
	var t=clampf(age/.56,0.,1.)
	var fade=1.-smoothstep(.58,1.,t)
	var off=0. if group<2 else (-36. if beat%2==0 else 36.)
	var head=dest+Vector2(off,-27.-41.*(1.-pow(1.-t,3.)))
	if hit.id==5:
		# Floating enemies have their weak points above them. Place the
		# damage to the open side of the sprite while the hit is visible.
		head.x=dest.x+107.+(16. if beat%2 else .0)
		head.y=dest.y+29.-t*35.
	if hit.broken:head.y-=18.
	var col=Color("b6ffe1") if heal or hit.damage<0 else (GOLD if hit.weak or hit.broken else WHITE)
	var number=("+" if hit.damage<0 else "")+str(absi(hit.damage))
	var status="复苏" if hit.revived else ("WEAK" if hit.weak and not hit.broken else "")
	if not hit.damage and not heal:number=hit.text
	if status!="":
		center(status,head.x-85,head.y-48,170,21,alpha(CYAN if hit.revived else GOLD,fade),strong if hit.revived else display,true)
	var sz=42+int(12.*sin(clampf(t*3.2,0.,1.)*PI))
	center(number,head.x-103,head.y,206,sz if hit.damage or heal else 26,alpha(col,fade),title_font if hit.damage or heal else strong,true)

# Map particle origins back to a particular cel. This keeps the breath at
# the muzzle and the indicator lamp inside the hub throughout camera motion.
func _socket(i,x,y):
	var stage=app.stage
	var key=stage.poses[i]
	var tex=stage.textures[key]
	var scale=stage.height_at(i)/tex.get_height()
	return stage.at(i)+(Vector2(x,y)-Vector2(.5,1.))*tex.get_size()*scale

func _mist_puff(point,t,reach,lift,ink,side=1.):
	if t<=0. or t>=1.:return
	var tick=floorf(t*20.)/20.
	for j in range(6):
		var p=(tick-.046*j)/.77
		if p<=.0 or p>=1.:continue
		var shell=sin(p*PI)
		var x=(1.-pow(1.-p,2.))*reach+sin(j*5.79)*lift*.28*p
		var y=lift*p*p+sin(j*2.44+tick*.9)*8.7*p
		var at=(point+Vector2(side*x,-y)).snapped(Vector2(2.5,2.5))
		var w=2.5*maxf(1.,roundf((.9+shell*2.34)*(1.+(j%3)*.39)))
		var c=alpha(ink,shell*(.196 if j%2 else .25))
		box(at.x-w,at.y-w*.54,w*2.,w*1.08,c)
		box(at.x-.52*w,at.y-.88*w,1.02*w,w*.41,c)
		box(at.x-.66*w,at.y+w*.53,w*.87,w*.28,alpha(c,c.a*.61))

func _beast_idle(view):
	if app.still_idle or app.reduce_motion or app.overlay!="" or app.photo:return
	for i in range(4,7):
		var unit=view[i]
		if unit.hp<=0 or unit.broken or app.stage.poses[i]!=unit.kind:continue
		var phase=time+(i-4)*1.896
		var spot=Vector2.ZERO
		var tone=BRASS
		match unit.kind:
			"bear":
				_mist_puff(_socket(i,.983,.211),fposmod(phase+.426,3.416)/1.17,65.,33.,Color("d7edf8"))
				spot=_socket(i,.519,.301);tone=Color("8ae0df")
			"wolf":
				_mist_puff(_socket(i,.971,.323),fposmod(phase+.248,2.951)/.921,51.,16.,Color("d6e9ff"))
			"tortoise":
				for v in range(2):
					_mist_puff(_socket(i,.263+v*.152,.094),fposmod(phase+v*.314,3.159)/1.345,21.,53.,Color("adc9df"),-1.)
				spot=_socket(i,.342,.508)
			"spider":
				spot=_socket(i,.761,.486);tone=Color("f16a67")
			"vendor":
				spot=_socket(i,.683,.214);tone=Color("93dfe5")
			"dragon":
				_mist_puff(_socket(i,.792,.32),fposmod(phase+.671,3.641)/1.146,64.,19.,Color("ade6cb"))
		if spot!=Vector2.ZERO:
			var pulse=pow(maxf(0.,sin(phase*2.77)),3.)*.664
			if pulse>.016:
				var p=spot.round()
				box(p.x-5.,p.y-2.,10.,4.,alpha(tone,pulse))
				box(p.x-2.,p.y-5.,4.,10.,alpha(tone,pulse*.884))
				box(p.x-1.,p.y-1.,3.,3.,alpha(FROST,pulse))

# Snow kicked up by the feet has a short ballistic arc. Use the same
# impact marker that moves the hit point and calls the sound mixer.
func _snow_spray(p,age,large=false,reverse=false):
	if age<0. or age>.483 or app.reduce_motion or app.stage.plate_name!="snowtrail":return
	var t=age/.483
	var fall=1.-smoothstep(.58,.994,t)
	var n=21 if large else 10
	for j in n:
		var seed=sin(j*67.234+7.139)
		var u=clampf(t*(1.12+.184*seed),0.,1.)
		if u==1.:continue
		var flight=4.*u*(1.-u)
		var vx=seed*(138. if large else 81.)+(-46. if reverse else 28.)
		var dz=sin(j*71.39+1.36)
		var at=p+Vector2(vx*(.19+u),dz*u*21.-flight*(.34+absf(dz))*(51. if large else 23.))
		at=at.snapped(Vector2(2.,2.))
		var size=2.+float(j%3)*1.65
		var ink=alpha(MILK if j%4 else WATER,(.35+.425*absf(seed))*fall)
		box(at.x,at.y,size*1.42,size,ink)
		if j%4==0:box(at.x+2.,at.y-size*.41,size*.82,size*.46,alpha(FROST,ink.a))

func _hostile_cast(e,id,dest,ground,age,col):
	var u=e.before[e.actor]
	var kind=u.kind
	var k=clampf((age+.218)/.223,.0,1.)
	var travel=sin(k*PI)
	var after=clampf(age/.378,.0,1.)
	var amplitude=sin(PI*after)
	if u.mode=="feed":
		var source_uv={"dragon":Vector2(.91,.52),"bear":Vector2(.834,.383),"spider":Vector2(.729,.434),"vendor":Vector2(.554,.547)}.get(kind,Vector2(.5,.574))
		_drain_pulse(dest,_socket(e.actor,source_uv.x,source_uv.y),age,id)
	elif kind=="jelly":
		_electric_tendril(_socket(e.actor,.848,.647),dest,age)
		if amplitude>.003:_ellipse(ground,33.+89.*after,.267,alpha(col,amplitude*.72),2.8)
	elif kind=="spider":
		_silk_snare(_socket(e.actor,.732,.436),dest,age,id)
	elif kind=="vendor":
		_can_volley(_socket(e.actor,.581,.469),dest,age,id)
	elif kind=="dragon":
		# Drawing one plume per frame keeps a single shared point of origin.
		if id==e.hits[0].id:
			var destinations=[]
			for hit in e.hits:
				if hit.id<4:destinations.append(app.stage.at(hit.id,.5))
			_heat_front(_socket(e.actor,.921,.549),destinations,age)

	else:
		# Frost and shockwaves arrive from the ground up. Keep the figure
		# and damage figures visible through the gaps in the ice.
		if travel>.0:
			var shell=app.stage.pts[e.actor].lerp(ground,k)
			_ellipse(shell,59.+k*50.,.25,alpha(col,travel*.654),3.)
		if amplitude>.0:
			_ellipse(ground,39.+after*135.,.319,alpha(col,1.-after),3.46)
			for j in range(5):
				var at=ground+Vector2((j-2.)*29.,sin(j*3.84)*12.)
				var high=(46.+29.*cos(j*4.7+id))*amplitude
				var tip=at+Vector2((j-2)*13.,-high)
				tri(at+Vector2(-12,0),tip,at+Vector2(13,0),alpha(col,.646*amplitude))
				tri(at,tip,at+Vector2(7,0),alpha(FROST,.827*amplitude))
			_snow_spray(ground,age,false)

func _effects(e,t):
	var world=app.stage
	var actor=e.actor
	if app.ev_time<app.cut:
		_cut_in(actor,app.ev_time/app.cut)
		return
	if e.has("dragon_move"):
		_dragon_attack(e)
		for beat in e.track:
			for impact in beat.hits:
				var age=e.time-beat.at
				var target=world.at(impact.id,.56)
				_impact_number(impact,age,target,beat.idx,e.track.size(),false)
				if impact.text=="抵御" and age>=.0 and age<.48:
					center("抵御",target.x-64.,target.y+26.,128.,18.,alpha(WATER,1.-smoothstep(.23,.48,age)),strong,true)
		return
	var el=e.element
	var col=E.get(el,CYAN)
	var contact=preload("res://scripts/beast_motion.gd").close_hit(e)
	if actor>=4:
		col={"wolf":Color("c4e6fa"),"bear":Color("f3c585"),"dragon":Color("89ddc0"),"gargoyle":Color("dfac88"),"jelly":Color("8de9e5"),"tortoise":Color("b6d1fc"),"spider":Color("ef8395"),"mantis":Color("b7d48b")}.get(e.before[actor].kind,col)
		if e.before[actor].kind=="dragon" and e.before[actor].mode=="sweep":col=Color("ffc183")
		if e.before[actor].mode=="feed":col=Color("a1e8cf")
	var pos=world.at(actor,.54)
	if contact and e.track.size()>0:
		var start=e.time-e.track[0].start
		_snow_spray(world.anchor(actor),start,e.before[actor].kind=="bear",true)
	var heal=el=="治疗"
	var support=heal or el=="防御"
	var power=1.27 if e.burst else 1.+e.boost*.09
	if el=="破防":
		center("行动中断",pos.x-115,pos.y-44,230,27,GOLD,strong,true)
		return
	if e.burst:
		col=[Color("80d7ff"),Color("ff78bb"),Color("c499ff"),Color("63ffde")][actor]
		_ring(world.pts[actor],136.,col,clampf(t*1.28,0.,1.))
	for b in e.track:
		var age=e.time-b.at
		if age<-.24 or age>.82:continue
		var j=b.idx
		var k=age/.295
		var charge=sin(PI*clampf((age+.236)/.254,0.,1.))
		if charge>.01 and not support:
			star(pos.x+(-31 if actor<4 else 36),pos.y-16,25.*charge*power,alpha(col,charge))
			if el in ["星光","电弧"]:_ring(world.pts[actor],76.,col,clampf((age+.229)/.26,0.,1.))
		for hit in b.hits:
			var id=hit.id
			var dest=world.at(id,.53)
			var ground=world.pts[id]
			var spread=Vector2(14.*sin(j*2.3),17.*cos(j*3.5))*minf(1.,j)
			if actor>=4 and actor==id:
				_impact_number(hit,age,dest,j,e.track.size(),true)
				continue
			if not support:
				if contact:
					var kind=e.before[actor].kind
					if kind in ["wolf","gargoyle","mantis","dragon","bear"]:
						var length=126. if kind in ["dragon","bear"] else 89.
						for n in (2 if kind=="mantis" else 3):
							var tilt=-.97+float(n)*.063
							if kind=="mantis" and n==1:tilt=.974
							_slash(dest+Vector2(n*14.-14.,n*3.),tilt,k+.10-.033*n,length*(1.-.054*absf(n-1.)),col)
					if kind in ["bear","tortoise"] and age>.0 and age<.367:
						_ellipse(ground,39.+age*336.,.287,alpha(col,1.-age/.367),3.25)
					_snow_spray(ground,age,kind in ["bear","tortoise","dragon"])
				elif actor>=4:
					_hostile_cast(e,id,dest,ground,age,col)
				elif el=="斩击":
					_slash(dest+spread,-.64+1.17*(j%2),k+.10,116.*power,col)
				elif el=="星光":
					var c=clampf((age+.174)/.174,0.,1.)
					if c>0. and c<1.:
						var tail=dest+spread+Vector2(143.-j%2*221.,-344.)*(1.-c)
						var dir=Vector2(78.-j%2*112.,-164.)
						tri(tail-Vector2(14,4),tail+Vector2(14,4),tail+dir,alpha(col,.63))
						star(tail.x,tail.y,31.*power,WHITE)
					if k>0. and k<1.:
						_ring(ground,117.*power,col,k)
						star(dest.x,dest.y,93.*power*(1.-k),alpha(col,1.-k))
				elif el=="电弧":
					if age>-.072 and age<.113:
						_bolt(pos,dest+spread,col,23.*power,floor(time*21.)+j)
						if hit.broken or e.burst:_bolt(dest+Vector2(80,-286),dest,col,43.,floor(time*17.)+3.)
				else:
					var c=clampf((age+.123)/.123,0.,1.)
					if c>0. and c<1.:
						var tip=pos.lerp(dest+spread,c)
						var beam=(dest+spread-pos).normalized()
						var tail=tip-beam*minf(pos.distance_to(tip),142.*power)
						var flank=beam.orthogonal()*8.*power
						tri(tail,tip-flank,tip+flank,alpha(col,.85))
						draw_line(tail,tip,WHITE,3.*power,true)
						draw_circle(tip,9.*power,alpha(col,.81))
						star(tip.x,tip.y,18.,WHITE)
				_sparkburst(dest+spread,col,k,power*(.77 if hit.broken else 1.),j+id)
			else:
				var life=clampf((t-.14)/.77,0.,1.)
				var amp=sin(life*PI)
				_ring(ground,72.,col,life)
				for m in 11:
					var p=ground+Vector2(57.*sin(m*2.77),-147.*fposmod(life+.12*m,1.))
					star(p.x,p.y,amp*(5.+m%4*2.),alpha(col,amp*.89))
				if el=="防御":symbol("guard",dest,38.*amp+.05,alpha(col,amp))
			if id==4 and hit.damage>0 and e.before[id].get("duel",false) and not hit.broken:
				_dragon_scales(dest,age,j,e.shown[id].broken)
			if hit.broken:
				_fracture(dest,age,clampf(world.height_at(id)/197.,.74,1.17),id)
			_impact_number(hit,age,dest,j,e.track.size(),heal)
	if e.has("interrupted") and e.break_time>=0.:
		var stop=e.time-e.break_time
		if stop<.92:
			var at=world.pts[4]+Vector2(.0,88.)
			center("已打断　"+e.interrupted,at.x-178.,at.y,356.,21.,BRASS,strong,true)
	if e.track.size()>1 and e.landed>=0:
		var at=e.track[e.landed].at
		var recent=1.-smoothstep(.007,.142,e.time-at)
		var ac=Color("ffce80") if e.break_count>0 else col
		var line="%d 连击     %d 伤害"%[e.landed+1,e.damage_done]
		var opacity=clampf((e.duration-e.time)/.177,.0,1.)
		_fade_strip(641.,755.,318.,44.,alpha(JET,.73*opacity),.29)
		center(line,644.,785.,312.,22+int(3.*recent),alpha(ac,opacity),strong,true)

	if not app.reduce_motion and e.burst and e.landed==0:
		var flash=clampf((e.time-e.track[0].at)/.128,0.,1.)
		if flash<1.:box(0,0,1600,900,alpha(col,.137*sin(flash*PI)))
