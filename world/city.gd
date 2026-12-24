class_name City
extends NavigationRegion3D
## Ночной город: раскладывает кварталы по карте LAYOUT и проводит между ними улицы.
## Один и тот же city_seed всегда даёт один и тот же город.

const STREET := 12.0
const PITCH := CityBlock.SIZE + STREET

## Карта города: одна буква на квартал, север сверху. Расшифровка в _block_types.
const LAYOUT: Array[String] = [
	"GGGKNNN",
	"GCGPNTN",
	"GGRPRNN",
	"PRR*RRP",
	"MPRRIII",
	"MMPSIFI",
	"MPSSIII",
]

@export var city_seed := 7

## Точки на улицах, где могут появляться враги.
var street_points: Array[Vector3] = []

var _kit: CityKit
var _block_types := {
	"*": PlazaBlock,
	"R": ResidentialBlock,
	"N": NeonBlock,
	"T": SkyscraperBlock,
	"G": GothicBlock,
	"C": CathedralBlock,
	"K": CastleBlock,
	"P": ParkBlock,
	"M": CemeteryBlock,
	"S": ShrineBlock,
	"I": IndustrialBlock,
	"F": FactoryBlock,
}

@onready var navigation: CityNavigation = $Navigation


func _ready() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = city_seed
	_kit = CityKit.new(self, rng)
	var half := LAYOUT.size() / 2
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
	return LAYOUT.size() * PITCH * 0.5


func _build_cell(x: int, z: int) -> void:
	var center := Vector3(x * PITCH, 0, z * PITCH)
	var asphalt := _kit.ground("asphalt", CityKit.Ground.ASPHALT, Color(0.1, 0.1, 0.12))
	_kit.box(center + Vector3.DOWN * 0.5, Vector3(PITCH, 1, PITCH), asphalt)
	var block := _block_for(x, z)
	block.ground(_kit, center)
	block.build(_kit, center)
	_build_lamps(center, block.lamp_color())


func _block_for(x: int, z: int) -> CityBlock:
	var half := LAYOUT.size() / 2
	return _block_types[LAYOUT[z + half][x + half]].new()


func _build_lamps(center: Vector3, color: Color) -> void:
	var offset := CityBlock.SIZE * 0.5 - 0.5
	for side: float in [-1.0, 1.0]:
		CityProps.lamp(_kit, center + Vector3(offset * side, 0, -offset * side), color)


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
				CityProps.car(_kit, Vector3(line + 4.6, 0, middle + _kit.rng.randf_range(-7, 7)))


## Стена домов по краю, за неё нельзя выйти.
func _build_border() -> void:
	var edge := half_size()
	for i in int(edge * 2.0 / 12.0):
		var along := -edge + 6.0 + i * 12.0
		for side: float in [-1.0, 1.0]:
			var height := _kit.rng.randf_range(14.0, 34.0)
			var across := side * (edge + 5.0)
			var at := Vector3(along, height * 0.5, across)
			_kit.box(at, Vector3(12, height, 10), _kit.random_facade(CityKit.Facade.FLATS))
			height = _kit.rng.randf_range(14.0, 34.0)
			at = Vector3(across, height * 0.5, along)
			_kit.box(at, Vector3(10, height, 12), _kit.random_facade(CityKit.Facade.FLATS))
