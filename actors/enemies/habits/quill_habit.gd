class_name QuillHabit
extends Habit
## Шипастая шкура: на удар вблизи отвечает кольцом игл. Бей и сразу отходи.

const NEAR := 5.0
const GAP := 1.6
const COUNT := 14
const DAMAGE := 13.0
const SPEED := 12.0
const DELAY := 0.35
const LIFETIME := 1.4

var _rest := 0.0


func title() -> String:
	return "Иглы"


func soften(amount: float, hit: Hit) -> float:
	if hit and hit.source != Vector3.INF and _rest <= 0.0 and is_awake():
		if hit.source.distance_to(body.global_position) < NEAR + body.data.radius:
			_rest = GAP
			_bristle()
	return amount


func _physics_process(delta: float) -> void:
	_rest -= delta


## Шкура вздыбилась: есть миг, чтобы отскочить.
func _bristle() -> void:
	Fx.sparks(body.get_parent(), body.center(), body.data.color, 1.0 + body.data.radius)
	var wait := create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	wait.tween_callback(_shoot).set_delay(DELAY)


## Удар, который сковал зверя, оставляет его и без ответа.
func _shoot() -> void:
	if not body.is_alive() or body.status.is_immobilized():
		return
	var hit := blow(DAMAGE)
	for i in COUNT:
		var dir := Vector3.FORWARD.rotated(Vector3.UP, TAU * i / COUNT)
		var quill := Projectile.new()
		quill.velocity = dir * SPEED
		quill.color = body.data.color
		quill.size = 0.16
		quill.shape = Projectile.Shape.BLADE
		quill.lifetime = LIFETIME
		quill.target_mask = body.allegiance.foe_mask()
		quill.impact = func(_point: Vector3, collider: Object) -> void:
			if collider is Actor:
				collider.take_hit(hit)
		var from := body.global_position + Vector3.UP * 1.1
		quill.launch(body.get_parent(), from + dir * (body.data.radius + 0.2))
