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
  if i==6:
   build_hand()
   continue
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
   mat.shader = preload("../封印分层_v2/paint.gdshader")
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
 var resist := smoothstep(4.19,5.16,t)*(1.-smoothstep(5.16,5.94,t))
 var bounce := 9.*sin(27.*t)*hit
 place($Sky,-50.+11.*wind,-35.+8.*cos(f),1710.,972.)
 place($FarCloud,-182.+94.*wind,-114.+23.*sin(2.*f),2060.,1150.)
 place($Ruins,-42.+19.*wind,160.+7.*cos(f)+bounce,1540.,864.)
 place($Smoke,-235.+81.*sin(f+.4)-90.*surge,25.+125.*push-56.*resist-108.*surge,2020.,1137.)
 place($Demon,-77.+46.*cos(f)-115.*surge,20.+147.*push-76.*resist-106.*surge+24.*sin(2.*f)+bounce,1930.,1086.)
 place($NearCloud,-245.+151.*sin(f+.6),158.+65.*push+19.*cos(2.*f),1960.,1104.)
 var angle := -.034*(1.-push)+.012*sin(f*2.)+.018*thrust
 place($Claw,-114.+51.*push+14.*wind,-243.+124.*push-16.*resist+25.*thrust+8.*sin(2.*f)+bounce,1570.,884.)
 $Claw.rotation=angle
 var center: Vector2=$Claw.transform*Vector2(953.,663.)+Vector2(0.,166.*(1.-push))
 var tilt: float=angle-.275
 flex_digits(f)
 for i in range(9):
  if i==6: continue
  var mat = get_child(i).material
  mat.set_shader_parameter("contact",contacts)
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
   var dt: float=t-TOUCH[i%3]-.16*g.w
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




# Joints are defined in the original painting's texel coordinates.
const ROOTS = [Vector2(361,302),Vector2(760,235),Vector2(1090,200)]
const HINGES = [Vector2(449,531),Vector2(930,421),Vector2(1260,361)]
const ENDS = [Vector2(657,752),Vector2(1006,641),Vector2(1359,554)]
const TOUCH = [3.33,3.14,3.49]
var contacts := Vector3.ZERO

func boundary(i:int, y:float) -> float:
 match i:
  0: return 0.
  1: return 674.+maxf(y-356.,0.)*.28
  2: return 1034.+maxf(y-325.,0.)*.44
 return 1672.

func build_hand():
 for i in range(3):
  var part := MeshInstance2D.new()
  part.name=["NearDigit","MiddleDigit","FarDigit"][i]
  $Claw.add_child(part)
  part.texture=load(ROOT+"claw.png")
  var points:=PackedVector2Array()
  var uv:=PackedVector2Array()
  var ids:=PackedInt32Array()
  for row in range(97):
   var y:=row*941./96.
   for col in range(65):
    var x:=lerpf(boundary(i,y),boundary(i+1,y),col/64.)
    points.append(Vector2(x,y))
    uv.append(Vector2(x/1672.,y/941.))
    var k:=row*65+col
    if row<96 and col<64: ids.append_array(PackedInt32Array([k,k+1,k+65,k+1,k+66,k+65]))
  var array:=[]
  array.resize(Mesh.ARRAY_MAX)
  array[Mesh.ARRAY_VERTEX]=points
  array[Mesh.ARRAY_TEX_UV]=uv
  array[Mesh.ARRAY_INDEX]=ids
  var mesh:=ArrayMesh.new()
  mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,array)
  part.mesh=mesh
  var mat:=ShaderMaterial.new()
  mat.shader=preload("digit.gdshader")
  part.material=mat
  mat.set_shader_parameter("pivot",ROOTS[i])
  mat.set_shader_parameter("hinge",HINGES[i])
  mat.set_shader_parameter("end_point",ENDS[i])


func around(p:Vector2,axis:Vector3,bend:float,roll:float)->Transform3D:
 var start:=Vector3(p.x,p.y,0)
 var basis:=Basis(Vector3.BACK,roll)*Basis(axis,bend)
 return Transform3D(basis,start-basis*start)

func flex_digits(f:float):
 tips.clear()
 for i in range(3):
  var delay:float=TOUCH[i]-3.14
  var s:=t-delay
  var spread:=smoothstep(.34,1.84,s)*(1.-smoothstep(2.08,3.10,s))
  var clamp_down:=smoothstep(2.25,3.19,s)*(1.-smoothstep(7.16,9.10,s))
  var relax:=smoothstep(7.12,8.19,s)*(1.-smoothstep(8.19,9.58,s))
  var recoil:=sin(maxf(0.,s-3.14)*12.)*exp(-maxf(0.,s-3.14)*4.7)
  var breath:=sin(f*2.+float(i)*1.34)
  var free:=1.-clamp_down
  var swing:float=[.098,-.055,-.134][i]*spread+free*(.018*breath+.034*relax)
  var curl:float=[.18,.225,.27][i]*free+spread*[-.065,-.205,-.31][i]+.11*recoil+.14*relax+.022*breath
  var grip:=smoothstep(4.55,5.24,s)*(1.-smoothstep(5.34,6.69,s))
  curl+=grip*[.103,.135,.116][i]
  swing-=.027*grip
  var axis2:Vector2=(HINGES[i]-ROOTS[i]).normalized()
  var axis:=Vector3(axis2.y,-axis2.x,0.)
  var proximal:=around(ROOTS[i],axis,.12*free+.17*spread+.025*breath,swing+.023*recoil)
  var distal:=proximal*around(HINGES[i],axis,.28*free+.21*relax+.18*grip+.045*breath,curl)
  var tip3:Vector3=distal*Vector3(ENDS[i].x,ENDS[i].y,0.)
  tips.append($Claw.transform*Vector2(tip3.x,tip3.y))
  contacts[i]=smoothstep(3.04,3.21,s)*(1.-smoothstep(7.12,7.77,s))
  var mat:ShaderMaterial=$Claw.get_child(i).material
  mat.set_shader_parameter("proximal",proximal)
  mat.set_shader_parameter("distal",distal)
  mat.set_shader_parameter("phase",f)
  mat.set_shader_parameter("power",power)
  mat.set_shader_parameter("hit",hit)
  mat.set_shader_parameter("touch",contacts[i])


