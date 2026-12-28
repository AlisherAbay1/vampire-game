class_name BannerHabit
extends Habit
## Знамя: рядом с ним враги быстрее, злее и крепче. Знаменосца стоит убить первым.

const RADIUS := 13.0
const GAP := 0.5
const PULSES := 4

var _wait := 0.0
var _beats := 0


func title() -> String:
	return "Воодушевляет"


func _physics_process(delta: float) -> void:
	_wait -= delta
	if _wait > 0.0 or not is_awake():
		return
	_wait = GAP
	var here := body.global_position
	for friend in Targeting.in_radius(get_tree(), here, RADIUS):
		if friend != body:
			friend.inspire(GAP * 2.0, body.data.color)
	_beats += 1
	if _beats % PULSES == 0:
		Fx.shockwave(body.get_parent(), here, Color(body.data.color, 0.5), RADIUS)
