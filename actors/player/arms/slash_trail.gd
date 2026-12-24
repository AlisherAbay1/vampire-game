class_name SlashTrail
extends MeshInstance3D
## Дуга, которую оставляет в воздухе клинок или когти.

const STEPS := 28
const FADE_TIME := 0.2

var _material: ShaderMaterial


## radius: расстояние от глаз до дуги, width: её ширина.
static func create(swing: ArmSwing, color: Color, lines: int, radius: float, width: float) -> SlashTrail:
	var trail := SlashTrail.new()
	var material := ShaderMaterial.new()
	material.shader = preload("res://fx/shaders/slash.gdshader")
	material.set_shader_parameter(&"tint", Color(color, 1.0))
	material.set_shader_parameter(&"lines", float(lines))
	trail._material = material
	trail.mesh = _arc(swing, radius, width)
	trail.material_override = material
	trail.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	trail.extra_cull_margin = 4.0
	return trail


func play(swing: ArmSwing) -> void:
	var tween := create_tween()
	tween.tween_interval(swing.strike_start())
	tween.tween_method(_set_head, 0.0, 1.15, swing.strike_time())
	tween.tween_method(_set_fade, 1.0, 0.0, FADE_TIME)
	tween.tween_callback(queue_free)


func _set_head(value: float) -> void:
	_material.set_shader_parameter(&"head", value)


func _set_fade(value: float) -> void:
	_material.set_shader_parameter(&"fade", value)


static func _arc(swing: ArmSwing, radius: float, width: float) -> ArrayMesh:
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
	for i in STEPS + 1:
		var share := float(i) / STEPS
		var dir := swing.direction(share)
		# Дуга выгнута, поэтому и строго поперёк взгляда она видна лентой.
		var side := swing.normal * width * (0.35 + 0.65 * sin(share * PI))
		var bow := swing.normal * width * 0.6 * sin(share * PI)
		for edge: float in [0.0, 1.0]:
			tool.set_uv(Vector2(share, edge))
			tool.add_vertex(swing.pivot + dir * radius + bow + side * (edge - 0.5))
	return tool.commit()
