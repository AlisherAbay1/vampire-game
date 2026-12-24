class_name Beam
extends Node3D
## Светящийся луч. Концы берёт из source, об уроне сообщает через on_tick.

var duration := 1.5
var width := 0.8
var tick := 0.2
var color := Color.WHITE
var accent := Color.WHITE
## source() -> [начало, конец]. Пустой ответ гасит луч раньше срока.
var source: Callable
## on_tick(from: Vector3, to: Vector3)
var on_tick: Callable

var _time := 0.0
var _tick_left := 0.0
var _core: MeshInstance3D
var _glow: MeshInstance3D
var _shell: ShaderMaterial
var _light: OmniLight3D


func _ready() -> void:
	_core = _cylinder(0.45, FxMaterials.glow(color.lightened(0.5), 3.0))
	_shell = FxMaterials.two_color(FxMaterials.BEAM, color, accent, 1.6)
	_glow = _cylinder(1.0, _shell)
	_light = OmniLight3D.new()
	_light.light_color = color
	_light.light_energy = 1.8
	_light.omni_range = 12.0
	add_child(_light)


func _physics_process(delta: float) -> void:
	_time += delta
	if _time >= duration:
		queue_free()
		return
	var ends: PackedVector3Array = source.call()
	if ends.is_empty():
		queue_free()
		return
	var from := ends[0]
	var to := _stop_at_wall(from, ends[1])
	_stretch(from, to)
	_tick_left -= delta
	if _tick_left <= 0.0:
		_tick_left = tick
		Fx.burst(get_parent(), to, color, width * 1.6, 0.25)
		Fx.runes(get_parent(), from, color, accent, width * 1.5, tick * 1.6, to - from)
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
	for part: MeshInstance3D in [_core, _glow]:
		part.scale = Vector3(girth, length, girth)


func _cylinder(radius: float, material: Material) -> MeshInstance3D:
	var part := MeshInstance3D.new()
	var mesh := CylinderMesh.new()
	mesh.top_radius = radius
	mesh.bottom_radius = radius * 0.35
	mesh.height = 1.0
	part.mesh = mesh
	part.rotation.x = -PI * 0.5
	part.material_override = material
	part.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(part)
	return part
