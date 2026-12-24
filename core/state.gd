class_name State
extends Node
## Одно состояние конечного автомата. Наследники переопределяют нужные методы.

var machine: StateMachine


## params: данные от того, кто запросил переход.
func enter(_params: Dictionary) -> void:
	pass


func exit() -> void:
	pass


func physics_update(_delta: float) -> void:
	pass
