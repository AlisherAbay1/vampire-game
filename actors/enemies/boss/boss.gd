class_name Boss
extends Enemy
## Босс. Вместо смерти переходит на следующую стадию.
## После последней его нельзя добить, только поглотить.

const CONTROL_SCALE := 0.3

@export var boss_data: BossData

var stage := 0


func _ready() -> void:
	data = boss_data.stages[0]
	super()
	status.control_scale = CONTROL_SCALE
	attack_cooldown = 1.5
	model.attack(&"roar", 1.0)


func stage_count() -> int:
	return boss_data.stages.size()


func next_stage() -> void:
	stage += 1
	status.clear()
	apply_data(boss_data.stages[stage])
	model.attack(&"roar", 0.9)
	EventBus.boss_stage_changed.emit(self)


func is_vulnerable() -> bool:
	return super() and not states.is_in(&"Transform") and not can_be_absorbed()


func _weak_share() -> float:
	return 0.0


func _on_exhausted() -> void:
	status.clear()
	states.transition(&"Transform" if stage < stage_count() - 1 else &"Weakened")
