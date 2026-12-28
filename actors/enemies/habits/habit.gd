class_name Habit
extends Node
## Повадка: то, чем враг опасен помимо ударов. Живёт на враге и исчезает вместе с ним.
## Повадки обычных тварей перечислены в EnemyData.habits, боссам их раздаёт TraitDeck.

var body: Enemy


func title() -> String:
	return ""


## Сколько урона дойдёт до врага. hit пустой, когда ранит горение, яд или кровотечение.
func soften(amount: float, _hit: Hit) -> float:
	return amount


## Врага убили или поглотили.
func on_defeat(_absorbed: bool) -> void:
	pass


## Сейчас ли время повадки: враг жив, на ногах и ему есть за кем охотиться.
func is_awake() -> bool:
	return (
		body.is_vulnerable()
		and not body.can_be_absorbed()
		and not body.status.is_immobilized()
		and not body.target.is_dead()
	)


func blow(damage: float) -> Hit:
	return Hit.new(damage * body.strength(), Vector3.ZERO, body.global_position).by(body, self)
