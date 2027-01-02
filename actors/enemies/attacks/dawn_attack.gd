class_name DawnAttack
extends EnemyAttack
## Рассвет: над улицей всходит солнце и, вспыхнув, сжигает всё, что видит. Спасает только тень:
## дом, своя стена или глыбы, которые поднимает сам удар. Следующий восход серии идёт
## с другой стороны, и тень приходится менять.

const SLAB := Vector3(2.8, 4.4, 2.0)
const NEAR := 5.0
const FAR := 10.0

## Сколько глыб вырастает вокруг жертвы. Ноль значит, что хватит прежних.
@export var slabs := 6
## Сколько секунд глыбы стоят.
@export var stand := 8.0
## С какой стороны всходит солнце, градусы по кругу. Если там дома, оно выйдет рядом.
@export var turn_degrees := 0.0


func needs_sight() -> bool:
	return false


func reaches_roofs() -> bool:
	return true


func sound() -> StringName:
	return &"fire"


func prepare(enemy: Enemy) -> void:
	var world := enemy.get_parent()
	var anchor := enemy.target.global_position
	var sun := Sunrise.new()
	sun.way = Sunrise.open_way(enemy.get_world_3d(), anchor, deg_to_rad(turn_degrees))
	_raise_slabs(enemy, anchor, sun.way)
	sun.color = enemy.data.color
	sun.warning = windup
	sun.victim = enemy.target
	sun.position = anchor
	world.add_child(sun)
	Sound.play(&"dawn", enemy.center())


func strike(enemy: Enemy) -> void:
	var world := enemy.get_parent()
	var sun := Sunrise.current(enemy.get_tree())
	if not sun:
		return
	sun.fade()
	var at := enemy.target.center() + sun.way * Sunrise.DISTANCE
	Fx.flash(world, at, enemy.data.color.lightened(0.5), 90.0, 0.8)
	Fx.shockwave(world, enemy.global_position, enemy.data.color, 20.0)
	EventBus.impact.emit(enemy.target.global_position, 0.8)
	for victim in Targeting.victims(enemy.get_tree(), enemy.allegiance.fights_monsters()):
		if Sunrise.sees(enemy.get_world_3d(), sun.way, victim):
			SpellFx.streak(world, at, victim.center(), enemy.data.color, 0.25, 0.5)
			Blast.play(world, victim.center(), Matter.Kind.FIRE, enemy.data.color, Color.WHITE, 2.0)
			victim.take_hit(hit(enemy))


func _raise_slabs(enemy: Enemy, anchor: Vector3, sunward: Vector3) -> void:
	var turn := atan2(sunward.x, sunward.z)
	for i in slabs:
		var out := Vector3.FORWARD.rotated(Vector3.UP, TAU * (i + randf_range(-0.25, 0.25)) / slabs)
		var place := Surface.below(
			enemy.get_world_3d(), anchor + Vector3.UP + out * randf_range(NEAR, FAR)
		)
		Structure.raise(enemy.get_parent(), place, turn, SLAB, Structure.Kind.STONE, stand)
