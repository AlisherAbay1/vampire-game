class_name PauseController
extends Node
## Захват мыши, пауза, гримуар и конец забега. Работает и на паузе (process_mode = Always).

@export var menu: PauseMenu
@export var grimoire: Grimoire
@export var player: Player
@export var session: GameSession
@export var conquest: Conquest


func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	grimoire.bind(player.abilities)
	menu.resumed.connect(_resume)
	menu.restarted.connect(_leave.bind(Router.restart))
	menu.left.connect(_leave.bind(Router.open_menu))
	player.died.connect(_on_died)
	conquest.won.connect(_on_won)
	if not Router.is_watched:
		_pause()


func _exit_tree() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


func _input(event: InputEvent) -> void:
	if player.is_dead():
		if event.is_action_pressed(&"restart"):
			_leave(Router.restart)
	elif grimoire.visible:
		if event.is_action_pressed(&"grimoire") or event.is_action_pressed(&"ui_cancel"):
			grimoire.close()
			_resume()
	elif event.is_action_pressed(&"grimoire") and not get_tree().paused:
		grimoire.open()
		_freeze()
	elif event.is_action_pressed(&"ui_cancel"):
		if get_tree().paused:
			_resume()
		else:
			_pause()


func _notification(what: int) -> void:
	if what != NOTIFICATION_APPLICATION_FOCUS_OUT or not is_node_ready():
		return
	if not (player.is_dead() or get_tree().paused):
		_pause()


func _pause() -> void:
	menu.show_pause()
	_freeze()


func _freeze() -> void:
	get_tree().paused = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	get_viewport().set_input_as_handled()


func _resume() -> void:
	menu.hide()
	get_tree().paused = false
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	get_viewport().set_input_as_handled()


func _on_died() -> void:
	session.finish()
	menu.show_defeat(session)
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


## Победа ставит мир на паузу, но забега не кончает: охотиться можно и дальше.
func _on_won() -> void:
	grimoire.close()
	menu.show_victory(session)
	_freeze()


## Кровь, собранная за забег, не пропадает, даже если выйти раньше.
func _leave(destination: Callable) -> void:
	session.finish()
	destination.call()
