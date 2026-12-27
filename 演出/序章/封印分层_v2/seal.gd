extends Node2D
const LOOP := 10.0
const MAP = ["sky","cloud","ruins","shade","shade","","claw","","cloud"]
const ROOT = "res://演出/序章/封印分层_v2/"
var t := 0.0
var paused := false
var grains := []
var power := 0.0
var hit := 0.0
var tips := []
func _ready():
 if OS.has_feature("movie") or OS.has_feature("movie_maker"):
  get_window().size=Vector2i(1600,900)
 for i in range(9):
  var node = get_child(i)
  var mat := ShaderMaterial.new()
  node.material = mat
  if MAP[i] == "":
   node.size = Vector2(1600,900)
   node.mouse_filter = Control.MOUSE_FILTER_IGNORE
   mat.shader = preload("seal.gdshader")
   mat.set_shader_parameter("front",i==7)
  else:
   node.texture = load(ROOT+MAP[i]+".png")
   node.centered = false
   mat.shader = preload("paint.gdshader")
   mat.set_shader_parameter("layer",5 if i==6 else i)
 var rng := RandomNumberGenerator.new()
 rng.seed = 451
 for i in range(315):
  grains.append(Vector4(rng.randf(),rng.randf(),rng.randf(),rng.randf()))
 $Embers.draw.connect(draw_embers)
 pose()

func place(node, x, y, w, h):
 node.position=Vector2(x,y)
 node.scale=Vector2(w/1672.0,h/941.0)

func pose():
 var f := TAU*t/LOOP
 var wind := sin(f)
 var push := smoothstep(1.7,3.54,t)*(1.-smoothstep(7.2,9.94,t))
 var thrust := smoothstep(3.0,3.51,t)*(1.-smoothstep(3.51,4.32,t))
 power = .29+.71*push
 hit = exp(-pow((t-3.56)/.23,2))
 var surge := smoothstep(.05,1.98,t)*(1.-smoothstep(2.45,3.8,t))
 var bounce := 9.*sin(27.*t)*hit
 place($Sky,-50.+11.*wind,-35.+8.*cos(f),1710.,972.)
 place($FarCloud,-182.+94.*wind,-114.+23.*sin(2.*f),2060.,1150.)
 place($Ruins,-42.+19.*wind,160.+7.*cos(f)+bounce,1540.,864.)
 place($Smoke,-235.+81.*sin(f+.4)-90.*surge,25.+125.*push-108.*surge,2020.,1137.)
 place($Demon,-77.+46.*cos(f)-115.*surge,20.+147.*push-106.*surge+24.*sin(2.*f)+bounce,1930.,1086.)
 place($NearCloud,-245.+151.*sin(f+.6),158.+65.*push+19.*cos(2.*f),1960.,1104.)
 var angle := -.034*(1.-push)+.012*sin(f*2.)+.018*thrust
 place($Claw,-114.+51.*push+14.*wind,-243.+124.*push+25.*thrust+8.*sin(2.*f)+bounce,1570.,884.)
 $Claw.rotation=angle
 tips=[$Claw.transform*Vector2(657,752),$Claw.transform*Vector2(1004,640),$Claw.transform*Vector2(1359,555)]
 var center: Vector2=tips[1]+Vector2(-51.,16.+155.*(1.-push))
 var tilt: float=(tips[2]-tips[0]).angle()
 for i in range(9):
  var mat = get_child(i).material
  mat.set_shader_parameter("power",power)
  mat.set_shader_parameter("hit",hit)
  if i==5 or i==7:
   mat.set_shader_parameter("t",t)
   mat.set_shader_parameter("center",center)
   mat.set_shader_parameter("tilt",tilt)
   for k in range(3): mat.set_shader_parameter("tip"+str(k+1),tips[k])
  else: mat.set_shader_parameter("phase",f)
 $Embers.queue_redraw()

func draw_embers():
 for i in range(grains.size()):
  var g: Vector4=grains[i]
  var u := fposmod(t*(2.+floor(g.z*3.))/10.+g.w,1.)
  var p := Vector2(1600.*g.x+75.*sin(5.*u+g.w*TAU)-180.*u,990.-u*(560.+560.*g.y))
  var a := sin(PI*u)*(.38+.61*g.z)
  var color := Color(1.,.34,.085,a) if p.y>565. else Color(1.,.85,.45,a)
  var dir := Vector2(-1.4+cos(6.*u+g.y*7.),-2.-4.*g.z)
  if i<120:
   var dt: float=t-3.29-.26*g.w
   if dt<0. or dt>1.65: continue
   var speed := Vector2((g.x-.5)*850.,-95.-350.*g.y)
   p=tips[i%3]+speed*dt+Vector2(0.,235.*dt*dt)
   dir=(speed+Vector2(0.,470.*dt))*.024
   color=Color(1.,.82,.36,1.-dt/1.65)
  $Embers.draw_circle(p,3.+g.y*4.,Color(color.r,color.g,color.b,color.a*.11))
  $Embers.draw_line(p,p+dir,color,1.+g.y*1.6,true)

func _process(delta):
 if not paused:
  t=fposmod(t+delta,LOOP)
  pose()

func _unhandled_key_input(e):
 if e is InputEventKey and e.pressed and not e.echo:
  if e.keycode==KEY_SPACE: paused=not paused
  if e.keycode==KEY_R: t=0.;pose()
  if e.keycode>=KEY_1 and e.keycode<=KEY_9:
   var n=get_child(e.keycode-KEY_1)
   n.visible=not n.visible


