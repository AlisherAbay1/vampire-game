class_name Serpent
extends Node3D
## Дракон из воды, огня или молний. Голова ведёт, тело повторяет её путь.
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
var matter := Matter.Kind.WATER
## on_touch(enemy: Enemy)
var on_touch: Callable
## on_burst(point: Vector3)
var on_burst: Callable

var _time := 0.0
var _touch_left := 0.0
var _path: PackedVector3Array = []
var _head: Node3D
var _body: SerpentBody


func _ready() -> void:
	_path.append(global_position)
	var hide := SerpentLook.skin(matter, color, accent)
	_head = SerpentLook.head(accent, hide)
	_head.scale = Vector3.ONE * size
	add_child(_head)
	_body = SerpentBody.new()
	_body.material_override = hide
	add_child(_body)
	add_child(SerpentLook.trail(self))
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
			Blast.play(get_parent(), enemy.center(), matter, color, accent, 0.9)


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
	var spine: PackedVector3Array = []
	var girth: PackedFloat32Array = []
	for i in SEGMENTS:
		while index >= 0 and at.distance_to(_path[index]) < left:
			left -= at.distance_to(_path[index])
			at = _path[index]
			index -= 1
		if index >= 0:
			at = at.move_toward(_path[index], left)
		left = spacing
		var share := float(i) / SEGMENTS
		var sway := Vector3.UP * sin(_time * 7.0 - i * 0.55) * size * 0.45 * share
		spine.append(at + sway - global_position)
		girth.append(size * 0.44 * (1.0 - share * 0.85) * (1.0 if index >= 0 else 0.0))
	_body.bend(spine, girth)


func _burst() -> void:
	Blast.play(get_parent(), global_position, matter, color, accent, size * 3.4)
	Fx.shockwave(get_parent(), global_position, color, size * 5.0, accent)
	EventBus.impact.emit(global_position, 0.7)
	on_burst.call(global_position)
	queue_free()
