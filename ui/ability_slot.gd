class_name AbilitySlot
extends PanelContainer
## Одна ячейка способности: название, уровень и перезарядка.

var index := 0
var ability: AbilityInstance

@onready var _label: Label = $Label
@onready var _shade: ColorRect = $Shade/Fill


func display(new_ability: AbilityInstance, chosen: bool) -> void:
	ability = new_ability
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.06, 0.05, 0.08, 0.92)
	style.set_border_width_all(3)
	style.set_corner_radius_all(6)
	if ability == null:
		style.border_color = Color(0.3, 0.3, 0.35, 0.5)
		_label.modulate = Color(1, 1, 1, 0.4)
		_label.text = "%d\nпусто" % (index + 1)
	else:
		var color := ability.data.color
		style.border_color = color if chosen else color.darkened(0.6)
		_label.modulate = Color.WHITE if chosen else Color(0.8, 0.8, 0.8)
	add_theme_stylebox_override(&"panel", style)


func _process(_delta: float) -> void:
	if ability == null:
		_shade.anchor_bottom = 0.0
		return
	_shade.anchor_bottom = ability.cooldown_left / ability.data.cooldown
	var status := "ур. %d из %d" % [ability.level, ability.data.level_cap()]
	if ability.is_mature():
		status = "ур. %d, предел" % ability.level
	if ability.is_active():
		status = "действует %.1f с" % ability.active_left
	_label.text = "%d. %s\n%s" % [index + 1, ability.data.title, status]
