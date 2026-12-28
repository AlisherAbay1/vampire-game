class_name RingsAttack
extends EnemyAttack
## Круги на воде: земля вокруг врага вспыхивает полосами, сперва через одну, затем остальные.
## Надо встать в тихую полосу и вовремя перейти в соседнюю.

@export var bands := 6
@export var band_width := 3.0
@export var waves := 3
@export var delay := 1.0
## Пауза между вспышками соседних полос.
@export var gap := 1.0


func needs_sight() -> bool:
	return false


func aftermath() -> float:
	return delay + gap * (waves - 1)


func sound() -> StringName:
	return &"cast_magic"


func strike(enemy: Enemy) -> void:
	var center := enemy.global_position
	for wave in waves:
		for band in bands:
			if (band + wave) % 2 == 0:
				_place(enemy, center, band, delay + gap * wave)


func _place(enemy: Enemy, center: Vector3, band: int, wait: float) -> void:
	var ring := RingHazard.new()
	ring.inner = maxf(band * band_width, 0.05)
	ring.outer = (band + 1) * band_width
	ring.delay = wait
	ring.color = enemy.data.color
	ring.hit = hit(enemy)
	ring.against_monsters = enemy.allegiance.fights_monsters()
	ring.place(enemy.get_parent(), center)
