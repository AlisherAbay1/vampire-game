class_name DashState
extends PlayerState
## Рывок сквозь врагов. Вампир в это время неуязвим.

var _velocity := Vector3.ZERO
var _time_left := 0.0
var _width := 1.5
var _on_hit: Callable
var _struck: Array[Enemy] = []


func enter(params: Dictionary) -> void:
	_velocity = params.velocity
	_time_left = params.time
	_width = params.width
	_on_hit = params.on_hit
	_struck.clear()
	player.collision_mask &= ~Layers.ENEMIES


func exit() -> void:
	player.collision_mask |= Layers.ENEMIES


func physics_update(delta: float) -> void:
	_time_left -= delta
	player.velocity = _velocity
	var dir := _velocity.normalized()
	for enemy in Targeting.in_radius(get_tree(), player.global_position, _width):
		if enemy in _struck:
			continue
		_struck.append(enemy)
		# Творение, начавшее рывок, может исчезнуть раньше его конца.
		if _on_hit.is_valid():
			_on_hit.call(enemy, dir)
		# Сквозь крупную тварь не проскочить.
		if enemy.data.is_big():
			_time_left = 0.0
	if _time_left <= 0.0:
		player.velocity = dir * motor.walk_speed
		motor.transition(&"Walk")
