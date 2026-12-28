class_name WorldCutWork
extends Working
## Рассечение сёгуна: один взмах режет всё, что видит вампир, даже за стенами. Миг тишины,
## и разрезанное распадается. Сами разрезы ещё висят в воздухе и режут тех, кто идёт сквозь них.

const SWEEP := 2.1
const DRAW := 0.14
## Когда клинок возвращается в ножны и раны открываются.
const SHEATHE := 0.8
const FALLING_APART := 8.0
const FLURRIES := 10
const HEIGHT := 0.06
## Насколько близко к разрезу опасно.
const EDGE := 0.9

var _way := Vector3.FORWARD
var _scars: Array[ShaderMaterial] = []
var _marked: Array[Enemy] = []
var _is_sheathed := false


func _begin() -> void:
	_way = context.forward()
	global_position = context.position()
	for i in spec.amount:
		_cut_air(_scar_distance(i), i)
	# Дальний разрез во весь взгляд.
	_cut_air(spec.reach, spec.amount)
	_marked = _in_sight()
	for enemy in _marked:
		hit(enemy, 0.5)
	if not context.is_remote():
		for tilt: float in [0.35, -0.5]:
			Slash.cut(world(), context.eyes(), _way, tilt, color(), 14.0)
	context.shake(0.25)


## Стенка света по дуге: сбоку это тонкая черта, поэтому видна из любой точки.
func _cut_air(radius: float, index: int) -> void:
	var light := FxMaterials.two_color(FxMaterials.ARC, color_of(index), Color.WHITE, 2.6)
	light.set_shader_parameter(&"head", 0.0)
	var scar := Fx.part(self, FxShapes.arc(SWEEP, 0.998, HEIGHT), light)
	var tilt := (0.09 if index % 2 else -0.07) * (1.0 + index * 0.3)
	scar.position = Vector3.UP * (1.25 - radius * HEIGHT * 0.5)
	scar.basis = Basis.looking_at(_way) * Basis(Vector3.BACK, tilt)
	scar.scale = Vector3.ONE * radius
	var draw := func(share: float) -> void: light.set_shader_parameter(&"head", share)
	scar.create_tween().tween_method(draw, 0.0, 1.15, DRAW + index * 0.03)
	_scars.append(light)


func _scar_distance(index: int) -> float:
	return spec.size * (index + 1.0)


## Стены не мешают: режется сам мир.
func _in_sight() -> Array[Enemy]:
	return Targeting.in_cone(get_tree(), global_position, _way, spec.reach, SWEEP * 0.5, 2.0)


func _work(_delta: float) -> void:
	if age < SHEATHE:
		return
	if not _is_sheathed:
		_is_sheathed = true
		_fall_apart()
	var glow := minf((spec.duration - age) * 2.0, 1.0) * (0.75 + 0.25 * sin(age * 20.0))
	for scar in _scars:
		scar.set_shader_parameter(&"fade", glow)
	for enemy in _in_sight():
		var away := enemy.global_position.distance_to(global_position)
		for i in spec.amount:
			if absf(away - _scar_distance(i)) > EDGE + enemy.data.radius:
				continue
			if graze(enemy, 1.0, _way * 5.0, 0.5):
				spark(enemy.center(), 0.9, i)


func _fall_apart() -> void:
	EventBus.impact.emit(context.position(), 1.0)
	context.shake(0.5)
	Fx.flash(world(), global_position + _way * 6.0, color(), 18.0, 0.4)
	var shown := 0
	for enemy in _marked:
		if not is_instance_valid(enemy) or enemy.is_dead():
			continue
		if shown < FLURRIES:
			Slash.flurry(world(), enemy.center(), color_of(shown), 1.6 + enemy.data.radius, 4)
			spark(enemy.center(), 1.4, shown)
		shown += 1
		hit(enemy, FALLING_APART, _way * 7.0 + Vector3.UP * 3.0)
	# Последний разрез гаснет: дальше висят только ближние.
	_scars.pop_back().set_shader_parameter(&"fade", 0.0)
