class_name Zone
extends Node3D
## Длительная область на земле: туман, воронка, храм клинков или тяжесть.

enum Look { MIST, VORTEX, BLADES, WEIGHT }

var radius := 5.0
var duration := 4.0
var tick := 0.5
var color := Color.WHITE
var look := Look.MIST
## За кем двигаться, null оставляет на месте.
var follow: Node3D
## on_tick(center: Vector3)
var on_tick: Callable

var _time := 0.0
var _tick_left := 0.0
var _disk: MeshInstance3D
var _core: MeshInstance3D


func place(parent: Node, at: Vector3) -> void:
	parent.add_child(self)
	global_position = Surface.below(get_world_3d(), at) + Vector3.UP * 0.1


func _ready() -> void:
	_disk = MeshInstance3D.new()
	var mesh := CylinderMesh.new()
	mesh.top_radius = radius
	mesh.bottom_radius = radius
	mesh.height = 0.03
	_disk.mesh = mesh
	_disk.material_override = Fx.glow_material(Color(color, 0.22), 0.8)
	add_child(_disk)
	add_child(_build_particles())
	if look == Look.VORTEX:
		_core = MeshInstance3D.new()
		var ball := SphereMesh.new()
		_core.mesh = ball
		_core.position.y = 1.6
		_core.material_override = Fx.energy_material(color, 4.0, 0.5)
		add_child(_core)


func _physics_process(delta: float) -> void:
	_time += delta
	if _time >= duration:
		queue_free()
		return
	if is_instance_valid(follow):
		global_position = follow.global_position + Vector3.UP * 0.1
	var fade := minf(_time * 5.0, 1.0) * minf((duration - _time) * 3.0, 1.0)
	_disk.scale = Vector3(fade, 1, fade)
	if _core:
		_core.scale = Vector3.ONE * fade * (1.5 + sin(_time * 20.0) * 0.15)
	_tick_left -= delta
	if _tick_left <= 0.0:
		_tick_left = tick
		_show_tick()
		on_tick.call(global_position)


func _show_tick() -> void:
	match look:
		Look.BLADES:
			Fx.slashes(get_parent(), global_position + Vector3.UP, color, radius, 10)
		Look.WEIGHT:
			Fx.shockwave(get_parent(), global_position, color, radius)


func _build_particles() -> CPUParticles3D:
	var particles := CPUParticles3D.new()
	var mist := look == Look.MIST
	particles.mesh = Fx.puff_mesh(2.6 if mist else 0.3, Color(color, 0.3 if mist else 0.9), 1.6)
	particles.amount = int(clampf(radius * 9.0, 20.0, 90.0))
	particles.lifetime = 1.4
	particles.emission_shape = CPUParticles3D.EMISSION_SHAPE_RING
	particles.emission_ring_axis = Vector3.UP
	particles.emission_ring_radius = radius
	particles.emission_ring_inner_radius = radius * (0.8 if look == Look.VORTEX else 0.0)
	particles.emission_ring_height = 0.6
	particles.gravity = Vector3.DOWN * 9.0 if look == Look.WEIGHT else Vector3.UP * 0.8
	particles.spread = 40.0
	particles.initial_velocity_max = 0.8
	if look == Look.VORTEX:
		particles.radial_accel_min = -14.0
		particles.radial_accel_max = -9.0
		particles.tangential_accel_min = 8.0
		particles.tangential_accel_max = 12.0
	if look == Look.WEIGHT:
		particles.position.y = 5.0
	return particles
