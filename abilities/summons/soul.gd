class_name Soul
extends Node3D
## Душа на месте гибели. Видна только во время обряда, а со временем уходит сама.

const LIFETIME := 30.0
const COLOR := Color(0.25, 1.0, 0.5)

var data: EnemyData

var _look: Node3D


func _ready() -> void:
	create_tween().tween_callback(queue_free).set_delay(LIFETIME)


func reveal(shown: bool) -> void:
	if shown and _look == null:
		_look = _build_look()
		add_child(_look)
	if _look:
		_look.visible = shown


func _build_look() -> Node3D:
	var look := Node3D.new()
	var wisp := MeshInstance3D.new()
	wisp.mesh = FxMaterials.puff_mesh(1.1, Color(COLOR, 0.9), 2.2)
	wisp.position.y = 1.2
	wisp.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	look.add_child(wisp)
	var sway := wisp.create_tween().set_loops().set_trans(Tween.TRANS_SINE)
	sway.tween_property(wisp, "position:y", 1.6, 0.7)
	sway.tween_property(wisp, "position:y", 1.1, 0.7)
	var flame := CPUParticles3D.new()
	flame.mesh = FxMaterials.puff_mesh(0.5, Color(COLOR, 0.6), 1.8)
	flame.amount = 16
	flame.lifetime = 1.1
	flame.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
	flame.emission_sphere_radius = 0.45
	flame.gravity = Vector3.UP * 2.6
	look.add_child(flame)
	return look
