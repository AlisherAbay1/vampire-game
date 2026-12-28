class_name LocationCard
extends Button
## Карточка места: картинка, название, описание и рекорд.

const PICTURE := "res://assets/locations/%s.png"


static func create(location: LocationData, best_kills: int) -> LocationCard:
	var card := LocationCard.new()
	card.custom_minimum_size = Vector2(384, 238)
	card.clip_contents = true
	var picture := TextureRect.new()
	var path := PICTURE % location.id
	if ResourceLoader.exists(path):
		picture.texture = load(path)
	picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	picture.custom_minimum_size.y = 106
	var title := _label(location.title, 24)
	title.modulate = location.color.lightened(0.3)
	var record := (
		"Рекорд: %s побед" % Amount.brief(best_kills)
		if best_kills > 0
		else "Ты здесь ещё не охотился"
	)
	var column := VBoxContainer.new()
	column.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, 8)
	for part: Control in [picture, title, _label(location.description, 14), _label(record, 14)]:
		part.mouse_filter = Control.MOUSE_FILTER_IGNORE
		column.add_child(part)
	column.mouse_filter = Control.MOUSE_FILTER_IGNORE
	card.add_child(column)
	return card


static func _label(content: String, size: int) -> Label:
	var label := Label.new()
	label.text = content
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.add_theme_font_size_override(&"font_size", size)
	return label
