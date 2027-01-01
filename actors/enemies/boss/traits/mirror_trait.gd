class_name MirrorTrait
extends BossTrait
## Зеркальная кожа: время от времени босс на миг становится зеркалом. Урон по нему пропадает,
## а каждый удар возвращается к вампиру медленным снарядом. Надо остановиться и переждать.

const PAUSE := 12.0
const WARNING := 0.7
const DURATION := 2.6
const DAMAGE := 15.0
const ANSWER_GAP := 0.45
const SHOT_SPEED := 11.0
const SHOT_LIFE := 4.0
const COLOR := Color(0.85, 0.95, 1.0)

var _time_left := PAUSE * 0.6
var _shining := 0.0
var _answer_left := 0.0
var _shell: MeshInstance3D


func title() -> String:
	return "Зеркальная кожа"


func is_shining() -> bool:
	return _shining > 0.0


## Отвечает только на удары: за горение, которое ещё тлеет на боссе, вампир не в ответе.
func soften(amount: float, hit: Hit) -> float:
	if not is_shining():
		return amount
	if hit and _answer_left <= 0.0 and is_awake():
		_answer_left = ANSWER_GAP
		_answer()
	return 0.0


func _physics_process(delta: float) -> void:
	_answer_left -= delta
	if is_shining():
		_shining -= delta
		_shell.scale = Vector3.ONE * boss.data.height * (0.62 + sin(_shining * 14.0) * 0.02)
		if not is_shining() or not is_awake():
			_fade()
		return
	if not is_awake():
		return
	_time_left -= delta
	if _time_left <= 0.0:
		_time_left = PAUSE
		_warn()


func _warn() -> void:
	EventBus.notice.emit("Зеркальная кожа: не бей!", COLOR)
	var at := boss.global_position
	Fx.runes(boss.get_parent(), at, COLOR, boss.data.color, boss.data.height, WARNING)
	var wait := create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	wait.tween_callback(_shine).set_delay(WARNING)


func _shine() -> void:
	if not is_awake():
		return
	_shining = DURATION
	_shell = Fx.part(boss, FxMaterials.ball(), _glass())
	_shell.position.y = boss.data.height * 0.5


func _fade() -> void:
	_shining = 0.0
	_shell.queue_free()


func _answer() -> void:
	var shot := Projectile.new()
	var from := boss.center()
	var to := (boss.target.center() - from).normalized()
	shot.velocity = to * SHOT_SPEED
	shot.color = COLOR
	shot.accent = boss.data.color
	shot.matter = Matter.Kind.SPIRIT
	shot.size = 0.4
	shot.homing = 0.9
	shot.prey = boss.target
	shot.lifetime = SHOT_LIFE
	shot.target_mask = boss.allegiance.foe_mask()
	var hit := blow(DAMAGE)
	shot.impact = func(_point: Vector3, collider: Object) -> void:
		if collider is Actor:
			collider.take_hit(hit)
	shot.launch(boss.get_parent(), from + to * (boss.data.radius + 0.8))


static func _glass() -> Material:
	return FxMaterials.glow(Color(COLOR, 0.32), 1.1)
