class_name Evasion
extends Node
## Уклонение: короткий рывок в любую сторону, пока он длится, вампира не ранить.
## Если именно в этот миг пришёлся удар, уклонение идеальное: оно сразу готово снова,
## а следующие удары вампира на несколько секунд сильнее.

const SPEED := 21.0
const TIME := 0.2
const REST := 1.1
const BUFF := &"evasion"
const REWARD_TIME := 2.5
const REWARD_SPEED := 1.15
const REWARD_DAMAGE := 1.5
const COLOR := Color(0.55, 0.85, 1.0)

var rest_left := 0.0

var _is_evading := false
var _is_credited := false

@onready var _player: Player = owner


func _physics_process(delta: float) -> void:
	rest_left = maxf(rest_left - delta, 0.0)
	_is_evading = _is_evading and _player.motor.is_dashing()


func start() -> void:
	if rest_left > 0.0 or not _player.motor.leaves_hands_free():
		return
	rest_left = REST
	_is_evading = true
	_is_credited = false
	var from := _player.global_position + Vector3.UP * 0.9
	# Отрицательная ширина: уклонение никого не задевает и проходит сквозь любую тварь.
	_player.motor.dash(SPEED, TIME, -INF, Callable())
	var way := _player.motor.dash_direction() * SPEED * TIME
	SpellFx.streak(_player.get_parent(), from, from + way, COLOR, 0.05, 0.3)
	Sound.play(&"dash", Sound.NOWHERE, 1.3, -6.0)
	_player.stats.train(PlayerStats.Kind.AGILITY, 0.6)


## Удар прошёл сквозь вампира. Считается один раз за уклонение.
func dodge(hit: Hit) -> void:
	if not _is_evading or _is_credited:
		return
	_is_credited = true
	rest_left = 0.0
	_player.buffs.apply(BUFF, REWARD_TIME, REWARD_SPEED, REWARD_DAMAGE)
	EventBus.notice.emit("Идеальное уклонение!", COLOR)
	Sound.play(&"dash", Sound.NOWHERE, 0.7)
	Fx.shockwave(_player.get_parent(), _player.global_position, COLOR, 4.0)
	if is_instance_valid(hit.author) and hit.author is Boss:
		(hit.author as Boss).miss()
