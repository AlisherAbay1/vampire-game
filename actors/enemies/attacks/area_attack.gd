class_name AreaAttack
extends EnemyAttack
## Удары по земле вокруг жертвы. Круг предупреждает заранее, из него можно убежать.

@export var count := 1
@export var scatter := 0.0
@export var radius := 2.4
## Сколько секунд круг горит до удара.
@export var delay := 1.0
@export var delay_step := 0.1
@export var look := Hazard.Look.LIGHTNING
## Круг появляется уже в начале замаха.
@export var warn_early := true


func sound() -> StringName:
	return &"cast_magic"


func prepare(enemy: Enemy) -> void:
	if warn_early:
		_place(enemy)


func strike(enemy: Enemy) -> void:
	if not warn_early:
		_place(enemy)


func _place(enemy: Enemy) -> void:
	var ahead := enemy.senses.target_shift(delay)
	for i in count:
		var offset := Vector3.ZERO
		if i > 0:
			offset = Vector3(randf_range(-scatter, scatter), 0, randf_range(-scatter, scatter))
		var hazard := Hazard.new()
		hazard.radius = radius
		hazard.delay = delay + i * delay_step
		hazard.color = enemy.data.color
		hazard.look = look
		hazard.hit = hit(enemy)
		hazard.against_monsters = enemy.allegiance.fights_monsters()
		hazard.place(enemy.get_parent(), enemy.target.global_position + ahead + offset)
