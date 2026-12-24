class_name SkyStrike
extends Node3D
## Предмет, падающий с неба в отмеченный круг.

enum Look { METEOR, BLADE, LIGHTNING, EXPLOSION }

const HEIGHT := 24.0

var radius := 3.0
var delay := 0.8
var color := Color.WHITE
var look := Look.METEOR
## impact(point: Vector3)
var impact: Callable

var _time := 0.0
var _body: MeshInstance3D


func place(parent: Node, at: Vector3) -> void:
	parent.add_child(self)
	global_position = Surface.below(get_world_3d(), at) + Vector3.UP * 0.08


func _ready() -> void:
	var ring := MeshInstance3D.new()
	var torus := TorusMesh.new()
	torus.inner_radius = radius * 0.94
	torus.outer_radius = radius
	ring.mesh = torus
	ring.scale.y = 0.2
	ring.material_override = Fx.glow_material(Color(color, 0.6), 1.5)
	add_child(ring)
	if look != Look.LIGHTNING:
		_body = _build_body()
		add_child(_body)


func _physics_process(delta: float) -> void:
	_time += delta
	var share := clampf(_time / delay, 0.0, 1.0)
	if look == Look.EXPLOSION:
		_body.scale = Vector3.ONE * (0.2 + share * radius * 0.35)
	elif _body:
		_body.position.y = HEIGHT * (1.0 - share * share)
	if _time >= delay:
		_land()
		queue_free()


func _land() -> void:
	var parent := get_parent()
	if look == Look.LIGHTNING:
		Fx.bolt(parent, global_position + Vector3.UP * HEIGHT, global_position, color, 0.14, 0.3)
	Fx.burst(parent, global_position + Vector3.UP * 0.5, color, radius, 0.45)
	Fx.shockwave(parent, global_position, color, radius * 1.2)
	impact.call(global_position)


func _build_body() -> MeshInstance3D:
	var body := MeshInstance3D.new()
	if look == Look.BLADE:
		var sword := PrismMesh.new()
		sword.size = Vector3(0.45, 3.2, 0.1)
		body.mesh = sword
		body.rotation = Vector3(PI, randf() * TAU, 0)
	else:
		var ball := SphereMesh.new()
		ball.radius = 1.0 if look == Look.EXPLOSION else radius * 0.35
		ball.height = ball.radius * 2.0
		body.mesh = ball
	var blade := look == Look.BLADE
	body.material_override = (
		Fx.glow_material(color, 2.5) if blade else Fx.energy_material(color, 4.0, 0.8)
	)
	return body
