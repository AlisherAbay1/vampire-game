class_name SecondLife
extends Node
## Купленные вторые жизни. Вместо смерти вампир встаёт с полным здоровьем, раскидывает
## толпу вокруг и несколько секунд неуязвим, чтобы успеть вырваться.

signal changed(left: int)

const COLOR := Color(1.0, 0.1, 0.2)
const SHELTER := 4.0
const RADIUS := 12.0
const PUSH := 22.0
const DAMAGE := 60.0
const STUN_TIME := 2.5

var left := 0:
	set(new_left):
		left = new_left
		changed.emit(left)

var _shelter := 0.0

@onready var _player: Player = owner


func _ready() -> void:
	left = int(Profile.bonus(UpgradeData.Effect.REVIVES))


func _physics_process(delta: float) -> void:
	_shelter = maxf(_shelter - delta, 0.0)


func is_sheltered() -> bool:
	return _shelter > 0.0


## false значит, что жизней больше нет.
func spend() -> bool:
	if left <= 0:
		return false
	left -= 1
	_shelter = SHELTER
	_player.health.restore(_player.health.maximum)
	_player.status.clear()
	_player.thirst.feed(BloodThirst.MAXIMUM)
	EventBus.notice.emit("Вторая жизнь! %d с неуязвимости" % int(SHELTER), COLOR)
	_scatter()
	_show()
	return true


func _scatter() -> void:
	var here := _player.global_position
	var stun := StatusEffect.new()
	stun.kind = StatusEffect.Kind.STUN
	stun.duration = STUN_TIME
	for enemy in Targeting.in_radius(get_tree(), here, RADIUS):
		var away := enemy.global_position - here
		away.y = 0.0
		var push := away.normalized() * PUSH + Vector3.UP * 5.0
		enemy.take_hit(_player.stats.blow(enemy, DAMAGE, push, here).with_statuses([stun]))


func _show() -> void:
	var world := _player.get_parent()
	var here := _player.global_position
	Blast.play(world, here, Matter.Kind.BLOOD, COLOR, COLOR, RADIUS * 0.6)
	Fx.shockwave(world, here, COLOR, RADIUS)
	NovaFx.ground_mark(world, here, COLOR, RADIUS * 0.8, SHELTER, 0.0)
	Guardian.surround(_player, Guardian.Kind.BLOOD, SHELTER, COLOR, COLOR)
	EventBus.impact.emit(here, 1.0)
