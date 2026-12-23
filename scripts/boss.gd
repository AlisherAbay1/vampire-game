class_name Boss
extends Enemy
## Босс с тремя стадиями. У каждой свой облик, здоровье и набор атак.
## После третьей стадии его можно поглотить и получить Кровавую бурю.

signal stage_changed(stage: int)

const STAGES := [
	{
		"title": "Кровавый граф", "model": "boss1", "power": Powers.BLOOD, "health": 1200.0, "speed": 4.6,
		"damage": 22.0, "range": 4.4, "windup": 0.6, "cooldown": 1.5, "attack": &"claws", "body": Vector2(3.8, 0.9),
		"attacks": [&"bolts"], "bolts": 3,
	},
	{
		"title": "Крылатый демон", "model": "boss2", "power": Powers.BLOOD, "health": 1700.0, "speed": 5.4,
		"damage": 27.0, "range": 5.4, "windup": 0.55, "cooldown": 1.2, "attack": &"claws", "body": Vector2(5.0, 1.1),
		"attacks": [&"bolts", &"leap"], "bolts": 5,
	},
	{
		"title": "Древний ужас", "model": "boss3", "power": Powers.BLOOD, "health": 2400.0, "speed": 5.0,
		"damage": 34.0, "range": 6.6, "windup": 0.65, "cooldown": 1.0, "attack": &"slam", "body": Vector2(6.8, 1.2),
		"attacks": [&"ring", &"storm", &"summon", &"leap"], "bolts": 7,
	},
]
const RED := Color(1.0, 0.1, 0.22)
const TRANSFORM_TIME := 2.4
const REACH := 26.0

var stage := 0
var _swapped := false


func _ready() -> void:
	type = &"boss"
	target = get_tree().get_first_node_in_group("player")
	hint.visible = false
	_cooldown = 1.5
	_apply_stats(STAGES[0])
	model.attack(&"roar", 1.0)


func title() -> String:
	return stats.title


func _choose_attack(distance: float) -> StringName:
	if _cooldown > 0.0:
		return stats.attack if distance <= stats.range else &""
	if distance <= stats.range and randf() < 0.7:
		return stats.attack
	return stats.attacks.pick_random() if distance <= REACH else &""


func _begin(attack: StringName) -> void:
	_attack = attack
	state = State.WINDUP
	_timer = stats.windup
	var pose: StringName = {&"bolts": &"cast", &"ring": &"cast", &"storm": &"roar", &"summon": &"roar", &"leap": &"slam"}.get(attack, attack)
	model.attack(pose, stats.windup)


func _strike(attack: StringName) -> void:
	match attack:
		&"bolts":
			var aim := target.global_position + Vector3.UP * 1.2
			var side := _to_target().normalized().cross(Vector3.UP)
			var half: int = stats.bolts / 2
			for i in range(-half, half + 1):
				_shoot(aim + side * i * _to_target().length() * 0.16, 15.0, stats.damage * 0.45, RED)
		&"ring":
			for i in 22:
				var dir := Vector3.FORWARD.rotated(Vector3.UP, TAU * i / 22.0)
				var from := global_position + Vector3.UP * 1.1 + dir * (radius() + 0.4)
				Projectile.launch(get_parent(), from, dir, 10.0, stats.damage * 0.5, 0.0, false, RED)
		&"storm":
			for i in 9:
				var spread := Vector3(randf_range(-9, 9), 0, randf_range(-9, 9)) if i > 0 else Vector3.ZERO
				Hazard.warn(get_parent(), target.global_position + spread, 2.6, 0.8 + i * 0.1, stats.damage * 0.7, RED, true)
		&"summon":
			var spawner: Spawner = get_tree().get_first_node_in_group("spawner")
			spawner.reinforce(3)
		&"leap":
			_jump(target.global_position)
		_:
			Fx.shockwave(get_parent(), global_position, RED, stats.range)
			_hit_near(stats.range + 0.5, stats.damage)


func _leap_radius() -> float:
	return 5.0 + stage


# --- Смена стадий ---

func _weak_limit() -> float:
	return 0.0


func _weaken() -> void:
	if stage < STAGES.size() - 1:
		state = State.TRANSFORM
		_timer = TRANSFORM_TIME
		_swapped = false
		model.kneeling = true
		return
	# Побеждённый босс ждёт, пока его поглотят.
	health = 1.0
	state = State.WEAKENED
	model.kneeling = true
	hint.visible = true


func take_damage(amount: float, push := Vector3.ZERO) -> void:
	if state != State.WEAKENED:
		super(amount, push)


func _recover() -> void:
	pass


## Босса нельзя заморозить надолго.
func freeze(seconds: float) -> void:
	if state != State.TRANSFORM:
		super(seconds * 0.3)


func _think(delta: float) -> Vector3:
	if state != State.TRANSFORM:
		return super(delta)
	if not _swapped and _timer <= TRANSFORM_TIME * 0.5:
		_swapped = true
		stage += 1
		model.kneeling = false
		_apply_stats(STAGES[stage])
		model.attack(&"roar", 0.9)
		Fx.burst(get_parent(), center(), RED, 7.0, 0.7)
		Fx.shockwave(get_parent(), global_position, RED, 12.0)
		target.shake(0.8)
		stage_changed.emit(stage)
	if _timer <= 0.0:
		state = State.CHASE
		_cooldown = 0.4
	return Vector3.ZERO
