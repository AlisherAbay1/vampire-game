class_name PauseController
extends Node
## Захват мыши, пауза, гримуар и перезапуск. Работает и на паузе (process_mode = Always).

@export var hud: Hud
@export var grimoire: Grimoire
@export var player: Player


func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	grimoire.bind(player.abilities)


func _exit_tree() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


func _input(event: InputEvent) -> void:
	if player.is_dead():
		if event.is_action_pressed(&"restart"):
			get_tree().reload_current_scene()
	elif grimoire.visible:
		if event.is_action_pressed(&"grimoire") or event.is_action_pressed(&"ui_cancel"):
			grimoire.close()
			_resume()
	elif event.is_action_pressed(&"grimoire"):
		hud.show_pause(false)
		grimoire.open()
		_freeze()
	elif event.is_action_pressed(&"ui_cancel"):
		if get_tree().paused:
			_resume()
		else:
			_pause()
	elif get_tree().paused and event is InputEventMouseButton and event.pressed:
		_resume()


func _notification(what: int) -> void:
	if what != NOTIFICATION_APPLICATION_FOCUS_OUT or not is_node_ready():
		return
	if not player.is_dead() and not grimoire.visible:
		_pause()


func _pause() -> void:
	hud.show_pause(true)
	_freeze()


func _freeze() -> void:
	get_tree().paused = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	get_viewport().set_input_as_handled()


func _resume() -> void:
	hud.show_pause(false)
	get_tree().paused = false
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	get_viewport().set_input_as_handled()
