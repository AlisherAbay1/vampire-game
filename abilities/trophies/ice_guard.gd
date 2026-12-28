class_name IceGuardWork
extends Working
## Гвардия королевы: строй ледяных всадников встаёт из мостовой, скачет сквозь толпу до конца
## улицы, разворачивается, возвращается и разбивается вдребезги на том же месте.

const MODEL := preload("res://assets/models/headless.glb")
const LANE := 2.3
const RISE := 0.45
const DEPTH := 3.2
const TRAMPLE := 1.7
const TOSS := 9.0
const TURNING := 0.35
const SPEED := 17.0


class Rider:
	var body: Node3D
	var way := Vector3.FORWARD
	var run := 0.0
	var rest := 0.0
	var is_returning := false


var _riders: Array[Rider] = []
var _way := Vector3.FORWARD


func _begin() -> void:
	_way = context.forward()
	global_position = ground(ahead(3.5))
	var side := _way.cross(Vector3.UP)
	for i in spec.amount:
		var at := global_position + side * (i - (spec.amount - 1) * 0.5) * LANE
		if is_walled(global_position + Vector3.UP, at + Vector3.UP):
			continue
		_mount(ground(at), i)
	Crystals.grow(world(), global_position, color(), spec.amount * LANE * 0.5, 30)
	Fx.shockwave(world(), global_position, color(), spec.amount * LANE * 0.6, accent())


func _mount(at: Vector3, index: int) -> void:
	var rider := Rider.new()
	rider.body = Node3D.new()
	rider.body.top_level = true
	add_child(rider.body)
	var figure: Node3D = MODEL.instantiate()
	rider.body.add_child(figure)
	var ice := FxMaterials.ice(color_of(index))
	for part: MeshInstance3D in figure.find_children("*", "MeshInstance3D", true, false):
		part.material_override = ice
		part.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	rider.body.add_child(Puffs.trail(Puffs.smoke_mesh(0.7, Blast.MIST, 0.4), 12, 0.7, 0.5))
	rider.way = _way
	rider.rest = RISE + (index % 3) * 0.06
	rider.body.global_position = at + Vector3.DOWN * DEPTH
	rider.body.basis = Basis.looking_at(_way)
	_riders.append(rider)


func _work(delta: float) -> void:
	for i in _riders.size():
		var rider := _riders[i]
		if is_instance_valid(rider.body):
			_ride(rider, i, delta)


func _ride(rider: Rider, index: int, delta: float) -> void:
	var body := rider.body
	rider.rest -= delta
	if age < RISE + 0.12:
		body.position.y = move_toward(body.position.y, global_position.y, DEPTH / RISE * delta)
	if rider.rest > 0.0:
		return
	var next := body.global_position + rider.way * SPEED * delta
	var chest := Vector3.UP * 1.2
	if is_walled(body.global_position + chest, next + chest + rider.way):
		rider.run = _lane_length()
	rider.run += SPEED * delta
	if rider.run >= _lane_length():
		_turn(rider, index)
		return
	var gallop := age * 13.0 + index
	next.y = ground(Vector3(next.x, body.global_position.y, next.z)).y + absf(sin(gallop)) * 0.3
	body.global_position = next
	body.basis = Basis.looking_at(rider.way) * Basis(Vector3.RIGHT, sin(gallop * 2.0) * 0.1)
	for enemy in foes(next + Vector3.UP, TRAMPLE):
		if graze(enemy, 1.0, rider.way * TOSS + Vector3.UP * 3.0, 0.5):
			spark(enemy.center(), 1.0, index)


## Сколько всадник успевает проскакать в одну сторону.
func _lane_length() -> float:
	return minf(spec.reach, SPEED * (spec.duration * 0.5 - RISE))


## В конце улицы всадник разворачивается, а вернувшись, рассыпается.
func _turn(rider: Rider, index: int) -> void:
	if rider.is_returning:
		_shatter(rider, index)
		return
	rider.is_returning = true
	rider.run = 0.0
	rider.rest = TURNING
	rider.way = -rider.way
	rider.body.basis = Basis.looking_at(rider.way)


func _shatter(rider: Rider, index: int) -> void:
	var at := rider.body.global_position
	rider.body.queue_free()
	spark(at + Vector3.UP, 2.2, index)
	Crystals.grow(world(), ground(at), color_of(index), 2.4, 9)
	EventBus.impact.emit(at, 0.4)
	hit_area(at, 3.0, 1.6, 8.0)


func _finish() -> void:
	for i in _riders.size():
		if is_instance_valid(_riders[i].body):
			_shatter(_riders[i], i)
