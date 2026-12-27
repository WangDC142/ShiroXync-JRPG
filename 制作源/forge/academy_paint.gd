extends SceneTree
# Windbell watercourse school: hand-designed repeats in local texel coordinates.
func _initialize():
	for key in ["tidetile","tideglass","tiderose"]:
		var size=Vector2i(128,224) if key=="tideglass" else Vector2i(192,192)
		var tex=Image.create_empty(size.x,size.y,false,Image.FORMAT_RGBA8)
		var normals=Image.create_empty(size.x,size.y,false,Image.FORMAT_RGB8)
		var heights=Image.create_empty(size.x,size.y,false,Image.FORMAT_RF)
		var rng=RandomNumberGenerator.new()
		rng.seed=2317
		for y in size.y:
			for x in size.x:
				var p=Vector2(x+.5,y+.5)
				var c=Color.TRANSPARENT
				var h=0.
				if key=="tidetile":
					# Six staggered courses, each ending in a fluted fish scale.
					var row=floori(p.y/24.)
					var dx=fposmod(p.x+16*(row%2),32.)-16.
					var v=fposmod(p.y,24.)
					if v>9.+sqrt(256.-dx*dx):
						row+=1;v-=24.;dx=fposmod(p.x+16*(row%2),32.)-16.
					var seam=minf(16.-absf(dx),16.-Vector2(dx,maxf(0.,v-9.)).length())
					var chip=sin(floorf((p.x+16*(row%2))/32.)*19.+posmod(row,8)*3.7)
					c=Color("214059").lerp(Color("54928d"),.37+.25*chip+.21*v/24.)
					c=c.lerp(Color("94b7a2"),.49*(1.-smoothstep(.8,2.9,absf(seam-2.3))))
					if seam<1.1:c=Color("152836")
					h=clampf(seam/3.,0.,1.)*.62+.25*v/24.
				elif key=="tideglass":
					var q=p-Vector2(64,81)
					var edge=minf(62.-absf(q.x),minf(221.-p.y,100.-Vector2(absf(q.x)+38.,minf(q.y,0.)).length()))
					if edge>0.:
						var u=q.x+9.*sin(q.y*.051)
						var lead=minf(absf(fposmod(q.y+u+20.,40.)-20.),absf(fposmod(q.y-u+20.,40.)-20.))
						var arc=absf(Vector2(q.x,q.y+17.).length()-29.)
						c=Color("408a99").lerp(Color("133359"),.48+.34*cos(floorf((q.y+u+20.)/40.)*4.+floorf((q.y-u+20.)/40.)))
						h=.15
						if lead<2.1 or absf(q.x)<2.:c=Color("b88b49");h=.48
						if edge<11.:c=Color("543a2c");h=.73
						if absf(edge-9.)<1.7 or absf(edge-3.)<1.3:c=Color("dfae61");h=.9
						if arc<2. or (absf(q.x)*1.62+absf(q.y+17.)<18.):c=Color("ffe29a");h=.78
				else:
					var q=p-Vector2(96,96)
					var r=q.length()
					var a=q.angle()
					if r<94.:
						c=Color("11435e").lerp(Color("49a7ae"),.5+.38*cos(8.*a+r*.036))
						h=.26
						var gold=absf(r-86.)<3. or absf(r-74.)<1.8 or absf(r-28.)<2.5
						var petal=absf(r-48.-17.*cos(8.*a))
						if r>78.:c=Color("634331");h=.57
						if petal<2.2 or gold or r<13.+10.*pow(absf(cos(4.*a)),6.):c=Color("ffda80");h=.87
						elif absf(sin(a*8.))*r<5.:c=Color("9c6939");h=.65
						if r>76. and r<83. and cos(16.*a)>.91:c=Color("baf7df")
				var grain=rng.randf_range(.91,1.09)
				tex.set_pixel(x,y,Color(c.r*grain,c.g*grain,c.b*grain,c.a))
				heights.set_pixel(x,y,Color(h,0,0))
		for y in size.y:
			for x in size.x:
				var dx=heights.get_pixel(posmod(x-1,size.x),y).r-heights.get_pixel((x+1)%size.x,y).r
				var dy=heights.get_pixel(x,(y+1)%size.y).r-heights.get_pixel(x,posmod(y-1,size.y)).r
				var n=Vector3(dx,dy,.83).normalized()*.5+Vector3.ONE*.5
				normals.set_pixel(x,y,Color(n.x,n.y,n.z))
		assert(tex.save_png(preload("res://程序/系统/资源路径.gd").surface(key+".png"))==OK)
		assert(normals.save_png(preload("res://程序/系统/资源路径.gd").surface(key+"_n.png"))==OK)
	quit()
