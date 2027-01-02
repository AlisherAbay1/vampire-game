class_name HuntTrial
extends Trial
## Охота на наместника: крупную тварь с именем, свитой и знаменем. Дважды он отступает
## на другую улицу, оставив вместо себя стаю, и его надо догнать.

const GROWTH := 1.3
## Наместником бывает и тот, кого вампир на улицах ещё не встречал.
const FORESIGHT := 60
## Из стольких самых крепких выбирает случай.
const CANDIDATES := 4
const HEALTH := 900.0
const HEALTH_PER_RANK := 400.0
const RETREATS: Array[float] = [0.65, 0.35]
const RETREAT_SLACK := 0.01
const NEAR := 16.0
const FAR := 40.0
const REFUGES := 5
const TRICKS: Array[GDScript] = [
	preload("res://actors/enemies/habits/quill_habit.gd"),
	preload("res://actors/enemies/habits/dodge_habit.gd"),
	preload("res://actors/enemies/habits/devour_habit.gd"),
]
## Как бы ни был силён вампир, за один миг он отнимет не больше трети.
const WARD_DEPTH := 0.36
const WARD_REFILL := 0.09

var _quarry: Enemy
var _ward := WardHabit.create(WARD_DEPTH, WARD_REFILL)
var _name := ""
var _retreats := 0


func _ready() -> void:
	var data := _pick_data()
	_name = data.title
	_quarry = spawner.spawn(data, _street(NEAR, FAR))
	_quarry.is_quarry = true
	_quarry.adopt(BannerHabit.new())
	_quarry.adopt((TRICKS.pick_random() as GDScript).new())
	_quarry.adopt(_ward)
	_guard_retreat()
	_quarry.model.attack(&"roar", 1.0)
	EventBus.enemy_defeated.connect(_on_enemy_defeated)
	director.send_pack(3 + rank, _quarry.global_position)


func goal() -> String:
	return "Убей наместника: %s" % _name


func state() -> String:
	if not is_instance_valid(_quarry):
		return ""
	if _quarry.can_be_absorbed():
		return "Он на коленях: выпей его"
	return "До него %d м" % roundi(_quarry.global_position.distance_to(player.global_position))


func progress() -> float:
	return 1.0 - _quarry.health.share() if is_instance_valid(_quarry) else 1.0


func marks() -> Array[Node3D]:
	return _mark(_quarry)


func dismiss() -> void:
	if is_instance_valid(_quarry) and _quarry.is_alive():
		_quarry.perish()
	super()


func _physics_process(_delta: float) -> void:
	# Его могли унести со сцены, не победив: тогда охота тоже кончена.
	if not is_instance_valid(_quarry):
		_win()
	elif _retreats < RETREATS.size() and _quarry.health.share() <= _retreat_share():
		_retreat()


func _retreat() -> void:
	if not _quarry.states.is_in(&"Chase"):
		return
	_retreats += 1
	_guard_retreat()
	director.send_pack(2 + rank, _quarry.global_position)
	_vanish()
	_quarry.global_position = _refuge()
	_vanish()
	EventBus.notice.emit("Наместник отступил: догони!", COLOR)


## Пока он не отступил, сломить его нельзя: иначе раненный посреди замаха не успел бы уйти.
func _guard_retreat() -> void:
	var is_last := _retreats >= RETREATS.size()
	_ward.least = 0.0 if is_last else _retreat_share() - RETREAT_SLACK


## При какой доле здоровья он уйдёт. Чуть раньше, чем ослабеет.
func _retreat_share() -> float:
	return maxf(RETREATS[_retreats], _quarry.weak_share() + RETREAT_SLACK * 2.0)


## Самая далёкая от него из нескольких улиц: иначе он отступил бы на два шага.
func _refuge() -> Vector3:
	var from := _quarry.global_position
	var best := from
	for i in REFUGES:
		var place := _street(NEAR, FAR)
		if place.distance_squared_to(from) > best.distance_squared_to(from):
			best = place
	return best


func _vanish() -> void:
	Fx.pillar(get_parent(), _quarry.global_position, COLOR, Color.WHITE, 1.5, 20.0)
	Fx.shockwave(get_parent(), _quarry.global_position, COLOR, 6.0)


func _on_enemy_defeated(enemy: Enemy, _absorbed: bool) -> void:
	if enemy == _quarry:
		_win()


func _pick_data() -> EnemyData:
	var kills := director.session.kills + FORESIGHT
	var known := director.roster.filter(
		func(data: EnemyData) -> bool: return data.unlock_kills <= kills and not data.is_rooted()
	)
	known.sort_custom(func(a: EnemyData, b: EnemyData) -> bool: return a.health > b.health)
	var data: EnemyData = (known.slice(0, CANDIDATES).pick_random() as EnemyData).grown(GROWTH)
	data.health = maxf(data.health * 2.5, HEALTH + HEALTH_PER_RANK * rank) * (1.0 - mercy)
	data.blood *= 4.0
	# Распавшийся наместник оставил бы вместо победы двоих поменьше.
	data.split_into = null
	return data
