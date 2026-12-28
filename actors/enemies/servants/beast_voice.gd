class_name BeastVoice
extends Node
## Сила вампира, вложенная в призванного зверя: раз в несколько секунд он применяет её сам,
## из своей пасти в свою жертву.

const REACH := 16.0
## Волны и удары вокруг себя зверь бережёт для тех, кто рядом.
const NEAR := 6.0

var _payload: Array[AbilityDelivery]
var _context: CastContext
var _wait := FusionBudget.VOICE * 0.4
var _turn := 0


func _init(delivery: AbilityDelivery, context: CastContext) -> void:
	_payload = delivery.payload
	_context = context


func _physics_process(delta: float) -> void:
	_wait -= delta
	var beast := get_parent() as Enemy
	if _wait > 0.0 or not beast.is_alive():
		return
	var part := _payload[_turn % _payload.size()]
	var is_close := part.family() in [AbilityDelivery.Family.WAVE, AbilityDelivery.Family.BLADE]
	var foe := beast.target as Enemy
	if not is_instance_valid(foe):
		return
	if foe.gap_to(beast.global_position) > (NEAR if is_close else REACH):
		return
	_wait = FusionBudget.VOICE
	_turn += 1
	var ahead := (foe.global_position - beast.global_position).normalized() * beast.data.radius
	var mouth := beast.global_position + Vector3.UP * beast.data.height * 0.7 + ahead
	part.cast(_context.voiced(part, mouth, foe.global_position))
