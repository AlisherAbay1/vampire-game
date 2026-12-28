class_name AbilityData
extends Resource
## Описание способности. Что именно происходит, решают deliveries (стратегии),
## поэтому новая способность обычно не требует кода, только файла в abilities/data.

enum School { MAGIC, BLADE, BODY }
## Жест, которым вампир применяет способность.
enum Gesture { PUSH, RAISE, SLAM, SWEEP, GRASP }
## Стихия. У слияния их две, и каждый его удар несёт прикосновение обеих (ElementTouch).
enum Element { FIRE, WATER, LIGHTNING, EARTH, WIND, BLOOD, SHADOW, STEEL, SPIRIT, DEATH }

## До этого уровня растёт обычная способность. С него же открывается слияние.
const LEVELS_PER_RANK := 20
const DAMAGE_PER_LEVEL := 0.25

@export var id: StringName
@export var title := ""
@export_multiline var description := ""
@export var school := School.MAGIC
@export var element := Element.SPIRIT
## Из чего сделаны эффекты. AUTO берёт стихию; вода, яд и чёрное пламя указаны отдельно.
@export var matter := Matter.Kind.AUTO
@export var color := Color.WHITE
## Из чего сделаны отсветы: у слияния это природа второй силы.
@export var accent_matter := Matter.Kind.AUTO
## Второй цвет эффектов. Прозрачный значит, что цвет один.
@export var accent := Color.TRANSPARENT
@export var gesture := Gesture.PUSH
@export var sound: StringName = &"cast_magic"
@export var damage := 40.0
## Перезарядка начинается, когда действие закончилось.
@export var cooldown := 3.0
## Какая доля урона возвращается здоровьем.
@export_range(0.0, 1.0) var life_steal := 0.0
## Из чего складывается имя слияния: «Клык» + «чёрного пламени».
@export var noun := ""
@export var essence := ""
## Сила босса: никто, кроме него, её не отдаст. В слиянии с обычной силой остаётся собой.
@export var is_trophy := false
@export var is_fusion := false
## Сколько раз сливали: 0 у обычных, 1 у первого слияния.
@export var rank := 0
## Чьи прикосновения несёт каждый удар слияния.
@export var touches: Array[Element] = []
## Из каких способностей слито.
@export var parts: Array[StringName] = []
@export var deliveries: Array[AbilityDelivery] = []
@export var statuses: Array[StatusEffect] = []


## Составные части, для обычной способности это она сама.
func all_parts() -> Array[StringName]:
	if parts.is_empty():
		return [id]
	return parts.duplicate()


func second_color() -> Color:
	return color if accent.a == 0.0 else accent


func second_matter() -> Matter.Kind:
	return Matter.of(self) if accent_matter == Matter.Kind.AUTO else accent_matter


## Предел уровня. У слитых он выше, поэтому им есть куда расти.
func level_cap() -> int:
	return LEVELS_PER_RANK * (rank + 1)


func damage_at(level: int) -> float:
	return damage * (1.0 + DAMAGE_PER_LEVEL * (level - 1))


## Сколько секунд способность действует после применения.
func active_time() -> float:
	var time := 0.0
	for delivery in deliveries:
		time = maxf(time, delivery.active_time())
	return time
