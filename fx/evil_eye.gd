class_name EvilEye
extends MeshInstance3D
## Огромное око над головой врага: медленно раскрывается, вспыхивает и закрывается.

const EYE := preload("res://fx/shaders/eye.gdshader")
const SIZE := 2.6
const BLINK := 0.25

var color := Color.WHITE
## Столько секунд раскрывается.
var warning := 3.0


func _ready() -> void:
	mesh = FxMaterials.plane()
	cast_shadow = SHADOW_CASTING_SETTING_OFF
	var mat := ShaderMaterial.new()
	mat.shader = EYE
	mat.set_shader_parameter(&"tint", Color(color, 1.0))
	material_override = mat
	var lid := func(value: float) -> void: mat.set_shader_parameter(&"open", value)
	var spin := func(value: float) -> void: mat.set_shader_parameter(&"spin", value)
	lid.call(0.0)
	create_tween().tween_method(spin, 0.0, TAU * 2.0, warning + BLINK)
	var life := create_tween()
	life.tween_method(lid, 0.0, 0.6, warning * 0.9)
	life.tween_method(lid, 0.6, 1.2, warning * 0.1)
	life.tween_method(lid, 1.2, 0.0, BLINK)
	life.tween_callback(queue_free)


## Око всегда смотрит на вампира.
func _process(_delta: float) -> void:
	var camera := get_viewport().get_camera_3d()
	var gaze := Basis.looking_at(global_position - camera.global_position)
	global_basis = (gaze * Basis(Vector3.RIGHT, PI * 0.5)).scaled(Vector3.ONE * SIZE)
