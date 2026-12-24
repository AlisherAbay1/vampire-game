class_name WeaponData
extends Resource
## Оружие ближнего боя: когти или призванный клинок.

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

## Второе оружие в левой руке и природа, которой горят оба. Их даёт слияние.
var offhand: WeaponData
var essences: Array[AbilityData] = []


func is_claws() -> bool:
	return model == null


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
