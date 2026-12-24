class_name Grimoire
extends Control
## Книга способностей: описание, раскладка по ячейкам и слияние.

## Какие карточки показаны.
enum Filter { ALL, PLAIN, FUSED, READY }

const FILTER_TITLES := {
	Filter.ALL: "Все",
	Filter.PLAIN: "Обычные",
	Filter.FUSED: "Слитые",
	Filter.READY: "Готовы к слиянию",
}
const ALTAR_HINT := """Положи две способности, доросшие до предела: у обычных это %d уровень.
Они растут, когда ты ими бьёшь, поглощаешь врагов и находишь их снова."""
const LEGEND_HINT := "Звёздочкой отмечены те, с которыми выйдет легендарная сила."

const CARD_SIZE := Vector2(196, 70)
const COLUMNS := 3
const UNCHOSEN := Color(1, 1, 1, 0.5)

var _inventory: AbilityInventory
var _chosen: StringName
## Что лежит на алтаре слияния, не больше двух.
var _altar: Array[StringName] = []
var _filter := Filter.ALL
var _path := FusionPath.default()

@onready var _cards: VBoxContainer = %Cards
@onready var _filters: HBoxContainer = %Filters
@onready var _paths: HBoxContainer = %Paths
@onready var _empty: Label = %Empty
@onready var _title: Label = %Title
@onready var _description: Label = %Description
@onready var _slots: HBoxContainer = %Slots
@onready var _offer: Button = %Offer
@onready var _formula: Label = %Formula
@onready var _outcome: Label = %Outcome
@onready var _fuse: Button = %Fuse


func bind(inventory: AbilityInventory) -> void:
	_inventory = inventory
	for i in AbilityInventory.SLOTS:
		var button := Button.new()
		button.text = str(i + 1)
		button.custom_minimum_size = Vector2(46, 40)
		button.pressed.connect(_put_in_slot.bind(i))
		_slots.add_child(button)
	for filter: Filter in FILTER_TITLES:
		_add_toggle(_filters, func() -> void: _filter = filter)
	for path in FusionPath.all():
		var button := _add_toggle(_paths, func() -> void: _path = path)
		button.text = path.title
		button.tooltip_text = path.description
	_offer.pressed.connect(_toggle_on_altar)
	_fuse.pressed.connect(_fuse_altar)


func open() -> void:
	_altar.clear()
	var current := _inventory.current()
	_chosen = current.data.id if current else &""
	_refresh()
	show()


func close() -> void:
	hide()


## Выбирает карточку, её описание появляется справа.
func choose(id: StringName) -> void:
	_chosen = id
	_refresh()


func _put_in_slot(slot: int) -> void:
	if _inventory.knows(_chosen):
		_inventory.assign(_chosen, slot)
		_refresh()


func _toggle_on_altar() -> void:
	if _chosen in _altar:
		_altar.erase(_chosen)
	elif _inventory.knows(_chosen):
		if _altar.size() == 2:
			_altar.pop_back()
		_altar.append(_chosen)
	_refresh()


func _fuse_altar() -> void:
	var result := _inventory.fuse(_altar[0], _altar[1], _path)
	if result:
		_altar.clear()
		_chosen = result.data.id
	_refresh()


func _refresh() -> void:
	_show_filters()
	_show_cards()
	_show_details()
	_show_altar()


func _add_toggle(row: HBoxContainer, choose_it: Callable) -> Button:
	var button := Button.new()
	button.add_theme_font_size_override(&"font_size", 15)
	button.pressed.connect(choose_it)
	button.pressed.connect(_refresh)
	row.add_child(button)
	return button


func _show_filters() -> void:
	for filter: Filter in FILTER_TITLES:
		var button: Button = _filters.get_child(filter)
		button.text = "%s: %d" % [FILTER_TITLES[filter], _abilities_in(filter).size()]
		button.modulate = Color.WHITE if filter == _filter else UNCHOSEN


## Обычные и слитые лежат отдельными разделами, внутри самые сильные впереди.
func _show_cards() -> void:
	for child in _cards.get_children():
		child.queue_free()
	_empty.visible = _inventory.owned.is_empty()
	match _filter:
		Filter.ALL:
			_add_section("Слитые способности", _abilities_in(Filter.FUSED))
			_add_section("Обычные способности", _abilities_in(Filter.PLAIN))
		_:
			_add_section(FILTER_TITLES[_filter], _abilities_in(_filter))


func _abilities_in(filter: Filter) -> Array[AbilityInstance]:
	var found: Array[AbilityInstance] = []
	for ability: AbilityInstance in _inventory.owned.values():
		if _fits(ability, filter):
			found.append(ability)
	found.sort_custom(_goes_before)
	return found


func _fits(ability: AbilityInstance, filter: Filter) -> bool:
	match filter:
		Filter.PLAIN:
			return not ability.data.is_fusion
		Filter.FUSED:
			return ability.data.is_fusion
		Filter.READY:
			return ability.is_mature()
	return true


func _goes_before(a: AbilityInstance, b: AbilityInstance) -> bool:
	if a.data.rank != b.data.rank:
		return a.data.rank > b.data.rank
	return a.level > b.level if a.level != b.level else a.data.title < b.data.title


func _add_section(title: String, abilities: Array[AbilityInstance]) -> void:
	if abilities.is_empty():
		return
	var heading := Label.new()
	heading.text = "%s (%d)" % [title, abilities.size()]
	heading.add_theme_font_size_override(&"font_size", 18)
	_cards.add_child(heading)
	var grid := GridContainer.new()
	grid.columns = COLUMNS
	_cards.add_child(grid)
	for ability in abilities:
		grid.add_child(_build_card(ability))


func _build_card(ability: AbilityInstance) -> AbilityCard:
	var id := ability.data.id
	var card := AbilityCard.new()
	card.custom_minimum_size = CARD_SIZE
	card.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	card.add_theme_font_size_override(&"font_size", 14)
	card.display(ability, id == _chosen or id in _altar, _is_legendary_pair(id))
	card.pressed.connect(choose.bind(id))
	return card


## Звёздочка подсказывает, что с первой способностью на алтаре выйдет легенда.
func _is_legendary_pair(id: StringName) -> bool:
	return _altar.size() == 1 and AbilityFusion.find_recipe(_altar[0], id) != null


func _show_details() -> void:
	var ability: AbilityInstance = _inventory.owned.get(_chosen)
	_offer.disabled = ability == null
	_offer.text = "Убрать с алтаря" if _chosen in _altar else "Положить на алтарь слияния"
	for i in _slots.get_child_count():
		var button: Button = _slots.get_child(i)
		button.disabled = ability == null
		button.modulate = Color(1, 0.5, 0.6) if _inventory.loadout[i] == _chosen else Color.WHITE
	if ability == null:
		_title.text = "Способность не выбрана"
		_description.text = ""
		return
	_title.text = ability.data.title
	_title.modulate = ability.data.color.lightened(0.3)
	_description.text = "%s\n\n%s" % [ability.data.description, _numbers(ability)]


func _show_altar() -> void:
	var names: Array[String] = ["…", "…"]
	for i in _altar.size():
		names[i] = _inventory.owned[_altar[i]].data.title
	_formula.text = "Алтарь: %s  +  %s" % names
	for i in _paths.get_child_count():
		var chosen := FusionPath.all()[i] == _path
		(_paths.get_child(i) as Button).modulate = Color.WHITE if chosen else UNCHOSEN
	_fuse.disabled = true
	_fuse.text = "Слить"
	_outcome.modulate = Color.WHITE
	if _altar.size() < 2:
		_outcome.text = (
			ALTAR_HINT % AbilityData.LEVELS_PER_RANK if _altar.is_empty() else LEGEND_HINT
		)
		return
	var result := _inventory.preview_fusion(_altar[0], _altar[1], _path)
	_fuse.disabled = not _inventory.can_fuse(_altar[0], _altar[1])
	if _fuse.disabled:
		_fuse.text = _refusal()
	elif _inventory.feeds(_altar[0], _altar[1]):
		_fuse.text = "Скормить: уровни сложатся"
	_outcome.modulate = result.data.color.lightened(0.4)
	_outcome.text = "%s\n%s\n%s" % [result.data.title, result.data.description, _numbers(result)]


## Почему сливать рано.
func _refusal() -> String:
	if _inventory.feeds(_altar[0], _altar[1]):
		return "Слияние уже на пределе"
	for id in _altar:
		var ability := _inventory.owned[id]
		if not ability.is_mature():
			return (
				"Рано: %s, уровень %d из %d"
				% [ability.data.title, ability.level, ability.data.level_cap()]
			)
	return ""


func _numbers(ability: AbilityInstance) -> String:
	var line := (
		"Уровень %d из %d. Урон %d. Перезарядка %.1f с."
		% [
			ability.level,
			ability.data.level_cap(),
			roundi(ability.data.damage_at(ability.level)),
			ability.data.cooldown
		]
	)
	if ability.data.life_steal > 0.0:
		line += " Крадёт жизнь."
	return line
