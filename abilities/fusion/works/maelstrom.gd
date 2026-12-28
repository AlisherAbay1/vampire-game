class_name MaelstromWork
extends Working
## Воронка: тяжёлый шар плывёт вперёд, стягивает к себе врагов, растёт от каждого задетого
## и схлопывается вместе со всеми, кого собрал.

const SPEED := 4.5
const TICK := 0.4
const MOST_GROWTH := 1.8

var _way := Vector3.FORWARD
var _core: Node3D
var _growth := 1.0
var _tick := 0.0


func _begin() -> void:
	_way = context.look_direction()
	_way.y = clampf(_way.y, -0.35, 0.35)
	global_position = context.hand() + _way * 1.5
	_core = orb(spec.size * 0.3)
	add_child(_core)
	for i in 2:
		var mat := FxMaterials.two_color(FxMaterials.ARC, color_of(i), color_of(i + 1), 1.8)
		mat.set_shader_parameter(&"head", 1.05)
		var arm := Fx.part(_core, FxShapes.arc(PI * 0.9, 0.55), mat)
		arm.scale = Vector3.ONE * 3.2
		arm.rotation = Vector3(0.25, PI * i, 0)
	lamp(self, 12.0)


func _work(delta: float) -> void:
	_core.rotation.y += delta * 9.0
	_core.scale = _core.scale.lerp(Vector3.ONE * spec.size * 0.6 * _growth, delta * 6.0)
	var next := global_position + _way * SPEED * delta
	if not is_walled(global_position, next + _way * spec.size * 0.3):
		global_position = next
		var floor_at := ground(global_position).y + 1.2
		global_position.y = maxf(global_position.y, floor_at)
	pull(global_position, spec.size * 1.6 * _growth, 11.0)
	_tick -= delta
	if _tick > 0.0:
		return
	_tick = TICK
	for i in 5:
		var angle := randf() * TAU
		var rim := Vector3(cos(angle), randf_range(-0.2, 0.4), sin(angle)) * spec.size * 1.5
		SpellFx.streak(world(), global_position + rim, global_position, color_of(i), 0.04, 0.3)
	for enemy in foes(global_position, spec.size):
		hit(enemy, 0.7)
		_growth = minf(_growth + 0.05, MOST_GROWTH)


func _finish() -> void:
	var radius := spec.size * 1.4 * _growth
	burst(global_position, radius)
	Fx.shockwave(world(), ground(global_position), color(), radius, accent())
	EventBus.impact.emit(global_position, 0.7)
	hit_area(global_position, radius, 2.0 * _growth, 12.0)
