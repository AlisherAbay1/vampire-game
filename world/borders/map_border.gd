class_name MapBorder
extends RefCounted
## Край карты, за который нельзя выйти. Наследники решают, как он выглядит.

const STEP := 12.0
## Невидимая стена выше любого дома, чтобы и летучая мышь не улетела.
const WALL_HEIGHT := 90.0


func build(kit: CityKit, edge: float) -> void:
	for i in int(edge * 2.0 / STEP):
		var along := -edge + STEP * (i + 0.5)
		for side: float in [-1.0, 1.0]:
			_segment(kit, Vector3(along, 0, side * edge), Vector3(0, 0, side))
			_segment(kit, Vector3(side * edge, 0, along), Vector3(side, 0, 0))
	for side: float in [-1.0, 1.0]:
		var middle := Vector3.UP * WALL_HEIGHT * 0.5
		var length := edge * 2.0 + 4.0
		kit.wall(middle + Vector3(0, 0, side * (edge + 1.0)), Vector3(length, WALL_HEIGHT, 2.0))
		kit.wall(middle + Vector3(side * (edge + 1.0), 0, 0), Vector3(2.0, WALL_HEIGHT, length))
	kit.wall(Vector3.UP * WALL_HEIGHT, Vector3(edge * 2.0, 1.0, edge * 2.0))


## at: точка на краю карты, out: направление наружу.
func _segment(_kit: CityKit, _at: Vector3, _out: Vector3) -> void:
	pass
