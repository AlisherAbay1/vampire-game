class_name PackMind
extends Node
## То, что толпа знает сообща: чья очередь бить, с какой стороны у вампира пусто, куда он
## бежит и чего все испугались. Где быть самому, каждый решает за себя (EnemyTactics).

enum Turn { CLOSE, RANGED }

## Кто ближе этого, тот уже участвует в драке и занимает свою сторону.
const ARENA := 15.0
const SECTORS := 12
const COUNT_TIME := 0.2
## Насколько неровно должна стоять толпа, чтобы кому-то стоило перейти: в долях ровной.
const UNEVEN := 1.0
const CROWDED := 1.7
## Сколько врагов бьют разом: пока вокруг почти никого и когда вокруг толпа.
const FEWEST_CLOSE := 4.0
const MOST_CLOSE := 7.0
const FEWEST_RANGED := 2.0
const MOST_RANGED := 6.0
const FULL_ARENA := 45.0
## Раненый огрызается и без очереди, но не больше стольких сверх неё.
const SPARE := 2
## Такая доля очереди достаётся тем, кого вампир не видит.
const BEHIND_SHARE := 0.34
const BEHIND := -0.2
## Быстрее этого вампир уже не идёт, а убегает.
const RUNNING := 4.0
## На рывок и на полёт мышью опережения не хватает.
const FASTEST := 11.0
const LOOK_AHEAD := 9.0
## В обход идут, если крюк не длиннее этого и не задевает самого вампира.
const LONGEST_ROUND := 2.0
const ROUND_MARGIN := 14.0
const CLEARANCE := 6.0
## На столько секунд вперёд прикидывают, где будет бегущий, когда обход кончится.
const CHASE_GUESS := 2.2
const ROUND_NEAR := 9.0
const ROUND_FAR := 15.0
## Дорогу в обход ищет один враг за столько секунд: поиск дорог недёшев.
const SCOUT_TIME := 0.07
## Силу замечают не дальше этого, и отскакивают от неё не больше стольких разом.
const WATCH := 32.0
const MOST_DODGERS := 2
## Гибель вожака видят дальше, чем то, как кого-то выпили.
const HORROR := 8.0
const LEADER_HORROR := 13.0
const LEADER_AWE := 1.6

## Насколько толпа хитра, от 0 до 1. Растёт с победами, задаёт режиссёр охоты.
var cunning := 0.0
## Сколько врагов сейчас дерётся с вампиром.
var crowd := 0

var _turns: Array[Dictionary] = [{}, {}]
var _clock := 0.0
var _count_left := 0.0
var _scout_left := 0.0
var _sides := PackedFloat32Array()
var _motion := Vector3.ZERO
## Куда вампир добежит, если не свернёт и не упрётся в стену.
var _heading := Vector3.ZERO

@onready var _spawner: EnemySpawner = get_parent()
@onready var _player: Player = _spawner.player


func _ready() -> void:
	_sides.resize(SECTORS)
	_player.caster.casted.connect(_on_casted)
	EventBus.enemy_defeated.connect(_on_enemy_defeated)


func _physics_process(delta: float) -> void:
	_clock += delta
	_scout_left -= delta
	var speed := Vector3(_player.velocity.x, 0, _player.velocity.z).limit_length(FASTEST)
	_motion = _motion.lerp(speed, minf(delta * 4.0, 1.0))
	for turns in _turns:
		for id: int in turns.keys():
			if turns[id].x <= _clock or not _can_strike(instance_from_id(id)):
				turns.erase(id)
	_count_left -= delta
	if _count_left <= 0.0:
		_count_left = COUNT_TIME
		_count()
		_look_ahead()


# --- Очередь ---


## Просит очередь на удар. Кто уже в очереди, тому её продлевают.
## angry: враг только что ранен и отвечает.
func take_turn(enemy: Enemy, kind: Turn, seconds: float, angry := false) -> bool:
	var turns := _turns[kind]
	var id := enemy.get_instance_id()
	var until := _clock + seconds
	if turns.has(id):
		turns[id].x = maxf(turns[id].x, until)
		return true
	if turns.size() >= limit(kind) + (SPARE if angry else 0):
		return false
	var is_behind := kind == Turn.CLOSE and _is_unseen(enemy)
	if is_behind and _count_behind(turns) >= ceili(limit(kind) * BEHIND_SHARE):
		return false
	turns[id] = Vector2(until, 1.0 if is_behind else 0.0)
	if is_behind:
		EventBus.enemy_crept_up.emit(enemy)
	return true


func has_turn(enemy: Enemy, kind: Turn) -> bool:
	return _turns[kind].has(enemy.get_instance_id())


func end_turn(enemy: Enemy, kind: Turn) -> void:
	_turns[kind].erase(enemy.get_instance_id())


## Сколько врагов могут бить одновременно.
func limit(kind: Turn) -> int:
	var fullness := minf(crowd / FULL_ARENA, 1.0)
	if kind == Turn.CLOSE:
		return roundi(lerpf(FEWEST_CLOSE, MOST_CLOSE, fullness))
	return roundi(lerpf(FEWEST_RANGED, MOST_RANGED, fullness))


## Сколько врагов бьют прямо сейчас.
func busy(kind: Turn) -> int:
	return _turns[kind].size()


## Погибший, ослабевший и уведённый место в очереди освобождают.
func _can_strike(enemy: Enemy) -> bool:
	return enemy != null and enemy.is_alive() and not enemy.can_be_absorbed()


func _count_behind(turns: Dictionary) -> int:
	var count := 0
	for turn: Vector2 in turns.values():
		count += int(turn.y)
	return count


func _is_unseen(enemy: Enemy) -> bool:
	var to := enemy.global_position - _player.global_position
	return to.normalized().dot(_player.look_forward()) < BEHIND


# --- Окружение ---


## В какую сторону обходить вампира, чтобы встать там, где своих меньше: 1 или -1.
## Ноль значит, что и здесь не тесно.
func emptier_side(at: Vector3) -> float:
	var own := _sector(at)
	var left := 0.0
	var right := 0.0
	for i in range(1, 5):
		left += _sides[(own + i) % SECTORS] / i
		right += _sides[posmod(own - i, SECTORS)] / i
	if absf(left - right) < maxf(_evenly() * UNEVEN, 0.75):
		return 0.0
	return 1.0 if left < right else -1.0


## Тесно ли на этой стороне по сравнению с остальными.
func is_crowded(at: Vector3) -> bool:
	return _sides[_sector(at)] > maxf(_evenly() * CROWDED, 1.0)


## Сколько врагов пришлось бы на каждую сторону, встань они ровно.
func _evenly() -> float:
	return float(crowd) / SECTORS


## Сколько врагов на этой стороне и рядом с ней.
func load_at(at: Vector3) -> float:
	var own := _sector(at)
	return _sides[own] + _sides[(own + 1) % SECTORS] + _sides[posmod(own - 1, SECTORS)]


func _sector(at: Vector3) -> int:
	var to := at - _player.global_position
	return posmod(floori(atan2(to.z, to.x) / TAU * SECTORS), SECTORS)


func _count() -> void:
	_sides.fill(0.0)
	crowd = 0
	for enemy in Targeting.all(get_tree()):
		if not is_same(enemy.target, _player) or enemy.can_be_absorbed():
			continue
		if enemy.global_position.distance_squared_to(_player.global_position) < ARENA * ARENA:
			crowd += 1
			_sides[_sector(enemy.global_position)] += 1.0


## Свободен ли разведчик: дорогу в обход ищут по одному.
func can_scout() -> bool:
	return _scout_left <= 0.0


## Улица сбоку или за спиной вампира, куда можно пройти, не столкнувшись с ним.
## INF значит, что в этот раз такой не нашлось.
func find_way_round(enemy: Enemy) -> Vector3:
	_scout_left = SCOUT_TIME
	var prey := _player.global_position
	var middle := destination()
	var from := enemy.global_position - middle
	from.y = 0.0
	var turn := randf_range(0.45, 0.9) * PI * (1.0 if randf() < 0.5 else -1.0)
	var out := from.normalized().rotated(Vector3.UP, turn) * randf_range(ROUND_NEAR, ROUND_FAR)
	var place := _spawner.city.nearest_street(middle + out)
	var way := _way_to(enemy, place)
	if way.is_empty() or way[-1].distance_to(place) > 2.5:
		return Vector3.INF
	var length := 0.0
	for i in way.size() - 1:
		length += way[i].distance_to(way[i + 1])
		var closest := Geometry3D.get_closest_point_to_segment(prey, way[i], way[i + 1])
		if closest.distance_to(prey) < CLEARANCE:
			return Vector3.INF
	return place if length < from.length() * LONGEST_ROUND + ROUND_MARGIN else Vector3.INF


## Где вампир будет к концу обхода: стоящий там же, а бегущий намного дальше.
func destination() -> Vector3:
	return _player.global_position + (_motion * CHASE_GUESS if is_prey_running() else Vector3.ZERO)


func _way_to(enemy: Enemy, place: Vector3) -> PackedVector3Array:
	if enemy.mover.airborne:
		return [enemy.global_position, place]
	var map := _spawner.city.navigation.map_for(enemy.data)
	return NavigationServer3D.map_get_path(map, enemy.global_position, place, true)


# --- Предвидение ---


## Скорость вампира без рывков и дрожи: по ней бьют на опережение.
func prey_motion() -> Vector3:
	return _motion


func is_prey_running() -> bool:
	return _motion.length() > RUNNING


## Где перехватить бегущего. Идущему шагом просто идут навстречу.
func meeting_point(distance: float) -> Vector3:
	return _player.global_position + _heading * clampf(distance / 14.0, 0.0, 1.0)


func _look_ahead() -> void:
	_heading = Vector3.ZERO
	if not is_prey_running() or not _player.is_on_floor():
		return
	var from := _player.center()
	var ray := PhysicsRayQueryParameters3D.create(
		from, from + _motion.normalized() * LOOK_AHEAD, Layers.WORLD
	)
	var wall := _player.get_world_3d().direct_space_state.intersect_ray(ray)
	_heading = ((wall.position if wall else ray.to) - from) * 0.85


# --- Испуг и осторожность ---


## Вампир применил силу: те, в кого она летит, могут успеть отскочить.
func _on_casted(ability: AbilityInstance) -> void:
	if not ability.data.deliveries.any(_can_be_dodged):
		return
	var eyes := _player.head.eyes()
	var look := _player.head.direction()
	var left := MOST_DODGERS
	for enemy in Targeting.all(get_tree()):
		var to := enemy.center() - eyes
		var along := to.dot(look)
		if along < 4.0 or along > WATCH:
			continue
		var aside := to - look * along
		if aside.length() < enemy.data.radius + 1.0 and enemy.tactics.sidestep(look, aside):
			left -= 1
			if left == 0:
				return


## Отскочить можно от того, что летит. От луча и удара с неба уже поздно.
func _can_be_dodged(delivery: AbilityDelivery) -> bool:
	return not delivery.is_vessel() and delivery.family() == AbilityDelivery.Family.SHOT


## Слабые духом бегут, увидев, как пьют соседа, а смерть вожака пугает многих.
func _on_enemy_defeated(enemy: Enemy, absorbed: bool) -> void:
	var is_leader := enemy.is_quarry or (enemy.data.temper != null and enemy.data.temper.hides)
	if not (absorbed or is_leader):
		return
	var reach := LEADER_HORROR if is_leader else HORROR
	for friend in Targeting.all(get_tree()):
		if friend != enemy and friend.global_position.distance_to(enemy.global_position) < reach:
			friend.tactics.frighten(LEADER_AWE if is_leader else 1.0)
