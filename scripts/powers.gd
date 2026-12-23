class_name Powers
## Силы, которые вампир может забрать у врагов.
## Чтобы добавить новую: опишите её здесь, выдайте типу врага в enemy.gd
## и реализуйте применение в player.gd (_use_power).

const FIRE := &"fire"
const DASH := &"dash"
const SLAM := &"slam"
const SWORD := &"sword"
const FROST := &"frost"
const LIGHTNING := &"lightning"
const BLOOD := &"blood"

## Порядок ячеек на экране и клавиш 1-7.
const ORDER: Array[StringName] = [FIRE, DASH, SLAM, SWORD, FROST, LIGHTNING, BLOOD]

const DATA := {
	FIRE: {"name": "Огненный шар", "color": Color(1.0, 0.42, 0.08), "cooldown": 1.6, "damage": 40.0},
	DASH: {"name": "Рывок", "color": Color(0.15, 0.75, 1.0), "cooldown": 1.8, "damage": 35.0},
	SLAM: {"name": "Удар по земле", "color": Color(0.45, 1.0, 0.3), "cooldown": 4.0, "damage": 45.0},
	# Меч горит duration секунд, перезарядка начинается, когда он погас.
	SWORD: {"name": "Огненный меч", "color": Color(1.0, 0.3, 0.05), "cooldown": 10.0, "damage": 50.0, "duration": 10.0},
	FROST: {"name": "Ледяная волна", "color": Color(0.45, 0.85, 1.0), "cooldown": 7.0, "damage": 30.0},
	LIGHTNING: {"name": "Цепная молния", "color": Color(0.7, 0.5, 1.0), "cooldown": 3.5, "damage": 45.0},
	BLOOD: {"name": "Кровавая буря", "color": Color(1.0, 0.08, 0.25), "cooldown": 14.0, "damage": 30.0},
}

const MAX_LEVEL := 20


## Каждый следующий уровень силы добавляет 25% урона.
static func damage(id: StringName, level: int) -> float:
	return DATA[id].damage * (1.0 + 0.25 * (level - 1))
