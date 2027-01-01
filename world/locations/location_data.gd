class_name LocationData
extends Resource
## Место, где идёт забег: карта, вид, погода, жители и боссы.
## Новое место это новый файл .tres и, если нужно, новые кварталы.

@export var id: StringName
@export var title := ""
@export_multiline var description := ""
@export var color := Color(1.0, 0.2, 0.3)
@export var music: StringName = &"city"

@export_group("Карта")
@export var map_seed := 7
## Одна буква на квартал, север сверху. Размер нечётный, игра начинается в середине.
## Точка значит, что клетку занимает большая постройка: её буква левее или выше.
@export var layout: Array[String] = []
## Буква -> скрипт-наследник CityBlock.
@export var blocks: Dictionary[String, Script] = {}
@export var border: Script
@export var street_style := CityKit.Ground.ASPHALT
@export var street_color := Color(0.1, 0.1, 0.12)
@export var has_traffic := true
## Наследник Express, который носится по улице, или пусто.
@export var express: Script
## По какой улице с запада он ездит: 1 первая.
@export var express_street := 5

@export_group("Атмосфера")
@export var environment: Environment
@export var light_color := Color(0.78, 0.66, 0.95)
@export var light_energy := 0.75
@export var weather := Weather.Kind.ASH

@export_group("Жители")
@export var roster: Array[EnemyData] = []
@export var bosses: Array[BossData] = []

@export_group("Захват")
## Районы, чьи печати надо сломать. Порядок выбирает игрок.
@export var districts: Array[DistrictData] = []
## Кто держит это место. Выходит, когда сломаны все печати.
@export var overlord: BossData


## Список всех мест в порядке показа.
static func all() -> Array[LocationData]:
	var list: Array[LocationData] = []
	for id: String in ["city", "snow", "hell", "desert", "farm", "port", "grove"]:
		list.append(load("res://world/locations/%s.tres" % id))
	return list
