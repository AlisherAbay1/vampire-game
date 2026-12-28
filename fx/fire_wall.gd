class_name FireWall
extends Node3D
## Кольцо пламени: сжимается, стоит и гаснет. Кто остался снаружи, горит.

const FLAMES := preload("res://fx/shaders/fire_wall.gdshader")
const HEIGHT := 4.2
const FADE_TIME := 0.6

var from_radius := 16.0
var to_radius := 7.0
var closing_time := 4.0
var hold_time := 4.0
var tick := 0.5
var color := Color.WHITE
var hit: Hit

var _time := 0.0
var _tick_left := 0.0
var _wall: MeshInstance3D
var _paint: ShaderMaterial


func place(parent: Node, at: Vector3) -> void:
	parent.add_child(self)
	global_position = Surface.below(get_world_3d(), at)


func radius() -> float:
	return lerpf(from_radius, to_radius, clampf(_time / closing_time, 0.0, 1.0))


func _ready() -> void:
	_paint = FxMaterials.two_color(FLAMES, color, color.lightened(0.5), 1.5)
	_wall = Fx.part(self, FxMaterials.tube(), _paint)
	_wall.position.y = HEIGHT * 0.5
	_resize()


func _physics_process(delta: float) -> void:
	_time += delta
	_resize()
	var left := closing_time + hold_time - _time
	if left <= 0.0:
		queue_free()
		return
	_paint.set_shader_parameter(&"fade", clampf(minf(left, _time) / FADE_TIME, 0.0, 1.0))
	_tick_left -= delta
	if _tick_left <= 0.0:
		_tick_left = tick
		_scorch()


func _resize() -> void:
	var size := radius()
	_wall.scale = Vector3(size, HEIGHT, size)
	_paint.set_shader_parameter(&"radius", size)


func _scorch() -> void:
	for victim in Targeting.victims(get_tree(), false):
		var to := victim.global_position - global_position
		if Vector2(to.x, to.z).length() - victim.girth() > radius():
			# Жжёт со стороны, толчка нет: вернуться внутрь можно всегда.
			hit.source = victim.global_position + Vector3(to.x, 0, to.z).normalized()
			victim.take_hit(hit)
