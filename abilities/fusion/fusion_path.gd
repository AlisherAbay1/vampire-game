class_name FusionPath
extends Resource
## Путь слияния: во что вложить силу двух способностей. Одна и та же пара
## на разных путях даёт разные способности.

const DIRECTORY := "res://abilities/fusion/paths/"

static var _all: Array[FusionPath] = []

@export var id: StringName
@export var title := ""
@export var description := ""
@export var order := 0
@export var damage := 1.5
## Радиус, дальность и количество.
@export var size := 1.35
@export var cooldown := 0.7
@export var life_steal := 0.0


static func all() -> Array[FusionPath]:
	if _all.is_empty():
		for file in ResourceLoader.list_directory(DIRECTORY):
			_all.append(load(DIRECTORY + file))
		_all.sort_custom(func(a: FusionPath, b: FusionPath) -> bool: return a.order < b.order)
	return _all


## Путь, который ничего не меняет в готовых легендах.
static func default() -> FusionPath:
	return all()[0]
