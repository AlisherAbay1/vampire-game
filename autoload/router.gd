extends Node
## Переходы между меню и забегом. Помнит выбранное место и то, смотрит ли игрок в окно:
## уйти он мог, пока забег ещё грузился.

const RUN := "res://main.tscn"

var location: LocationData = load("res://world/locations/city.tres")
var is_watched := true


func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT:
		is_watched = false
	elif what == NOTIFICATION_APPLICATION_FOCUS_IN:
		is_watched = true


func start_run(place: LocationData) -> void:
	location = place
	_open(RUN)


func restart() -> void:
	_open(RUN)


func open_menu() -> void:
	_open(ProjectSettings.get_setting("application/run/main_scene"))


func _open(path: String) -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file(path)
