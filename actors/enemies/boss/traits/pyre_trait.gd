class_name PyreTrait
extends BossTrait
## Огненный круг: вокруг босса смыкается кольцо пламени. Снаружи горишь, внутри тесно,
## и от ударов приходится уходить рядом с ним.

const PAUSE := 23.0
const DAMAGE := 8.0

var _wait := PAUSE * 0.35


func title() -> String:
	return "Огненный круг"


func _physics_process(delta: float) -> void:
	_wait -= delta
	if _wait > 0.0 or not is_awake():
		return
	_wait = PAUSE
	EventBus.notice.emit("Огненный круг: держись внутри!", boss.data.color)
	var wall := FireWall.new()
	wall.color = boss.data.color
	wall.hit = blow(DAMAGE)
	wall.from_radius = maxf(wall.from_radius, boss.senses.target_distance() + 4.0)
	wall.place(boss.get_parent(), boss.global_position)
