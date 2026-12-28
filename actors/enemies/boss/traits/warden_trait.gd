class_name WardenTrait
extends BossTrait
## Стражи: в начале каждой стадии вокруг босса встают глаза-стражи. Пока жив хоть один,
## босс почти неуязвим. Сперва приходится разбить их.

const GUARD: EnemyData = preload("res://actors/enemies/data/warden_eye.tres")
const COUNT := 3
const DISTANCE := 7.0
const SHIELDED := 0.1
const THREAD_GAP := 0.6

var _guards: Array[Enemy] = []
var _thread_left := 0.0


func title() -> String:
	return "Стражи"


func on_stage() -> void:
	# Босс ещё не поднялся: стражи выходят вместе с ним.
	_call.call_deferred()


func soften(amount: float, _hit: Hit) -> float:
	return amount if _alive().is_empty() else amount * SHIELDED


func _physics_process(delta: float) -> void:
	_thread_left -= delta
	if _thread_left > 0.0:
		return
	_thread_left = THREAD_GAP
	for guard in _alive():
		SpellFx.streak(
			boss.get_parent(), guard.center(), boss.center(), boss.data.color, 0.06, THREAD_GAP
		)


func _exit_tree() -> void:
	for guard in _alive():
		guard.queue_free()


func _call() -> void:
	# Забег могли закрыть в тот же миг, когда босс появился.
	if not boss.is_inside_tree():
		return
	EventBus.notice.emit("Стражи хранят босса: разбей их!", boss.data.color)
	for i in COUNT:
		var out := Vector3.FORWARD.rotated(Vector3.UP, TAU * i / COUNT) * DISTANCE
		var at := Surface.below(boss.get_world_3d(), boss.global_position + out + Vector3.UP * 2.0)
		var guard := boss.spawner.spawn(GUARD, at + Vector3.UP * 0.1)
		guard.rise_from_ground()
		_guards.append(guard)


## Ослабленный страж уже никого не хранит.
func _alive() -> Array[Enemy]:
	var alive: Array[Enemy] = []
	for guard: Variant in _guards:
		if is_instance_valid(guard) and guard.is_alive() and not guard.can_be_absorbed():
			alive.append(guard)
	_guards = alive
	return alive
