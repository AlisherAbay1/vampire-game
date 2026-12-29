class_name CloudWork
extends Working
## Туча: идёт по небу туда, куда смотрит вампир, и бьёт вниз по всем, кто под ней.

const HEIGHT := 8.5
const PAUSE := 0.3
const AHEAD := 8.0
const FALL := 0.22
const SPEED := 9.0
## Клубов в каждом из двух слоёв тучи. Она во всё небо: лишний клуб стоит целого экрана.
const PUFFS := 15

var _pause := 0.5
var _count := 0


func _begin() -> void:
	global_position = ground(ahead(AHEAD))
	for i in 2:
		var tint := color_of(i).darkened(0.45)
		var puffs := Puffs.trail(Puffs.smoke_mesh(spec.size * 0.75, tint, 0.9), PUFFS, 1.8, 0.1)
		puffs.local_coords = false
		puffs.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
		puffs.emission_box_extents = Vector3(spec.size * 0.7, 0.5, spec.size * 0.7)
		puffs.position.y = HEIGHT + i * 0.6
		add_child(puffs)
		FxBudget.count(puffs)
	lamp(self, 6.0)


func _work(delta: float) -> void:
	global_position = global_position.move_toward(ground(ahead(AHEAD)), SPEED * delta)
	_pause -= delta
	# Последняя капля должна успеть долететь.
	if _pause > 0.0 or spec.duration - age < FALL:
		return
	_pause = PAUSE
	_count += 1
	var near := foes(global_position, spec.size)
	var at := ground(global_position + _somewhere())
	if not near.is_empty():
		at = near.pick_random().global_position
	var from := at + Vector3(randf_range(-1.5, 1.5), HEIGHT, randf_range(-1.5, 1.5))
	_fall(from, at)


## Капля бури: разряд, сосулька, клинок или сгусток огня, смотря чья сейчас очередь.
func _fall(from: Vector3, at: Vector3) -> void:
	var index := _count
	if matter_of(index) == Matter.Kind.LIGHTNING:
		Lightning.strike(world(), from, at, color_of(index), 0.12, 0.3)
		_land(at, index)
		return
	var drop := token(0.45, index)
	world().add_child(drop)
	drop.global_position = from
	drop.look_at(at, Vector3.RIGHT)
	SpellFx.streak(world(), from, at, color_of(index), 0.05, 0.25)
	var fall := drop.create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	fall.tween_property(drop, "global_position", at, FALL).set_ease(Tween.EASE_IN)
	fall.tween_callback(_land.bind(at, index))
	fall.tween_callback(drop.queue_free)


func _land(at: Vector3, index: int) -> void:
	spark(at + Vector3.UP * 0.5, 1.6, index)
	hit_area(at, 1.8, 1.0, 3.0)


func _somewhere() -> Vector3:
	return Vector3.FORWARD.rotated(Vector3.UP, randf() * TAU) * sqrt(randf()) * spec.size
