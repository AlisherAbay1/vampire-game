class_name ShieldHabit
extends Habit
## Башенный щит: спереди почти не пробить. Надо зайти за спину, оглушить или расколоть щит.

const LEAK := 0.12
## Косинус угла, который щит прикрывает в каждую сторону: около 70 градусов.
const COVER := 0.35
## Столько своего здоровья щит примет, прежде чем расколется.
const STURDINESS := 0.7
const SPARK_GAP := 0.12
const BONE := "shield"

var _left := INF
var _spark_left := 0.0


func title() -> String:
	return "Щит"


func is_whole() -> bool:
	return _left > 0.0


func soften(amount: float, hit: Hit) -> float:
	if not is_whole() or not _covers(hit):
		return amount
	_left = minf(_left, body.health.maximum * STURDINESS) - amount
	if is_whole():
		_clang()
	else:
		_shatter()
	return amount * LEAK


func _physics_process(delta: float) -> void:
	_spark_left -= delta


func _covers(hit: Hit) -> bool:
	if hit == null or hit.source == Vector3.INF or not is_awake():
		return false
	var to := hit.source - body.global_position
	to.y = 0.0
	return to.normalized().dot(-body.model.global_basis.z.normalized()) > COVER


func _clang() -> void:
	if _spark_left > 0.0:
		return
	_spark_left = SPARK_GAP
	Fx.sparks(body.get_parent(), _front(), body.data.color.lightened(0.5), 0.8)
	Sound.play(&"hit_heavy", body.center(), 1.5)


func _shatter() -> void:
	body.model.drop_part(BONE)
	Fx.burst(body.get_parent(), _front(), body.data.color, 1.6)
	EventBus.impact.emit(body.global_position, 0.4)


func _front() -> Vector3:
	return body.center() - body.model.global_basis.z.normalized() * (body.data.radius + 0.4)
