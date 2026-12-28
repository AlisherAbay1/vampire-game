class_name BrandTrait
extends BossTrait
## Роковая метка: круг бегает за вампиром, замирает и взрывается. Замани им самого босса,
## и метка ударит по нему.

const PAUSE := 13.0
const CHASE_TIME := 3.0
const FREEZE_TIME := 0.75
const RADIUS := 4.2
const DAMAGE := 30.0
## Какую долю здоровья теряет сам босс.
const BACKFIRE := 0.05

var _wait := PAUSE * 0.5
var _follow_left := 0.0
var _circle: Hazard


func title() -> String:
	return "Роковая метка"


func _physics_process(delta: float) -> void:
	_wait -= delta
	if _wait <= 0.0 and is_awake():
		_mark()
	if _follow_left <= 0.0:
		return
	_follow_left -= delta
	var prey := boss.target
	var under := Surface.below(prey.get_world_3d(), prey.global_position + Vector3.UP * 0.5)
	_circle.global_position = under + Vector3.UP * 0.08


func _mark() -> void:
	_wait = PAUSE
	_follow_left = CHASE_TIME
	EventBus.notice.emit("Метка! Замани под неё босса", boss.data.color)
	_circle = Hazard.new()
	_circle.radius = RADIUS
	_circle.delay = CHASE_TIME + FREEZE_TIME
	_circle.color = boss.data.color
	_circle.hit = blow(DAMAGE)
	_circle.place(boss.get_parent(), boss.target.global_position)
	_circle.tree_exiting.connect(_backfire.bind(_circle))


## Круг кончается взрывом. Если забег закрыли раньше, взрыва не было.
func _backfire(circle: Hazard) -> void:
	_follow_left = 0.0
	if not circle.is_queued_for_deletion() or not boss.is_vulnerable():
		return
	if boss.gap_to(circle.global_position) > RADIUS:
		return
	boss.health.damage(boss.health.maximum * BACKFIRE)
	boss.collapse()
