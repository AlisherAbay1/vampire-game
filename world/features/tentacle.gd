class_name Tentacle
extends MeshInstance3D
## Щупальце из глубины: качается над водой, а подошедшего близко бьёт с размаху.
## Удар видно заранее по кругу, и под него выгодно подставить толпу.

const SHADER := preload("res://world/tentacle.gdshader")
const RINGS := 22
const SIDES := 9
const REACH := 15.0
const WARNING := 1.1
const RADIUS := 3.0
const HARM := 0.35
const DAMAGE := 20.0

var _height := 12.0
var _rest := randf_range(2.0, 6.0)
var _aim := Vector3.ZERO
var _is_warning := false
var _skin := ShaderMaterial.new()


static func create(at: Vector3, height: float, color: Color) -> Tentacle:
	var tentacle := Tentacle.new()
	tentacle.position = at
	tentacle._height = height
	tentacle.mesh = _tube()
	tentacle.scale = Vector3(1, 1, 1) * height
	tentacle._skin.shader = SHADER
	tentacle._skin.set_shader_parameter(&"color", color)
	tentacle._skin.set_shader_parameter(&"phase", at.x + at.z)
	tentacle.material_override = tentacle._skin
	tentacle.extra_cull_margin = height
	return tentacle


func _physics_process(delta: float) -> void:
	_rest -= delta
	if _rest > 0.0:
		return
	if _is_warning:
		slam()
	else:
		_seek()


## Бьёт того, кто ближе: вампира или врага рядом.
func _seek() -> void:
	_rest = 0.7
	for actor in WorldHarm.everyone(get_tree()):
		var to := actor.global_position - global_position
		if absf(to.y) < 4.0 and Vector2(to.x, to.z).length() < REACH and not actor.is_dead():
			aim(actor.global_position)
			return


func aim(at: Vector3) -> void:
	_aim = at
	_is_warning = true
	_rest = WARNING
	var ring := Hazard.new()
	ring.radius = RADIUS
	ring.delay = WARNING
	ring.color = Color(0.3, 1.0, 0.8)
	ring.place(get_parent(), at)
	var away := (at - global_position) * Vector3(1, 0, 1)
	_skin.set_shader_parameter(&"aim", away.normalized())
	create_tween().tween_method(_lean, 0.0, -0.45, WARNING * 0.85)


func slam() -> void:
	_is_warning = false
	_rest = randf_range(4.0, 7.0)
	var tween := create_tween()
	tween.tween_method(_lean, -0.45, 1.0, 0.09)
	tween.tween_interval(0.35)
	tween.tween_method(_lean, 1.0, 0.0, 1.1)
	var push := (_aim - global_position).normalized() * 6.0 + Vector3.UP * 7.0
	WorldHarm.burst(get_tree(), _aim, RADIUS, HARM, DAMAGE, push)
	Blast.play(get_parent(), _aim, Matter.Kind.WATER, Color(0.3, 0.75, 0.75), Color.WHITE, RADIUS)
	Sound.play(&"splash", _aim, 0.7)
	EventBus.impact.emit(_aim, 0.5)


func _lean(share: float) -> void:
	_skin.set_shader_parameter(&"lean", share)


## Сужающаяся труба высотой в метр. UV.x идёт по кругу, UV.y по высоте.
static func _tube() -> ArrayMesh:
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	for ring in RINGS + 1:
		var share := float(ring) / RINGS
		var girth := 0.075 * (1.0 - share * 0.86)
		for side in SIDES + 1:
			var turn := TAU * side / SIDES
			var out := Vector3(cos(turn), 0, sin(turn))
			surface.set_normal(out)
			surface.set_uv(Vector2(float(side) / SIDES, share))
			surface.add_vertex(out * girth + Vector3.UP * share)
	var row := SIDES + 1
	for ring in RINGS:
		for side in SIDES:
			var corner := ring * row + side
			for index: int in [
				corner, corner + 1, corner + row, corner + 1, corner + row + 1, corner + row
			]:
				surface.add_index(index)
	return surface.commit()
