class_name Companion
extends Node
## Спасённый сородич: дерётся рядом до конца ночи. Павший, он через время возвращается сам.

const KIN := preload("res://actors/enemies/data/fallen_vampire.tres")
const RETURN_TIME := 30.0
## Бьёт заметно слабее врага с тем же лицом: помощник не должен выиграть забег за игрока.
const STRENGTH := 0.3
## Крепчает вместе с врагами.
const REGENERATION := 0.03
const COLOR := Color(1.0, 0.25, 0.35)

var _necromancer: Necromancer
var _session: GameSession
var _body: Enemy
var _wait := 0.0


static func create(player: Player, session: GameSession, at: Vector3) -> Companion:
	var companion := Companion.new()
	companion._necromancer = player.necromancer
	companion._session = session
	companion._come.call_deferred(at)
	return companion


func is_here() -> bool:
	return is_instance_valid(_body) and not _body.is_dead()


func _physics_process(delta: float) -> void:
	if is_here():
		_body.health.heal(_body.health.maximum * REGENERATION * delta)
		_wait = RETURN_TIME
		return
	_wait -= delta
	var player := _necromancer.owner as Player
	if _wait <= 0.0 and not player.is_dead():
		_come(player.global_position + player.global_basis.z * 2.0)
		EventBus.notice.emit("Сородич вернулся", COLOR)


func _come(at: Vector3) -> void:
	_wait = RETURN_TIME
	var data: EnemyData = KIN.duplicate()
	data.title = "Сородич"
	_body = _necromancer.serve(data, at, INF, STRENGTH * _session.toughness())
