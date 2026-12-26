extends Node
## Переходы между меню и забегом. Помнит выбранное место.

const MENU := "res://ui/menu/main_menu.tscn"
const RUN := "res://main.tscn"

var location: LocationData = load("res://world/locations/city.tres")

var _rehearsal: Rehearsal


## Вход из меню: перед первым забегом в этом месте идёт репетиция эффектов.
func enter(place: LocationData) -> void:
	if is_instance_valid(_rehearsal):
		return
	if Rehearsal.is_needed(place):
		_rehearsal = Rehearsal.create(place)
		get_tree().root.add_child(_rehearsal)
	else:
		start_run(place)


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
