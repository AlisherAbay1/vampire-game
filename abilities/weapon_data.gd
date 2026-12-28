class_name WeaponData
extends Resource
## Оружие ближнего боя: когти или призванный клинок.

## По паре видов выбирается образец перековки (WeaponPattern). У выкованного оружия вид говорит,
## кем оно считается в следующий раз: так третье оружие всегда даёт что-то новое.
enum Kind { CLAWS, BLADE, SCYTHE, MACE, POLE }

@export var kind := Kind.CLAWS
@export var reach := 2.8
@export var half_angle_degrees := 66.0
@export var cooldown := 0.35
@export var push := 4.0
## Урон когтей. У клинка урон задаёт способность.
@export var damage := 20.0
@export var heal_on_hit := 2.0
@export var trail_color := Color(1.0, 0.12, 0.2, 0.8)
## Модель в правой руке, пусто для когтей.
@export var model: PackedScene
## Удары по порядку. Если продолжать бить, они складываются в серию.
@export var combo: Array[SwingData] = []
## Сколько можно ждать, не теряя серию.
@export var combo_window := 0.9
@export var swing_sound: StringName = &"claw_swing"
@export var hit_sound: StringName = &"hit_flesh"
@export var light_color := Color(1.0, 0.45, 0.12)
## Чем дымится клинок в руке. AUTO значит, что ничем.
@export var matter := Matter.Kind.AUTO
## От кулака до острия, в метрах: по нему в воздухе остаётся след.
@export var length := 1.0
## Бьёт обоими концами: каждый взмах задевает врага дважды.
@export var double_ended := false

## Такое же оружие в левой руке.
var offhand: WeaponData
## Две силы, из которых оно выковано: каждая светится на своей половине.
var halves: Array[AbilityData] = []
## Чужая природа поверх всего оружия.
var essences: Array[AbilityData] = []


func is_claws() -> bool:
	return model == null


## Сколько раз взмах задевает врага.
func cuts() -> int:
	return 2 if double_ended else 1


## Сколько длится серия и сколько полных ударов в секунду она наносит.
func combo_time() -> float:
	return cooldown * combo.size()


func rhythm() -> float:
	var blows := 0.0
	for swing in combo:
		blows += swing.power
	return blows * cuts() / combo_time()


## Цвет следа. У выкованного у каждой половины он свой.
func trail_tint(half := 0) -> Color:
	return trail_color if halves.is_empty() else Color(halves[half].color, trail_color.a)


## Два клинка бьют по очереди, а последний удар серии обоими сразу.
func swing_at(step: int) -> SwingData:
	var swing := combo[step % combo.size()]
	if offhand == null:
		return swing
	var last := is_last(step)
	if not last and step % 2 == 0:
		return swing
	var paired := swing if last else swing.mirrored()
	paired = paired.duplicate()
	paired.hand = SwingData.Hand.BOTH if last else SwingData.Hand.LEFT
	return paired


func is_last(step: int) -> bool:
	return step % combo.size() == combo.size() - 1
