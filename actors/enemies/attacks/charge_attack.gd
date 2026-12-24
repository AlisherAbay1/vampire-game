class_name ChargeAttack
extends EnemyAttack
## Молниеносный бросок насквозь. Направление выбирается в конце замаха.

@export var speed := 26.0
## На сколько метров бросок уходит за спину жертвы.
@export var overshoot := 4.0
@export var width := 1.4


func sound() -> StringName:
	return &"sword_swing"


func prepare(enemy: Enemy) -> void:
	var from := enemy.global_position + Vector3.UP * 0.2
	var to := (
		from
		+ enemy.senses.to_target().normalized() * (enemy.senses.to_target().length() + overshoot)
	)
	SpellFx.streak(enemy.get_parent(), from, to, enemy.data.color, width * 0.5, windup)


func strike(enemy: Enemy) -> void:
	enemy.states.transition(&"Charge", {"attack": self})
