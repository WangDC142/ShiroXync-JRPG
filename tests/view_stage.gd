extends SceneTree
var world
var turns=0
var c
func _initialize():
	world=preload("res://scripts/stage.gd").new()
	root.add_child(world)
	c=preload("res://scripts/combat.gd").new()
	c.start(0)
func _process(delta):
	turns+=1
	world.set_room(0)
	world.frame(delta,c.units,0,[4],{},0.0,"fight")
	if turns==15:
		root.get_texture().get_image().save_png(ProjectSettings.globalize_path("user://stage.png"))
		quit()
	return false
