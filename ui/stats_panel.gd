class_name StatsPanel
extends VBoxContainer
## Базовые характеристики: уровень и путь до следующего.

var _stats: PlayerStats
var _bars: Dictionary[PlayerStats.Kind, ProgressBar] = {}
var _labels: Dictionary[PlayerStats.Kind, Label] = {}


func bind(stats: PlayerStats) -> void:
	_stats = stats
	for kind: PlayerStats.Kind in PlayerStats.Kind.values():
		var bar := ProgressBar.new()
		bar.custom_minimum_size = Vector2(190, 20)
		bar.show_percentage = false
		bar.max_value = 1.0
		bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var fill: StyleBoxFlat = get_theme_stylebox(&"fill", &"ProgressBar").duplicate()
		fill.bg_color = PlayerStats.COLORS[kind].darkened(0.45)
		bar.add_theme_stylebox_override(&"fill", fill)
		var label := Label.new()
		label.set_anchors_preset(Control.PRESET_FULL_RECT)
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		label.add_theme_font_size_override(&"font_size", 12)
		bar.add_child(label)
		add_child(bar)
		_bars[kind] = bar
		_labels[kind] = label
		_show_level(kind, stats.level(kind))
	stats.leveled.connect(_show_level)


func _process(_delta: float) -> void:
	for kind: PlayerStats.Kind in _bars:
		_bars[kind].value = _stats.progress(kind)


func _show_level(kind: PlayerStats.Kind, level: int) -> void:
	_labels[kind].text = "%s %d" % [PlayerStats.TITLES[kind], level]
