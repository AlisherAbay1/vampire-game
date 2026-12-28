class_name AbilitySlot
extends PanelContainer
## Одна ячейка способности: название, уровень и перезарядка.

var index := 0
var ability: AbilityInstance

var _frame := StyleBoxFlat.new()
var _was_active := false

@onready var _lines: VBoxContainer = $Lines
@onready var _title: Label = %Title
@onready var _state: Label = %State
@onready var _shade: ColorRect = $Shade/Fill


func _ready() -> void:
	_frame.bg_color = Color(0.06, 0.05, 0.08, 0.92)
	_frame.set_border_width_all(3)
	_frame.set_corner_radius_all(6)
	add_theme_stylebox_override(&"panel", _frame)


func display(new_ability: AbilityInstance, chosen: bool) -> void:
	ability = new_ability
	set_process(ability != null)
	_shade.anchor_bottom = 0.0
	if ability == null:
		_frame.border_color = Color(0.3, 0.3, 0.35, 0.5)
		_lines.modulate = Color(1, 1, 1, 0.4)
		_title.text = str(index + 1)
		_state.text = "пусто"
	else:
		var color := ability.data.color
		_frame.border_color = color if chosen else color.darkened(0.6)
		_lines.modulate = Color.WHITE if chosen else Color(0.8, 0.8, 0.8)
		_describe()


func _process(_delta: float) -> void:
	_shade.anchor_bottom = ability.cooldown_left / maxf(ability.data.cooldown, 0.01)
	# Пока сила действует, на ячейке идёт отсчёт, остальное меняется редко.
	if ability.is_active() or _was_active:
		_was_active = ability.is_active()
		_describe()


func _describe() -> void:
	_title.text = "%d. %s" % [index + 1, ability.data.title]
	_state.text = "ур. %d из %d" % [ability.level, ability.data.level_cap()]
	if ability.is_mature():
		_state.text = "ур. %d, предел" % ability.level
	if ability.is_active():
		_state.text = "действует %.1f с" % ability.active_left
