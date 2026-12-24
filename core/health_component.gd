class_name HealthComponent
extends Node
## Здоровье. Ничего не знает о владельце, только считает и сообщает.

signal changed(current: float, maximum: float)
signal depleted

@export var maximum := 100.0

var current := 0.0


func _ready() -> void:
	current = maximum


func setup(value: float) -> void:
	maximum = value
	restore(value)


func restore(value: float) -> void:
	current = clampf(value, 0.0, maximum)
	changed.emit(current, maximum)


func heal(amount: float) -> void:
	if current > 0.0:
		restore(current + amount)


func raise_maximum(amount: float) -> void:
	maximum += amount
	heal(amount)


func damage(amount: float) -> void:
	if current <= 0.0:
		return
	restore(current - amount)
	if current <= 0.0:
		depleted.emit()


func share() -> float:
	return current / maximum
