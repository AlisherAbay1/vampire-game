class_name StalkerTrait
extends BossTrait
## Преследователь: от него не отсидеться вдали. Если вампир долго держится далеко,
## круг на земле показывает, где босс возникнет.

const FAR := 15.0
const PATIENCE := 3.0
const WARNING := 0.9
const DISTANCE := 4.5

var _away := 0.0


func title() -> String:
	return "Преследователь"


func _physics_process(delta: float) -> void:
	var is_far := boss.senses.target_distance() > FAR and is_awake()
	_away = _away + delta if is_far and boss.states.is_in(&"Chase") else 0.0
	if _away < PATIENCE:
		return
	_away = 0.0
	_step()


func _step() -> void:
	var prey := boss.target
	var side := Vector3.FORWARD.rotated(Vector3.UP, randf() * TAU) * DISTANCE
	if not Targeting.is_clear(prey.get_world_3d(), prey.center(), prey.center() + side * 1.3):
		side = -side
	var at := Surface.below(prey.get_world_3d(), prey.global_position + side + Vector3.UP)
	var circle := Hazard.new()
	circle.radius = boss.data.radius + 1.2
	circle.delay = WARNING
	circle.color = boss.data.color
	circle.place(boss.get_parent(), at)
	var wait := create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	wait.tween_callback(_appear.bind(at)).set_delay(WARNING)


func _appear(at: Vector3) -> void:
	if not is_awake():
		return
	Fx.burst(boss.get_parent(), boss.center(), boss.data.color, boss.data.height * 0.5)
	boss.global_position = at + Vector3.UP * 0.1
	boss.attack_cooldown = maxf(boss.attack_cooldown, 0.6)
	Fx.pillar(boss.get_parent(), at, boss.data.color, Color.WHITE, 1.4, 10.0)
	Sound.play(&"dash", at, 0.7)
