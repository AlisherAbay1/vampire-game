class_name Trial
extends Node3D
## Испытание печати. Чем оно отличается от других, решают наследники, а начинает
## и кончает его Conquest. Стоит там же, где печать.

signal won
signal lost(why: String)

const COLOR := Seal.GOLD
## С каждой неудачей испытание на столько легче, но не легче половины.
const MERCY := 0.15
const MOST_MERCY := 0.45

var spawner: EnemySpawner
var director: HuntDirector
var player: Player
## Сколько районов уже взято: каждый следующий отдают дороже.
var rank := 0
## Насколько испытание смягчилось после неудач, от 0 до MOST_MERCY.
var mercy := 0.0

var _is_over := false


func setup(hunt: HuntDirector, taken: int, failures: int) -> void:
	director = hunt
	spawner = hunt.spawner
	player = hunt.player
	rank = taken
	mercy = minf(failures * MERCY, MOST_MERCY)


## Что здесь делать, одной строкой.
func goal() -> String:
	return ""


## Где испытание сейчас: счёт, остаток времени или чего не хватает.
func state() -> String:
	return ""


## Доля пути до победы.
func progress() -> float:
	return 0.0


## Куда смотреть: на эти места указывают метки.
func marks() -> Array[Node3D]:
	return []


## Испытание кончилось, как бы ни кончилось: убрать за собой.
func dismiss() -> void:
	_is_over = true
	queue_free()


## Погибший уже ничего не выиграет и не проиграет, даже если время вышло в его пользу.
func _win() -> void:
	if not _is_over and not player.is_dead():
		_is_over = true
		won.emit()


func _lose(why: String) -> void:
	if not _is_over and not player.is_dead():
		_is_over = true
		lost.emit(why)


## Метка, если она нужна и то, на что она указывает, ещё здесь.
static func _mark(target: Variant, is_needed := true) -> Array[Node3D]:
	var found: Array[Node3D] = []
	if is_needed and is_instance_valid(target):
		found.append(target)
	return found


## Насколько игрок далеко по земле.
func _distance_to_player() -> float:
	var to := player.global_position - global_position
	return Vector2(to.x, to.z).length()


## Улица не ближе near и не дальше far от печати.
func _street(near: float, far: float) -> Vector3:
	var points := spawner.city.streets_around(global_position, near, far)
	return (
		spawner.city.nearest_street(global_position) if points.is_empty() else points.pick_random()
	)


## Стая, которую печать зовёт на помощь.
func _call_pack(count: int, near := 14.0, far := 30.0) -> void:
	director.send_pack(count, _street(near, far))
