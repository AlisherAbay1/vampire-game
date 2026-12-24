class_name StateMachine
extends Node
## Конечный автомат. Состояния это дочерние узлы, имя узла служит именем состояния.

signal state_changed(state_name: StringName)

@export var initial: State

var current: State


func _ready() -> void:
	for child in get_children():
		if child is State:
			child.machine = self


## Запускает автомат. Вызывает владелец, когда сам готов.
func start() -> void:
	_enter(initial, {})


func physics_update(delta: float) -> void:
	if current:
		current.physics_update(delta)


func transition(state_name: StringName, params := {}) -> void:
	var next: State = get_node(NodePath(state_name))
	if current:
		current.exit()
	_enter(next, params)


func is_in(state_name: StringName) -> bool:
	return current != null and current.name == state_name


func _enter(state: State, params: Dictionary) -> void:
	current = state
	current.enter(params)
	state_changed.emit(state.name)
