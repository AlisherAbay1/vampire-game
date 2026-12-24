class_name ShadowMinion
extends Node3D
## Тень на службе у вампира. Проходит сквозь стены и бьёт ближайшего врага.

const SPEED := 7.5
const REACH := 1.6
## Дальше этого от хозяина тень врагов не ищет: карту она в одиночку не чистит.
const LEASH := 14.0
const ATTACK_TIME := 1.1
## Держится рядом с хозяином, когда бить некого.
const HEEL := 3.5
const GROUP := &"minions"

var form: EnemyData
var lifetime := 12.0
var ghostly := true
## Сколько ударов тень нанесёт, прежде чем развеется.
var blows := 8
var master: Node3D
var color := Color(0.3, 0.1, 0.75)
## strike(enemy: Enemy)
var strike: Callable

var _cooldown := 0.0
var _model: MonsterModel


func _ready() -> void:
	add_to_group(GROUP)
	_model = MonsterModel.new()
	add_child(_model)
	_model.setup(form)
	if ghostly:
		_model.make_shadow(color.darkened(0.2))
	Fx.burst(get_parent(), position + Vector3.UP, color, 1.5)


func _physics_process(delta: float) -> void:
	lifetime -= delta
	_cooldown -= delta
	if lifetime <= 0.0 or blows <= 0:
		vanish()
		return
	var enemy := Targeting.nearest(get_tree(), master.global_position, LEASH)
	var speed := 0.0
	if enemy:
		var to := enemy.global_position - global_position
		_model.rotation.y = atan2(-to.x, -to.z)
		if enemy.gap_to(global_position) > REACH:
			# К летунам и на крыши тень поднимается сама.
			speed = SPEED
			global_position = global_position.move_toward(enemy.global_position, SPEED * delta)
		elif _cooldown <= 0.0:
			_cooldown = ATTACK_TIME
			blows -= 1
			_model.attack(&"swing", 0.2)
			strike.call(enemy)
	elif global_position.distance_to(master.global_position) > HEEL:
		speed = SPEED
		var home := master.global_position
		_model.rotation.y = atan2(global_position.x - home.x, global_position.z - home.z)
		global_position = global_position.move_toward(home, SPEED * delta)
	_model.animate(speed, delta)


func vanish() -> void:
	remove_from_group(GROUP)
	Fx.burst(get_parent(), global_position + Vector3.UP, color, 1.5)
	queue_free()
