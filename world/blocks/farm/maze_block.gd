class_name MazeBlock
extends FarmBlock
## Кукурузный лабиринт на четыре квартала. В середине вышка и источник крови.

const CELLS := 11
const CELL := 5.2
## Доля лишних проходов: без них толпа упиралась бы в тупики.
const LOOPS := 0.3
const WAYS: Array[Vector2i] = [Vector2i.RIGHT, Vector2i.LEFT, Vector2i.DOWN, Vector2i.UP]


func span() -> Vector2i:
	return Vector2i(2, 2)


func open_points() -> Array[Vector3]:
	var points: Array[Vector3] = []
	for x in range(1, CELLS, 3):
		for z in range(1, CELLS, 3):
			points.append(_middle(Vector2i(x, z)) + Vector3.UP * 0.1)
	return points


func build(kit: CityKit, center: Vector3) -> void:
	var open := _carve(kit.rng)
	for x in CELLS:
		for z in CELLS:
			var cell := Vector2i(x, z)
			for way: Vector2i in [Vector2i.RIGHT, Vector2i.DOWN]:
				var next := cell + way
				var is_edge := next.x >= CELLS or next.y >= CELLS
				if (is_edge and not _is_gate(cell)) or (not is_edge and [cell, next] not in open):
					_hedge(kit, center, cell, way)
			for way: Vector2i in [Vector2i.LEFT, Vector2i.UP]:
				var next := cell + way
				if (next.x < 0 or next.y < 0) and not _is_gate(cell):
					_hedge(kit, center, cell, way)
	_tower(kit, center)
	for side: float in [-1.0, 1.0]:
		var gate := center + Vector3(3.6 * side, 0, CELLS * CELL * 0.5 + 0.6)
		FarmProps.pumpkin(kit, gate, 1.7)
		FarmProps.scarecrow(kit, gate + Vector3(2.4 * side, 0, 0.4), 0.0, 1.3)


## Прокладывает ходы так, чтобы из любой клетки можно было дойти до любой.
func _carve(rng: RandomNumberGenerator) -> Array:
	var open := []
	var seen: Dictionary[Vector2i, bool] = {Vector2i.ZERO: true}
	var path: Array[Vector2i] = [Vector2i.ZERO]
	while not path.is_empty():
		var cell := path[-1]
		var ways := WAYS.filter(
			func(way: Vector2i) -> bool: return _is_inside(cell + way) and not seen.has(cell + way)
		)
		if ways.is_empty():
			path.pop_back()
			continue
		var next: Vector2i = cell + ways[rng.randi() % ways.size()]
		seen[next] = true
		path.append(next)
		_open(open, cell, next)
	var heart := Vector2i.ONE * (CELLS / 2)
	for x in CELLS:
		for z in CELLS:
			for way: Vector2i in [Vector2i.RIGHT, Vector2i.DOWN]:
				var cell := Vector2i(x, z)
				var is_heart := maxi(absi(x - heart.x), absi(z - heart.y)) <= 1
				if _is_inside(cell + way) and (rng.randf() < LOOPS or is_heart):
					_open(open, cell, cell + way)
	return open


func _open(open: Array, cell: Vector2i, next: Vector2i) -> void:
	open.append([cell, next])
	open.append([next, cell])


func _is_inside(cell: Vector2i) -> bool:
	return cell.x >= 0 and cell.y >= 0 and cell.x < CELLS and cell.y < CELLS


## Ворота посередине каждой стороны.
func _is_gate(cell: Vector2i) -> bool:
	return cell.x == CELLS / 2 or cell.y == CELLS / 2


func _middle(cell: Vector2i) -> Vector3:
	return Vector3(cell.x - (CELLS - 1) * 0.5, 0, cell.y - (CELLS - 1) * 0.5) * CELL


## Живая стена на границе клетки со стороны way.
func _hedge(kit: CityKit, center: Vector3, cell: Vector2i, way: Vector2i) -> void:
	var edge := center + _middle(cell) + Vector3(way.x, 0, way.y) * CELL * 0.5
	var along := Vector3(way.y, 0, way.x) * CELL * 0.5
	FarmProps.corn_row(kit, edge - along, edge + along, true, 0.5)


func _tower(kit: CityKit, at: Vector3) -> void:
	var wood := FarmProps.wood(kit)
	for x: float in [-2.2, 2.2]:
		for z: float in [-2.2, 2.2]:
			kit.box(at + Vector3(x, 4.5, z), Vector3(0.4, 9.0, 0.4), wood)
	kit.box(at + Vector3.UP * 9.0, Vector3(6.2, 0.4, 6.2), wood)
	kit.pyramid(at + Vector3.UP * 13.4, 4.8, 2.6, kit.flat("shingle", Color(0.13, 0.1, 0.1), 0.95))
	for x: float in [-2.8, 2.8]:
		for z: float in [-2.8, 2.8]:
			kit.box(at + Vector3(x, 10.7, z), Vector3(0.2, 3.0, 0.2), wood, false)
	for side: float in [-1.0, 1.0]:
		kit.beam(at + Vector3(-2.2, 0.4, 2.2 * side), at + Vector3(2.2, 8.4, 2.2 * side), 0.1, wood)
		kit.beam(at + Vector3(2.2, 0.4, 2.2 * side), at + Vector3(-2.2, 8.4, 2.2 * side), 0.1, wood)
	FarmProps.scarecrow(kit, at + Vector3(0, 9.1, 0), 0.0, 1.2)
	kit.cylinder(at + Vector3.UP * 0.15, 2.0, 0.3, kit.flat("stone", Color(0.3, 0.28, 0.33)), false)
	kit.attach(BloodSpring.create(at + Vector3.UP * 0.32, 1.8))
