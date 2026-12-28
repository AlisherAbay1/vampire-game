class_name FusionManner
extends Resource
## Во что превращается пара семейств: снаряд и область дают воронку, рывок и клинок дают разрез.
## Новая повадка слияния это файл в abilities/fusion/manners и творение в abilities/fusion/works.

const DIRECTORY := "res://abilities/fusion/manners/"

static var _by_pair: Dictionary[Vector2i, FusionManner] = {}
static var _all: Array[FusionManner] = []

@export var id: StringName
## Имя творения, к нему в названии силы добавляется природа.
@export var noun := ""
@export var description := ""
## Пары семейств через пробел: "SHOT FIELD".
## Не PackedStringArray: с умолчанием [] Godot 4.4 теряет такие значения при сборке .exe.
@export var pairs: Array[String] = []
@export var gesture := AbilityData.Gesture.PUSH
@export var delivery: WorkDelivery


static func all() -> Array[FusionManner]:
	if _all.is_empty():
		for file in ResourceLoader.list_directory(DIRECTORY):
			_all.append(load(DIRECTORY + file))
	return _all


## Порядок семейств не важен.
static func of(a: AbilityDelivery.Family, b: AbilityDelivery.Family) -> FusionManner:
	if _by_pair.is_empty():
		for manner in all():
			for pair in manner.pairs:
				_by_pair[_key(pair.split(" "))] = manner
	return _by_pair.get(Vector2i(mini(a, b), maxi(a, b)))


static func _key(names: PackedStringArray) -> Vector2i:
	var a: int = AbilityDelivery.Family[names[0]]
	var b: int = AbilityDelivery.Family[names[1]]
	return Vector2i(mini(a, b), maxi(a, b))
