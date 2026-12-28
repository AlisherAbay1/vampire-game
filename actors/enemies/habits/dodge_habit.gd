class_name DodgeHabit
extends Habit
## Увёртливый: первый удар всегда мимо, зверь уже в стороне. Потом ему нужно отдышаться.

const REST := 3.2
const LEAP := 15.0

var _rest := 0.0


func title() -> String:
	return "Увёртливый"


func soften(amount: float, hit: Hit) -> float:
	if hit == null or _rest > 0.0 or not is_awake():
		return amount
	_rest = REST
	var away := body.senses.to_target().normalized()
	var side := away.cross(Vector3.UP) * (1.0 if randf() < 0.5 else -1.0)
	Fx.dust(body.get_parent(), body.global_position, body.data.radius * 2.0, Blast.DUST)
	body.mover.dash(side * LEAP)
	Sound.play(&"dash", body.center(), 1.2)
	return 0.0


func _physics_process(delta: float) -> void:
	_rest -= delta
