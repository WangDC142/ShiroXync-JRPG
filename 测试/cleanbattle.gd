extends SceneTree
var j
var fails=0
func _initialize():call_deferred("go")
func test(ok,msg):
 if not ok:fails+=1;print("FAULT ",msg)
func go():
 j=root.get_node("Journey")
 if not j.no_disk:quit(2);return
 var out=OS.get_environment("OUT_DIR")
 var cfg=ConfigFile.new()
 cfg.set_value("crossing","schema",1);cfg.set_value("crossing","zone","fen")
 cfg.set_value("crossing","foot",Vector2(11.64,-19.5))
 cfg.set_value("progress","opened",{"fen_nest":true});cfg.set_value("progress","beaten",{"fen_wisp":true})
 cfg.set_value("progress","story",3);cfg.set_value("progress","silver",173)
 j.default_path=out+"/oldfen.cfg";cfg.save(j.default_path);j.read_save()
 test(j.foot.is_equal_approx(Vector2(-12,17.7)) and j.story==3 and j.silver==173 and j.opened.has("fen_nest") and j.beaten.has("fen_wisp"),"migration")
 print("OLD SAVE ",j.area," ",j.foot," story=",j.story," money=",j.silver," loot=",j.opened)
 j.quiet=true;j.fresh=false;j.beaten.clear()
 for zone in ["fen","estuary"]:
  var plan=j.surveys[zone]
  j.area=zone;j.foot=Vector2(plan.spawn[0],plan.spawn[1])
  for enemy in plan.foes:
   var start=j.foot;var before=j.silver
   j.begin_encounter(enemy[0],enemy[6])
   for k in 14:await process_frame
   test(current_scene.stage.wild_model.scene_file_path.ends_with("fight_"+zone+".tscn"),"battle backdrop "+enemy[0])
   print("ENTER ",enemy[0]," ",current_scene.stage.wild_model.scene_file_path)
   await RenderingServer.frame_post_draw
   root.get_texture().get_image().save_png(out+"/"+enemy[0]+"_fight.png")
   j.victory();j.victory()
   test(j.silver==before+j.PRIZES[enemy[0]],"credit once")
   j.return_from_battle()
   for k in 10:await process_frame
   test(current_scene.plan.key==zone and j.foot.distance_to(start)<.18,"return "+enemy[0])
   print("RETURN ",j.area," ",j.foot," silver=",j.silver)
   current_scene.music.stop_all()
 var old=current_scene
 current_scene=null;old.queue_free()
 for k in 16:await process_frame
 await create_timer(.6).timeout
 print("BATTLE AND SAVE faults=",fails)
 quit(0 if fails==0 else 6)

