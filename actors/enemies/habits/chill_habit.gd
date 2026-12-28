class_name ChillHabit
extends Habit
## Стылая аура: рядом с такой тварью ноги вязнут. Держись дальше или бей наскоком.

const RADIUS := 6.0
const GAP := 0.4
const SLOWDOWN := 0.35

var _wait := 0.0
var _slow := StatusEffect.new()
var _pulses := 0


func title() -> String:
	return "Сковывает"


func _ready() -> void:
	_slow.kind = StatusEffect.Kind.SLOW
	_slow.duration = GAP * 2.0
	_slow.strength = SLOWDOWN


func _physics_process(delta: float) -> void:
	_wait -= delta
	if _wait > 0.0 or not is_awake():
		return
	_wait = GAP
	_pulses += 1
	if _pulses % 4 == 0:
		Fx.shockwave(body.get_parent(), body.global_position, Color(body.data.color, 0.4), RADIUS)
	var victim := body.target as Player
	if victim and body.senses.target_distance() <= RADIUS and not victim.is_invulnerable():
		victim.status.apply(_slow, 0.0)
