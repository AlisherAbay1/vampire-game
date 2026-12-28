class_name Beam
extends Node3D
## Светящийся луч. Концы берёт из source, об уроне сообщает через on_tick.

var duration := 1.5
var width := 0.8
var tick := 0.2
var color := Color.WHITE
var accent := Color.WHITE
## Огненный луч это струя пламени, остальные светятся ровно.
var matter := Matter.Kind.ENERGY
## source(time: float) -> [начало, конец]. Пустой ответ гасит луч раньше срока.
var source: Callable
## Из чьих рук бьёт луч. С ним луч плывёт вместе с взглядом, а не раз в шаг физики.
var bearer: Actor
## on_tick(from: Vector3, to: Vector3)
var on_tick: Callable

var _time := 0.0
var _tick_left := 0.0
var _core: MeshInstance3D
var _glow: MeshInstance3D
var _shell: ShaderMaterial
var _light: OmniLight3D
var _jet: CPUParticles3D


func _ready() -> void:
	var hot := FxMaterials.glow(color.lightened(0.3), 1.3)
	if _is_fire():
		hot = FxMaterials.glow(Color(accent, 0.35), 1.0)
		_jet = _build_jet()
		add_child(_jet)
	_core = _cylinder(0.4, hot)
	_shell = FxMaterials.two_color(FxMaterials.BEAM, color, accent, 1.2)
	_glow = _cylinder(1.0, _shell)
	_light = OmniLight3D.new()
	_light.light_color = color
	_light.light_energy = 1.8
	_light.omni_range = 12.0
	add_child(_light)


func _process(_delta: float) -> void:
	if not is_instance_valid(bearer) or _time == 0.0:
		return
	var ends: PackedVector3Array = source.call(_time)
	if not ends.is_empty():
		var from := ends[0] + bearer.visual_lag()
		_stretch(from, _stop_at_wall(from, ends[1]))


func _physics_process(delta: float) -> void:
	_time += delta
	if _time >= duration:
		queue_free()
		return
	var ends: PackedVector3Array = source.call(_time)
	if ends.is_empty():
		queue_free()
		return
	var from := ends[0]
	var to := _stop_at_wall(from, ends[1])
	_stretch(from, to)
	_tick_left -= delta
	if _tick_left <= 0.0:
		_tick_left = tick
		Blast.play(get_parent(), to, matter, color, accent, width * 1.6)
		_ring(from, to)
		on_tick.call(from, to)


func _stop_at_wall(from: Vector3, to: Vector3) -> Vector3:
	var query := PhysicsRayQueryParameters3D.create(from, to, Layers.WORLD)
	var hit := get_world_3d().direct_space_state.intersect_ray(query)
	return to if hit.is_empty() else hit.position


func _stretch(from: Vector3, to: Vector3) -> void:
	var length := maxf(from.distance_to(to), 0.1)
	global_position = (from + to) * 0.5
	var dir := (to - from) / length
	look_at(to, Vector3.RIGHT if absf(dir.y) > 0.95 else Vector3.UP)
	# Луч нарастает, пульсирует и сужается в конце.
	var swell := minf(_time * 8.0, 1.0) * minf((duration - _time) * 5.0, 1.0)
	_shell.set_shader_parameter(&"length_scale", length)
	_light.position.z = -length * 0.5 + 0.5
	var girth := width * swell * (1.0 + sin(_time * 50.0) * 0.08)
	if _jet:
		_shoot(length)
	for part: MeshInstance3D in [_core, _glow]:
		part.scale = Vector3(girth, length, girth)


func _cylinder(radius: float, material: Material) -> MeshInstance3D:
	var part := MeshInstance3D.new()
	var mesh := CylinderMesh.new()
	mesh.top_radius = radius
	mesh.bottom_radius = radius * 0.2
	mesh.height = 1.0
	# Торцы видно от первого лица, как плоский диск на весь экран.
	mesh.cap_top = false
	mesh.cap_bottom = false
	part.mesh = mesh
	part.rotation.x = -PI * 0.5
	part.material_override = material
	part.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(part)
	return part


func _is_fire() -> bool:
	return matter == Matter.Kind.FIRE or matter == Matter.Kind.BLACK_FIRE


## Кольцо сжатого воздуха соскальзывает по лучу вперёд.
func _ring(from: Vector3, to: Vector3) -> void:
	var way := (to - from).normalized()
	var mat := FxMaterials.two_color(FxMaterials.WAVE, color, accent, 1.4)
	var ring := Fx.prop(get_parent(), FxMaterials.plane(), mat, from + way * 2.5)
	ring.quaternion = Quaternion(Vector3.UP, way)
	ring.scale = Vector3.ONE * width * 0.8
	var tween := ring.create_tween().set_parallel()
	tween.tween_property(ring, "global_position", from + way * 12.0, 0.4)
	tween.tween_property(ring, "scale", Vector3.ONE * width * 2.6, 0.4)
	tween.tween_method(Fx.fader(mat), 1.0, 0.0, 0.4)
	tween.chain().tween_callback(ring.queue_free)


## Языки пламени летят вдоль луча и раздуваются.
func _build_jet() -> CPUParticles3D:
	var jet := Puffs.trail(
		Puffs.flame_mesh(width * 1.3, color, Matter.heart(matter, accent)), 46, 0.5, width * 0.2
	)
	jet.local_coords = true
	jet.direction = Vector3.FORWARD
	jet.spread = 7.0
	jet.scale_amount_curve = FxMaterials.swell()
	return jet


func _shoot(length: float) -> void:
	_jet.position.z = length * 0.5 - 0.6
	_jet.initial_velocity_min = length / _jet.lifetime * 0.7
	_jet.initial_velocity_max = length / _jet.lifetime
