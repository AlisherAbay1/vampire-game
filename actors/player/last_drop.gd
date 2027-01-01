class_name LastDrop
extends Node
## Последняя капля: когда здоровья почти не осталось, кровь вампира взрывается сама. Толпа
## отлетает, часть ран затягивается, и пару секунд его не достать. Потом силе нужен отдых.

const BRINK := 0.3
const HEAL := 0.35
const SHELTER := 1.5
const RADIUS := 10.0
const PUSH := 20.0
const DAMAGE := 120.0
## Отдых на первом уровне и насколько он короче с каждым следующим.
const REST := 100.0
const REST_PER_RANK := 25.0
const COLOR := Color(1.0, 0.15, 0.2)

var rest_left := 0.0

var _shelter := 0.0

@onready var _player: Player = owner


func _physics_process(delta: float) -> void:
	rest_left = maxf(rest_left - delta, 0.0)
	_shelter = maxf(_shelter - delta, 0.0)


func is_sheltered() -> bool:
	return _shelter > 0.0


## Строка для экрана или ничего, если сила не куплена.
func state() -> Array[String]:
	if _rank() == 0:
		return []
	return ["Последняя капля: " + ("готова" if rest_left <= 0.0 else "%d с" % ceili(rest_left))]


func _rank() -> int:
	return int(Profile.bonus(UpgradeData.Effect.LAST_DROP))


## Здоровье изменилось: не пора ли.
func check() -> void:
	var health := _player.health
	if _rank() > 0 and rest_left <= 0.0 and not _player.is_dead() and health.share() < BRINK:
		_erupt()


func _erupt() -> void:
	rest_left = REST - REST_PER_RANK * (_rank() - 1)
	_shelter = SHELTER
	_player.health.heal(_player.health.maximum * HEAL)
	EventBus.notice.emit("Последняя капля!", COLOR)
	var world := _player.get_parent()
	var here := _player.global_position
	for enemy in Targeting.in_radius(get_tree(), here, RADIUS):
		var away := enemy.global_position - here
		away.y = 0.0
		var damage := DAMAGE * _player.stats.spell_scale()
		var push := away.normalized() * PUSH + Vector3.UP * 4.0
		enemy.take_hit(_player.stats.blow(enemy, damage, push, here))
	Blast.play(world, here, Matter.Kind.BLOOD, COLOR, COLOR, RADIUS * 0.6)
	Fx.shockwave(world, here, COLOR, RADIUS)
	Guardian.surround(_player, Guardian.Kind.BLOOD, SHELTER, COLOR, COLOR)
	EventBus.impact.emit(here, 0.9)
