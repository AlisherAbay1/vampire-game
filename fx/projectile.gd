class_name Projectile
extends Node3D
## Летящий снаряд. Не знает, кто его выпустил: о попадании сообщает через impact.

enum Shape {
	ORB,
	BLADE,
	NEEDLE,
	ROCK,
	BIRD,
	SKULL,
	COB,
	KERNEL,
	BAT,
	FEATHER,
	PETAL,
	ICICLE,
	BONE,
	IMP,
	SHURIKEN,
	KEG,
}

const HOMING_REACH := 30.0

const GROW_TIME := 0.22
## Рой светит вместе: больше огней разом глаз не различит, а видеокарта считает каждый.
const MAX_LIGHTS := 8

static var _lights := 0

var velocity := Vector3.ZERO
var gravity := 0.0
var color := Color.WHITE
var accent := Color.WHITE
var size := 0.25
var shape := Shape.ORB
## Из чего сделан: от этого зависят след и взрыв.
var matter := Matter.Kind.ENERGY
var pierce := false
## Насколько быстро доворачивает к ближайшему врагу, радиан в секунду.
var homing := 0.0
## За кем гонится. Без него самонаведение ищет ближайшего врага.
var prey: Actor
var lifetime := 4.0
var blast_radius := 0.0
## Срабатывает и без цели, когда кончается полёт.
var bursts_at_end := false
## Слой тех, в кого можно попасть, кроме стен.
var target_mask := 0
## impact(point: Vector3, collider: Object)
var impact: Callable

var _struck: Array[Object] = []


func launch(parent: Node, from: Vector3) -> void:
	position = from
	parent.add_child(self)


func _ready() -> void:
	var body := ProjectileLook.body(self)
	add_child(body)
	# Вырастает в полёте: у самых глаз большой снаряд закрыл бы весь вид.
	var full := body.scale
	body.scale = full * 0.2
	body.create_tween().tween_property(body, "scale", full, GROW_TIME)
	var width := size * ProjectileLook.ribbon_share(self)
	if width > 0.0 and not Ribbon.is_plenty() and FxBudget.is_generous(self, global_position):
		get_parent().add_child.call_deferred(Ribbon.create(self, color, width))
	var trail := ProjectileLook.trail(self)
	if trail:
		FxBudget.adorn(self, trail)
	_turn_forward()
	# Мелочь летит десятками, свет у каждой вещи лишний.
	if size < 0.2 or _lights >= MAX_LIGHTS:
		return
	_lights += 1
	var light := OmniLight3D.new()
	light.light_color = color
	light.light_energy = 2.0
	light.omni_range = 6.0
	light.tree_exited.connect(func() -> void: _lights -= 1)
	add_child(light)


func _physics_process(delta: float) -> void:
	lifetime -= delta
	if lifetime <= 0.0:
		if blast_radius > 0.0 or bursts_at_end:
			_explode(global_position, null)
		queue_free()
		return
	velocity.y -= gravity * delta
	if homing > 0.0:
		_steer(delta)
	var next := global_position + velocity * delta
	var collision := _trace(next)
	if collision.is_empty():
		global_position = next
		return
	var point: Vector3 = collision.position
	if collision.normal == Vector3.ZERO:
		point = global_position
	_explode(point, collision.collider)
	if pierce and collision.collider is Enemy:
		_struck.append(collision.collider)
		global_position = next
	else:
		queue_free()


func _trace(to: Vector3) -> Dictionary:
	var space := get_world_3d().direct_space_state
	# Крупный снаряд ловит цели шире, чем тонкий луч.
	if size > 0.5 and target_mask == Layers.ENEMIES:
		for enemy in Targeting.in_radius(get_tree(), to, size):
			if enemy not in _struck:
				return {"position": to, "normal": Vector3.UP, "collider": enemy}
	var query := PhysicsRayQueryParameters3D.create(global_position, to, Layers.WORLD | target_mask)
	query.hit_from_inside = true
	for struck in _struck:
		if is_instance_valid(struck):
			query.exclude += [(struck as CollisionObject3D).get_rid()]
	return space.intersect_ray(query)


func _explode(point: Vector3, collider: Object) -> void:
	Blast.play(
		get_parent(), point, matter, color, accent, maxf(blast_radius, minf(size * 3.0, 1.6))
	)
	if blast_radius > 1.5:
		EventBus.impact.emit(point, clampf(blast_radius * 0.12, 0.25, 1.0))
	impact.call(point, collider)


func _steer(delta: float) -> void:
	# Жертва могла исчезнуть, пока снаряд летел.
	var quarry: Actor = prey if is_instance_valid(prey) else null
	# Сам ищет цель только снаряд вампира: монстру незачем сворачивать к своим.
	if quarry == null and target_mask & Layers.ENEMIES:
		quarry = Targeting.nearest(get_tree(), global_position, HOMING_REACH)
	if quarry == null:
		return
	var wanted := (quarry.center() - global_position).normalized()
	var dir := velocity.normalized()
	if dir.dot(wanted) < 0.999:
		var turn := minf(homing * delta / maxf(dir.angle_to(wanted), 0.01), 1.0)
		velocity = dir.slerp(wanted, turn) * velocity.length()
		_turn_forward()


func _turn_forward() -> void:
	var dir := velocity.normalized()
	if dir.length() > 0.5 and absf(dir.y) < 0.99:
		look_at(global_position + dir)
