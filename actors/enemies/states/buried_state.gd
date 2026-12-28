class_name BuriedState
extends EnemyState
## Под землёй: врага не достать, а он ползёт к жертве. Круг показывает, где он вынырнет.

## Во сколько своих ростов уходит вглубь.
const DEPTH := 1.3
const DUST_GAP := 0.18

var _attack: DiveAttack
var _time_left := 0.0
var _dust_left := 0.0
var _warned := false
var _exit := Vector3.ZERO


func enter(params: Dictionary) -> void:
	_attack = params.attack
	_time_left = _attack.crawl_time + _attack.warning
	_warned = false
	enemy.velocity = Vector3.ZERO
	enemy.collision_layer = 0
	enemy.sunk = DEPTH
	Fx.dust(enemy.get_parent(), enemy.global_position, enemy.data.radius * 3.0, Blast.DUST)


func exit() -> void:
	enemy.collision_layer = Layers.ALLIES if enemy.allegiance.is_thrall else Layers.ENEMIES
	enemy.sunk = 0.0


func physics_update(delta: float) -> void:
	_time_left -= delta
	_dust_left -= delta
	if not _warned:
		_crawl(delta)
		if _time_left <= _attack.warning:
			_warned = true
			_exit = _attack.warn(enemy)
	if _time_left <= 0.0:
		enemy.global_position = _exit + Vector3.UP * 0.1
		enemy.sunk = 0.0
		machine.transition(&"Chase")
		_attack.emerge(enemy)


## Бугор земли бежит к жертве: видно, где враг прямо сейчас.
func _crawl(delta: float) -> void:
	enemy.mover.approach(delta)
	enemy.mover.wanted *= _attack.haste
	if _dust_left <= 0.0:
		_dust_left = DUST_GAP
		var here := enemy.global_position
		Fx.dust(enemy.get_parent(), here, enemy.data.radius * 1.4, enemy.data.color.darkened(0.4))
