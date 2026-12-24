class_name TenshuBlock
extends SnowBlock
## Белый замок даймё на каменном основании.

const STEPS := 10
const STEP := Vector3(4.0, 0.4, 0.5)


func build(kit: CityKit, center: Vector3) -> void:
	var stone := kit.flat("castle_base", Color(0.2, 0.21, 0.26), 0.95)
	kit.box(center + Vector3.UP * 2.0, Vector3(17, 4, 17), stone)
	kit.box(center + Vector3.UP * 4.6, Vector3(15.6, 1.2, 15.6), stone)
	_stairs(kit, center + Vector3(0, 0, 8.5), stone)
	var base := 5.2
	for i in 5:
		var wide := 13.0 - i * 2.1
		var tall := 4.2 - i * 0.2
		SnowProps.timber_walls(kit, center + Vector3.UP * base, Vector3(wide, tall, wide))
		base += tall
		SnowProps.tiered_roof(kit, center + Vector3.UP * base, wide, 2.4)
		base += 1.0
	var gold := kit.flat("gold", Color(0.75, 0.52, 0.18), 0.35, 0.8)
	for side: float in [-1.0, 1.0]:
		kit.beam(
			center + Vector3(1.0 * side, base + 0.6, 0),
			center + Vector3(2.2 * side, base + 2.4, 0),
			0.25,
			gold
		)
		SnowProps.stone_lantern(kit, center + Vector3(4.0 * side, 0, 10.5), Color(0.5, 0.75, 1.0))
	kit.light(center + Vector3(0, 9, 9), Color(0.55, 0.7, 1.0), 3.0, 18.0)


## Лестница к основанию. at: где она упирается в стену. По ступеням ведёт невидимый скат,
## иначе вампир застревал бы у каждой.
func _stairs(kit: CityKit, at: Vector3, stone: String) -> void:
	for i in STEPS:
		var top := STEP.y * (i + 1)
		var place := at + Vector3(0, top * 0.5, STEP.z * (STEPS - i - 0.5))
		kit.box(place, Vector3(STEP.x, top, STEP.z), stone, false)
	var slope := Vector2(STEP.z, STEP.y) * STEPS
	var angle := slope.angle()
	var middle := at + Vector3(0, slope.y, slope.x) * 0.5
	var up := Vector3(0, cos(angle), sin(angle))
	kit.wall(middle - up * 0.2, Vector3(STEP.x, 0.4, slope.length()), Vector3(angle, 0, 0))
