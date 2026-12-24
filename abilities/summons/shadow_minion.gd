class_name ShadowMinion
extends Node3D
## Тень на службе у вампира. Проходит сквозь стены и бьёт ближайшего врага.

const SPEED := 9.0
const REACH := 1.6
const SEARCH := 40.0
const ATTACK_TIME := 0.8

var form: EnemyData
var lifetime := 12.0
var ghostly := true
var color := Color(0.3, 0.1, 0.75)
## strike(enemy: Enemy)
var strike: Callable

var _cooldown := 0.0
var _model: MonsterModel


func _ready() -> void:
	_model = MonsterModel.new()
	add_child(_model)
	_model.setup(form)
	if ghostly:
		_model.make_shadow(color.darkened(0.2))
	Fx.burst(get_parent(), position + Vector3.UP, color, 1.5)


func _physics_process(delta: float) -> void:
	lifetime -= delta
	_cooldown -= delta
	if lifetime <= 0.0:
		Fx.burst(get_parent(), global_position + Vector3.UP, color, 1.5)
		queue_free()
		return
	var enemy := Targeting.nearest(get_tree(), global_position, SEARCH)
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
			_model.attack(&"swing", 0.2)
			strike.call(enemy)
	_model.animate(speed, delta)
