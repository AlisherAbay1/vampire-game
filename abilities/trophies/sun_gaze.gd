class_name SunGazeWork
extends Working
## Гнев Ра: над улицей зажигается солнце, и столб света идёт туда, куда смотрит вампир.
## Земля за ним горит, а погибшие в свете рассыпаются песком и ранят соседей.

const CHASE := 15.0
const TICK := 0.2
const SUN_HEIGHT := 13.0
const SUN_SIZE := 4.6
const SKY := 60.0
const SWELL := 0.5
## Как часто столб оставляет за собой горящую землю и сколько она горит.
const STEP := 1.6
const EMBER_TIME := 2.6
const EMBER_RADIUS := 1.5

var _sun: Node3D
var _light: Node3D
var _tick := 0.0
var _last_ember := Vector3.INF
## Место -> когда погаснет.
var _embers: Dictionary[Vector3, float] = {}


func _begin() -> void:
	global_position = _target()
	mourn()
	_light = Node3D.new()
	add_child(_light)
	_column(spec.size * 2.0, color(), accent(), 0.3)
	_column(spec.size * 0.8, accent(), accent().lightened(0.4), 0.55)
	var circle := FxMaterials.two_color(FxMaterials.RUNES, color(), accent(), 1.1)
	circle.set_shader_parameter(&"points", 8.0)
	var ring := Fx.part(self, FxMaterials.plane(), circle)
	ring.position.y = 0.12
	ring.scale = Vector3.ONE * spec.size * 1.5
	ring.create_tween().set_loops().tween_property(ring, "rotation:y", TAU, 4.0).as_relative()
	_raise_sun()
	var flames := Puffs.trail(Puffs.flame_mesh(1.0, color(), accent(), 0.9), 36, 0.8)
	flames.emission_shape = CPUParticles3D.EMISSION_SHAPE_RING
	flames.emission_ring_axis = Vector3.UP
	flames.emission_ring_radius = spec.size
	flames.emission_ring_inner_radius = spec.size * 0.6
	flames.emission_ring_height = 0.3
	flames.gravity = Vector3.UP * 5.0
	add_child(flames)
	lamp(self, 16.0)
	EventBus.impact.emit(global_position, 0.8)


func _column(width: float, first: Color, second: Color, energy: float) -> void:
	var beam := FxMaterials.two_color(FxMaterials.BEAM, first, second, energy)
	beam.set_shader_parameter(&"length_scale", SKY * 0.4)
	beam.set_shader_parameter(&"speed", -9.0)
	var column := Fx.part(_light, FxMaterials.tube(), beam)
	column.position.y = SKY * 0.5
	column.scale = Vector3(width, SKY, width)


## Диск с короной лучей. Висит невысоко, чтобы его было видно, не задирая головы.
func _raise_sun() -> void:
	_sun = Node3D.new()
	_sun.position.y = SUN_HEIGHT
	add_child(_sun)
	var ball := Fx.part(
		_sun,
		FxMaterials.ball(),
		FxMaterials.two_color(FxMaterials.FIREBALL, color(), accent(), 1.0)
	)
	ball.scale = Vector3.ONE * SUN_SIZE
	for i in 2:
		var crown := FxMaterials.two_color(FxMaterials.RUNES, accent(), color(), 1.0)
		crown.set_shader_parameter(&"points", 8.0)
		crown.set_shader_parameter(&"seed", i * 7.0)
		var corona := Fx.part(_sun, FxMaterials.plane(), crown)
		corona.scale = Vector3.ONE * SUN_SIZE * (1.1 + i * 0.5)
		var spin := TAU if i else -TAU
		(
			corona
			. create_tween()
			. set_loops()
			. tween_property(corona, "rotation:y", spin, 6.0)
			. as_relative()
		)


## Куда светить: туда, куда смотрит вампир, а без него солнце само ищет врагов.
func _target() -> Vector3:
	if not context.is_remote():
		return ground(context.aim_point(spec.reach))
	var prey := quarry(context.position(), spec.reach)
	return prey.global_position if prey else context.position()


func _work(delta: float) -> void:
	var swell := minf(age / SWELL, 1.0) * minf((spec.duration - age) * 4.0, 1.0)
	_light.scale = Vector3(swell, 1.0, swell)
	_sun.scale = Vector3.ONE * maxf(swell, 0.01)
	var next := global_position.move_toward(_target(), CHASE * delta)
	global_position = ground(next + Vector3.UP * 0.6)
	if global_position.distance_to(_last_ember) > STEP:
		_scorch()
	for grave in fresh_graves(global_position, spec.size * 2.0):
		Blast.play(world(), grave + Vector3.UP, Matter.Kind.EARTH, color(), accent(), 2.4)
		hit_area(grave, 3.0, 2.0)
	_tick -= delta
	if _tick <= 0.0:
		_tick = TICK
		hit_area(global_position, spec.size, 1.0, 1.0)
		_burn_ground()


func _scorch() -> void:
	_last_ember = global_position
	_embers[global_position] = age + EMBER_TIME
	NovaFx.ground_mark(world(), global_position, color(), EMBER_RADIUS * 1.3, EMBER_TIME, 0.0)
	Puffs.flames(world(), global_position + Vector3.UP * 0.3, color(), accent(), 0.9, 1.1)


func _burn_ground() -> void:
	for at: Vector3 in _embers.keys():
		if _embers[at] <= age:
			_embers.erase(at)
			continue
		for enemy in foes(at, EMBER_RADIUS):
			graze(enemy, 0.5, Vector3.ZERO, 0.4)


## Солнце падает.
func _finish() -> void:
	burst(global_position + Vector3.UP, spec.size * 2.2)
	Fx.shockwave(world(), global_position, color(), spec.size * 3.0, accent())
	EventBus.impact.emit(global_position, 1.0)
	hit_area(global_position, spec.size * 2.6, 8.0, 14.0)
