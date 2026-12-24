class_name AbilityData
extends Resource
## Описание способности. Что именно происходит, решают deliveries (стратегии),
## поэтому новая способность обычно не требует кода, только файла в abilities/data.

enum School { MAGIC, BLADE, BODY }

const MAX_LEVEL := 20
const DAMAGE_PER_LEVEL := 0.25

@export var id: StringName
@export var title := ""
@export_multiline var description := ""
@export var school := School.MAGIC
@export var color := Color.WHITE
@export var damage := 40.0
## Перезарядка начинается, когда действие закончилось.
@export var cooldown := 3.0
## Какая доля урона возвращается здоровьем.
@export_range(0.0, 1.0) var life_steal := 0.0
## Из чего складывается имя слияния: «Клык» + «чёрного пламени».
@export var noun := ""
@export var essence := ""
@export var is_fusion := false
@export var deliveries: Array[AbilityDelivery] = []
@export var statuses: Array[StatusEffect] = []


func damage_at(level: int) -> float:
	return damage * (1.0 + DAMAGE_PER_LEVEL * (level - 1))


## Сколько секунд способность действует после применения.
func active_time() -> float:
	var time := 0.0
	for delivery in deliveries:
		time = maxf(time, delivery.active_time())
	return time
