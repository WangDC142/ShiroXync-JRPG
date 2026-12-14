extends Node
## Load one chapter at a time. No second 3D viewport, input listener or audio
## player is left alive while the other chapter runs.
const TOWN="res://winter.tscn"
const PATROL="res://main.tscn"
const PATROL_ARGS=["--story","--fieldqa","--qa","--tour","--motion-qa","--optics","--idle-check","--sets-qa","--live-sets"]
var chapter
var curtain:ColorRect
var changing=false
var patrol=false
var switch_count=0

func _ready():
	var args=OS.get_cmdline_user_args()
	for flag in PATROL_ARGS:
		if flag in args:patrol=true
	var layer=CanvasLayer.new()
	layer.layer=120;add_child(layer)
	curtain=ColorRect.new()
	curtain.color=Color("050a12")
	curtain.mouse_filter=Control.MOUSE_FILTER_IGNORE
	curtain.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	curtain.hide();layer.add_child(curtain)
	_start_chapter(patrol)
	if "--linktest" in args:
		var check=load("res://qa/linktest.gd").new()
		check.host=self;add_child(check)

func _start_chapter(city):
	get_tree().auto_accept_quit=true
	patrol=city
	chapter=load(PATROL if city else TOWN).instantiate()
	add_child(chapter)

func cross_over(city):
	if changing or city==patrol:return
	changing=true
	chapter.set_process_input(false)
	chapter.set_process_unhandled_input(false)
	_switch.call_deferred(city)

func _switch(city):
	if patrol:chapter.sound.stop_all()
	else:chapter.ambient.mute(true)
	curtain.modulate.a=0.
	curtain.show()
	var fade=create_tween().set_trans(Tween.TRANS_SINE)
	fade.tween_property(curtain,"modulate:a",1.,.193)
	await fade.finished
	chapter.free()
	Input.set_default_cursor_shape(Input.CURSOR_ARROW)
	_start_chapter(city)
	switch_count+=1
	await get_tree().process_frame
	var reveal=create_tween().set_trans(Tween.TRANS_SINE)
	reveal.tween_property(curtain,"modulate:a",.0,.255)
	await reveal.finished
	curtain.hide()
	changing=false

# A contact battle is an overlay on the suspended district. It never visits
# the city title and never reads or writes the city campaign's save slot.
var encounter=null
var chapter_was_processing=false
var input_was_enabled=false
var ink:ShaderMaterial

func contact(pack):
	if changing or patrol or encounter!=null:return
	changing=true
	input_was_enabled=chapter.is_processing_input()
	chapter_was_processing=chapter.is_processing()
	chapter.set_process_input(false)
	chapter.set_process(false)
	chapter.ambient.cue("page",.99)
	_enter_fight.call_deferred(pack)

func _wipe(cover,seconds):
	if DisplayServer.get_name()=="headless":
		curtain.visible=cover;curtain.modulate.a=1. if cover else .0
		await get_tree().process_frame
		return
	curtain.modulate.a=0. if cover else 1.
	curtain.show()
	var tween=create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tween.tween_property(curtain,"modulate:a",1. if cover else .0,seconds)
	await tween.finished
	if not cover:curtain.hide()
func _sweep(cover):
	if DisplayServer.get_name()=="headless" or chapter.fight_info.slow:
		await _wipe(cover,.173 if cover else .221)
		return
	if not ink:
		ink=ShaderMaterial.new();ink.shader=preload("res://shader/encounter.gdshader")
	curtain.material=ink
	curtain.modulate.a=1.
	ink.set_shader_parameter("slide",.0 if cover else 1.)
	curtain.show()
	var tween=create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tween.tween_property(ink,"shader_parameter/slide",1. if cover else 2.,.217 if cover else .267)
	await tween.finished
	if not cover:curtain.hide();curtain.material=null

func _enter_fight(pack):
	await _sweep(true)
	if not is_inside_tree():return
	chapter.ambient.suspend(true)
	chapter.scene.hide();chapter.weather.hide();chapter.interface.hide()
	chapter.camera.current=false
	encounter=load(PATROL).instantiate()
	encounter.trail_owner=chapter
	encounter.trail_pack=pack
	add_child(encounter)
	encounter.set_process_input(false)
	if chapter.proof:encounter.set_process(false)
	encounter._process(.0)
	await get_tree().process_frame
	await _sweep(false)
	changing=false
	if encounter:encounter.set_process_input(input_was_enabled)
func end_contact(outcome):
	if changing or encounter==null:return
	changing=true
	encounter.set_process_input(false)
	encounter.set_process(false)
	_exit_fight.call_deferred(outcome)
func _exit_fight(outcome):
	await _wipe(true,.174)
	encounter.save()
	encounter.sound.stop_all()
	encounter.free();encounter=null
	Input.set_default_cursor_shape(Input.CURSOR_ARROW)
	if not chapter.proof:Engine.max_fps=120
	chapter.camera.make_current()
	chapter.scene.show();chapter.weather.show();chapter.interface.show()
	chapter.ambient.suspend(false)
	chapter.return_to_field(outcome)
	await get_tree().process_frame
	await _wipe(false,.242)
	chapter.set_process_input(input_was_enabled)
	chapter.set_process(chapter_was_processing)
	changing=false
func _notification(what):
	if what==NOTIFICATION_WM_CLOSE_REQUEST and changing and not patrol and is_instance_valid(chapter) and chapter.in_fight:
		if encounter:encounter._close_game()
		else:chapter.close_town()
