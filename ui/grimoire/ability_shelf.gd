class_name AbilityShelf
extends VBoxContainer
## Карточки известных способностей: разделы, порядок и вкладки над ними.

signal picked(id: StringName)

## Какие карточки показаны.
enum Filter { ALL, PLAIN, FUSED, READY, TROPHY }

const TITLES: Dictionary[Filter, String] = {
	Filter.ALL: "Все",
	Filter.PLAIN: "Обычные",
	Filter.FUSED: "Слитые",
	Filter.READY: "Готовы к слиянию",
	Filter.TROPHY: "От боссов",
}
const CARD_SIZE := Vector2(196, 70)
const COLUMNS := 3

var _inventory: AbilityInventory
var _filter := Filter.ALL
var _chosen: StringName
var _altar: Array[StringName] = []

@onready var _tabs: ToggleRow = %Filters
@onready var _empty: Label = %Empty


func bind(inventory: AbilityInventory) -> void:
	_inventory = inventory
	for filter: Filter in TITLES:
		_tabs.add_toggle(TITLES[filter])
	_tabs.toggled.connect(
		func(index: int) -> void:
			_filter = index as Filter
			_rebuild()
	)


## chosen: чьё описание открыто, altar: что лежит на алтаре.
func display(chosen: StringName, altar: Array[StringName]) -> void:
	_chosen = chosen
	_altar = altar
	_rebuild()


## Обычные и слитые лежат отдельными разделами, внутри самые сильные впереди.
func _rebuild() -> void:
	for filter: Filter in TITLES:
		_tabs.retitle(filter, "%s: %d" % [TITLES[filter], _abilities_in(filter).size()])
	_tabs.highlight(_filter)
	for child in get_children():
		child.queue_free()
	_empty.visible = _inventory.owned.is_empty()
	match _filter:
		Filter.ALL:
			_add_section("Силы боссов", _abilities_in(Filter.TROPHY))
			_add_section("Слитые способности", _abilities_in(Filter.FUSED))
			_add_section("Обычные способности", _abilities_in(Filter.PLAIN))
		_:
			_add_section(TITLES[_filter], _abilities_in(_filter))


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
			return not ability.data.is_fusion and not ability.data.is_trophy
		Filter.FUSED:
			return ability.data.is_fusion
		Filter.READY:
			return ability.is_mature()
		Filter.TROPHY:
			return ability.data.is_trophy and not ability.data.is_fusion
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
	add_child(heading)
	var grid := GridContainer.new()
	grid.columns = COLUMNS
	add_child(grid)
	for ability in abilities:
		grid.add_child(_build_card(ability))


func _build_card(ability: AbilityInstance) -> AbilityCard:
	var id := ability.data.id
	var card := AbilityCard.new()
	card.custom_minimum_size = CARD_SIZE
	card.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	card.add_theme_font_size_override(&"font_size", 14)
	card.display(ability, id == _chosen or id in _altar, _is_legendary_pair(id))
	card.pressed.connect(picked.emit.bind(id))
	return card


## Звёздочка подсказывает, что с первой способностью на алтаре выйдет легенда.
func _is_legendary_pair(id: StringName) -> bool:
	return _altar.size() == 1 and AbilityFusion.find_recipe(_altar[0], id) != null
