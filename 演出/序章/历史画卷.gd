extends Node2D

const ART = [
 preload("res://演出/序章/历史插画_v1/01_龙王封印魔王.png"),
 preload("res://演出/序章/历史插画_v1/02_雪钟镇_永冬.png"),
 preload("res://演出/序章/历史插画_v1/03_白帆港_永雨.png"),
 preload("res://演出/序章/历史插画_v1/04_日轮城_永昼.png")
]
const START = [0.0, 6.0, 11.8, 17.6]
const LENGTH = 24.0
signal finished
var elapsed := 0.0
var playing := true
var panels: Array[ColorRect] = []

func _ready() -> void:
 for i in range(4):
  var panel := ColorRect.new()
  panel.size = Vector2(1600,900)
  panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
  var mat := ShaderMaterial.new()
  mat.shader = preload("res://演出/序章/历史画卷.gdshader")
  mat.set_shader_parameter("plate", ART[i])
  mat.set_shader_parameter("shot", i)
  panel.material = mat
  add_child(panel)
  panels.append(panel)
 seek(0.0)

func seek(seconds: float) -> void:
 elapsed = clampf(seconds,0.0,LENGTH)
 for i in range(4):
  var local: float = elapsed - START[i]
  panels[i].visible = local >= 0.0 and (i == 3 or elapsed < START[i+1] + 0.8)
  if panels[i].visible:
   panels[i].material.set_shader_parameter("t",local)

func _process(delta: float) -> void:
 if playing:
  seek(elapsed+delta)
  if elapsed >= LENGTH:
   playing = false
   finished.emit()

func _unhandled_key_input(event: InputEvent) -> void:
 if event is InputEventKey and event.pressed and not event.echo:
  match event.keycode:
   KEY_SPACE:
    if elapsed >= LENGTH: seek(0)
    playing = not playing
   KEY_LEFT: seek(elapsed-2)
   KEY_RIGHT: seek(elapsed+2)
   KEY_R:
    seek(0)
    playing = true
