class_name Grimoire
extends Control
## Книга способностей: описание выбранной и раскладка по ячейкам.
## Карточками занимается AbilityShelf, слиянием FusionAltar.

var _inventory: AbilityInventory
var _chosen: StringName

@onready var _shelf: AbilityShelf = %Cards
@onready var _altar: FusionAltar = %Altar
@onready var _title: Label = %Title
@onready var _numbers: Label = %Numbers
@onready var _description: ScrollText = %Description
@onready var _slots: HBoxContainer = %Slots
@onready var _offer: Button = %Offer


func bind(inventory: AbilityInventory) -> void:
	_inventory = inventory
	for i in AbilityInventory.SLOTS:
		var button := Button.new()
		button.text = str(i + 1)
		button.custom_minimum_size = Vector2(46, 40)
		button.pressed.connect(_put_in_slot.bind(i))
		_slots.add_child(button)
	_shelf.bind(inventory)
	_shelf.picked.connect(choose)
	_altar.bind(inventory)
	_altar.fused.connect(func(result: AbilityInstance) -> void: choose(result.data.id))
	_offer.pressed.connect(_toggle_on_altar)


func open() -> void:
	_altar.clear()
	var current := _inventory.current()
	choose(current.data.id if current else &"")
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
	_altar.toggle(_chosen)
	_refresh()


func _refresh() -> void:
	_shelf.display(_chosen, _altar.offered)
	_show_details()
	_altar.refresh()


func _show_details() -> void:
	var ability: AbilityInstance = _inventory.owned.get(_chosen)
	_offer.disabled = ability == null
	_offer.text = "Убрать с алтаря" if _chosen in _altar.offered else "Положить на алтарь слияния"
	for i in _slots.get_child_count():
		var button: Button = _slots.get_child(i)
		button.disabled = ability == null
		button.modulate = Color(1, 0.5, 0.6) if _inventory.loadout[i] == _chosen else Color.WHITE
	if ability == null:
		_title.text = "Способность не выбрана"
		_numbers.text = ""
		_description.text = ""
		return
	_title.text = ability.data.title
	_title.modulate = ability.data.color.lightened(0.3)
	_numbers.text = ability.summary()
	_description.text = ability.data.description
