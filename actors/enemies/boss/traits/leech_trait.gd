class_name LeechTrait
extends BossTrait
## Кровосос: каждая рана вампира лечит босса. Сам урон обычный, но ошибки затягивают бой.

const SHARE := 0.03
const COLOR := Color(1.0, 0.1, 0.2)


func _ready() -> void:
	EventBus.player_wounded.connect(_on_player_wounded)


func title() -> String:
	return "Кровосос"


func _on_player_wounded(hit: Hit) -> void:
	if not is_instance_valid(hit.author) or hit.author != boss or not is_awake():
		return
	boss.health.heal(boss.health.maximum * SHARE)
	SpellFx.drain(boss.get_parent(), boss.target.center(), boss, COLOR, 0.5)
