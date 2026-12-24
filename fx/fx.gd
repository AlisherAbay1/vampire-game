class_name Fx
## Простые визуальные эффекты без внешних файлов.


static func glow_material(color: Color, energy := 2.5) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mat.emission_enabled = true
	mat.emission = Color(color.r, color.g, color.b)
	mat.emission_energy_multiplier = energy
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	return mat


## Вспышка-сфера, которая раздувается до radius и гаснет.
static func burst(parent: Node, pos: Vector3, color: Color, radius: float, time := 0.35) -> void:
	var sphere := MeshInstance3D.new()
	sphere.mesh = SphereMesh.new()
	var mat := glow_material(Color(color, 0.55))
	sphere.material_override = mat
	sphere.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(sphere)
	sphere.global_position = pos
	sphere.scale = Vector3.ONE * 0.2
	var tween := sphere.create_tween().set_parallel()
	tween.tween_property(sphere, "scale", Vector3.ONE * radius * 2.0, time).set_ease(Tween.EASE_OUT)
	tween.tween_property(mat, "albedo_color:a", 0.0, time)
	tween.tween_property(mat, "emission_energy_multiplier", 0.0, time)
	tween.chain().tween_callback(sphere.queue_free)


## Кольцо ударной волны на земле.
static func shockwave(parent: Node, pos: Vector3, color: Color, radius: float) -> void:
	var ring := MeshInstance3D.new()
	var torus := TorusMesh.new()
	torus.inner_radius = 0.8
	torus.outer_radius = 1.0
	ring.mesh = torus
	var mat := glow_material(Color(color, 0.8))
	ring.material_override = mat
	parent.add_child(ring)
	ring.global_position = pos + Vector3.UP * 0.15
	ring.scale = Vector3(0.3, 0.6, 0.3)
	var tween := ring.create_tween().set_parallel()
	tween.tween_property(ring, "scale", Vector3(radius, 0.6, radius), 0.4).set_ease(Tween.EASE_OUT)
	tween.tween_property(mat, "albedo_color:a", 0.0, 0.45)
	tween.chain().tween_callback(ring.queue_free)


## Разлетающиеся капли.
static func splash(parent: Node, pos: Vector3, color: Color, amount := 14) -> void:
	var p := CPUParticles3D.new()
	var mesh := SphereMesh.new()
	mesh.radius = 0.06
	mesh.height = 0.12
	mesh.radial_segments = 6
	mesh.rings = 3
	mesh.material = glow_material(color, 1.2)
	p.mesh = mesh
	p.amount = amount
	p.one_shot = true
	p.explosiveness = 1.0
	p.lifetime = 0.6
	p.direction = Vector3.UP
	p.spread = 70.0
	p.initial_velocity_min = 2.0
	p.initial_velocity_max = 5.0
	parent.add_child(p)
	p.global_position = pos
	p.finished.connect(p.queue_free)
	p.emitting = true


## Поток энергии от врага к вампиру.
static func drain(parent: Node, from: Vector3, target: Node3D, color: Color, time: float) -> void:
	for i in 10:
		var orb := MeshInstance3D.new()
		var mesh := SphereMesh.new()
		mesh.radius = 0.07
		mesh.height = 0.14
		orb.mesh = mesh
		orb.material_override = glow_material(color, 4.0)
		parent.add_child(orb)
		var start := (
			from + Vector3(randf_range(-0.4, 0.4), randf_range(-0.5, 0.5), randf_range(-0.4, 0.4))
		)
		var bend := Vector3(randf_range(-1.0, 1.0), randf_range(0.3, 1.4), randf_range(-1.0, 1.0))
		orb.global_position = start
		var move := func(t: float) -> void:
			if is_instance_valid(target):
				var end := target.global_position + Vector3.UP * 1.0
				orb.global_position = start.lerp(end, t * 0.85) + bend * sin(t * PI) * 0.6
				orb.scale = Vector3.ONE * (1.0 - t * 0.7)
		var tween := orb.create_tween()
		tween.tween_interval(time * 0.6 * i / 10.0)
		tween.tween_method(move, 0.0, 1.0, time * 0.4)
		tween.tween_callback(orb.queue_free)


## Ломаная молния между двумя точками.
static func bolt(
	parent: Node, from: Vector3, to: Vector3, color: Color, width := 0.07, time := 0.22
) -> void:
	var node := MeshInstance3D.new()
	var mesh := ImmediateMesh.new()
	node.mesh = mesh
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var mat := glow_material(color.lightened(0.3), 6.0)
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	var steps := maxi(4, int(from.distance_to(to) / 0.7))
	var jitter := 0.35
	mesh.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP, mat)
	var forward := (to - from).normalized()
	var side := forward.cross(Vector3.UP)
	side = Vector3.RIGHT if side.length() < 0.1 else side.normalized()
	var up := side.cross(forward)
	for i in steps + 1:
		var t := float(i) / steps
		var point := from.lerp(to, t)
		if i > 0 and i < steps:
			point += side * randf_range(-jitter, jitter) + up * randf_range(-jitter, jitter)
		mesh.surface_add_vertex(point + (side + up) * width)
		mesh.surface_add_vertex(point - (side + up) * width)
	mesh.surface_end()
	parent.add_child(node)
	var tween := node.create_tween().set_parallel()
	tween.tween_property(mat, "albedo_color:a", 0.0, time)
	tween.tween_property(mat, "emission_energy_multiplier", 0.0, time)
	tween.chain().tween_callback(node.queue_free)


## Ледяные иглы, вырастающие веером из земли.
static func ice_wave(
	parent: Node, pos: Vector3, forward: Vector3, reach: float, spread: float
) -> void:
	var mat := glow_material(Color(0.6, 0.9, 1.0, 0.85), 0.7)
	mat.roughness = 0.1
	for i in 34:
		var distance := randf_range(1.5, reach)
		var dir := forward.rotated(Vector3.UP, randf_range(-spread, spread))
		var spike := MeshInstance3D.new()
		var mesh := CylinderMesh.new()
		mesh.top_radius = 0.0
		mesh.bottom_radius = randf_range(0.12, 0.28)
		mesh.height = randf_range(0.7, 1.9)
		mesh.radial_segments = 5
		mesh.rings = 1
		spike.mesh = mesh
		spike.material_override = mat
		parent.add_child(spike)
		spike.global_position = pos + dir * distance + Vector3.DOWN * mesh.height * 0.5
		spike.rotation = Vector3(randf_range(-0.4, 0.4), randf() * TAU, randf_range(-0.4, 0.4))
		var tween := spike.create_tween()
		tween.tween_interval(distance * 0.02)
		tween.tween_property(spike, "position:y", pos.y + mesh.height * 0.4, 0.1)
		tween.tween_interval(0.7)
		tween.tween_property(spike, "position:y", pos.y - mesh.height, 0.4)
		tween.tween_callback(spike.queue_free)


## Росчерки клинков вокруг точки.
static func slashes(
	parent: Node, center: Vector3, color: Color, radius: float, amount := 12
) -> void:
	for i in amount:
		var dir := (
			Vector3(randf_range(-1, 1), randf_range(-0.2, 0.5), randf_range(-1, 1)).normalized()
		)
		var middle := center + dir * randf_range(1.5, radius)
		var along := (
			dir.cross(Vector3(randf(), randf(), randf())).normalized() * randf_range(1.0, 2.6)
		)
		streak(parent, middle - along, middle + along, color)


## Прямой росчерк, который быстро гаснет.
static func streak(
	parent: Node, from: Vector3, to: Vector3, color: Color, width := 0.05, time := 0.22
) -> void:
	var node := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = Vector3(width, width, 1.0)
	node.mesh = mesh
	var mat := glow_material(color, 5.0)
	node.material_override = mat
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(node)
	node.global_position = (from + to) * 0.5
	var dir := to - from
	node.look_at(to, Vector3.RIGHT if absf(dir.normalized().y) > 0.95 else Vector3.UP)
	node.scale = Vector3(1.0, 1.0, dir.length())
	var tween := node.create_tween()
	tween.tween_property(node, "scale:x", 0.05, time)
	tween.parallel().tween_property(node, "scale:y", 0.05, time)
	tween.tween_callback(node.queue_free)


## Взрыв сектором вперёд.
static func cone_blast(
	parent: Node, from: Vector3, forward: Vector3, reach: float, half_angle: float, color: Color
) -> void:
	for i in 9:
		var dir := forward.rotated(Vector3.UP, randf_range(-half_angle, half_angle) * 0.8)
		burst(parent, from + dir * randf_range(1.5, reach), color, randf_range(0.8, 2.0), 0.4)
