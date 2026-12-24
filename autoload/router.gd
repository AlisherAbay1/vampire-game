extends Node
## Переходы между меню и забегом. Помнит выбранное место.

const MENU := "res://ui/menu/main_menu.tscn"
const RUN := "res://main.tscn"

var location: LocationData = load("res://world/locations/city.tres")


func start_run(place: LocationData) -> void:
	location = place
	_open(RUN)


func restart() -> void:
	_open(RUN)


func open_menu() -> void:
	_open(MENU)


func _open(path: String) -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file(path)
