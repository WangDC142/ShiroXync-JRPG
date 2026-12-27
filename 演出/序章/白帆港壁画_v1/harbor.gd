extends Node2D
const ART=preload("../历史插画_v2/03_白帆港_永雨壁画.png")
const BASE=preload("港湾底层.png")
const PERIOD:=12.
const SHIP:=Vector2(1272,656)
const BOAT:=Vector2(628,728)
const IVORY:=Color(.94,.848,.704)
var seconds:=0.
var paused:=false
var seeds:Array[Vector4]=[]
var paints:Array[ShaderMaterial]=[]

var oar:Polygon2D
var rower:Polygon2D
var blade:Vector2
var stroke:=0.
var drops:=[]
func paint(n:CanvasItem, kind:int):
 var m:=ShaderMaterial.new()
 m.shader=preload("pigment.gdshader")
 m.set_shader_parameter("base",BASE)
 m.set_shader_parameter("kind",kind)
 n.material=m
 paints.append(m)

func cut(parent:Node2D,label:String,origin:Vector2,xy:Array,kind:=0)->Polygon2D:
 var n:=Polygon2D.new()
 n.name=label
 var vertices:=PackedVector2Array()
 var tex:=PackedVector2Array()
 for i in range(0,xy.size(),2):
  var p:=Vector2(xy[i],xy[i+1])
  tex.append(p)
  vertices.append(p-origin)
 n.polygon=vertices
 n.uv=tex
 n.texture=ART
 n.antialiased=true
 paint(n,kind)
 parent.add_child(n)
 return n

func fabric(label:String,bounds:Rect2,kind:int):
 var n:=MeshInstance2D.new()
 n.name=label
 n.texture=ART
 var m:=ShaderMaterial.new()
 m.shader=preload("fabric.gdshader")
 m.set_shader_parameter("kind",kind)
 n.material=m
 paints.append(m)
 var verts:=PackedVector2Array()
 var uv:=PackedVector2Array()
 var ids:=PackedInt32Array()
 for y in range(25):
  for x in range(49):
   var point:=bounds.position+bounds.size*Vector2(x/48.,y/24.)
   verts.append(point-SHIP)
   uv.append(point/Vector2(1672,941))
   var k:=y*49+x
   if x<48 and y<24: ids.append_array(PackedInt32Array([k,k+1,k+49,k+1,k+50,k+49]))
 var a:=[]
 a.resize(Mesh.ARRAY_MAX)
 a[Mesh.ARRAY_VERTEX]=verts
 a[Mesh.ARRAY_TEX_UV]=uv
 a[Mesh.ARRAY_INDEX]=ids
 var mesh:=ArrayMesh.new()
 mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,a)
 n.mesh=mesh
 $Merchant.add_child(n)

func _ready():
 scale=Vector2(1600./1672.,900./941.)
 var wall:=Sprite2D.new()
 wall.texture=BASE
 wall.centered=false
 paint(wall,4)
 $Wall.add_child(wall)
 $Lantern.position=Vector2(522,463)
 var cord:=Line2D.new()
 cord.points=PackedVector2Array([Vector2(0,-3),Vector2(0,23)])
 cord.width=3.
 cord.default_color=Color("725444")
 $Lantern.add_child(cord)
 cut($Lantern,"Lamp",$Lantern.position,[518,463,525,463,526,480,558,500,550,541,528,557,527,581,515,581,514,554,488,532,487,498,518,480],5)
 cut($Merchant,"Hull",SHIP,[940,548,952,535,969,533,1012,551,1067,570,1127,589,1208,606,1278,614,1331,615,1356,593,1434,587,1518,574,1572,560,1561,591,1542,629,1516,662,1465,661,1384,675,1296,678,1183,676,1119,670,1056,672,1030,642,1000,590,982,566,970,554,969,568,953,570,940,560])
 cut($Merchant,"Foremast",SHIP,[1284,202,1293,202,1292,616,1276,616])
 cut($Merchant,"Mizzen",SHIP,[1440,347,1446,347,1444,595,1433,596])
 fabric("Pennant",Rect2(1289,204,276,63),0)
 fabric("MainSail",Rect2(1090,262,310,326),1)
 fabric("SmallSail",Rect2(1341,361,192,218),2)
 rower=cut($Ferry,"Ferryman",Vector2(630,714),[608,619,644,597,678,619,651,621,654,632,647,636,657,648,664,675,673,707,578,716,593,685,577,695,597,669,581,675,613,645,631,633,630,621],2)
 rower.position=Vector2(630,714)-BOAT
 cut($Ferry,"Skiff",BOAT,[482,683,510,696,544,703,584,708,623,710,677,706,729,695,774,675,762,704,744,726,717,743,653,745,528,743,506,726,489,703],2)
 oar=cut($Ferry,"Oar",Vector2(650,693),[678,650,687,655,611,764,594,764],0)
 for i in range(3):
  var box:Rect2=[Rect2(372,180,40,97),Rect2(812,277,46,109),Rect2(1548,314,37,84)][i]
  var v:=box.position
  var h:=box.size.y
  var w:=box.size.x
  var drop:=cut($Drizzle,"Drop"+str(i),v,[v.x+w,v.y,v.x+w*.97,v.y+h*.81,v.x+w*.82,v.y+h*.95,v.x+w*.51,v.y+h,v.x+w*.18,v.y+h*.97,v.x,v.y+h*.82,v.x+w*.08,v.y+h*.66])
  drops.append(drop)
 var rng:=RandomNumberGenerator.new()
 rng.seed=3701
 for i in range(415): seeds.append(Vector4(rng.randf(),rng.randf(),rng.randf(),rng.randf()))
 $Drizzle.draw.connect(rain.bind(false))
 $Rain.draw.connect(rain.bind(true))
 $Wake.draw.connect(wake)
 $Water.draw.connect(water)
 pose()

func pose():
 var a:=TAU*seconds/PERIOD
 for m in paints: m.set_shader_parameter("phase",a)
 $Lantern.rotation=-.083+.124*sin(4.*a)+.058*sin(7.*a-.63)
 $Merchant.position=SHIP+Vector2(12.*sin(a),6.*sin(3.*a+.8))
 $Merchant.rotation=.021*sin(3.*a-.4)+.008*sin(a*5.)
 stroke=a*5.
 $Ferry.position=BOAT+Vector2(65.*sin(a-.9)+5.*sin(stroke),8.*sin(a*4.-.7)+2.*sin(stroke))
 $Ferry.rotation=.042*sin(a*4.)+.012*sin(stroke)
 rower.rotation=.117*sin(stroke-.55)
 oar.position=Vector2(22.+8.*sin(stroke-.55),-35.+7.*cos(stroke))
 oar.rotation=.51*sin(stroke)+.02
 blade=$Ferry.transform*(oar.transform*Vector2(-48.,70.))
 for i in range(3):
  var u:=fposmod(seconds/4.+.32*i,1.)
  var pt:Vector2=[Vector2(372,180),Vector2(812,277),Vector2(1548,314)][i]
  drops[i].position=pt+Vector2(-57.,138.)*(u-.39)
  drops[i].modulate.a=smoothstep(0.,.22,u)*smoothstep(0.,.26,1.-u)
 for n in [$Rain,$Drizzle,$Water,$Wake]: n.queue_redraw()

func rain(near:bool):
 var n:Node2D=$Rain if near else $Drizzle
 var a:=TAU*seconds/PERIOD
 for i in range(315):
  if near!=(i<64): continue
  var g:=seeds[i]
  var u:=fposmod(seconds/PERIOD*(6.+floor(7.*g.z))+g.y,1.)
  var p:=Vector2(fposmod(2010.*g.x-u*361.+23.*sin(2.*a+g.y),2010.)-160.,89.+u*602.)
  var k:=smoothstep(.0,.15,u)*smoothstep(.0,.16,1.-u)
  var c:=Color(IVORY,k*(.23+.52*g.w)*(.59 if near else 1.))
  var v:=Vector2(-.53,1.)*(18.+64.*g.w)
  n.draw_line(p-v,p,c,1.1+g.z*2.1,true)

func ripple(n:Node2D,p:Vector2,r:float,opacity:float):
 var pts:=PackedVector2Array()
 for j in range(41):
  var b:=TAU*j/40.
  pts.append(p+Vector2(cos(b)*r,sin(b)*r*.122))
 n.draw_polyline(pts,Color(IVORY,opacity),1.9,true)

func water():
 for i in range(315,415):
  var g:=seeds[i]
  var u:=fposmod(seconds/PERIOD*(5.+floor(5.*g.w))+g.y,1.)
  var p:=Vector2(1672.*g.x,674.+222.*g.z)
  if i%3==0 and u>.55:
   var fall:=(1.-u)/.45
   var head:=p+Vector2(124.,-244.)*fall
   $Water.draw_line(head,head+Vector2(10.,-20.)*smoothstep(.0,.09,fall),Color(IVORY,.62*smoothstep(0.,.28,1.-fall)),1.9,true)
  ripple($Water,p,(20.+38.*g.z)*sqrt(u),(.75-.67*u)*smoothstep(0.,.13,u))
  if u<.15: $Water.draw_line(p,p+Vector2(2.,-9.)*(1.-u/.15),Color(IVORY,.58),2.,true)

func wake():
 if blade.y>741.:
  ripple($Wake,blade,19.+11.*cos(stroke),smoothstep(741.,757.,blade.y)*.9)
 for i in range(3):
  var u:=fposmod(seconds/2.4+i/3.,1.)
  ripple($Wake,$Ferry.position+Vector2(92.+78.*u,8.+6.*u),34.+33.*u,.47*(1.-u))

func _process(delta):
 if not paused:
  seconds=fposmod(seconds+delta,PERIOD)
  pose()

func _unhandled_key_input(e):
 if e is InputEventKey and e.pressed and not e.echo:
  if e.keycode==KEY_SPACE: paused=not paused
  if e.keycode==KEY_R: seconds=0.;pose()
  if e.keycode>=KEY_1 and e.keycode<=KEY_8:
   var n=get_child(e.keycode-KEY_1)
   n.visible=not n.visible

