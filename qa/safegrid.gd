extends SceneTree
var fails=0
var j
var w
var step=.18
var out
func _initialize():call_deferred("go")
func pt(k):return Vector2(k)*step
func scan(zone):
 j.area=zone
 var plan=j.surveys[zone]
 j.foot=Vector2(plan.spawn[0],plan.spawn[1])
 w=load("res://voyage.tscn").instantiate();root.add_child(w);current_scene=w;w.set_process(false)
 var t=w.terrain
 var key=Vector2i((j.foot/step).round())
 var queue=[key]
 var from={key:key}
 var ys={key:t.sample(pt(key))}
 var k=0
 var dirs=[Vector2i.RIGHT,Vector2i.LEFT,Vector2i.UP,Vector2i.DOWN]
 while k<queue.size():
  var node=queue[k];k+=1
  for d in dirs:
   var q=node+d
   if from.has(q):continue
   var p=pt(q)
   if not ys.has(q):
    var y=t.sample(p)
    var ok=t.free_at(p,y)
    if ok:
     for off in [Vector2(.12,.12),Vector2(.12,-.12),Vector2(-.12,.12),Vector2(-.12,-.12)]:
      if not t.safe(p+off,y):ok=false;break
    ys[q]=y if ok else -900.
   if absf(ys[q]-ys[node])>.22:continue
   if not t.safe((pt(node)+p)*.5,ys[node]):continue
   from[q]=node;queue.append(q)
 print(zone," reachable area ",queue.size()*step*step," m2")
 var tracks={}
 var failed=0
 for item in w.points:
  var target=Vector2(item.p.x,item.p.z)
  var cell=Vector2i((target/step).round())
  var best=INF
  var chosen=null
  var n=ceili(item.radius/step)+1
  for a in range(-n,n+1):
   for b in range(-n,n+1):
    var q=cell+Vector2i(a,b)
    if not from.has(q) or pt(q).distance_to(target)>best:continue
    j.foot=pt(q);w.player.position=t.location(j.foot);w.near={}
    if w._nearest().get("id","")==item.id:
     chosen=q;best=j.foot.distance_to(target)
  if chosen==null:
   print("FAULT ",zone," ",item.id," ",target," ",item.p.y);fails+=1;failed+=1;continue
  var path=[]
  while chosen!=key:
   var p=pt(chosen)
   path.append([p.x,p.y])
   chosen=from[chosen]
  path.reverse()
  var actual=pt(key)
  for node in path:
   var expected=Vector2(node[0],node[1])
   actual=t.walk(actual,expected-actual)
   if actual.distance_to(expected)>.025:
    print("FAULT motion ",zone," ",item.id," ",actual," ",expected);fails+=1;break
  tracks[item.id]=path
  print("REACHED ",item.id," ",snappedf(path.size()*step,.1)," m")
 var fp=FileAccess.open(out+"/"+zone+"_paths.json",FileAccess.WRITE);fp.store_string(JSON.stringify(tracks));fp.close()
 var samples=[]
 for node in queue:
  if node.x%4==0 and node.y%4==0:
   var p=pt(node);samples.append([p.x,p.y])
 fp=FileAccess.open(out+"/"+zone+"_views.json",FileAccess.WRITE);fp.store_string(JSON.stringify(samples));fp.close()
 print("GRID ",zone," points=",w.points.size()," misses=",failed," camera sites=",samples.size())
 w.music.stop_all();current_scene=null;w.queue_free()
 for i in 4:await process_frame
func go():
 j=root.get_node("Journey")
 if not j.no_disk:quit(2);return
 j.fresh=false;j.quiet=true;out=OS.get_environment("OUT_DIR")
 for zone in ["fen","estuary"]:await scan(zone)
 print("FINISHED ",fails)
 quit(0 if fails==0 else 8)
