class_name SwingData
extends Resource
## Один удар из серии: как идёт рука и насколько он силён.

enum Hand { RIGHT, LEFT, BOTH }
## WHIRL: рука на месте, а оружие крутится в кисти и бьёт всех вокруг.
enum Kind { SLASH, THRUST, WHIRL }

@export var hand := Hand.RIGHT
@export var kind := Kind.SLASH
## Наклон дуги: 0 вдоль горизонта, 90 сверху вниз.
@export var roll_degrees := 0.0
## Углы дуги от взгляда: плюс справа (или сверху), минус слева (или снизу).
## У вращения это путь самого оружия, он бывает больше полного круга.
@export var from_degrees := 75.0
@export var to_degrees := -75.0
@export var duration := 0.42
## Доля времени, когда удар достигает цели.
@export var contact := 0.32

## Во сколько раз оружие вытягивается в этом ударе: столп растёт, цепь разматывается.
@export var stretch := 1.0

@export_group("Сила")
@export var power := 1.0
@export var push_scale := 1.0
## Рывок вперёд вместе с ударом, м/с.
@export var lunge := 0.0
## Насколько удар тяжёлый: тряска камеры и задержка кадра.
@export var weight := 0.3


## Тот же удар другой рукой.
func mirrored() -> SwingData:
	var other: SwingData = duplicate()
	other.roll_degrees = -roll_degrees
	other.from_degrees = -from_degrees
	other.to_degrees = -to_degrees
	return other


func contact_time() -> float:
	return duration * contact
