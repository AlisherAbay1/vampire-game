class_name CometLeapWork
extends Working
## Комета: вампир взмывает вверх и падает туда, куда смотрит, оставляя кратер.

const RISE := 0.45
const FALL_SPEED := 46.0
const LATEST := 2.4
## Насколько должен повернуться взгляд, чтобы комета сменила цель.
const RETARGET := 0.14

var _goal := Vector3.ZERO
var _look := Vector3.FORWARD
var _head: Node3D
var _is_falling := false


func _begin() -> void:
	global_position = context.position()
	_goal = ground(context.aim_point(spec.reach))
	_look = context.look_direction()
	Fx.runes(world(), _goal + Vector3.UP * 0.1, color(), accent(), spec.size, 1.4)
	if context.is_remote() or context.is_caster_busy():
		_crash(_goal)
		return
	context.caster.velocity = Vector3.UP * 19.0
	Fx.shockwave(world(), global_position, color(), 3.0, accent())
	_head = orb(0.5)
	_head.visible = false
	add_child(_head)
	add_child(Ribbon.create(self, color(), 0.9))


func _work(_delta: float) -> void:
	var caster := context.caster
	global_position = caster.global_position
	if age < RISE:
		return
	if not _is_falling:
		_is_falling = true
		# Сверху тот же взгляд уходит дальше цели, поэтому новая точка нужна лишь новому взгляду.
		if _look.angle_to(context.look_direction()) > RETARGET:
			_goal = ground(context.aim_point(spec.reach))
	var way := _goal - caster.global_position
	if age > LATEST or caster.is_on_floor() or way.length() < 1.6 or context.is_caster_busy():
		_crash(caster.global_position)
		return
	caster.velocity = way.normalized() * FALL_SPEED
	spark(caster.global_position - way.normalized() * 1.5, 0.9, Engine.get_physics_frames() / 4)


func _crash(at: Vector3) -> void:
	if not context.is_remote():
		context.caster.velocity = Vector3.UP * 4.0
	burst(at + Vector3.UP * 0.5, spec.size)
	Fx.shockwave(world(), at, accent(), spec.size * 1.5, color())
	NovaFx.ground_mark(world(), at, color(), spec.size, 5.0, 0.0)
	for i in 8:
		var out := Vector3.FORWARD.rotated(Vector3.UP, TAU * i / 8) * spec.size
		spark(ground(at + out) + Vector3.UP * 0.5, 1.4, i)
	context.shake(0.7)
	EventBus.impact.emit(at, 1.0)
	hit_area(at, spec.size * 0.6, 1.0, 16.0)
	hit_area(at, spec.size * 1.3, 1.0, 16.0)
	queue_free()
