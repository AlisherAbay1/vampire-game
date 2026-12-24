class_name Projectile
extends Node3D
## Летящий снаряд. Не знает, кто его выпустил: о попадании сообщает через impact.

enum Shape { ORB, BLADE, NEEDLE, ROCK, BIRD, SKULL }

const HOMING_REACH := 30.0

var velocity := Vector3.ZERO
var gravity := 0.0
var color := Color.WHITE
var accent := Color.WHITE
var size := 0.25
var shape := Shape.ORB
var pierce := false
## Насколько быстро доворачивает к ближайшему врагу, радиан в секунду.
var homing := 0.0
var lifetime := 4.0
var blast_radius := 0.0
## Слой тех, в кого можно попасть, кроме стен.
var target_mask := 0
## impact(point: Vector3, collider: Object)
var impact: Callable

var _struck: Array[Object] = []


func launch(parent: Node, from: Vector3) -> void:
	position = from
	parent.add_child(self)


func _ready() -> void:
	add_child(_build_body())
	add_child(_build_trail())
	if shape != Shape.ROCK:
		get_parent().add_child.call_deferred(Ribbon.create(self, color, size * 0.7))
	if size >= 0.45 and shape == Shape.ORB:
		add_child(_build_orbit())
	var light := OmniLight3D.new()
	light.light_color = color
	light.light_energy = 2.0
	light.omni_range = 6.0
	add_child(light)
	_turn_forward()


func _physics_process(delta: float) -> void:
	lifetime -= delta
	if lifetime <= 0.0:
		if blast_radius > 0.0:
			_explode(global_position, null)
		queue_free()
		return
	velocity.y -= gravity * delta
	if homing > 0.0:
		_steer(delta)
	var next := global_position + velocity * delta
	var collision := _trace(next)
	if collision.is_empty():
		global_position = next
		return
	var point: Vector3 = collision.position
	if collision.normal == Vector3.ZERO:
		point = global_position
	_explode(point, collision.collider)
	if pierce and collision.collider is Enemy:
		_struck.append(collision.collider)
		global_position = next
	else:
		queue_free()


func _trace(to: Vector3) -> Dictionary:
	var space := get_world_3d().direct_space_state
	# Крупный снаряд ловит цели шире, чем тонкий луч.
	if size > 0.5 and target_mask == Layers.ENEMIES:
		for enemy in Targeting.in_radius(get_tree(), to, size):
			if enemy not in _struck:
				return {"position": to, "normal": Vector3.UP, "collider": enemy}
	var query := PhysicsRayQueryParameters3D.create(global_position, to, Layers.WORLD | target_mask)
	query.hit_from_inside = true
	for struck in _struck:
		if is_instance_valid(struck):
			query.exclude += [(struck as CollisionObject3D).get_rid()]
	return space.intersect_ray(query)


func _explode(point: Vector3, collider: Object) -> void:
	Fx.burst(get_parent(), point, color, maxf(blast_radius, size * 3.0))
	if blast_radius > 1.5:
		EventBus.impact.emit(point, clampf(blast_radius * 0.12, 0.25, 1.0))
	impact.call(point, collider)


func _steer(delta: float) -> void:
	var enemy := Targeting.nearest(get_tree(), global_position, HOMING_REACH)
	if enemy == null:
		return
	var wanted := (enemy.center() - global_position).normalized()
	var dir := velocity.normalized()
	if dir.dot(wanted) < 0.999:
		var turn := minf(homing * delta / maxf(dir.angle_to(wanted), 0.01), 1.0)
		velocity = dir.slerp(wanted, turn) * velocity.length()
		_turn_forward()


func _turn_forward() -> void:
	var dir := velocity.normalized()
	if dir.length() > 0.5 and absf(dir.y) < 0.99:
		look_at(global_position + dir)


func _build_body() -> MeshInstance3D:
	var body := MeshInstance3D.new()
	match shape:
		Shape.ORB:
			var ball := SphereMesh.new()
			ball.radius = size
			ball.height = size * 2.0
			body.mesh = ball
		Shape.BLADE:
			body.mesh = _crescent()
			body.rotation.z = randf_range(-0.5, 0.5)
		Shape.NEEDLE:
			var needle := CylinderMesh.new()
			needle.top_radius = 0.0
			needle.bottom_radius = size * 0.35
			needle.height = size * 5.0
			needle.radial_segments = 6
			body.mesh = needle
			body.rotation.x = -PI * 0.5
		Shape.BIRD:
			body.mesh = _bird()
			body.material_override = FxMaterials.bone(color)
			return body
		Shape.SKULL:
			body.mesh = _skull()
			return body
		Shape.ROCK:
			var rock := SphereMesh.new()
			rock.radius = size
			rock.height = size * 1.7
			rock.radial_segments = 7
			rock.rings = 4
			body.mesh = rock
			body.material_override = FxMaterials.rock(color)
			return body
	var solid := shape != Shape.ORB
	body.material_override = (
		FxMaterials.glow(color, 3.0) if solid else FxMaterials.energy(color, 4.0, 1.0)
	)
	if shape == Shape.BLADE:
		body.material_override.cull_mode = BaseMaterial3D.CULL_DISABLED
	return body


## Плоский полумесяц остриём вперёд.
func _crescent() -> ArrayMesh:
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
	surface.set_normal(Vector3.UP)
	const STEPS := 16
	for i in STEPS + 1:
		var angle := lerpf(-1.35, 1.35, float(i) / STEPS)
		var outer := Vector3(sin(angle), 0, -cos(angle)) * size
		var thickness := size * 0.38 * cos(angle * 1.16)
		surface.add_vertex(outer)
		surface.add_vertex(outer + Vector3(0, 0, maxf(thickness, 0.0)))
	return surface.commit()


## Глиняная птица: тело и расправленные крылья.
func _bird() -> ArrayMesh:
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	_append_ball(surface, Vector3.ZERO, Vector3(0.7, 0.6, 1.5))
	_append_ball(surface, Vector3(0, 0.25, -0.75), Vector3(0.45, 0.45, 0.55))
	for side: float in [-1.0, 1.0]:
		_append_ball(surface, Vector3(0.85 * side, 0.25, 0.1), Vector3(1.5, 0.12, 0.7))
	return surface.commit()


## Череп с глазницами и челюстью.
func _skull() -> ArrayMesh:
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	_append_ball(surface, Vector3(0, 0.2, 0.1), Vector3(1.6, 1.6, 1.8))
	_append_ball(surface, Vector3(0, -0.45, -0.35), Vector3(1.0, 0.7, 1.0))
	surface.set_material(FxMaterials.bone(color))
	var mesh := surface.commit()
	var holes := SurfaceTool.new()
	holes.begin(Mesh.PRIMITIVE_TRIANGLES)
	for side: float in [-1.0, 1.0]:
		_append_ball(holes, Vector3(0.36 * side, 0.16, -0.62), Vector3(0.5, 0.46, 0.36))
	_append_ball(holes, Vector3(0, -0.16, -0.72), Vector3(0.18, 0.26, 0.2))
	for tooth in 4:
		_append_ball(holes, Vector3((tooth - 1.5) * 0.2, -0.5, -0.83), Vector3(0.05, 0.3, 0.1))
	holes.set_material(FxMaterials.dark())
	return holes.commit(mesh)


func _append_ball(surface: SurfaceTool, at: Vector3, extents: Vector3) -> void:
	surface.append_from(
		FxMaterials.ball(), 0, Transform3D(Basis.from_scale(extents * size), at * size)
	)


## Вокруг крупной сферы кружатся лезвия второго цвета.
func _build_orbit() -> Node3D:
	var orbit := Node3D.new()
	for i in 3:
		var arc := MeshInstance3D.new()
		var mesh := TorusMesh.new()
		mesh.inner_radius = size * 1.35
		mesh.outer_radius = size * 1.5
		arc.mesh = mesh
		arc.scale.y = 0.35
		arc.rotation = Vector3(TAU * i / 3.0, 0.9 * i, 0.6)
		arc.material_override = FxMaterials.glow(Color(accent, 0.8), 3.0)
		arc.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		orbit.add_child(arc)
	(
		orbit
		. create_tween()
		. set_loops()
		. tween_property(orbit, "rotation", Vector3(TAU, TAU * 2.0, 0), 1.1)
		. as_relative()
	)
	return orbit


func _build_trail() -> CPUParticles3D:
	var trail := CPUParticles3D.new()
	trail.mesh = FxMaterials.puff_mesh(minf(size, 0.6) * 1.6, Color(color, 0.7), 2.0)
	trail.amount = 14
	trail.lifetime = 0.35
	trail.gravity = Vector3.UP * 1.5
	trail.spread = 180.0
	trail.initial_velocity_max = 0.8
	var shrink := Curve.new()
	shrink.add_point(Vector2(0, 1))
	shrink.add_point(Vector2(1, 0))
	trail.scale_amount_curve = shrink
	return trail
