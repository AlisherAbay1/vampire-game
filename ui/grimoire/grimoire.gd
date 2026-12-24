class_name Grimoire
extends Control
## Книга способностей: описание, раскладка по ячейкам и слияние.

const CARD_SIZE := Vector2(196, 62)

var _inventory: AbilityInventory
var _chosen: StringName
## Что лежит на алтаре слияния, не больше двух.
var _altar: Array[StringName] = []

@onready var _cards: GridContainer = %Cards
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
	var result := _inventory.fuse(_altar[0], _altar[1])
	if result:
		_altar.clear()
		_chosen = result.data.id
	_refresh()


func _refresh() -> void:
	_show_cards()
	_show_details()
	_show_altar()


func _show_cards() -> void:
	for card in _cards.get_children():
		card.queue_free()
	var abilities: Array[AbilityInstance] = []
	abilities.assign(_inventory.owned.values())
	abilities.sort_custom(
		func(a: AbilityInstance, b: AbilityInstance) -> bool: return a.data.title < b.data.title
	)
	_empty.visible = abilities.is_empty()
	for ability in abilities:
		var id := ability.data.id
		var card := AbilityCard.new()
		card.custom_minimum_size = CARD_SIZE
		card.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		card.add_theme_font_size_override(&"font_size", 14)
		card.display(ability, id == _chosen or id in _altar, _is_legendary_pair(id))
		card.pressed.connect(choose.bind(id))
		_cards.add_child(card)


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
	_formula.text = "%s  +  %s" % names
	_fuse.disabled = true
	_outcome.modulate = Color.WHITE
	if _altar.size() < 2:
		_outcome.text = "Положи две способности. Исходные исчезнут, но их можно поглотить снова."
		if _altar.size() == 1:
			_outcome.text += " Звёздочкой отмечены те, с которыми выйдет легендарная сила."
		return
	var result := _inventory.preview_fusion(_altar[0], _altar[1])
	if result == null:
		_outcome.text = "Два слияния между собой не соединяются."
		return
	_fuse.disabled = false
	_outcome.modulate = result.data.color.lightened(0.4)
	_outcome.text = "%s\n%s\n%s" % [result.data.title, result.data.description, _numbers(result)]


func _numbers(ability: AbilityInstance) -> String:
	var line := (
		"Уровень %d. Урон %d. Перезарядка %.1f с."
		% [ability.level, roundi(ability.data.damage_at(ability.level)), ability.data.cooldown]
	)
	if ability.data.life_steal > 0.0:
		line += " Крадёт жизнь."
	return line
