class_name Ribbon
extends MeshInstance3D
## Лента, которая тянется за летящим предметом и тает.

const LENGTH := 14
const FADE_TIME := 0.25
## Лента каждый миг чертится заново, поэтому украшений разом не больше этого.
const PLENTY := 24

static var _count := 0

var _target: Node3D
var _width := 0.2
var _points: PackedVector3Array = []
var _mesh := ImmediateMesh.new()
var _fade := 1.0


## Не слишком ли их уже много для ещё одной, без которой можно обойтись.
static func is_plenty() -> bool:
	return _count >= PLENTY


func _enter_tree() -> void:
	_count += 1


func _exit_tree() -> void:
	_count -= 1


static func create(target: Node3D, color: Color, width: float, energy := 1.6) -> Ribbon:
	var ribbon := Ribbon.new()
	ribbon._target = target
	ribbon._width = maxf(width, 0.05)
	var glow := FxMaterials.glow(Color(color, 0.6), energy)
	glow.cull_mode = BaseMaterial3D.CULL_DISABLED
	glow.vertex_color_use_as_albedo = true
	# Лента, которая прилетает к самым глазам, не должна закрыть вид.
	glow.distance_fade_mode = BaseMaterial3D.DISTANCE_FADE_PIXEL_ALPHA
	glow.distance_fade_min_distance = 1.2
	glow.distance_fade_max_distance = 5.0
	# Сетка поначалу пуста, поэтому материал надет на узел: так его видит репетиция.
	ribbon.material_override = glow
	ribbon.mesh = ribbon._mesh
	ribbon.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	ribbon.top_level = true
	return ribbon


func _physics_process(delta: float) -> void:
	if is_instance_valid(_target) and _target.is_inside_tree():
		_points.append(_target.global_position)
		if _points.size() > LENGTH:
			_points.remove_at(0)
	else:
		_fade -= delta / FADE_TIME
		if _fade <= 0.0:
			queue_free()
			return
	_draw()


func _draw() -> void:
	_mesh.clear_surfaces()
	var eye := get_viewport().get_camera_3d()
	if _points.size() < 2 or eye == null:
		return
	_mesh.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
	for i in _points.size():
		var share := float(i) / (_points.size() - 1)
		var along := _points[mini(i + 1, _points.size() - 1)] - _points[maxi(i - 1, 0)]
		var side := along.cross(_points[i] - eye.global_position).normalized()
		side *= _width * share * _fade
		_mesh.surface_set_color(Color(1, 1, 1, share * _fade))
		_mesh.surface_add_vertex(_points[i] + side)
		_mesh.surface_set_color(Color(1, 1, 1, share * _fade))
		_mesh.surface_add_vertex(_points[i] - side)
	_mesh.surface_end()
