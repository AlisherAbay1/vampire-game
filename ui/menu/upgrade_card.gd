class_name UpgradeCard
extends Button
## Товар в лавке: улучшение, его уровень и цена следующего.

var _upgrade: UpgradeData


static func create(upgrade: UpgradeData) -> UpgradeCard:
	var card := UpgradeCard.new()
	card._upgrade = upgrade
	card.custom_minimum_size = Vector2(282, 74)
	card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	card.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	card.alignment = HORIZONTAL_ALIGNMENT_LEFT
	card.add_theme_font_size_override(&"font_size", 14)
	return card


func refresh() -> void:
	var level := Profile.level_of(_upgrade)
	var price := "куплено всё"
	if level < _upgrade.max_level:
		price = "%s крови" % Amount.brief(_upgrade.cost(level))
	text = (
		"%s  %d/%d   (%s)\n%s"
		% [_upgrade.title, level, _upgrade.max_level, price, _upgrade.description]
	)
	disabled = not Profile.can_buy(_upgrade)
