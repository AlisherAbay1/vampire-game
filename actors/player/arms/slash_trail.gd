class_name SlashTrail
extends MeshInstance3D
## Дуга, которую оставляет в воздухе клинок или когти.

const STEPS := 28
const DEGREES_PER_STEP := 9.0
const FADE_TIME := 0.2

var _material: ShaderMaterial


## Следы от того, чем бьют: от когтей или от клинка. Выкованное оружие оставляет два:
## по одному от каждой природы.
static func of(swing: ArmSwing, weapon: WeaponData) -> Array[SlashTrail]:
	if weapon.is_claws():
		return [claws(swing, weapon.trail_color, 0.95, 0.3)]
	var length := weapon.length * swing.data.stretch
	var first := weapon.trail_tint()
	if weapon.halves.is_empty():
		return [blade(swing, first, HeldBlade.REACH, Vector2(0.2, 0.98) * length)]
	var second := weapon.trail_tint(1)
	var other := Vector2(-0.2, -0.88) if weapon.double_ended else Vector2(0.2, 0.62)
	return [
		blade(swing, first, HeldBlade.REACH, Vector2(0.45, 0.98) * length),
		blade(swing, second, HeldBlade.REACH, other * length),
	]


## radius: расстояние от глаз до дуги, width: её ширина.
static func claws(swing: ArmSwing, color: Color, radius: float, width: float) -> SlashTrail:
	return _create(_arc(swing, radius, width), color, 4)


## reach: расстояние от глаз до рукояти, edge: от какого места клинка до какого тянется след.
static func blade(swing: ArmSwing, color: Color, reach: float, edge: Vector2) -> SlashTrail:
	var trail := _create(_sweep(swing, reach, edge), color, 1)
	# За вращением след тает на том же угле, что и за обычным взмахом.
	trail._material.set_shader_parameter(&"decay", 2.0 * _sharpness(swing))
	return trail


static func _create(shape: ArrayMesh, color: Color, lines: int) -> SlashTrail:
	var trail := SlashTrail.new()
	var material := ShaderMaterial.new()
	material.shader = preload("res://fx/shaders/slash.gdshader")
	material.set_shader_parameter(&"tint", Color(color, 1.0))
	material.set_shader_parameter(&"lines", float(lines))
	trail._material = material
	trail.mesh = shape
	trail.material_override = material
	trail.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	trail.extra_cull_margin = 4.0
	return trail


func play(swing: ArmSwing) -> void:
	var tween := create_tween()
	tween.tween_interval(swing.strike_start())
	tween.tween_method(
		func(share: float) -> void: _set_head(swing.eased(share) * 1.08),
		0.0,
		1.0,
		swing.strike_time()
	)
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
		var bow := swing.normal * width * 0.4 * sin(share * PI)
		for edge: float in [0.0, 1.0]:
			tool.set_uv(Vector2(share, edge))
			tool.add_vertex(swing.pivot + dir * radius + bow + side * (edge - 0.5))
	return tool.commit()


static func _sharpness(swing: ArmSwing) -> float:
	return maxf(
		absf(swing.data.to_degrees - swing.data.from_degrees) / (STEPS * DEGREES_PER_STEP), 1.0
	)


## Поверхность, которую проходит клинок от одного места на нём до другого.
static func _sweep(swing: ArmSwing, reach: float, edge: Vector2) -> ArrayMesh:
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
	var steps := roundi(STEPS * _sharpness(swing))
	for i in steps + 1:
		var share := float(i) / steps
		var grip := swing.grip(share, reach)
		var tip := swing.blade_direction(share)
		for side: float in [0.0, 1.0]:
			tool.set_uv(Vector2(share, side))
			tool.add_vertex(grip + tip * lerpf(edge.x, edge.y, side))
	return tool.commit()
