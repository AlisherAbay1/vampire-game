class_name BloodStain
extends MeshInstance3D
## Пятно крови на земле или крыше. Самые старые исчезают первыми.

const LIMIT := 70
const DRY_TIME := 25.0
## Кровь сохнет медленно: чаще обновлять семьдесят пятен незачем.
const DRY_STEP := 0.25

static var _stains: Array[BloodStain] = []

var _dryness := 0.0


static func spill(parent: Node3D, near: Vector3, color: Color, amount: float) -> void:
	var stain := BloodStain.new()
	stain.mesh = FxMaterials.plane()
	var mat := ShaderMaterial.new()
	mat.shader = preload("res://fx/shaders/blood_stain.gdshader")
	mat.set_shader_parameter(&"tint", color)
	mat.set_shader_parameter(&"seed", randf() * 50.0)
	stain.material_override = mat
	stain.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(stain)
	var floor_point := Surface.below(parent.get_world_3d(), near)
	stain.global_position = floor_point + Vector3.UP * randf_range(0.02, 0.05)
	stain.rotation.y = randf() * TAU
	stain.scale = Vector3.ONE * randf_range(0.35, 0.65) * (0.7 + amount)
	stain._spread(mat)
	_stains.append(stain)
	if _stains.size() > LIMIT:
		_stains.pop_front().queue_free()


func _exit_tree() -> void:
	_stains.erase(self)


func _spread(mat: ShaderMaterial) -> void:
	var set_size := func(share: float) -> void: mat.set_shader_parameter(&"spread", share)
	var tween := create_tween()
	tween.tween_interval(0.15)
	tween.tween_method(set_size, 0.0, 1.0, 0.5).set_ease(Tween.EASE_OUT).set_trans(
		Tween.TRANS_CUBIC
	)
	tween.tween_callback(_start_drying.bind(mat))


func _start_drying(mat: ShaderMaterial) -> void:
	var tween := create_tween().set_loops()
	tween.tween_interval(DRY_STEP)
	tween.tween_callback(_dry.bind(mat))


func _dry(mat: ShaderMaterial) -> void:
	_dryness += DRY_STEP / DRY_TIME
	mat.set_shader_parameter(&"dry", minf(_dryness, 1.0))
	if _dryness >= 1.0:
		queue_free()
