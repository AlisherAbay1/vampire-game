class_name HookAttack
extends ProjectileAttack
## Крюк на цепи: попав, сдёргивает жертву к врагу, даже с крыши.

@export var pull := 17.0


func sound() -> StringName:
	return &"chain"


func reaches_roofs() -> bool:
	return true


func strike(enemy: Enemy) -> void:
	var from := enemy.global_position + Vector3.UP * enemy.data.height * 0.62
	SpellFx.streak(
		enemy.get_parent(), from, enemy.senses.target_point(), enemy.data.color, 0.05, 0.6
	)
	super(enemy)


func hit(enemy: Enemy, share := 1.0) -> Hit:
	var blow := super(enemy, share)
	var to := enemy.global_position - enemy.target.global_position
	blow.push = to.normalized() * pull + Vector3.UP * 4.0
	return blow
