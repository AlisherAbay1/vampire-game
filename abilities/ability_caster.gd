class_name AbilityCaster
extends Node
## Применяет выбранную способность: проверяет готовность и запускает стратегии.

signal casted(ability: AbilityInstance)

## Даже промах немного учит.
const CAST_EXPERIENCE := 0.1

@export var inventory: AbilityInventory

@onready var _player: Player = owner


func cast_selected() -> bool:
	var ability := inventory.current()
	if ability == null or not ability.is_ready():
		return false
	ability.start()
	cast(ability)
	inventory.recharge = _player.stats.recharge_scale()
	return true


## Само действие, без проверки готовности и перезарядки.
func cast(ability: AbilityInstance) -> void:
	ability.train(CAST_EXPERIENCE)
	for delivery in ability.data.deliveries:
		var context := CastContext.new(_player, ability, delivery.power, delivery.origin)
		delivery.cast(context)
	_player.stats.train(PlayerStats.Kind.SORCERY, 1.5)
	casted.emit(ability)
