class_name SettingsPanel
extends BoxContainer
## Ползунки громкости, чувствительности мыши и чёткости картинки. Значения хранит Profile.
## Столбцом подпись стоит рядом с ползунком, а строкой над ним: так в неё входят все четыре.

const ROWS := {
	"music": ["Музыка", 0.0, 1.0],
	"effects": ["Звуки", 0.0, 1.0],
	"sensitivity": ["Чувствительность мыши", 0.2, 3.0],
	"sharpness": ["Чёткость (меньше: быстрее)", 0.5, 1.0],
}


func _ready() -> void:
	for key: String in ROWS:
		var row := BoxContainer.new()
		row.vertical = not vertical
		row.add_theme_constant_override(&"separation", 4 if vertical else 0)
		var label := Label.new()
		label.text = ROWS[key][0]
		label.custom_minimum_size.x = 230 if vertical else 0
		var slider := HSlider.new()
		slider.min_value = ROWS[key][1]
		slider.max_value = ROWS[key][2]
		slider.step = 0.05
		slider.value = Profile.settings[key]
		slider.custom_minimum_size = Vector2(230 if vertical else 200, 26 if vertical else 20)
		slider.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		slider.value_changed.connect(_on_changed.bind(key))
		row.add_child(label)
		row.add_child(slider)
		add_child(row)


func _on_changed(value: float, key: String) -> void:
	Profile.set_setting(key, value)
