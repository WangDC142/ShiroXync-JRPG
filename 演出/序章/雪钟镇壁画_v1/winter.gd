extends Node2D
const ART=preload("../历史插画_v2/02_雪钟镇_永冬壁画.png")
const CLEAN=preload("壁画底层.png")
const PERIOD=12.
var time:=0.
var paused:=false
var trails:Array[Curve2D]=[]
var seeds:Array[Vector4]=[]
var wall:Sprite2D
var stars:=[]
var tongue:Polygon2D

func cut(parent:Node2D, label:String, pivot:Vector2, coords:Array, key:=false)->Polygon2D:
 var obj:=Polygon2D.new()
 obj.name=label
 var pts:=PackedVector2Array()
 var uv:=PackedVector2Array()
 for i in range(0,coords.size(),2):
  var p:=Vector2(coords[i],coords[i+1])
  pts.append(p-pivot)
  uv.append(p)
 obj.polygon=pts
 obj.uv=uv
 obj.texture=ART
 obj.antialiased=true
 if key:
  var m:=ShaderMaterial.new()
  m.shader=preload("cord.gdshader")
  obj.material=m
 parent.add_child(obj)
 return obj

func curve(coords:Array):
 var path:=Curve2D.new()
 var pts:=[]
 for i in range(0,coords.size(),2): pts.append(Vector2(coords[i],coords[i+1]))
 for i in range(pts.size()):
  var h:Vector2=(pts[mini(i+1,pts.size()-1)]-pts[maxi(i-1,0)])*.162
  path.add_point(pts[i],-h,h)
 trails.append(path)

func _ready():
 scale=Vector2(1600./1672.,900./941.)
 wall=Sprite2D.new()
 wall.texture=CLEAN
 wall.centered=false
 var m:=ShaderMaterial.new()
 m.shader=preload("wall.gdshader")
 m.set_shader_parameter("original",ART)
 wall.material=m
 $Plaster.add_child(wall)
 $LongCord.position=Vector2(314,170)
 $ShortCord.position=Vector2(535,180)
 cut($LongCord,"Knot",$LongCord.position,[299,165,324,165,323,350,381,351,380,409,325,411,313,428,300,411,242,409,242,350,300,350],true)
 cut($ShortCord,"Knot",$ShortCord.position,[527,176,543,176,543,270,583,270,584,310,541,310,534,324,525,310,482,310,482,270,527,270],true)
 stars.append(cut($LongCord,"Paper",Vector2(312,405),[312,404,349,473,428,502,363,550,366,622,305,583,238,619,248,545,188,504,269,479]))
 stars.append(cut($ShortCord,"Paper",Vector2(535,308),[535,307,558,351,610,370,567,399,568,441,529,417,488,437,493,391,450,356,504,346]))
 stars[0].position=Vector2(-2,235)
 stars[1].position=Vector2(0,128)
 $Bell.position=Vector2(1463,241)
 tongue=cut($Bell,"Clapper",Vector2(1464,320),[1458,320,1468,320,1469,346,1472,350,1467,358,1459,357,1455,350,1459,346])
 tongue.position=Vector2(1,79)
 cut($Bell,"Bronze",$Bell.position,[1461,238,1465,238,1466,255,1472,261,1469,269,1481,273,1488,284,1492,316,1497,328,1503,334,1505,343,1426,344,1428,334,1436,327,1441,285,1446,276,1457,269,1454,261,1461,254])
 curve([-60,527,201,488,470,509,634,457,794,388,911,381,949,408,920,440,864,439,862,461,912,480,1003,458,1185,366,1342,316])
 curve([-60,65,134,106,400,24,587,42,820,100,962,99,1020,62,968,29,898,45,911,70])
 curve([1705,625,1521,663,1351,704,1085,744,886,738,669,721,510,733,324,783,97,815,-48,802])
 curve([1700,42,1556,56,1390,114,1248,165,1140,146,1086,123,1021,142])
 var rng:=RandomNumberGenerator.new()
 rng.seed=805
 for i in range(440): seeds.append(Vector4(rng.randf(),rng.randf(),rng.randf(),rng.randf()))
 $Wind.draw.connect(draw_wind)
 $Snow.draw.connect(draw_snow)
 pose()

func pose():
 var a:=TAU*time/PERIOD
 var gust:=pow(.5+.5*sin(2.*a-.95),2.)
 $LongCord.rotation=.043+.086*sin(a*3.-.48)+.046*sin(5.*a)+gust*.126
 $ShortCord.rotation=.058+.108*sin(a*4.+.28)+gust*.17+.031*sin(7.*a)
 for i in range(2):
  var phase:float=a*(4.+i)-.87+float(i)*1.2
  stars[i].rotation=.078*sin(phase)+.034*sin(phase*2.)
  stars[i].scale.x=.94+.06*cos(phase*2.+.39)
 $Bell.rotation=.145*sin(3.*a)*(.82+.18*cos(a))
 tongue.rotation=-.38*sin(a*3.-.62)
 wall.material.set_shader_parameter("phase",a)
 $Wind.queue_redraw()
 $Snow.queue_redraw()

func draw_wind():
 for j in range(trails.size()):
  var path:=trails[j]
  var length:=path.get_baked_length()
  for k in range(2):
   var u:=fposmod(time/PERIOD*(2.+j%2)+j*.241+k*.47,1.)
   var head:=u*(length+490.)
   var stream:=PackedVector2Array()
   var shades:=PackedColorArray()
   for i in range(96):
    var d:=head-i*5.
    if d<0. or d>length: continue
    var p:=path.sample_baked(d,true)
    var tang:=(path.sample_baked(minf(d+2.,length))-path.sample_baked(maxf(d-2.,0.))).normalized()
    var w:=sin(PI*i/96.)*smoothstep(0.,50.,d)*smoothstep(0.,65.,length-d)
    p+=tang.orthogonal()*(sin(d*.013+TAU*time/6.)*3.+k*8.-4.)
    stream.append(p)
    shades.append(Color(1.,.943,.773,.66*w))
   if stream.size()>1: $Wind.draw_polyline_colors(stream,shades,3.2 if k==0 else 1.8,true)

func draw_snow():
 var a:=TAU*time/PERIOD
 for i in range(seeds.size()):
  var s:=seeds[i]
  var u:=fposmod(time/PERIOD*(1.+floor(s.z*2.99))+s.w,1.)
  var drift:=-u*(420.+540.*s.z)+62.*sin(2.*a+u*3.+s.y)-23.*cos(4.*a+s.x*3.)
  var p:=Vector2(fposmod(s.x*1830.+drift,1830.)-80.,u*1060.-60.+21.*sin(3.*a+s.x*31.+u*5.))
  var size:=1.+s.z*s.z*3.1
  var alpha:float=(.32+.49*s.y)*smoothstep(0.,.11,u)*smoothstep(0.,.15,1.-u)
  var c:=Color(.996,.939,.818,alpha)
  if i%21==0:
   for j in range(6):
    var v:=Vector2.from_angle(j*TAU/6.+a*(1.+i%2)+s.z*TAU)*(5.+7.*s.z)
    $Snow.draw_line(p,p+v,c,1.45,true)
    for signum in [-1.,1.]:
     $Snow.draw_line(p+v*.56,p+v*.56+v.rotated(signum*.74)*.34,c,1.08,true)
  else:
   $Snow.draw_line(p,p+Vector2(-size*1.5,size),c,size,true)

func _process(delta):
 if not paused:
  time=fposmod(time+delta,PERIOD)
  pose()

func _unhandled_key_input(e):
 if e is InputEventKey and e.pressed and not e.echo:
  if e.keycode==KEY_SPACE: paused=not paused
  if e.keycode==KEY_R: time=0.;pose()
  if e.keycode>=KEY_1 and e.keycode<=KEY_6:
   var n=get_child(e.keycode-KEY_1)
   n.visible=not n.visible

