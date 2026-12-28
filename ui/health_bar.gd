class_name HealthBar
extends ProgressBar
## Полоса здоровья с числами. Подключается к любому HealthComponent.

const GAIN_TIME := 1.8

## Только что полученное здоровье, пока оно показано рядом с числами.
var _gain := 0.0
var _current := 0.0
var _shield := 0.0
var _tween: Tween

@onready var _label: Label = $Label


func bind(health: HealthComponent) -> void:
	health.changed.connect(_show)
	_show(health.current, health.maximum)


func _show(current: float, maximum: float) -> void:
	max_value = maximum
	value = current
	_current = current
	_refresh()


## Прибавка от поглощения: видно, насколько сытной была жертва.
func show_gain(amount: float) -> void:
	if amount < 1.0:
		return
	_gain = amount
	if _tween:
		_tween.kill()
	_tween = create_tween()
	_tween.tween_interval(GAIN_TIME)
	_tween.tween_callback(_forget_gain)
	_refresh()


## Кровавый панцирь поверх здоровья.
func show_shield(amount: float) -> void:
	_shield = amount
	_refresh()


func _forget_gain() -> void:
	_gain = 0.0
	_refresh()


func _refresh() -> void:
	_label.text = "%d / %d" % [ceili(_current), int(max_value)]
	if _shield >= 1.0:
		_label.text += "   щит %d" % roundi(_shield)
	if _gain > 0.0:
		_label.text += "   +%d" % roundi(_gain)
