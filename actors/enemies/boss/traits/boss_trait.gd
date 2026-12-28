class_name BossTrait
extends Node
## Повадка босса. Каждый следующий босс приходит с новыми: опаснее становятся приёмы, а не цифры.
## Живёт на боссе, исчезает вместе с ним.

var boss: Boss


func title() -> String:
	return ""


## Сколько урона дойдёт до босса.
func soften(amount: float) -> float:
	return amount


## Началась новая стадия.
func on_stage() -> void:
	pass


## Сейчас ли время повадки: не во время превращения, передышки и гибели.
func is_awake() -> bool:
	return boss.is_vulnerable() and not boss.states.is_in(&"Winded") and not boss.target.is_dead()


func blow(damage: float) -> Hit:
	return Hit.new(damage * boss.strength(), Vector3.ZERO, boss.global_position).by(boss, self)
