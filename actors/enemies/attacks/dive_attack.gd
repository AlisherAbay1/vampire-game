class_name DiveAttack
extends EnemyAttack
## Уходит под землю и выныривает прямо под жертвой. Как ползёт, видно по пыли, а где
## вынырнет, покажет круг.

@export var radius := 3.4
@export var push := 9.0
## Сколько секунд ползёт и сколько горит круг.
@export var crawl_time := 1.1
@export var warning := 0.8
## Во сколько раз под землёй быстрее, чем по ней.
@export var haste := 1.7


func aftermath() -> float:
	return crawl_time + warning


func needs_sight() -> bool:
	return false


func sound() -> StringName:
	return &"earth"


func strike(enemy: Enemy) -> void:
	enemy.states.transition(&"Buried", {"attack": self})


## Круг ложится под ноги жертве. Возвращает место, где враг вынырнет.
func warn(enemy: Enemy) -> Vector3:
	var place := enemy.target.global_position
	var at := Surface.below(enemy.get_world_3d(), place + Vector3.UP)
	var circle := Hazard.new()
	circle.radius = radius
	circle.delay = warning
	circle.color = enemy.data.color
	circle.look = Hazard.Look.SPIKES
	circle.hit = hit(enemy)
	circle.hit.push = Vector3.UP * push
	circle.against_monsters = enemy.allegiance.fights_monsters()
	circle.place(enemy.get_parent(), at)
	return at


func emerge(enemy: Enemy) -> void:
	enemy.model.attack(&"slam", 0.15)
	Fx.shockwave(enemy.get_parent(), enemy.global_position, enemy.data.color, radius * 1.4)
	EventBus.impact.emit(enemy.global_position, 0.5)
