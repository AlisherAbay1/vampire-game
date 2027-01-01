class_name FeastTrial
extends Trial
## Напоить печать: кровь убитых рядом течёт к ней. Выпитый стоит четырёх убитых,
## поэтому выгоднее рисковать и пить, а уводить врагов далеко нельзя.

const REACH := 20.0
const THIRST := 28
const THIRST_PER_RANK := 7
const SIP := 1
const DRAUGHT := 4
const PACK_TIME := 6.0
const COLOR_OF_BLOOD := Seal.BLOOD

var _drunk := 0
var _thirst := 0
var _pack_left := 1.0


func _ready() -> void:
	_thirst = ceili((THIRST + THIRST_PER_RANK * rank) * (1.0 - mercy))
	add_child(ClaimCircle.create(REACH, COLOR_OF_BLOOD))
	EventBus.enemy_defeated.connect(_on_enemy_defeated)


func goal() -> String:
	return "Напои печать кровью"


func state() -> String:
	if _distance_to_player() > REACH:
		return "Вернись: кровь должна литься в круге"
	return "%d из %d. Выпитый враг стоит %d убитых" % [_drunk, _thirst, DRAUGHT]


func progress() -> float:
	return float(_drunk) / _thirst


func marks() -> Array[Node3D]:
	return _mark(self, _distance_to_player() > REACH)


func _physics_process(delta: float) -> void:
	_pack_left -= delta
	if _pack_left <= 0.0:
		_pack_left = PACK_TIME
		_call_pack(3 + rank, 12.0, REACH + 4.0)


func _on_enemy_defeated(enemy: Enemy, absorbed: bool) -> void:
	var to := enemy.global_position - global_position
	if Vector2(to.x, to.z).length() > REACH + enemy.data.radius:
		return
	_drunk = mini(_drunk + (DRAUGHT if absorbed else SIP), _thirst)
	SpellFx.drain(get_parent(), enemy.center(), self, COLOR_OF_BLOOD, 0.7)
	if _drunk >= _thirst:
		_win()
