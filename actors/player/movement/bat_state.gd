class_name BatState
extends PlayerState
## Летучая мышь: свободный полёт туда, куда смотришь. Кусает всех, кого заденет.

const COLOR := Color(0.55, 0.05, 0.15)
const BITE_REACH := 1.6
const BITE_BLOOD := 4.0
## Какую долю удара когтями несёт укус.
const BITE_SHARE := 0.8

var time_left := 0.0

var _bitten: Array[Enemy] = []


func enter(_params: Dictionary) -> void:
	time_left = motor.bat_time + Profile.bonus(UpgradeData.Effect.BAT_TIME)
	_bitten.clear()
	player.collision_mask &= ~Layers.ENEMIES
	player.velocity.y = 6.0
	_transform_flash()


func exit() -> void:
	player.collision_mask |= Layers.ENEMIES
	player.head.lean = 0.0
	motor.bat_cooldown_left = motor.bat_cooldown
	motor.refresh_air()
	_transform_flash()


func physics_update(delta: float) -> void:
	time_left -= delta
	var input := player.move_input()
	var basis := player.head.global_basis
	var dir := basis.z * input.y + basis.x * input.x
	if Input.is_action_pressed(&"jump"):
		dir += Vector3.UP
	var wanted := dir.limit_length(1.0) * motor.bat_speed * motor.speed_scale()
	player.velocity = player.velocity.move_toward(wanted, 55.0 * delta)
	player.head.lean = -input.x * 0.25
	_bite()
	if time_left <= 0.0 or Input.is_action_just_pressed(&"bat"):
		motor.transition(&"Walk")


func _bite() -> void:
	for enemy in Targeting.in_radius(get_tree(), player.global_position, BITE_REACH):
		if enemy in _bitten:
			continue
		_bitten.append(enemy)
		var bite := player.melee.claw_damage() * BITE_SHARE
		enemy.take_hit(player.stats.blow(enemy, bite, Vector3.ZERO, player.global_position))
		player.thirst.feed(BITE_BLOOD)


func _transform_flash() -> void:
	var at := player.global_position + Vector3.UP
	Fx.burst(player.get_parent(), at, COLOR, 1.8)
	Fx.splash(player.get_parent(), at, COLOR, 24)
