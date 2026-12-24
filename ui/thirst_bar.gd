class_name ThirstBar
extends ProgressBar
## Шкала крови: цвет и подпись показывают, чем сейчас живёт вампир.

var _fill: StyleBoxFlat

@onready var _label: Label = $Label


func bind(thirst: BloodThirst) -> void:
	_fill = get_theme_stylebox(&"fill").duplicate()
	add_theme_stylebox_override(&"fill", _fill)
	max_value = BloodThirst.MAXIMUM
	thirst.changed.connect(set_value_no_signal)
	thirst.mood_changed.connect(_show_mood)
	set_value_no_signal(thirst.value)
	_show_mood(thirst.mood)


func _show_mood(mood: BloodThirst.Mood) -> void:
	_label.text = BloodThirst.TITLES[mood]
	_fill.bg_color = BloodThirst.COLORS[mood]
	pivot_offset = size * 0.5
	scale = Vector2.ONE * 1.12
	create_tween().tween_property(self, "scale", Vector2.ONE, 0.3)
