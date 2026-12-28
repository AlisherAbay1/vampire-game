class_name TerrainDelivery
extends AbilityDelivery
## Временно меняет местность: поднимает стену, столп под ногами, кольцо или мост.

enum Shape { WALL, PILLAR, RING, BRIDGE, FIELD }

const STEP := 0.05

@export var shape := Shape.WALL
@export var look := Structure.Kind.STONE
## Ширина, высота и толщина одной глыбы.
@export var size := Vector3(3.0, 4.5, 1.2)
@export var count := 5
@export var duration := 12.0
## На каком расстоянии от вампира растёт.
@export var distance := 6.0
## Кого зацепит при появлении.
@export var strike_radius := 2.4


func cast(context: CastContext) -> void:
	context.shake(0.45)
	match shape:
		Shape.PILLAR:
			_lift(context)
		Shape.BRIDGE:
			var from := context.position()
			var dir := context.look_direction()
			context.repeat(count, STEP, _bridge_step.bind(from, dir, context))
		_:
			context.repeat(count, STEP, _raise_part.bind(_layout(context), context))


func landings() -> int:
	return 1


## Места и повороты глыб: [точка, поворот].
func _layout(context: CastContext) -> Array[Array]:
	var forward := context.forward()
	var right := forward.cross(Vector3.UP)
	var turn := context.caster.rotation.y
	var center := context.position()
	if context.is_aimed():
		center += forward * distance
	var places: Array[Array] = []
	for i in count:
		# От середины к краям: 0, 1, -1, 2, -2...
		var side := ceilf(i * 0.5) * (1.0 if i % 2 else -1.0)
		match shape:
			Shape.WALL:
				places.append([center + right * side * size.x * 0.96, turn])
			Shape.RING:
				var angle := TAU * i / count
				var out := Vector3(sin(angle), 0, cos(angle))
				places.append([context.position() + out * distance, angle])
			Shape.FIELD:
				var angle := i * 2.4
				var out := Vector3(sin(angle), 0, cos(angle)) * sqrt(i + 0.3) * 1.5
				places.append([center + out, angle])
	return places


func _raise_part(index: int, places: Array[Array], context: CastContext) -> void:
	_raise(places[index][0], places[index][1], context)


func _raise(place: Vector3, turn: float, context: CastContext) -> void:
	var at := Surface.below(context.space(), place + Vector3.UP * 1.5, 8.0)
	Structure.raise(context.world(), at, turn, size, look, duration)
	context.strike_area(at, strike_radius, 1.0, 9.0)


## Столп выталкивает вампира вверх, на высоту крыш.
func _lift(context: CastContext) -> void:
	var at := Surface.below(context.space(), context.position())
	Structure.raise(context.world(), at, context.caster.rotation.y, size, look, duration)
	context.caster.global_position.y = at.y + size.y + 0.2
	context.caster.velocity.y = 6.0
	context.strike_area(at, strike_radius, 1.0, 14.0)


## Плиты моста висят в воздухе и ведут туда, куда смотрел вампир.
func _bridge_step(index: int, from: Vector3, dir: Vector3, context: CastContext) -> void:
	var at := from + dir * (1.6 + index * size.z * 0.9) + Vector3.DOWN * (size.y + 0.05)
	Structure.raise(context.world(), at, atan2(-dir.x, -dir.z), size, look, duration)
	context.strike_area(at, strike_radius)


func family() -> Family:
	return Family.WALL


func strikes() -> float:
	return maxf(count * 0.3, 1.0)


func shortened() -> AbilityDelivery:
	var copy: TerrainDelivery = super()
	if copy.shape in [Shape.PILLAR, Shape.BRIDGE, Shape.RING]:
		copy.shape = Shape.WALL
	copy.count = clampi(copy.count, 3, 4)
	copy.size.y = minf(copy.size.y, 3.0)
	copy.distance = 4.0
	copy.duration = 1.8
	return copy


func _grow(factor: float) -> void:
	duration *= factor
	strike_radius *= factor
	if shape != Shape.PILLAR:
		count = ceili(count * factor)
