class_name SkyStrike
extends Node3D
## Предмет, падающий с неба в отмеченный круг.

enum Look { METEOR, BLADE, LIGHTNING, EXPLOSION }

const HEIGHT := 24.0

var radius := 3.0
var delay := 0.8
var color := Color.WHITE
var accent := Color.WHITE
var look := Look.METEOR
## impact(point: Vector3)
var impact: Callable

var _time := 0.0
var _body: MeshInstance3D


func place(parent: Node, at: Vector3) -> void:
	parent.add_child(self)
	global_position = Surface.below(get_world_3d(), at) + Vector3.UP * 0.08


func _ready() -> void:
	_draw_mark.call_deferred()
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


func _draw_mark() -> void:
	Fx.runes(get_parent(), global_position, color, accent, radius, delay + 0.25)


func _land() -> void:
	var parent := get_parent()
	if look == Look.LIGHTNING:
		SpellFx.bolt(
			parent, global_position + Vector3.UP * HEIGHT, global_position, color, 0.14, 0.3
		)
	Fx.burst(parent, global_position + Vector3.UP * 0.5, color, radius, 0.45)
	EventBus.impact.emit(global_position, clampf(radius * 0.13, 0.25, 1.0))
	Fx.shockwave(parent, global_position, color, radius * 1.2, accent)
	if look != Look.BLADE:
		Fx.pillar(parent, global_position, color, accent, radius * 0.45, 9.0 + radius)
	impact.call(global_position)


func ball_radius() -> float:
	return 1.0 if look == Look.EXPLOSION else radius * 0.35


## Огненный хвост метеора.
func _build_tail(thickness: float) -> CPUParticles3D:
	var tail := CPUParticles3D.new()
	tail.mesh = FxMaterials.puff_mesh(thickness * 2.6, Color(color, 0.8), 2.4)
	tail.amount = 26
	tail.lifetime = 0.5
	tail.local_coords = false
	tail.gravity = Vector3.UP * 6.0
	tail.spread = 25.0
	return tail


func _build_body() -> MeshInstance3D:
	var body := MeshInstance3D.new()
	if look == Look.BLADE:
		var sword := PrismMesh.new()
		sword.size = Vector3(0.45, 3.2, 0.1)
		body.mesh = sword
		body.rotation = Vector3(PI, randf() * TAU, 0)
	else:
		var ball := SphereMesh.new()
		ball.radius = ball_radius()
		ball.height = ball.radius * 2.0
		body.mesh = ball
	var blade := look == Look.BLADE
	if look == Look.METEOR:
		body.add_child(_build_tail(ball_radius()))
	body.material_override = (
		FxMaterials.glow(color, 2.5) if blade else FxMaterials.energy(color, 4.0, 0.8)
	)
	return body
