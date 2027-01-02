class_name EnemyAttack
extends Resource
## Базовая атака врага: когда годится и что делает после замаха.

## Кто не достаёт дальше этого, тот бьёт вплотную.
const CLOSE := 6.0

## Коронный приём объявляет себя на экране.
@export var title := ""
@export var min_distance := 0.0
@export var max_distance := 2.0
@export var damage := 8.0
@export var windup := 0.45
## Пауза после удара перед любой следующей атакой.
@export var cooldown := 1.2
## Через сколько секунд враг может повторить именно эту атаку. Остальные ему доступны.
@export var recharge := 0.0
## Чем больше, тем чаще враг выбирает эту атаку из подходящих.
@export var weight := 1.0
## Имя приёма из actors/enemies/animation/moves.
@export var pose: StringName = &"swing"
@export var statuses: Array[StatusEffect] = []
## Следующий удар серии: идёт сразу, если жертва не отошла.
@export var followup: EnemyAttack


func fits(distance: float) -> bool:
	return distance >= min_distance and distance <= max_distance


## Есть ли сейчас смысл в этой атаке.
func is_wanted(_enemy: Enemy) -> bool:
	return true


## Достаёт ли того, кто забрался на крышу.
func reaches_roofs() -> bool:
	return false


## Нужно ли видеть жертву, чтобы бить.
func needs_sight() -> bool:
	return true


## Годится ли тем, кто дерётся с монстрами.
func suits_thralls() -> bool:
	return true


## Сколько секунд после удара приём ещё идёт сам собой.
func aftermath() -> float:
	return 0.0


func is_close() -> bool:
	return max_distance < CLOSE


## Ранит ли сама. Призыв и лечение не ранят.
func is_harmful() -> bool:
	return true


func sound() -> StringName:
	return &"heavy_swing"


## Начало замаха: здесь можно предупредить жертву.
func prepare(_enemy: Enemy) -> void:
	pass


func strike(_enemy: Enemy) -> void:
	pass


func hit(enemy: Enemy, share := 1.0) -> Hit:
	var amount := damage * share * enemy.strength() * enemy.allegiance.damage_scale()
	var blow := Hit.new(amount, Vector3.ZERO, enemy.global_position)
	return blow.with_statuses(statuses).by(enemy, self)
