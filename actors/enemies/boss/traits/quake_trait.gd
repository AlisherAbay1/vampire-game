class_name QuakeTrait
extends BossTrait
## Землетряс: от каждого удара вблизи по земле бежит кольцо. Его перепрыгивают.

const DAMAGE := 16.0
const REACH := 13.0
const SPEED := 11.0
const WAIT := 0.35


func _ready() -> void:
	EventBus.enemy_struck.connect(_on_struck)


func title() -> String:
	return "Землетряс"


func _on_struck(enemy: Enemy, attack: EnemyAttack) -> void:
	if enemy != boss or not (attack is MeleeAttack or attack is LeapAttack) or not is_awake():
		return
	var wave := GroundWave.new()
	wave.reach = REACH
	wave.speed = SPEED
	wave.wait = WAIT
	wave.color = boss.data.color
	wave.hit = blow(DAMAGE)
	wave.place(boss.get_parent(), boss.global_position)
