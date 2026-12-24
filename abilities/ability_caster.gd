class_name AbilityCaster
extends Node
## Применяет выбранную способность: проверяет готовность и запускает стратегии.

signal casted(ability: AbilityInstance)

@export var inventory: AbilityInventory

@onready var _player: Player = owner


func cast_selected() -> bool:
	var ability := inventory.current()
	if ability == null or not ability.is_ready():
		return false
	ability.start()
	for delivery in ability.data.deliveries:
		var context := CastContext.new(_player, ability.data, ability.level, delivery.power)
		delivery.cast(context)
	_player.stats.train(PlayerStats.Kind.SORCERY, 1.5)
	inventory.recharge = _player.stats.recharge_scale()
	casted.emit(ability)
	return true
