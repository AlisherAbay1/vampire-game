class_name ThiefTrait
extends BossTrait
## Похититель сил: рана от него сбивает силы вампира, их перезарядка начинается заново.
## Урон обычный, но попавший под удар остаётся без ответа.

const SETBACK := 2.5
const COLOR := Color(0.75, 0.4, 1.0)
const REST := 1.0

var _rest := 0.0


func _ready() -> void:
	EventBus.player_wounded.connect(_on_player_wounded)


func title() -> String:
	return "Похититель сил"


func _physics_process(delta: float) -> void:
	_rest -= delta


func _on_player_wounded(hit: Hit) -> void:
	var victim := boss.target as Player
	if victim == null or _rest > 0.0 or not is_awake():
		return
	if not is_instance_valid(hit.author) or hit.author != boss:
		return
	_rest = REST
	for ability: AbilityInstance in victim.abilities.owned.values():
		if not ability.is_active():
			ability.cooldown_left = maxf(ability.cooldown_left, SETBACK)
	SpellFx.drain(boss.get_parent(), victim.center(), boss, COLOR, 0.6)
