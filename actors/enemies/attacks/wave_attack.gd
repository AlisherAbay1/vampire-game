class_name WaveAttack
extends EnemyAttack
## Кольцо расходится по земле от врага. Его можно перепрыгнуть.

@export var reach := 16.0
@export var speed := 13.0
@export var waves := 1
@export var wave_gap := 0.55


func sound() -> StringName:
	return &"earth"


func strike(enemy: Enemy) -> void:
	for i in waves:
		var wave := GroundWave.new()
		wave.reach = reach
		wave.speed = speed
		wave.wait = i * wave_gap
		wave.color = enemy.data.color
		wave.hit = hit(enemy)
		wave.against_monsters = enemy.allegiance.fights_monsters()
		wave.place(enemy.get_parent(), enemy.global_position)
