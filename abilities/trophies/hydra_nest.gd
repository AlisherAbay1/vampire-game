class_name HydraNestWork
extends Working
## Гнездо гидры: из топи поднимаются змеиные головы. Ближних кусают, в дальних плюют ядом,
## а на месте каждого погибшего рядом врага из гнезда вырастают две новые.

const BONES := 12
const NECK := 0.3
const FIRST_HEADS := 3
const RING := 1.5
const POOL := 3.4
const LUNGE := 26.0
const RETURN := 9.0
const PAUSE := 0.7
const SPIT := 0.24
## Во сколько раз дальше укуса долетает плевок.
const SPIT_REACH := 2.4


class Head:
	var skull: Node3D
	var neck: SerpentBody
	var root := Vector3.ZERO
	var tip := Vector3.ZERO
	var prey: Enemy
	var rest := 0.0
	var phase := 0.0
	var born := 0.0


var _heads: Array[Head] = []
var _venom := Volley.new()


func _begin() -> void:
	global_position = ground(ahead(6.5))
	mourn()
	_venom.speed = 20.0
	_venom.on_land = _on_venom_landed
	add_child(_venom)
	_spill_swamp()
	for i in mini(FIRST_HEADS, spec.amount):
		_grow_head()
	burst(global_position, spec.size)


## Топь, из которой растут шеи.
func _spill_swamp() -> void:
	var pool := ZoneLook.puddle(POOL, color(), accent())
	pool.position.y = 0.08
	pool.scale = Vector3(0.1, 1.0, 0.1)
	add_child(pool)
	pool.create_tween().tween_property(pool, "scale", Vector3.ONE, 0.4)
	lamp(self, 8.0)


func _grow_head() -> void:
	if _heads.size() >= spec.amount:
		return
	var index := _heads.size()
	var head := Head.new()
	var skin := SerpentLook.skin(matter_of(index), color_of(index), color_of(index + 1))
	var angle := index * 2.4
	head.root = Vector3(cos(angle), 0, sin(angle)) * RING * (0.35 + 0.65 * (index % 3) * 0.5)
	head.tip = global_position + head.root + Vector3.DOWN
	head.phase = angle
	head.rest = 0.5 + randf() * 0.4
	head.born = age
	head.skull = SerpentLook.head(color_of(index + 1), skin)
	head.skull.scale = Vector3.ONE * spec.size * 0.24
	add_child(head.skull)
	head.neck = SerpentBody.new()
	head.neck.material_override = skin
	add_child(head.neck)
	_heads.append(head)


func _work(delta: float) -> void:
	for grave in fresh_graves(global_position, spec.reach * 1.5):
		spark(grave + Vector3.UP * 0.5, 1.2, _heads.size())
		_grow_head()
		_grow_head()
	for i in _heads.size():
		var head := _heads[i]
		head.rest -= delta
		if is_instance_valid(head.prey) and not head.prey.is_dead():
			_lunge(head, i, delta)
		else:
			_sway(head, delta)
			if head.rest <= 0.0:
				_choose(head, i)
		_bend(head)


## Покачивается над гнездом и высматривает жертву. Под конец головы уходят обратно в топь.
func _sway(head: Head, delta: float) -> void:
	var out := head.root.normalized()
	var high := spec.size * (0.85 + 0.12 * sin(age * 2.2 + head.phase))
	if spec.duration - age < 0.5:
		high = -1.0
	var side := out.cross(Vector3.UP) * sin(age * 1.7 + head.phase) * 0.6
	var seat := global_position + head.root + out * spec.size * 0.35 + side + Vector3.UP * high
	head.tip = head.tip.lerp(seat, minf(delta * RETURN, 1.0))
	var watched := quarry(head.tip, spec.reach * SPIT_REACH)
	_face(head, watched.center() if watched else head.tip + out * 3.0, delta)


func _choose(head: Head, index: int) -> void:
	var prey := quarry(global_position, spec.reach * SPIT_REACH)
	if prey == null:
		return
	var near := foes(global_position, spec.reach)
	if not near.is_empty():
		head.prey = near[index % near.size()]
		return
	head.rest = PAUSE * 1.5
	_venom.launch(orb(SPIT, index), head.skull.global_position, prey, index)


func _lunge(head: Head, index: int, delta: float) -> void:
	var goal := head.prey.center()
	head.tip = head.tip.move_toward(goal, LUNGE * delta)
	_face(head, goal + (goal - head.tip).normalized(), delta * 3.0)
	if head.tip.distance_to(goal) > 0.5 + head.prey.data.radius:
		return
	hit(head.prey, 1.0, (goal - global_position).normalized() * 4.0)
	spark(goal, 1.1, index)
	head.prey = null
	head.rest = PAUSE * randf_range(0.8, 1.3)


func _on_venom_landed(_prey: Enemy, at: Vector3, index: int) -> void:
	spark(at, 1.5, index)
	hit_area(at, 1.8, 0.8, 2.0)


func _face(head: Head, at: Vector3, delta: float) -> void:
	head.skull.global_position = head.tip
	var way := at - head.tip
	if way.length() < 0.1 or absf(way.normalized().y) > 0.98:
		return
	var turn := Quaternion(Basis.looking_at(way))
	var now := Quaternion(head.skull.global_basis.orthonormalized())
	var size := head.skull.scale
	head.skull.global_basis = Basis(now.slerp(turn, minf(delta * 8.0, 1.0)))
	head.skull.scale = size


## Шея дугой: из топи вверх и вперёд к голове.
func _bend(head: Head) -> void:
	var root := head.root
	var tip := head.tip - global_position
	var back := head.skull.global_basis.z.normalized()
	var knee := root + Vector3.UP * spec.size * 1.1 + back * 0.4
	var spine: PackedVector3Array = []
	var girth: PackedFloat32Array = []
	for i in BONES:
		var share := float(i) / (BONES - 1)
		var near := tip.lerp(tip + back * spec.size * 0.5, share)
		spine.append(
			near.lerp(knee, share).lerp(knee.lerp(root + Vector3.DOWN * 0.4, share), share)
		)
		girth.append(NECK * spec.size * 0.33 * lerpf(0.8, 1.5, share))
	head.neck.bend(spine, girth)


func _finish() -> void:
	burst(global_position, spec.size * 1.3)
	EventBus.impact.emit(global_position, 0.8)
	hit_area(global_position, spec.size * 1.6, 0.8 * _heads.size(), 9.0)
