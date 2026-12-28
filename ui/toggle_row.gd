class_name ToggleRow
extends HBoxContainer
## Ряд кнопок, из которых выбрана одна.

signal toggled(index: int)

const FONT_SIZE := 15
const UNCHOSEN := Color(1, 1, 1, 0.5)


func add_toggle(title: String, hint := "") -> void:
	var button := Button.new()
	button.text = title
	button.tooltip_text = hint
	button.add_theme_font_size_override(&"font_size", FONT_SIZE)
	button.pressed.connect(toggled.emit.bind(get_child_count()))
	add_child(button)


func retitle(index: int, title: String) -> void:
	(get_child(index) as Button).text = title


func highlight(chosen: int) -> void:
	for i in get_child_count():
		(get_child(i) as Button).modulate = Color.WHITE if i == chosen else UNCHOSEN
