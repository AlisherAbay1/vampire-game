class_name City
extends NavigationRegion3D
## Строит карту выбранного места: раскладывает кварталы и проводит между ними улицы.
## Одно и то же зерно всегда даёт одну и ту же карту.

## Клетка, занятая большой постройкой, что стоит левее или выше.
const TAKEN := "."

## Точки на улицах и площадях, где могут появляться враги.
var street_points: Array[Vector3] = []

var _kit: CityKit
var _location: LocationData
## Участки больших построек: улицы и машины их обходят.
var _estates: Array[Rect2] = []

@onready var navigation: CityNavigation = $Navigation


func _ready() -> void:
	var rng := RandomNumberGenerator.new()
	_location = Router.location
	rng.seed = _location.map_seed
	_kit = CityKit.new(self, rng)
	for z in _location.layout.size():
		for x in _location.layout.size():
			if _location.layout[z][x] != TAKEN:
				_build_cell(Vector2i(x, z))
	_kit.begin(half_size())
	(_location.border.new() as MapBorder).build(_kit, half_size())
	_build_streets()
	if _location.express:
		var express: Express = _location.express.new()
		express.lay(_kit, _location.express_street * CityBlock.PITCH - half_size(), half_size())
	_kit.finish()
	navigation.bake(self, half_size())


func half_size() -> float:
	return _location.layout.size() * CityBlock.PITCH * 0.5


## Середина перекрёстка: какая улица с запада и какая с севера, 1 первая.
func crossing(place: Vector2i) -> Vector3:
	return Vector3(place.x, 0, place.y) * CityBlock.PITCH - Vector3(1, 0, 1) * half_size()


## Точки улиц не ближе near и не дальше far от места.
func streets_around(place: Vector3, near: float, far: float) -> Array[Vector3]:
	return street_points.filter(
		func(point: Vector3) -> bool:
			var distance := point.distance_to(place)
			return distance >= near and distance <= far
	)


func nearest_street(place: Vector3) -> Vector3:
	var best := street_points[0]
	for point in street_points:
		if point.distance_squared_to(place) < best.distance_squared_to(place):
			best = point
	return best


## cell: клетка, где стоит буква. Большая постройка тянется от неё на восток и на юг.
func _build_cell(cell: Vector2i) -> void:
	var block: CityBlock = _location.blocks[_location.layout[cell.y][cell.x]].new()
	var area := block.area()
	var middle := Vector2(cell) + Vector2(block.span()) * 0.5
	var center := Vector3(middle.x, 0, middle.y) * CityBlock.PITCH - Vector3(1, 0, 1) * half_size()
	_kit.begin((maxf(area.x, area.y) - CityBlock.SIZE) * 0.5)
	var street := _kit.ground("street", _location.street_style, _location.street_color)
	block.foundation(_kit, center, street)
	block.ground(_kit, center)
	block.build(_kit, center)
	_build_lamps(center, block)
	_kit.finish()
	if block.span() != Vector2i.ONE:
		_estates.append(Rect2(Vector2(center.x, center.z) - area * 0.5, area))
		for point in block.open_points():
			street_points.append(center + point)


func _build_lamps(center: Vector3, block: CityBlock) -> void:
	var corner := block.area() * 0.5 - Vector2(0.5, 0.5)
	for side: float in [-1.0, 1.0]:
		block.lamp(_kit, center + Vector3(corner.x * side, 0, -corner.y * side))


func _build_streets() -> void:
	var count := _location.layout.size()
	for i in range(1, count):
		var line := i * CityBlock.PITCH - half_size()
		for j in count:
			var middle := (j + 0.5) * CityBlock.PITCH - half_size()
			for side: float in [-9.0, 0.0, 9.0]:
				_open_street(Vector3(line, 0.1, middle + side))
				_open_street(Vector3(middle + side, 0.1, line))
			if _location.has_traffic:
				_build_traffic(line, middle)


func _open_street(point: Vector3) -> void:
	if _is_street(point):
		street_points.append(point)


func _is_street(point: Vector3) -> bool:
	var place := Vector2(point.x, point.z)
	return not _estates.any(func(estate: Rect2) -> bool: return estate.has_point(place))


## Разметка и брошенные машины.
func _build_traffic(line: float, middle: float) -> void:
	var paint := _kit.flat("mark", Color(0.6, 0.58, 0.5))
	for dash in 6:
		var at := middle - 12.5 + dash * 5.0
		if _is_street(Vector3(line, 0, at)):
			_kit.box(Vector3(line, 0.02, at), Vector3(0.18, 0.02, 2.2), paint, false)
		if _is_street(Vector3(at, 0, line)):
			_kit.box(Vector3(at, 0.02, line), Vector3(2.2, 0.02, 0.18), paint, false)
	var parking := Vector3(line + 4.6, 0, middle + _kit.rng.randf_range(-7, 7))
	if _kit.rng.randf() < 0.55 and _is_street(parking):
		CityProps.car(_kit, parking)
