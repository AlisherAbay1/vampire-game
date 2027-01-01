class_name LocationCard
extends Button
## Карточка места во всю картинку. Под курсором рекорд сменяется описанием.

const PICTURE := "res://assets/locations/%s.png"
const SIZE := Vector2(288, 118)
const SHADE := Color(0.02, 0.0, 0.03, 0.92)
const MINE := Color(1.0, 0.3, 0.36)

var _note: Label
var _banner: Label
var _record := ""
var _description := ""


static func create(location: LocationData, best_kills: int, conquests: int) -> LocationCard:
	var card := LocationCard.new()
	card._record = (
		"Рекорд: %s побед" % Amount.brief(best_kills)
		if best_kills > 0
		else "Ты здесь ещё не охотился"
	)
	card._description = location.description
	card._build(PICTURE % location.id, location.title, location.color)
	if conquests > 0:
		card._raise_banner(conquests)
	return card


## Карточка, которая отправляет куда повезёт.
static func create_random() -> LocationCard:
	var card := LocationCard.new()
	card._record = "Куда заведёт ночь"
	card._description = "Любое из мест, выбирает судьба. Ты узнаешь его, когда откроешь глаза."
	card._build(PICTURE % "random", "Случайная охота", Color(0.8, 0.2, 0.35))
	return card


func _build(picture_path: String, place: String, tint: Color) -> void:
	custom_minimum_size = SIZE
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	clip_contents = true
	var picture := TextureRect.new()
	picture.texture = load(picture_path)
	picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	_cover(picture, 3)
	_cover(_shade(), 3)
	var title := _label(place, 21)
	title.modulate = tint.lightened(0.45)
	_note = _label(_record, 14)
	var column := VBoxContainer.new()
	column.alignment = BoxContainer.ALIGNMENT_END
	column.add_theme_constant_override(&"separation", 0)
	column.add_child(title)
	column.add_child(_note)
	_cover(column, 10)
	for appear: Signal in [mouse_entered, focus_entered]:
		appear.connect(_tell.bind(true))
	for leave: Signal in [mouse_exited, focus_exited]:
		leave.connect(_tell.bind(false))


## Знамя в углу: эту землю вампир уже отбил.
func _raise_banner(conquests: int) -> void:
	_banner = _label("Покорено" if conquests == 1 else "Покорено: %d" % conquests, 15)
	_banner.autowrap_mode = TextServer.AUTOWRAP_OFF
	_banner.modulate = MINE
	_banner.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_banner.set_anchors_and_offsets_preset(PRESET_TOP_WIDE, PRESET_MODE_MINSIZE, 8)
	add_child(_banner)


## Описание занимает всю карточку, знамени рядом с ним нет места.
func _tell(in_detail: bool) -> void:
	if _banner:
		_banner.visible = not in_detail
	_note.text = _description if in_detail else _record


func _cover(part: Control, margin: int) -> void:
	part.set_anchors_and_offsets_preset(PRESET_FULL_RECT, PRESET_MODE_MINSIZE, margin)
	part.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(part)


## Затемнение снизу, чтобы подпись читалась на любой картинке.
static func _shade() -> TextureRect:
	var gradient := Gradient.new()
	gradient.offsets = PackedFloat32Array([0.0, 0.3, 1.0])
	gradient.colors = PackedColorArray([Color(SHADE, 0.0), Color(SHADE, 0.12), SHADE])
	var texture := GradientTexture2D.new()
	texture.gradient = gradient
	texture.fill_to = Vector2(0, 1)
	var shade := TextureRect.new()
	shade.texture = texture
	shade.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	return shade


static func _label(content: String, font_size: int) -> Label:
	var label := Label.new()
	label.text = content
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.mouse_filter = MOUSE_FILTER_IGNORE
	label.add_theme_font_size_override(&"font_size", font_size)
	label.add_theme_constant_override(&"outline_size", 5)
	label.add_theme_color_override(&"font_outline_color", Color(0, 0, 0, 0.8))
	return label
