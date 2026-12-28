class_name HuntFrenzy
extends Node
## Азарт охоты: после каждой череды побед вампир на несколько секунд быстрее и сильнее.

const BUFF := &"hunt_frenzy"
const TIME := 8.0
const SPEED := 1.25
const DAMAGE := 1.5
## Сколько побед нужно на первом уровне и насколько меньше на каждом следующем.
const KILLS := 40
const KILLS_PER_RANK := 6
const COLOR := Color(1.0, 0.3, 0.1)
const GLOW := Color(1.0, 0.75, 0.3)

var _streak := 0

@onready var _player: Player = owner


func _ready() -> void:
	EventBus.enemy_defeated.connect(_on_enemy_defeated.unbind(2))


func _on_enemy_defeated() -> void:
	var rank := int(Profile.bonus(UpgradeData.Effect.HUNT_FRENZY))
	if rank == 0 or _player.is_dead():
		return
	_streak += 1
	if _streak < KILLS - KILLS_PER_RANK * (rank - 1):
		return
	_streak = 0
	_player.buffs.apply(BUFF, TIME, SPEED, DAMAGE)
	Guardian.surround(_player, Guardian.Kind.FLAME, TIME, COLOR, GLOW)
	EventBus.notice.emit("Азарт охоты!", COLOR)
