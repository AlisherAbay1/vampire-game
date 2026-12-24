class_name HealthBar
extends ProgressBar
## Полоса здоровья с числами. Подключается к любому HealthComponent.

@onready var _label: Label = $Label


func bind(health: HealthComponent) -> void:
	health.changed.connect(_show)
	_show(health.current, health.maximum)


func _show(current: float, maximum: float) -> void:
	max_value = maximum
	value = current
	_label.text = "%d / %d" % [ceili(current), int(maximum)]
