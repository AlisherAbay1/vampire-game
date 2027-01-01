class_name BulwarkTrait
extends BossTrait
## Заклятие под щитом: босс укрывается куполом и колдует. Разбей купол, пока он не закончил,
## и босс выдохнется. Не успел, и по земле побегут волны.

const PAUSE := 25.0
const TIME := 7.0
## Сколько урона держит купол и сколько засчитает за один удар, доли здоровья стадии.
const STURDINESS := 0.08
const MOST_AT_ONCE := 0.012
const DAMAGE := 22.0
const WAVES := 3
const WAVE_GAP := 0.6
const REACH := 24.0

var _wait := PAUSE * 0.45
var _time_left := 0.0
var _left := 0.0
var _dome: MeshInstance3D


func title() -> String:
	return "Заклятие под щитом"


func is_casting() -> bool:
	return _time_left > 0.0


func soften(amount: float, _hit: Hit) -> float:
	if not is_casting():
		return amount
	_left -= minf(amount, boss.health.maximum * MOST_AT_ONCE)
	# Ран нет, но видно, что купол поддаётся.
	boss.model.flash()
	if _left <= 0.0:
		_shatter()
	return 0.0


func on_stage() -> void:
	_close()


func _physics_process(delta: float) -> void:
	if not is_casting():
		_wait -= delta
		if _wait <= 0.0 and is_awake():
			_raise()
		return
	_time_left -= delta
	var beat := 1.0 + 0.03 * sin(_time_left * 9.0)
	_dome.scale = Vector3.ONE * boss.data.height * 1.35 * beat
	if _time_left <= 0.0:
		_close()
		_release()


func _raise() -> void:
	_wait = PAUSE
	_time_left = TIME
	_left = boss.health.maximum * STURDINESS
	EventBus.notice.emit("Щит! Разбей его, пока босс колдует", boss.data.color)
	_dome = Fx.part(boss, FxMaterials.ball(), _glass(boss.data.color))
	_dome.position.y = boss.data.height * 0.5
	Fx.runes(
		boss.get_parent(),
		boss.global_position,
		boss.data.color,
		Color.WHITE,
		boss.data.height * 1.5,
		TIME
	)


func _shatter() -> void:
	Fx.burst(boss.get_parent(), boss.center(), boss.data.color, boss.data.height)
	EventBus.impact.emit(boss.global_position, 0.7)
	_close()
	boss.collapse()


func _release() -> void:
	if not is_awake():
		return
	for i in WAVES:
		var wave := GroundWave.new()
		wave.reach = REACH
		wave.wait = WAVE_GAP * i
		wave.color = boss.data.color
		wave.hit = blow(DAMAGE)
		wave.place(boss.get_parent(), boss.global_position)


func _close() -> void:
	_time_left = 0.0
	if is_instance_valid(_dome):
		_dome.queue_free()


## Сквозь купол видно, что внутри колдует босс.
static func _glass(color: Color) -> Material:
	var mat := FxMaterials.two_color(FxMaterials.SWIRL, color, color.lightened(0.6), 1.3)
	mat.set_shader_parameter(&"core", 0.12)
	mat.set_shader_parameter(&"speed", 3.0)
	return mat
