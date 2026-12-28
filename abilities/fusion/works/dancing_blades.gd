class_name DancingBladesWork
extends Working
## Танец клинков: мечи висят за плечами вампира, сами бросаются на врагов,
## пронзают их насквозь и возвращаются.

const LUNGE := 30.0
const RETURN := 14.0
const OVERSHOOT := 2.5
const PAUSE := 0.35


class Blade:
	var body: Node3D
	var goal := Vector3.ZERO
	var prey: Enemy
	var is_lunging := false
	var rest := 0.0


var _blades: Array[Blade] = []


func _begin() -> void:
	bearer = context.anchor()
	for i in spec.amount:
		var blade := Blade.new()
		blade.body = Node3D.new()
		blade.body.top_level = true
		add_child(blade.body)
		var tint := color_of(i).lerp(Color.WHITE, 0.25)
		var sword := Fx.part(blade.body, FxShapes.sword(tint), null)
		sword.rotation.x = -PI * 0.5
		sword.scale = Vector3.ONE * spec.size
		add_child(Ribbon.create(blade.body, color_of(i), 0.07))
		blade.rest = 0.3 + i * 0.12
		blade.body.global_position = _seat(i)
		_blades.append(blade)


## Место клинка в полукруге за спиной.
func _seat(index: int) -> Vector3:
	var side := (index - (spec.amount - 1) * 0.5) * 0.55
	var back := context.caster.global_basis if not context.is_remote() else Basis.IDENTITY
	var bob := sin(age * 2.5 + index) * 0.12
	return context.position() + back * Vector3(sin(side) * 2.4, 2.1 + cos(side) * 0.5 + bob, 1.2)


func _work(delta: float) -> void:
	for i in _blades.size():
		var blade := _blades[i]
		blade.rest -= delta
		if blade.is_lunging:
			_lunge(blade, i, delta)
			continue
		var seat := _seat(i)
		var away := blade.body.global_position.distance_to(seat)
		blade.body.global_position = blade.body.global_position.move_toward(
			seat, maxf(RETURN, away * 6.0) * delta
		)
		if away < 1.0:
			blade.body.rotation = Vector3(PI * 0.42, context.caster.rotation.y, 0)
		if blade.rest <= 0.0:
			_choose(blade, i)


func _choose(blade: Blade, index: int) -> void:
	var near := foes(context.position(), spec.reach)
	if near.is_empty():
		return
	blade.prey = near[index % near.size()]
	var way := (blade.prey.center() - blade.body.global_position).normalized()
	blade.goal = blade.prey.center() + way * (OVERSHOOT + blade.prey.data.radius)
	blade.is_lunging = true
	if absf(way.y) < 0.98:
		blade.body.look_at(blade.goal)


func _lunge(blade: Blade, index: int, delta: float) -> void:
	var from := blade.body.global_position
	blade.body.global_position = from.move_toward(blade.goal, LUNGE * delta)
	if is_instance_valid(blade.prey) and blade.prey.gap_to(blade.body.global_position) < 0.8:
		hit(blade.prey, 1.0, (blade.goal - from).normalized() * 3.0)
		Slash.flurry(world(), blade.prey.center(), color_of(index), 1.3, 2)
		spark(blade.prey.center(), 0.7, index)
		blade.prey = null
	if blade.body.global_position.distance_to(blade.goal) < 0.3:
		blade.is_lunging = false
		blade.rest = PAUSE


func _finish() -> void:
	for i in _blades.size():
		Fx.sparks(world(), _blades[i].body.global_position, color_of(i), 0.6)
