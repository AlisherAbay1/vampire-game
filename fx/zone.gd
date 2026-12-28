class_name Zone
extends Node3D
## Длительная область на земле: туман, воронка, храм клинков, тяжесть,
## лава, смерч, вьюга, трясина, руки мертвецов, пламя, вихревой шар или разлитое пиво.
## Здесь срок и удары, внешность собирает ZoneLook.

enum Look {MIST, VORTEX, BLADES, WEIGHT, LAVA, TORNADO, BLIZZARD, SWAMP, HANDS, FLAMES, GALE, BEER}

var radius := 5.0
var duration := 4.0
var tick := 0.5
var color := Color.WHITE
var accent := Color.WHITE
var matter := Matter.Kind.ENERGY
var look := Look.MIST
## Скорость, с которой область уползает вперёд.
var drift := Vector3.ZERO
## За кем двигаться, null оставляет на месте.
var follow: Node3D
## on_tick(center: Vector3)
var on_tick: Callable

var _time := 0.0
var _tick_left := 0.0
var _disk: MeshInstance3D
var _core: Node3D
var _hands: Array[MeshInstance3D] = []


func place(parent: Node, at: Vector3) -> void:
	parent.add_child(self)
	global_position = Surface.below(get_world_3d(), at) + Vector3.UP * 0.1


func _ready() -> void:
	_disk = ZoneLook.ground(self)
	add_child(_disk)
	for particles in ZoneLook.particles(self):
		add_child(particles)
	_core = ZoneLook.core(self)
	if _core:
		add_child(_core)
	if look == Look.HANDS:
		_hands = ZoneLook.hands(self)
	if look in [Look.VORTEX, Look.WEIGHT, Look.BLADES, Look.HANDS]:
		Fx.runes(self, global_position, color, accent, radius, duration)


## Область вокруг вампира плывёт вместе с его взглядом.
func _process(_delta: float) -> void:
	var bearer := follow as Actor if is_instance_valid(follow) else null
	if bearer:
		global_position = bearer.global_position + bearer.visual_lag() + Vector3.UP * 0.1


func _physics_process(delta: float) -> void:
	_time += delta
	if _time >= duration:
		queue_free()
		return
	if is_instance_valid(follow):
		global_position = follow.global_position + Vector3.UP * 0.1
	elif drift != Vector3.ZERO:
		global_position += drift * delta
	var fade := minf(_time * 5.0, 1.0) * minf((duration - _time) * 3.0, 1.0)
	_disk.scale = Vector3(fade, 1, fade)
	if _core:
		_core.scale = Vector3.ONE * maxf(fade, 0.01)
		_core.rotation.y -= delta * 5.0
	for i in _hands.size():
		_hands[i].position.y = (sin(_time * 3.0 + i * 1.9) * 0.35 - 0.3) - (1.0 - fade) * 2.6
	_tick_left -= delta
	if _tick_left <= 0.0:
		_tick_left = tick
		_show_tick()
		on_tick.call(global_position)


func _show_tick() -> void:
	var world := get_parent()
	var spot := global_position + _somewhere()
	match look:
		Look.BLADES, Look.GALE:
			# Большой храм режет чаще: в редких дугах он кажется пустым.
			var amount := clampi(int(radius * 0.9), 6, 14)
			for i in amount:
				var at := global_position + _somewhere() + Vector3.UP * randf_range(0.6, 2.6)
				var turn := Basis.from_euler(
					Vector3(randf_range(-0.8, 0.8), randf() * TAU, randf() * TAU)
				)
				Slash.arc(world, at, turn, color, minf(radius * 0.4, 3.0), 2.4, 0.4, 0.5)
			if look == Look.BLADES:
				NovaFx.ground_mark(world, spot, color, 1.6, 0.8, 0.0)
		Look.WEIGHT:
			Fx.shockwave(world, global_position, color, radius, accent)
			NovaFx.ground_mark(world, spot, color, radius * 0.45, 1.0, 0.0)
			Puffs.cloud(world, spot, Blast.DUST.lerp(color, 0.4), 1.2, 0.8, 0.4, 0.4)
		Look.LAVA:
			Puffs.flames(world, spot + Vector3.UP * 0.6, color, accent, 1.5, 0.7)
			Fx.splash(world, spot, color, 16)
		Look.VORTEX:
			var from := global_position + _somewhere().normalized() * radius + Vector3.UP * 1.6
			SpellFx.streak(world, from, global_position + Vector3.UP * 1.6, color, 0.03, 0.3)
		Look.TORNADO:
			Slash.arc(
				world,
				global_position + Vector3.UP * randf_range(0.6, 3.5),
				Basis(Vector3.UP, randf() * TAU),
				accent,
				radius,
				3.4,
				0.4,
				0.2
			)


func _somewhere() -> Vector3:
	var angle := randf() * TAU
	return Vector3(cos(angle), 0, sin(angle)) * sqrt(randf()) * radius * 0.85
