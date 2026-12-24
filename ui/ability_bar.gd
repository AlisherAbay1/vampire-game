class_name AbilityBar
extends HBoxContainer
## Ряд ячеек со способностями игрока.

@export var slot_scene: PackedScene

var _inventory: AbilityInventory
var _slots: Array[AbilitySlot] = []


func bind(inventory: AbilityInventory) -> void:
	_inventory = inventory
	for i in AbilityInventory.SLOTS:
		var slot: AbilitySlot = slot_scene.instantiate()
		slot.index = i
		add_child(slot)
		_slots.append(slot)
	inventory.changed.connect(_refresh)
	_refresh()


func _refresh() -> void:
	for slot in _slots:
		slot.display(_inventory.in_slot(slot.index), slot.index == _inventory.selected)
