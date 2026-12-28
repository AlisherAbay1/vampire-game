class_name City
extends NavigationRegion3D
## Строит карту выбранного места: раскладывает кварталы и проводит между ними улицы.
## Одно и то же зерно всегда даёт одну и ту же карту.

const STREET := 12.0
const PITCH := CityBlock.SIZE + STREET

## Точки на улицах, где могут появляться враги.
var street_points: Array[Vector3] = []

var _kit: CityKit
var _location: LocationData

@onready var navigation: CityNavigation = $Navigation


func _ready() -> void:
	var rng := RandomNumberGenerator.new()
	_location = Router.location
	rng.seed = _location.map_seed
	_kit = CityKit.new(self, rng)
	var half := _location.layout.size() / 2
	for x in range(-half, half + 1):
		for z in range(-half, half + 1):
			_kit.begin()
			_build_cell(x, z)
			_kit.finish()
	_kit.begin()
	(_location.border.new() as MapBorder).build(_kit, half_size())
	_build_streets(half)
	_kit.finish()
	navigation.bake(self, half_size())


func half_size() -> float:
	return _location.layout.size() * PITCH * 0.5


func nearest_street(place: Vector3) -> Vector3:
	var best := street_points[0]
	for point in street_points:
		if point.distance_squared_to(place) < best.distance_squared_to(place):
			best = point
	return best


func _build_cell(x: int, z: int) -> void:
	var center := Vector3(x * PITCH, 0, z * PITCH)
	var street := _kit.ground("street", _location.street_style, _location.street_color)
	_kit.box(center + Vector3.DOWN * 0.5, Vector3(PITCH, 1, PITCH), street)
	var block := _block_for(x, z)
	block.ground(_kit, center)
	block.build(_kit, center)
	_build_lamps(center, block)


func _block_for(x: int, z: int) -> CityBlock:
	var half := _location.layout.size() / 2
	return _location.blocks[_location.layout[z + half][x + half]].new()


func _build_lamps(center: Vector3, block: CityBlock) -> void:
	var offset := CityBlock.SIZE * 0.5 - 0.5
	for side: float in [-1.0, 1.0]:
		block.lamp(_kit, center + Vector3(offset * side, 0, -offset * side))


func _build_streets(half: int) -> void:
	for i in range(-half + 1, half + 1):
		var line := (i - 0.5) * PITCH
		for j in range(-half, half + 1):
			var middle := j * PITCH
			for side: float in [-9.0, 0.0, 9.0]:
				street_points.append(Vector3(line, 0.1, middle + side))
				street_points.append(Vector3(middle + side, 0.1, line))
			if _location.has_traffic:
				_build_traffic(line, middle)


## Разметка и брошенные машины.
func _build_traffic(line: float, middle: float) -> void:
	var paint := _kit.flat("mark", Color(0.6, 0.58, 0.5))
	for dash in 6:
		var at := middle - 12.5 + dash * 5.0
		_kit.box(Vector3(line, 0.02, at), Vector3(0.18, 0.02, 2.2), paint, false)
		_kit.box(Vector3(at, 0.02, line), Vector3(2.2, 0.02, 0.18), paint, false)
	if _kit.rng.randf() < 0.55:
		CityProps.car(_kit, Vector3(line + 4.6, 0, middle + _kit.rng.randf_range(-7, 7)))
