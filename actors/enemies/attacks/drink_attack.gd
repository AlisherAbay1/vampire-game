class_name DrinkAttack
extends EnemyAttack
## Призывает кружку пива и пьёт: лечится всё время, пока не допил. Сильный натиск
## выбивает кружку из рук, и остаток лечения пропадает.

## Какую долю здоровья стадии вернёт полная кружка.
@export var share := 0.18
## Пьёт, только если здоровья осталось меньше.
@export var thirst := 0.8
## Потеряв такую долю здоровья за время питья, роняет кружку.
@export var spill_share := 0.1
@export var mugs := 1
@export var frenzy_time := 7.0
@export var frenzy_power := 1.3
## Пена, которая расплёскивается после последнего глотка.
@export var foam_radius := 6.0


func is_wanted(enemy: Enemy) -> bool:
	return enemy.health.share() < thirst


func is_harmful() -> bool:
	return false


func suits_thralls() -> bool:
	return false


func needs_sight() -> bool:
	return false


func sound() -> StringName:
	return &"boss_roar"


func prepare(enemy: Enemy) -> void:
	var feast := BeerFeast.new()
	feast.attack = self
	feast.drinker = enemy
	enemy.add_child(feast)


## Последний глоток: рёв, волна пены и хмельная ярость.
func strike(enemy: Enemy) -> void:
	var feast: BeerFeast = enemy.get_node_or_null(BeerFeast.NAME)
	if feast == null or feast.is_spilled():
		return
	feast.finish()
	if enemy is Boss:
		enemy.enter_frenzy(frenzy_time, frenzy_power)
	BeerFx.foam(enemy.get_parent(), enemy.global_position, foam_radius)
	if enemy.senses.target_distance() <= foam_radius:
		var blow := hit(enemy)
		blow.push = enemy.senses.to_target().normalized() * 12.0 + Vector3.UP * 5.0
		enemy.target.take_hit(blow)
