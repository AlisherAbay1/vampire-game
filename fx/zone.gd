class_name Zone
extends Node3D
## Длительная область на земле: туман, воронка, храм клинков, тяжесть,
## лава, смерч, вьюга, трясина или руки мертвецов.

enum Look { MIST, VORTEX, BLADES, WEIGHT, LAVA, TORNADO, BLIZZARD, SWAMP, HANDS }

const SWAMP := preload("res://fx/shaders/swamp.gdshader")
const HANDS := 18

var radius := 5.0
var duration := 4.0
var tick := 0.5
var color := Color.WHITE
var accent := Color.WHITE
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
var _core: MeshInstance3D
var _hands: Array[MeshInstance3D] = []


func place(parent: Node, at: Vector3) -> void:
	parent.add_child(self)
	global_position = Surface.below(get_world_3d(), at) + Vector3.UP * 0.1


func _ready() -> void:
	_disk = _build_ground()
	add_child(_disk)
	add_child(_build_particles())
	Fx.runes(self, global_position, color, accent, radius, duration)
	match look:
		Look.HANDS:
			_plant_hands()
		Look.VORTEX:
			_core = MeshInstance3D.new()
			_core.mesh = SphereMesh.new()
			_core.position.y = 1.6
			_core.material_override = FxMaterials.energy(color, 4.0, 0.5)
			add_child(_core)
		Look.TORNADO:
			_core = _build_funnel()
			add_child(_core)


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
	if _core and look == Look.TORNADO:
		_core.scale = Vector3(fade, fade, fade)
		_core.rotation.y -= delta * 9.0
	elif _core:
		_core.scale = Vector3.ONE * fade * (1.5 + sin(_time * 20.0) * 0.15)
	for i in _hands.size():
		_hands[i].position.y = (sin(_time * 3.0 + i * 1.9) * 0.35 - 0.35) - (1.0 - fade) * 1.6
	_tick_left -= delta
	if _tick_left <= 0.0:
		_tick_left = tick
		_show_tick()
		on_tick.call(global_position)


func _show_tick() -> void:
	match look:
		Look.BLADES:
			SpellFx.slashes(get_parent(), global_position + Vector3.UP, color, radius, 10)
		Look.WEIGHT:
			Fx.shockwave(get_parent(), global_position, color, radius, accent)
		Look.LAVA:
			var spot := Vector3(randf_range(-0.6, 0.6), 0, randf_range(-0.6, 0.6)) * radius
			Fx.splash(get_parent(), global_position + spot, color, 16)


## Лава плавит землю, остальные области только подсвечивают её.
func _build_ground() -> MeshInstance3D:
	var disk := MeshInstance3D.new()
	var mesh := CylinderMesh.new()
	mesh.top_radius = radius
	mesh.bottom_radius = radius
	mesh.height = 0.03
	disk.mesh = mesh
	if look == Look.LAVA:
		var lava := ShaderMaterial.new()
		lava.shader = CityPalette.GROUND_SHADER
		lava.set_shader_parameter(&"style", CityKit.Ground.LAVA)
		lava.set_shader_parameter(&"color", color)
		disk.material_override = lava
	elif look == Look.SWAMP:
		var mud := FxMaterials.two_color(SWAMP, color, accent, 1.0)
		mud.set_shader_parameter(&"radius", radius)
		disk.material_override = mud
	else:
		disk.material_override = FxMaterials.glow(Color(color, 0.16), 0.8)
	return disk


## Костяные руки тянутся из земли по всей площади.
func _plant_hands() -> void:
	var mesh := SpellFx.hand_mesh()
	var bone := FxMaterials.bone(color)
	for i in HANDS:
		var hand := MeshInstance3D.new()
		var away := sqrt((i + 0.5) / HANDS) * radius * 0.92
		hand.mesh = mesh
		hand.material_override = bone
		hand.position = Vector3(cos(i * 2.4) * away, -1.6, sin(i * 2.4) * away)
		hand.rotation = Vector3(randf_range(-0.4, 0.4), randf() * TAU, randf_range(-0.4, 0.4))
		hand.scale = Vector3.ONE * randf_range(0.9, 1.5)
		_hands.append(hand)
		add_child(hand)


## Воронка смерча: конус со всполохами, расширяющийся кверху.
func _build_funnel() -> MeshInstance3D:
	var funnel := MeshInstance3D.new()
	for layer in 2:
		var part := MeshInstance3D.new()
		var mesh := CylinderMesh.new()
		mesh.top_radius = radius * (0.9 - layer * 0.35)
		mesh.bottom_radius = radius * (0.22 - layer * 0.08)
		mesh.height = radius * 2.4
		mesh.cap_top = false
		mesh.cap_bottom = false
		part.mesh = mesh
		var mat := FxMaterials.two_color(FxMaterials.BEAM, color, accent, 1.3)
		mat.set_shader_parameter(&"length_scale", 5.0)
		mat.set_shader_parameter(&"speed", 2.5)
		part.material_override = mat
		part.position.y = mesh.height * 0.5
		part.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		funnel.add_child(part)
	return funnel


func _build_particles() -> CPUParticles3D:
	var particles := CPUParticles3D.new()
	particles.lifetime = 1.4
	particles.emission_shape = CPUParticles3D.EMISSION_SHAPE_RING
	particles.emission_ring_axis = Vector3.UP
	particles.emission_ring_radius = radius
	particles.emission_ring_height = 0.6
	particles.gravity = Vector3.UP * 0.8
	particles.spread = 40.0
	particles.initial_velocity_max = 0.8
	particles.amount = int(clampf(radius * 9.0, 20.0, 90.0))
	particles.mesh = FxMaterials.puff_mesh(0.3, Color(color, 0.9), 1.6)
	match look:
		Look.MIST:
			particles.mesh = FxMaterials.puff_mesh(2.6, Color(color, 0.3), 1.6)
		Look.VORTEX, Look.TORNADO:
			particles.emission_ring_inner_radius = radius * 0.8
			particles.radial_accel_min = -14.0
			particles.radial_accel_max = -9.0
			particles.tangential_accel_min = 8.0
			particles.tangential_accel_max = 12.0
		Look.WEIGHT:
			particles.gravity = Vector3.DOWN * 9.0
			particles.position.y = 5.0
		Look.LAVA:
			particles.gravity = Vector3.UP * 3.0
			particles.mesh = FxMaterials.puff_mesh(0.2, Color(accent, 0.95), 3.0)
		Look.SWAMP:
			particles.mesh = FxMaterials.puff_mesh(1.4, Color(accent, 0.22), 1.0)
		Look.BLIZZARD:
			particles.amount = 260
			particles.emission_ring_height = 7.0
			particles.position.y = 3.0
			particles.mesh = FxMaterials.puff_mesh(0.16, Color(1, 1, 1, 0.9), 1.4)
			particles.gravity = Vector3.DOWN * 2.0
			particles.tangential_accel_min = 14.0
			particles.tangential_accel_max = 22.0
	return particles
