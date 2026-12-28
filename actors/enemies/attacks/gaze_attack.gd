class_name GazeAttack
extends EnemyAttack
## Взгляд: над врагом раскрывается око. Когда оно вспыхнет, ранит всех, кого видит.
## Спасает только укрытие: стена, дом или своя каменная стена. Или уклонение в тот самый миг.

@export var reach := 60.0


func needs_sight() -> bool:
	return false


func sound() -> StringName:
	return &"boss_roar"


func reaches_roofs() -> bool:
	return true


func prepare(enemy: Enemy) -> void:
	var eye := EvilEye.new()
	eye.color = enemy.data.color
	eye.warning = windup
	eye.position.y = enemy.data.height + EvilEye.SIZE * 0.75
	enemy.add_child(eye)
	Fx.runes(
		enemy.get_parent(),
		enemy.global_position,
		enemy.data.color,
		Color.WHITE,
		enemy.data.height,
		windup
	)


func strike(enemy: Enemy) -> void:
	var from := enemy.center()
	Fx.shockwave(enemy.get_parent(), enemy.global_position, enemy.data.color, 14.0)
	Fx.flash(enemy.get_parent(), from + Vector3.UP * 3.0, enemy.data.color, 40.0, 0.7)
	EventBus.impact.emit(from, 0.7)
	if enemy.senses.target_distance() <= reach and enemy.senses.sees_target():
		SpellFx.streak(
			enemy.get_parent(),
			from + Vector3.UP * enemy.data.height,
			enemy.target.center(),
			enemy.data.color,
			0.12,
			0.4
		)
		enemy.target.take_hit(hit(enemy))
