class_name City
extends NavigationRegion3D
## Ночной город: раскладывает кварталы по сетке и проводит между ними улицы.
## Один и тот же city_seed всегда даёт один и тот же город.

const STREET := 12.0
const PITCH := CityBlock.SIZE + STREET

@export var city_seed := 7
@export_range(3, 9, 2) var blocks := 5

## Точки на улицах, где могут появляться враги.
var street_points: Array[Vector3] = []

var _kit: CityKit

@onready var navigation: CityNavigation = $Navigation


func _ready() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = city_seed
	_kit = CityKit.new(self, rng)
	var half := blocks / 2
	for x in range(-half, half + 1):
		for z in range(-half, half + 1):
			_kit.begin()
			_build_cell(x, z)
			_kit.finish()
	_kit.begin()
	_build_border()
	_build_streets(half)
	_kit.finish()
	navigation.bake(self, half_size())


func half_size() -> float:
	return blocks * PITCH * 0.5


func _build_cell(x: int, z: int) -> void:
	var center := Vector3(x * PITCH, 0, z * PITCH)
	var asphalt := _kit.flat("asphalt", Color(0.075, 0.075, 0.09), 0.55)
	_kit.box(center + Vector3.DOWN * 0.5, Vector3(PITCH, 1, PITCH), asphalt)
	var block := _block_for(x, z)
	block.ground(_kit, center)
	block.build(_kit, center)
	_build_lamps(center)


func _block_for(x: int, z: int) -> CityBlock:
	return PlazaBlock.new() if x == 0 and z == 0 else ResidentialBlock.new()


func _build_lamps(center: Vector3) -> void:
	var offset := CityBlock.SIZE * 0.5 - 0.5
	var pole := _kit.flat("pole", Color(0.05, 0.05, 0.06), 0.5)
	var lamp := _kit.glow("lamp", Color(1.0, 0.75, 0.45))
	for side: float in [-1.0, 1.0]:
		var at := center + Vector3(offset * side, 0, -offset * side)
		_kit.box(at + Vector3.UP * 2.4, Vector3(0.16, 4.8, 0.16), pole)
		_kit.box(at + Vector3.UP * 4.9, Vector3(0.6, 0.25, 0.6), lamp, false)
		_kit.light(at + Vector3.UP * 4.5, Color(1.0, 0.68, 0.36), 3.2, 15.0)


func _build_streets(half: int) -> void:
	var paint := _kit.flat("mark", Color(0.6, 0.58, 0.5))
	for i in range(-half + 1, half + 1):
		var line := (i - 0.5) * PITCH
		for j in range(-half, half + 1):
			var middle := j * PITCH
			for side: float in [-9.0, 0.0, 9.0]:
				street_points.append(Vector3(line, 0.1, middle + side))
				street_points.append(Vector3(middle + side, 0.1, line))
			for dash in 6:
				var at := middle - 12.5 + dash * 5.0
				_kit.box(Vector3(line, 0.02, at), Vector3(0.18, 0.02, 2.2), paint, false)
				_kit.box(Vector3(at, 0.02, line), Vector3(2.2, 0.02, 0.18), paint, false)
			if _kit.rng.randf() < 0.55:
				_build_car(Vector3(line + 4.6, 0, middle + _kit.rng.randf_range(-7, 7)))


func _build_car(at: Vector3) -> void:
	var colors: Array[Color] = [
		Color(0.35, 0.05, 0.06),
		Color(0.08, 0.12, 0.25),
		Color(0.3, 0.3, 0.32),
		Color(0.04, 0.04, 0.05)
	]
	var index := _kit.rng.randi() % colors.size()
	var paint := _kit.flat("car%d" % index, colors[index], 0.25, 0.4)
	_kit.box(at + Vector3.UP * 0.65, Vector3(1.8, 0.7, 4.2), paint)
	var glass := _kit.flat("glass", Color(0.02, 0.03, 0.05), 0.1)
	_kit.box(at + Vector3(0, 1.25, 0.2), Vector3(1.6, 0.55, 2.2), glass)
	var tire := _kit.flat("tire", Color(0.02, 0.02, 0.02), 0.9)
	for x: float in [-0.9, 0.9]:
		for z: float in [-1.3, 1.3]:
			_kit.box(at + Vector3(x, 0.33, z), Vector3(0.25, 0.66, 0.66), tire, false)


## Стена домов по краю, за неё нельзя выйти.
func _build_border() -> void:
	var edge := half_size()
	for i in int(edge * 2.0 / 12.0):
		var along := -edge + 6.0 + i * 12.0
		for side: float in [-1.0, 1.0]:
			var height := _kit.rng.randf_range(14.0, 34.0)
			var across := side * (edge + 5.0)
			var at := Vector3(along, height * 0.5, across)
			_kit.box(at, Vector3(12, height, 10), _kit.random_facade())
			height = _kit.rng.randf_range(14.0, 34.0)
			at = Vector3(across, height * 0.5, along)
			_kit.box(at, Vector3(10, height, 12), _kit.random_facade())
