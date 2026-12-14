extends RefCounted
## The printed map uses the 3D trail splines recorded by the builder. The
## footprint, exit pins and live course are always projected by the field HUD.
const SEPIA=Color("cdbd9e")
const BRUME=Color("6f9eaa")
const COLD=Color("243e4f")
const INK=Color("122435")
var ui
func pt(x,z):
	return ui.chart_space(Vector3(x,.0,z))
func curve(coords,closed=false):
	var path=PackedVector2Array()
	var n=coords.size()
	for i in n:path.append(pt(coords[i][0],coords[i][1]))
	var result=PackedVector2Array()
	for i in (n if closed else n-1):
		var a=path[posmod(i-1,n)] if closed or i>0 else path[i]
		var b=path[(i+2)%n] if closed or i+2<n else path[n-1]
		for j in 4:result.append(path[i].cubic_interpolate(path[(i+1)%n],a,b,float(j)*.25))
	if not closed:result.append(path[-1])
	return result
func bank(coords,fill,stroke):
	var pts=curve(coords,true)
	var side=PackedVector2Array()
	for p in pts:side.append(p+Vector2(-1.4,8.5))
	ui.draw_colored_polygon(side,Color("0a1522e2"))
	ui.draw_colored_polygon(pts,fill)
	pts.append(pts[0]);side.append(side[0])
	ui.draw_polyline(pts,stroke,2.,true)
	ui.draw_polyline(side,Color("6793a053"),1.2,true)
func stream():
	var a=curve([[-2.26,-20.27],[-4.87,-16.9],[-4.02,-11.96],[-5.37,-6.42],[-4.39,-1.14],[-4.72,4.26],[-4.58,9.06],[-5.21,14.71],[-4.5,16.04]])
	var b=curve([[2.25,-20.27],[4.67,-16.9],[4.04,-11.96],[4.65,-6.42],[4.27,-1.14],[5.2,4.26],[4.75,9.06],[4.47,14.71],[4.,16.04]])
	var p=PackedVector2Array(a)
	var q=PackedVector2Array(b);q.reverse();p.append_array(q)
	ui.draw_colored_polygon(p,Color("172e41"))
	for j in range(1,9):
		var r=PackedVector2Array()
		for k in a.size():
			r.append(a[k].lerp(b[k],float(j)/9.)+Vector2(sin(.55*k+.61*j)*4.,.0))
		ui.draw_polyline(r,Color("75afc63f"),1.16,true)
	for i in 10:
		var top=pt(-2.45+.5*i,-18.9+.2*cos(i*1.1))
		ui.draw_line(top,top+Vector2(-1.,15.+4.*cos(i*3.1)),Color("8ab6c4aa"),1.6,true)
	for i in 5:ui.draw_arc(pt(-2.16+1.1*i,-17.5),6.,3.66,6.12,10,Color("9bcadaab"),1.45,true)
func bridge(z,hanging):
	var y=pt(0.,z).y
	var left=pt(-6.46,z).x;var right=pt(6.46,z).x
	var h=10. if hanging else 15.
	var span=right-left
	ui.box(left,y-h,span,h*2.,Color("3d515a"))
	for k in 23:
		var x=left+span*(k+.5)/23.
		ui.ln(x,y-h,x,y+h,Color("83949588"),1.21)
	for side in [-1.,1.]:
		var yl=y+side*h
		ui.ln(left,yl,right,yl,Color("d3c9ae"),1.6)
		if hanging:
			var wire=PackedVector2Array()
			for k in 23:
				var f=float(k)/22.
				wire.append(Vector2(lerpf(left,right,f),yl+side*(1.+12.*pow(f*2.-1.,2.))))
			ui.draw_polyline(wire,Color("c5b78e"),1.18,true)
		for x in [left,right]:ui.kite(Vector2(x,yl),4.,SEPIA)
	ui.center("吊桥" if hanging else "石桥",left,y-h-10.,span,16,ui.RICE,ui.strong,true)
func steps(x,a,b):
	var l=pt(x-1.88,a);var r=pt(x+1.88,b)
	ui.draw_rect(Rect2(l,r-l),Color("516775"))
	for j in 10:
		var y=lerpf(l.y,r.y,(j+.5)/10.)
		ui.ln(l.x,y,r.x,y,Color("a0b5b5"),1.48)
	ui.ln(l.x,l.y,l.x,r.y,BRUME,1.42);ui.ln(r.x,l.y,r.x,r.y,BRUME,1.42)
func spruce(x,z,h,c):
	var p=pt(x,z)
	var points=PackedVector2Array()
	for delta in [[-.06,.09],[-.06,-.14],[-.399,-.14],[-.215,-.436],[-.313,-.421],[-.136,-.711],[-.232,-.69],[.0,-1.02],[.232,-.69],[.136,-.711],[.313,-.421],[.215,-.436],[.399,-.14],[.06,-.14],[.06,.09]]:
		points.append(p+Vector2(delta[0],delta[1])*h)
	ui.draw_colored_polygon(points,c)
	ui.draw_polyline(PackedVector2Array([p+Vector2(-.307,-.421)*h,p+Vector2(-.136,-.711)*h,p+Vector2(-.223,-.69)*h,p+Vector2(.0,-1.02)*h,p+Vector2(.224,-.69)*h]),Color("b5d4d293"),1.3,true)
func forest():
	for cluster in [[-27.73,-9.73,3],[-22.55,-15.32,4],[-19.84,-6.192,5],[-9.92,-6.22,3],[-25.44,3.26,3],[-15.88,1.47,3],[-11.72,14.91,4],[6.76,3.14,4],[17.18,14.81,3],[22.83,1.23,4],[25.61,-7.715,3],[8.51,-14.183,3],[19.77,-6.316,3],[11.17,-24.886,3],[22.28,-20.564,3]]:
		for k in cluster[2]:
			var x=cluster[0]+1.13*(k-(cluster[2]-1)*.5)
			var z=cluster[1]+sin(x*1.673)*.524
			spruce(x,z,21.+5.6*sin(x*2.174),Color("182f3c") if k%2==0 else Color("1a3846"))
func peak(x,z,w):
	var pos=pt(x,z)
	var points=[Vector2(-.86,.0),Vector2(-.28,-.663),Vector2(-.163,-.461),Vector2(.08,-.847),Vector2(.38,-.373),Vector2(.48,-.513),Vector2(.873,.0)]
	var pts=PackedVector2Array()
	for v in points:pts.append(pos+v*w)
	ui.draw_colored_polygon(pts,Color("21394a"))
	ui.draw_polyline(pts,Color("83a7b8b4"),1.55,true)
	ui.draw_colored_polygon(PackedVector2Array([pts[3],pts[4],pts[6],pos+Vector2(-.11,-.03)*w]),Color("172838"))
	ui.draw_polyline(PackedVector2Array([pos+Vector2(-.12,-.533)*w,pos+Vector2(.08,-.847)*w,pos+Vector2(.249,-.583)*w]),Color("cedcdac4"),2.,true)
func paint(canvas):
	ui=canvas
	stream()
	for v in [[-24.878,-17.953,36.],[-20.46,-18.19,51.],[-15.33,-18.11,42.],[-10.41,-17.876,48.],[-6.21,-18.93,31.],[5.648,-19.818,34.],[7.252,-22.146,32.],[-22.98,-2.126,34.],[-19.135,-2.43,42.],[8.549,-2.976,31.],[22.106,-2.731,46.]]:
		peak(v[0],v[1],v[2])
	bank([[-27.543,-13.68],[-25.48,-16.17],[-20.15,-16.49],[-15.325,-16.021],[-9.726,-16.68],[-6.455,-15.571],[-5.524,-12.447],[-6.22,-8.27],[-5.96,-5.825],[-8.534,-5.158],[-13.395,-5.63],[-17.221,-4.947],[-21.169,-5.633],[-25.69,-5.774],[-27.248,-8.127]],Color("344f5c"),Color("80a3ab"))
	bank([[-27.296,2.143],[-24.79,-.293],[-19.778,.113],[-14.746,-.692],[-10.695,-.444],[-7.36,-.01],[-6.127,2.469],[-6.474,5.968],[-5.633,8.837],[-6.024,13.992],[-7.161,15.614],[-12.52,15.034],[-17.728,15.695],[-23.661,15.18],[-25.718,13.483],[-25.514,11.126],[-28.023,9.533],[-28.274,7.369],[-26.263,5.091]],Color("253f4f"),Color("6f949f"))
	bank([[6.969,-15.366],[10.146,-16.728],[14.06,-16.361],[17.86,-16.973],[21.312,-16.145],[25.085,-16.383],[26.583,-14.141],[27.342,-10.833],[26.371,-5.788],[22.137,-5.237],[19.492,-5.826],[15.323,-5.334],[10.546,-5.82],[7.221,-4.947],[5.954,-6.385],[6.263,-9.238],[5.786,-11.763]],Color("344f5c"),Color("80a3ab"))
	bank([[6.724,.222],[10.973,-.554],[15.021,.064],[19.133,-.63],[25.396,-.244],[26.829,2.325],[26.317,6.53],[27.194,10.761],[26.065,14.843],[23.385,15.642],[18.463,15.097],[15.072,15.735],[11.097,15.164],[6.713,15.329],[5.888,12.286],[6.457,9.259],[5.936,6.765],[6.427,3.528]],Color("253f4f"),Color("6f949f"))
	bank([[9.034,-25.615],[12.672,-27.379],[16.72,-27.825],[20.484,-27.223],[23.291,-27.459],[24.383,-24.03],[23.45,-20.517],[20.246,-20.555],[16.574,-20.125],[11.861,-20.555],[9.496,-21.776]],Color("47606a"),Color("a2bcc1"))
	for record in ui.app.environment.get_meta("tracks",[]):
		var path=PackedVector2Array()
		for xyz in record[0]:path.append(ui.chart_space(xyz))
		var wide=record[1]>2.6
		ui.draw_polyline(path,Color("c5bca921"),record[1]*4.5,true)
		ui.draw_polyline(path,Color("d1c7a9b1") if wide else Color("d4c8af79"),4.3 if wide else 2.6,true)
	steps(-12.57,-5.41,-.42);steps(15.02,-5.41,-.42);steps(16.7,-20.63,-16.21)
	bridge(-9.26,true);bridge(8.56,false)
	forest()
	for v in [[-7.12,-14.547,6.54],[-6.43,-14.946,9.23]]:
		var p=pt(v[0],v[1])
		ui.draw_arc(p,v[2],.0,TAU,27,SEPIA,1.6,true)
		for k in 5:ui.draw_line(p,p+Vector2.RIGHT.rotated(TAU*k/5.)*v[2],SEPIA,1.2,true)
	for text in [["巡林营地",-20.,1.426],["北坡中继塔",16.422,-28.531],["水轮房",-5.72,-16.431]]:
		var p=pt(text[1],text[2])
		ui.center(text[0],p.x-82.,p.y,164.,16,ui.CHALK,ui.strong,true)
	ui=null
