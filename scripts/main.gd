extends Node3D
## Корень игры: захват мыши, пауза и перезапуск.

@onready var hud: Hud = $Hud
@onready var player: Player = $Player


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for child in get_children():
		child.process_mode = Node.PROCESS_MODE_PAUSABLE
	child_entered_tree.connect(func(node: Node) -> void: node.process_mode = Node.PROCESS_MODE_PAUSABLE)
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _exit_tree() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


func _input(event: InputEvent) -> void:
	if event.is_action_pressed("restart") and player.is_dead:
		get_tree().reload_current_scene()
	elif event.is_action_pressed("ui_cancel") and not player.is_dead:
		_set_paused(not get_tree().paused)
	elif get_tree().paused and event is InputEventMouseButton and event.pressed:
		_set_paused(false)
		get_viewport().set_input_as_handled()


func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT and is_node_ready() and not player.is_dead:
		_set_paused(true)


func _set_paused(paused: bool) -> void:
	get_tree().paused = paused
	hud.show_pause(paused)
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE if paused else Input.MOUSE_MODE_CAPTURED
