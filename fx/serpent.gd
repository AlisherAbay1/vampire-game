class_name Serpent
extends Node3D
## Дракон из воды или огня. Голова ведёт, тело повторяет её путь.
## О касаниях сообщает через on_touch, в конце жизни взрывается через on_burst.

const SEGMENTS := 30
## Расстояние между сегментами в долях размера.
const SPACING := 0.42
const TURN := 3.4
const SIGHT := 34.0
const TOUCH_TIME := 0.35

var velocity := Vector3.ZERO
var size := 1.0
var lifetime := 4.0
var color := Color.WHITE
var accent := Color.WHITE
## on_touch(enemy: Enemy)
var on_touch: Callable
## on_burst(point: Vector3)
var on_burst: Callable

var _time := 0.0
var _touch_left := 0.0
var _path: PackedVector3Array = []
var _head: Node3D
var _body: MultiMesh


func _ready() -> void:
	_path.append(global_position)
	_head = _build_head()
	add_child(_head)
	add_child(_build_body())
	var light := OmniLight3D.new()
	light.light_color = color
	light.light_energy = 2.5
	light.omni_range = 9.0
	_head.add_child(light)


func _physics_process(delta: float) -> void:
	_time += delta
	_steer(delta)
	var next := global_position + velocity * delta
	if _time >= lifetime or not Targeting.is_clear(get_world_3d(), global_position, next):
		_burst()
		return
	global_position = next
	_follow()
	_touch_left -= delta
	if _touch_left <= 0.0:
		_touch_left = TOUCH_TIME
		for enemy in Targeting.in_radius(get_tree(), global_position, size * 1.6):
			on_touch.call(enemy)
			Fx.splash(get_parent(), enemy.center(), color, 12)


func _steer(delta: float) -> void:
	var dir := velocity.normalized()
	var enemy := Targeting.nearest(get_tree(), global_position + dir * 6.0, SIGHT)
	if enemy:
		var wanted := (enemy.center() - global_position).normalized()
		if dir.angle_to(wanted) > 0.02:
			dir = dir.slerp(wanted, minf(TURN * delta / dir.angle_to(wanted), 1.0))
	velocity = dir * velocity.length()
	if absf(dir.y) < 0.98:
		_head.look_at(global_position + dir)
	_head.rotation.z = sin(_time * 5.0) * 0.3


## Тело тянется по следу головы, покачиваясь волной.
func _follow() -> void:
	if _path[-1].distance_to(global_position) > 0.12:
		_path.append(global_position)
	var spacing := size * SPACING
	var index := _path.size() - 1
	var at := global_position
	var left := spacing
	for i in SEGMENTS:
		while index >= 0 and at.distance_to(_path[index]) < left:
			left -= at.distance_to(_path[index])
			at = _path[index]
			index -= 1
		if index >= 0:
			at = at.move_toward(_path[index], left)
		left = spacing
		var share := float(i) / SEGMENTS
		var girth := size * (0.95 - share * 0.8) * (1.0 if index >= 0 else 0.0)
		var sway := Vector3.UP * sin(_time * 7.0 - i * 0.55) * size * 0.45 * share
		_body.set_instance_transform(
			i, Transform3D(Basis.from_scale(Vector3.ONE * girth), at + sway - global_position)
		)


func _burst() -> void:
	Fx.burst(get_parent(), global_position, color, size * 4.0, 0.5)
	Fx.shockwave(get_parent(), global_position, color, size * 5.0, accent)
	Fx.splash(get_parent(), global_position, color, 40)
	EventBus.impact.emit(global_position, 0.7)
	on_burst.call(global_position)
	queue_free()


func _build_body() -> MultiMeshInstance3D:
	_body = MultiMesh.new()
	_body.transform_format = MultiMesh.TRANSFORM_3D
	_body.mesh = FxMaterials.ball()
	_body.instance_count = SEGMENTS
	for i in SEGMENTS:
		_body.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3.ZERO), Vector3.ZERO))
	var node := MultiMeshInstance3D.new()
	node.multimesh = _body
	node.material_override = FxMaterials.energy(color, 1.6, 0.55)
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	node.custom_aabb = AABB(Vector3.ONE * -30.0, Vector3.ONE * 60.0)
	return node


## Пасть, рога, усы и горящие глаза. Морда смотрит вдоль -Z.
func _build_head() -> Node3D:
	var head := Node3D.new()
	var skin := FxMaterials.energy(color, 2.0, 0.8)
	var bright := FxMaterials.glow(accent, 3.0)
	_blob(head, Vector3.ZERO, Vector3(1.0, 0.9, 1.3), skin)
	_blob(head, Vector3(0, 0.12, -0.85), Vector3(0.62, 0.36, 1.1), skin)
	_blob(head, Vector3(0, -0.32, -0.7), Vector3(0.5, 0.2, 0.95), skin)
	for side: float in [-1.0, 1.0]:
		_blob(head, Vector3(0.33 * side, 0.3, -0.42), Vector3.ONE * 0.2, bright)
		_spike(head, Vector3(0.3 * side, 0.5, 0.45), Vector3(0.9, 0, -0.25 * side), 1.3, bright)
		_spike(head, Vector3(0.6 * side, 0.05, 0.5), Vector3(1.2, 0, -0.9 * side), 0.8, skin)
		for tooth in 3:
			var at := Vector3(0.2 * side, -0.1, -0.7 - tooth * 0.22)
			_spike(head, at, Vector3(PI, 0, 0), 0.24, bright)
	head.scale = Vector3.ONE * size
	return head


func _blob(parent: Node3D, at: Vector3, extents: Vector3, material: Material) -> void:
	_part(parent, FxMaterials.ball(), at, material).scale = extents


func _spike(
	parent: Node3D, at: Vector3, angles: Vector3, length: float, material: Material
) -> void:
	var cone := CylinderMesh.new()
	cone.top_radius = 0.0
	cone.bottom_radius = length * 0.13
	cone.height = length
	cone.radial_segments = 6
	cone.rings = 1
	_part(parent, cone, at, material).rotation = angles


func _part(parent: Node3D, mesh: Mesh, at: Vector3, material: Material) -> MeshInstance3D:
	var part := MeshInstance3D.new()
	part.mesh = mesh
	part.position = at
	part.material_override = material
	part.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(part)
	return part
