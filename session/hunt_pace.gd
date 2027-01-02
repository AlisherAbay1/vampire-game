class_name HuntPace
extends Resource
## Темп охоты: сколько врагов вокруг, какими стаями и как часто они выходят.
## Со временем улицы наполняются, а с победами толпа становится всё гуще.

@export var start_count := 6
## Столько врагов бывает в начале партии, когда улицы наполнились.
@export var max_count := 24
## Раз в столько секунд предел врагов растёт на одного.
@export var growth_seconds := 9.0
## Насколько больше врагов бывает в разгар охоты.
@export var late_count := 36
## После стольких побед гуще уже не станет.
@export var full_kills := 800
@export_group("Стаи")
@export var spawn_interval := 0.8
@export var late_interval := 0.45
## Сколько врагов выходит разом в разгар охоты.
@export var late_pack := 7
@export_group("Босс")
## Сколько обычных врагов остаётся во время боя с боссом в начале и в разгар охоты.
@export var count_with_boss := 5
@export var late_count_with_boss := 12

@export_group("Плавность")
## Во сколько раз реже поздняя толпа, если компьютер совсем не успевает.
@export var thinnest := 0.4

## Сколько тянет компьютер, от 0 до 1. Задаёт Steadiness.
var capacity := 1.0


## Доля пути до самой густой толпы. Первые победы заметнее: корень растёт быстрее вначале.
func depth(kills: int) -> float:
	return sqrt(clampf(float(kills) / full_kills, 0.0, 1.0))


func limit(kills: int, elapsed: float) -> int:
	var usual := mini(start_count + int(elapsed / growth_seconds), max_count)
	return usual + int(late_count * depth(kills) * lerpf(thinnest, 1.0, capacity))


## Гуще толпа не бывает даже на испытании.
func most() -> int:
	return max_count + int(late_count * lerpf(thinnest, 1.0, capacity))


## Вместе с самим боссом.
func limit_with_boss(kills: int) -> int:
	return int(lerpf(count_with_boss, late_count_with_boss, depth(kills))) + 1


func interval(kills: int) -> float:
	return lerpf(spawn_interval, late_interval, depth(kills))


## Стаи бывают разными, от одиночки до самой большой.
func pack_size(kills: int, dice: RandomNumberGenerator) -> int:
	return dice.randi_range(1, 1 + int(late_pack * depth(kills)))
