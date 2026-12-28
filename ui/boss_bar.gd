class_name BossBar
extends ProgressBar
## Полоса здоровья босса с названием стадии.

var _boss: Boss

@onready var _label: Label = $Label
@onready var _traits: Label = $Traits


func _ready() -> void:
	hide()
	EventBus.boss_appeared.connect(_bind)
	EventBus.boss_stage_changed.connect(_refresh)
	EventBus.boss_defeated.connect(func(_defeated: Boss) -> void: hide())


func _bind(boss: Boss) -> void:
	# Прежний босс мог остаться жив, полоса показывает только нового.
	if is_instance_valid(_boss):
		_boss.health.changed.disconnect(_on_health)
	_boss = boss
	boss.health.changed.connect(_on_health)
	_on_health(boss.health.current, boss.health.maximum)
	_traits.text = ", ".join(
		boss.traits.map(func(habit: BossTrait) -> String: return habit.title())
	)
	_refresh(boss)
	show()


func _refresh(boss: Boss) -> void:
	var fame := "    ранг %d" % (boss.rank + 1) if boss.rank > 0 else ""
	_label.text = (
		"%s%s    стадия %d из %d" % [boss.data.title, fame, boss.stage + 1, boss.stage_count()]
	)


func _on_health(current: float, maximum: float) -> void:
	max_value = maximum
	value = current
