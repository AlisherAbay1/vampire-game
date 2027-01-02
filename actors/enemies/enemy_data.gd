class_name EnemyData
extends Resource
## Описание типа врага. Поведение складывается из списка атак.

## Как существо передвигается, от этого зависит анимация.
enum Gait { WALK, HOVER, CRAWL, HOP, HOUND, FLY, SLITHER, CENTAUR }

## Где существо может пройти: по улицам, ещё и по стенам или по воздуху.
enum Travel { GROUND, WALLS, AIR }

## С этого радиуса тварь считается крупной и ходит только по широким проходам.
const BIG_RADIUS := 0.6
## Столько побед после знакомства тварь встречается в полную силу.
const FRESH_KILLS := 60.0
## Насколько круто старые типы вытесняются новыми.
const STALENESS := 1.5
## Крупнее взрыв природы закрыл бы улицу целиком.
const MAX_ERUPTION := 4.5

@export var id: StringName
@export var title := ""
@export var model: PackedScene
## Одна модель может служить существам разного размера.
@export var model_scale := 1.0
@export var gait := Gait.WALK
@export var color := Color(0.9, 0.08, 0.12)
## Существо приходит только на зов вампира.
@export var is_called := false

@export_group("Тело")
@export var height := 1.9
@export var radius := 0.4
@export var health := 50.0
@export var speed := 4.0
@export var travel := Travel.GROUND
## На сколько метров выше игрока держится летун.
@export var flight_height := 0.6

@export_group("Бой")
@export var attacks: Array[EnemyAttack] = []
## Как ведёт себя на охоте, из actors/enemies/mind/tempers. Без нрава идёт напрямик.
@export var temper: Temper
## Повадки помимо ударов, из actors/enemies/habits.
@export var habits: Array[GDScript] = []

@export_group("Гибель")
## На кого распадается, если его убить, а не поглотить.
@export var split_into: EnemyData
@export var split_count := 2
## Что брызжет из ран.
@export var blood_color := Fx.BLOOD

@export_group("Награда")
## Способности, одну из которых получает поглотивший.
@export var abilities: Array[AbilityData] = []
@export var bonus_health := 0.0
## Сколько крови в жертве: утоляет жажду и идёт в копилку между забегами.
@export var blood := 6.0

@export_group("Появление")
## После скольких побед тип начинает появляться.
@export var unlock_kills := 0
@export var spawn_weight := 1.0

## Природа способностей, которой пропитан слуга: главная и последняя из добавленных.
var essence: AbilityData
var accent_essence: AbilityData


func second_color() -> Color:
	return essence.second_color() if essence else Color.WHITE


func matter() -> Matter.Kind:
	return Matter.of(essence) if essence else Matter.Kind.ENERGY


## Удар пропитанного существа взрывается его природой, у обычного ничего не происходит.
func erupt(world: Node, at: Vector3, reach: float) -> void:
	if essence:
		var radius := minf(reach, MAX_ERUPTION)
		Blast.play(world, at + Vector3.UP, matter(), essence.color, essence.second_color(), radius)


## Такое же существо, только крупнее. Тело растёт вместе с видом: иначе удары проходили бы
## сквозь то, что видно.
func grown(factor: float) -> EnemyData:
	var bigger: EnemyData = duplicate()
	bigger.essence = essence
	bigger.accent_essence = accent_essence
	bigger.model_scale *= factor
	bigger.height *= factor
	bigger.radius *= factor
	return bigger


## Прикован к месту: сам не ходит, и сдвинуть его нельзя.
func is_rooted() -> bool:
	return speed <= 0.0


func is_big() -> bool:
	return radius >= BIG_RADIUS


## Насколько часто появляется после стольких побед: слабые уступают место сильным насовсем.
func spawn_chance(kills: int) -> float:
	var freshness := minf((unlock_kills + FRESH_KILLS) / maxf(kills, 1.0), 1.0)
	return spawn_weight * pow(freshness, STALENESS)


## Достанет ли существо того, кто стоит на крыше.
func reaches_roofs() -> bool:
	if travel != Travel.GROUND:
		return true
	return attacks.any(func(attack: EnemyAttack) -> bool: return attack.reaches_roofs())


## Сначала отдаёт то, чего у игрока ещё нет.
func pick_ability(inventory: AbilityInventory) -> AbilityData:
	var fresh := abilities.filter(
		func(ability: AbilityData) -> bool: return not inventory.knows(ability.id)
	)
	if not fresh.is_empty():
		return fresh.pick_random()
	return null if abilities.is_empty() else abilities.pick_random()
