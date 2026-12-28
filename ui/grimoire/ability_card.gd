class_name AbilityCard
extends Button
## Карточка способности в гримуаре.

const SCHOOLS := {
	AbilityData.School.MAGIC: "магия",
	AbilityData.School.BLADE: "меч",
	AbilityData.School.BODY: "тело",
}

var ability: AbilityInstance


func display(new_ability: AbilityInstance, chosen: bool, legendary: bool) -> void:
	ability = new_ability
	var data := ability.data
	var kind: String = SCHOOLS[data.school]
	if data.is_fusion:
		kind = "слияние %d ранга" % maxi(data.rank, 1)
	elif data.is_trophy:
		kind = "сила босса"
	var growth := "готова к слиянию" if ability.is_mature() else _level_text()
	text = "%s%s\n%s, %s" % ["★ " if legendary else "", data.title, kind, growth]
	_add_growth_bar()
	for state: StringName in [&"normal", &"hover", &"pressed", &"focus"]:
		add_theme_stylebox_override(state, _style(data.color, chosen, state == &"hover"))


func _level_text() -> String:
	return "ур. %d из %d" % [ability.level, ability.data.level_cap()]


## Полоска внизу: сколько осталось до предела.
func _add_growth_bar() -> void:
	var data := ability.data
	var bar := ColorRect.new()
	bar.color = data.color if ability.is_mature() else data.color.darkened(0.3)
	bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bar.anchor_top = 1.0
	bar.anchor_bottom = 1.0
	bar.anchor_right = float(ability.level) / data.level_cap()
	bar.offset_top = -4.0
	add_child(bar)


func _style(color: Color, chosen: bool, hovered: bool) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = color.darkened(0.6 if chosen else 0.82)
	if hovered:
		style.bg_color = style.bg_color.lightened(0.08)
	style.border_color = color if chosen else color.darkened(0.35)
	style.set_border_width_all(3 if chosen else 1)
	style.set_corner_radius_all(6)
	style.set_content_margin_all(8)
	return style
