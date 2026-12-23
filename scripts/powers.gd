class_name Powers
## Силы, которые вампир может забрать у врагов.
## Чтобы добавить новую: опишите её здесь, выдайте типу врага в enemy.gd
## и реализуйте применение в player.gd (_use_power).

const FIRE := &"fire"
const DASH := &"dash"
const SLAM := &"slam"

## Порядок ячеек на экране и клавиш 1, 2, 3.
const ORDER: Array[StringName] = [FIRE, DASH, SLAM]

const DATA := {
	FIRE: {"name": "Огненный шар", "color": Color(1.0, 0.42, 0.08), "cooldown": 1.6, "damage": 40.0},
	DASH: {"name": "Рывок", "color": Color(0.15, 0.75, 1.0), "cooldown": 1.8, "damage": 35.0},
	SLAM: {"name": "Удар по земле", "color": Color(0.45, 1.0, 0.3), "cooldown": 4.0, "damage": 45.0},
}

const MAX_LEVEL := 5


## Каждый следующий уровень силы добавляет 25% урона.
static func damage(id: StringName, level: int) -> float:
	return DATA[id].damage * (1.0 + 0.25 * (level - 1))
