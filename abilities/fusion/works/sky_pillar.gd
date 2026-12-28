class_name SkyPillarWork
extends Working
## Перст небес: столб света бьёт с неба и идёт по земле туда, куда смотрит вампир.

const SPEED := 10.0
const HEIGHT := 40.0
const TICK := 0.22

var _outer: MeshInstance3D
var _inner: MeshInstance3D
var _tick := 0.0
var _count := 0


func _begin() -> void:
	global_position = ground(context.landing_point(spec.reach))
	_outer = rod(0, 0.45)
	_inner = rod(1, 0.6)
	Fx.runes(world(), global_position + Vector3.UP * 0.1, color(), accent(), spec.size * 1.6, 0.8)
	lamp(self, 16.0)


func _work(delta: float) -> void:
	var goal := ground(context.aim_point(spec.reach))
	global_position = ground(global_position.move_toward(goal, SPEED * delta))
	var girth := minf(age * 3.0, 1.0) * minf((spec.duration - age) * 4.0, 1.0)
	girth *= 1.0 + sin(age * 40.0) * 0.06
	var top := global_position + Vector3.UP * HEIGHT
	span(_outer, global_position, top, spec.size * 0.55 * girth)
	span(_inner, global_position, top, spec.size * 0.3 * girth)
	_tick -= delta
	if _tick > 0.0:
		return
	_tick = TICK
	_count += 1
	spark(global_position + Vector3.UP * 0.6, spec.size * 0.7, _count)
	NovaFx.ground_mark(world(), global_position, color(), spec.size * 0.6, 1.2, 0.0)
	EventBus.impact.emit(global_position, 0.12)
	hit_area(global_position, spec.size, 1.0, 1.0)


func _finish() -> void:
	burst(global_position + Vector3.UP, spec.size * 1.6)
	hit_area(global_position, spec.size * 1.5, 2.0, 12.0)
