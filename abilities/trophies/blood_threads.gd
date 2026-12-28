class_name BloodThreadsWork
extends Working
## Нити Кровавого графа: тянутся от руки к каждому врагу вокруг и пьют его. Связанные делят раны:
## ударь одного, и больно всем. Под конец нити стягивают всех в один узел, и он лопается.

const TICK := 0.25
## Доля чужой раны, которую чувствует каждый связанный.
const SHARED := 0.35
const WIDTH := 0.05
## За сколько секунд до конца нити начинают стягиваться и с какой силой.
const GATHERING := 0.9
const GATHER_FORCE := 13.0
const KNOT_AHEAD := 6.0


class Strand:
	var ray: MeshInstance3D
	var prey: Enemy
	## Сколько здоровья было у жертвы в прошлый раз: так видно, что её ранил кто-то ещё.
	var health := 0.0


var _strands: Array[Strand] = []
var _tick := 0.0
var _knot := Vector3.ZERO


func _begin() -> void:
	bearer = context.anchor()
	global_position = context.position()
	for i in spec.amount:
		var strand := Strand.new()
		strand.ray = rod(i, 1.2)
		strand.ray.visible = false
		_strands.append(strand)
	Fx.runes(world(), global_position + Vector3.UP * 0.1, color(), accent(), 3.5, 1.0)


func _work(delta: float) -> void:
	_catch()
	_tick -= delta
	if _tick <= 0.0:
		_tick = TICK
		_drink()
	var left := spec.duration - age
	if left <= GATHERING:
		if _knot == Vector3.ZERO:
			_knot = ground(ahead(KNOT_AHEAD))
		for strand in _bound():
			var to := _knot - strand.prey.global_position
			to.y = 0.0
			strand.prey.mover.push(to.limit_length(1.0) * GATHER_FORCE)
	_draw_strands()


## Свободная нить сразу находит нового врага.
func _catch() -> void:
	var held: Array[Enemy] = []
	for strand in _bound():
		held.append(strand.prey)
	for strand in _strands:
		if is_instance_valid(strand.prey) and not strand.prey.is_dead():
			continue
		strand.prey = Targeting.nearest(get_tree(), context.position(), spec.reach, held)
		strand.ray.visible = strand.prey != null
		if strand.prey == null:
			return
		held.append(strand.prey)
		strand.health = strand.prey.health.current
		Puffs.spray(world(), strand.prey.center(), color(), 10, 4.0)


func _bound() -> Array[Strand]:
	return _strands.filter(
		func(strand: Strand) -> bool:
			return is_instance_valid(strand.prey) and not strand.prey.is_dead()
	)


func _drink() -> void:
	var bound := _bound()
	var spilled := 0.0
	var wounds: Array[float] = []
	for strand in bound:
		wounds.append(maxf(strand.health - strand.prey.health.current, 0.0))
		spilled += wounds[-1]
	for i in bound.size():
		var prey := bound[i].prey
		hit(prey, 1.0)
		var echo := (spilled - wounds[i]) * SHARED
		if echo >= 1.0 and is_instance_valid(prey):
			prey.take_hit(Hit.new(echo, Vector3.ZERO, prey.center()))
	for strand in bound:
		if is_instance_valid(strand.prey):
			strand.health = strand.prey.health.current


func _draw_strands() -> void:
	var from := context.hand()
	for i in _strands.size():
		var strand := _strands[i]
		if not is_instance_valid(strand.prey):
			strand.ray.visible = false
			continue
		# Нить вздрагивает с каждым глотком.
		var beat := 1.0 + 0.6 * maxf(sin(age * 12.0 + i), 0.0)
		span(strand.ray, from, strand.prey.center(), WIDTH * beat)


func _finish() -> void:
	if _knot == Vector3.ZERO:
		_knot = ground(ahead(KNOT_AHEAD))
	burst(_knot + Vector3.UP, spec.size)
	Fx.shockwave(world(), _knot, color(), spec.size * 1.3, accent())
	EventBus.impact.emit(_knot, 0.9)
	hit_area(_knot, spec.size, 7.0, 10.0)
