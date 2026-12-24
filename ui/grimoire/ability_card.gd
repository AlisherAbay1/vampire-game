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
	var kind: String = (
		"слияние %d ранга" % maxi(data.rank, 1) if data.is_fusion else SCHOOLS[data.school]
	)
	text = "%s%s\n%s, ур. %d" % ["★ " if legendary else "", data.title, kind, ability.level]
	for state: StringName in [&"normal", &"hover", &"pressed", &"focus"]:
		add_theme_stylebox_override(state, _style(data.color, chosen, state == &"hover"))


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
