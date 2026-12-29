class_name Steadiness
extends Node
## Следит за плавностью. Когда кадры падают, ищет виновника. Не успевает видеокарта: картинка
## рисуется чуть грубее, а тени ближе. Не успевает процессор: эффекты скромнее, поздняя толпа реже.
## Запас вернулся, и красота возвращается вместе с ним.

## Раз в столько секунд подводятся итоги.
const LOOK := 0.5
## Столько кадров в секунду уже плавно. На медленном мониторе спрос меньше.
const SMOOTH := 55.0
const MONITOR_SHARE := 0.92
## Кадр длиннее этого, секунд, случается при загрузке: по нему не судят.
const HITCH := 0.25
## Если видеокарта занята большую часть кадра, дело в ней.
const PICTURE_FAULT := 0.7
## На сколько меняется выносливость за раз. Уступает игра быстрее, чем возвращает.
const GIVE_WAY := 0.15
const GIVE_BACK := 0.03
const LEAST := 0.3
## Столько раз подряд должно быть плавно, прежде чем картинка станет чётче.
const PATIENCE := 16

## Настроение компьютера не меняется от забега к забегу.
static var _capacity := 1.0
static var _coarseness := 0

@export var atmosphere: Atmosphere
@export var director: HuntDirector

var _frames := 0
var _spent := 0.0
var _last := 0
var _calm := 0


func _ready() -> void:
	# Без экрана плавности нет, а проверки обязаны идти одинаково на любом компьютере.
	set_process(DisplayServer.get_name() != "headless")
	RenderingServer.viewport_set_measure_render_time(_screen(), is_processing())
	_apply()


## Время берётся настоящее: замедление от сильного удара это не потеря кадров.
func _process(_delta: float) -> void:
	var now := Time.get_ticks_usec()
	var frame := (now - _last) / 1e6
	_last = now
	if frame > HITCH:
		return
	_frames += 1
	_spent += frame
	if _spent >= LOOK:
		judge(
			_spent / _frames, RenderingServer.viewport_get_measured_render_time_gpu(_screen()) / 1e3
		)
		_frames = 0
		_spent = 0.0


## frame: сколько в среднем длился кадр, picture: сколько из него занимала видеокарта, секунд.
func judge(frame: float, picture: float) -> void:
	var wanted := 1.0 / _smooth()
	if frame <= wanted:
		_calm += 1
		_capacity = minf(_capacity + GIVE_BACK, 1.0)
		if _calm >= PATIENCE and picture * Atmosphere.gain(_coarseness) < wanted * PICTURE_FAULT:
			_calm = 0
			_coarseness = maxi(_coarseness - 1, 0)
	else:
		_calm = 0
		if picture > frame * PICTURE_FAULT and _coarseness < Atmosphere.COARSEST:
			_coarseness += 1
		else:
			_capacity = maxf(_capacity - GIVE_WAY, LEAST)
	_apply()


func _apply() -> void:
	FxBudget.capacity = _capacity
	director.pace.capacity = _capacity
	atmosphere.coarsen(_coarseness)


func _smooth() -> float:
	var monitor := DisplayServer.screen_get_refresh_rate()
	return minf(SMOOTH, monitor * MONITOR_SHARE) if monitor > 0.0 else SMOOTH


func _screen() -> RID:
	return get_viewport().get_viewport_rid()
