class_name EnemyData
extends Resource
## Описание типа врага. Поведение складывается из списка атак.

## Как существо передвигается, от этого зависит анимация.
enum Gait { WALK, HOVER, CRAWL, HOP }

## С этого радиуса тварь считается крупной и ходит только по широким проходам.
const BIG_RADIUS := 0.6

@export var id: StringName
@export var title := ""
@export var model: PackedScene
## Одна модель может служить существам разного размера.
@export var model_scale := 1.0
@export var gait := Gait.WALK
@export var color := Color(0.9, 0.08, 0.12)

@export_group("Тело")
@export var height := 1.9
@export var radius := 0.4
@export var health := 50.0
@export var speed := 4.0

@export_group("Бой")
@export var attacks: Array[EnemyAttack] = []

@export_group("Гибель")
## На кого распадается, если его убить, а не поглотить.
@export var split_into: EnemyData
@export var split_count := 2

@export_group("Награда")
## Способности, одну из которых получает поглотивший.
@export var abilities: Array[AbilityData] = []
@export var bonus_health := 0.0

@export_group("Появление")
## После скольких побед тип начинает появляться.
@export var unlock_kills := 0
@export var spawn_weight := 1.0


func is_big() -> bool:
	return radius >= BIG_RADIUS


## Сначала отдаёт то, чего у игрока ещё нет.
func pick_ability(inventory: AbilityInventory) -> AbilityData:
	var fresh := abilities.filter(
		func(ability: AbilityData) -> bool: return not inventory.knows(ability.id)
	)
	if not fresh.is_empty():
		return fresh.pick_random()
	return null if abilities.is_empty() else abilities.pick_random()
