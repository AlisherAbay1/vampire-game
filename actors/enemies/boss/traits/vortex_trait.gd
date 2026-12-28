class_name VortexTrait
extends BossTrait
## Воронка: босс втягивает вампира к себе, а потом взрывается. Беги прочь или уклоняйся.

const PAUSE := 17.0
const PULL_TIME := 2.6
const PULL := 5.4
const REACH := 26.0
const RADIUS := 7.0
const DAMAGE := 30.0
const PUFF_GAP := 0.25

var _wait := PAUSE * 0.5
var _pull_left := 0.0
var _puff_left := 0.0


func title() -> String:
	return "Воронка"


func _physics_process(delta: float) -> void:
	_wait -= delta
	if _wait <= 0.0 and is_awake():
		_open()
	if _pull_left > 0.0:
		_pull_left -= delta
		_drag(delta)


func _open() -> void:
	_wait = PAUSE
	_pull_left = PULL_TIME
	EventBus.notice.emit("Воронка: беги!", boss.data.color)
	var circle := Hazard.new()
	circle.radius = RADIUS
	circle.delay = PULL_TIME + 0.2
	circle.color = boss.data.color
	circle.hit = blow(DAMAGE)
	circle.hit.push = Vector3.UP * 7.0
	circle.place(boss.get_parent(), boss.global_position)


func _drag(delta: float) -> void:
	var prey := boss.target
	var to := boss.global_position - prey.global_position
	to.y = 0.0
	if not boss.is_vulnerable() or to.length() < 1.5 or to.length() > REACH:
		return
	prey.move_and_collide(to.normalized() * PULL * delta)
	_puff_left -= delta
	if _puff_left <= 0.0:
		_puff_left = PUFF_GAP
		var from := boss.global_position - to.normalized().rotated(Vector3.UP, randf() * TAU) * 9.0
		SpellFx.drain(boss.get_parent(), from, boss, boss.data.color, 0.5)
