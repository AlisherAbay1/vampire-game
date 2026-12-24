class_name SpellFx
## Разовые эффекты заклинаний и клинков: молнии, лёд, росчерки, поток силы.

const SPARK_SIZE := 0.14

static var _hand: ArrayMesh


## Поток энергии от врага к вампиру.
static func drain(parent: Node, from: Vector3, target: Node3D, color: Color, time: float) -> void:
	var mat := FxMaterials.glow(color, 4.0)
	for i in 10:
		var orb := MeshInstance3D.new()
		orb.mesh = FxMaterials.ball()
		orb.scale = Vector3.ONE * SPARK_SIZE
		orb.material_override = mat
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
				orb.scale = Vector3.ONE * SPARK_SIZE * (1.0 - t * 0.7)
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
	var mat := FxMaterials.glow(color.lightened(0.3), 6.0)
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
	var mat := FxMaterials.glow(Color(0.6, 0.9, 1.0, 0.85), 0.7)
	mat.roughness = 0.1
	for i in 34:
		var distance := randf_range(1.5, reach)
		var dir := forward.rotated(Vector3.UP, randf_range(-spread, spread))
		var spike := MeshInstance3D.new()
		var width := randf_range(0.24, 0.56)
		var height := randf_range(0.7, 1.9)
		spike.mesh = FxMaterials.spike()
		spike.material_override = mat
		parent.add_child(spike)
		spike.global_position = pos + dir * distance + Vector3.DOWN * height * 0.5
		spike.rotation = Vector3(randf_range(-0.4, 0.4), randf() * TAU, randf_range(-0.4, 0.4))
		spike.scale = Vector3(width, height, width)
		var tween := spike.create_tween()
		tween.tween_interval(distance * 0.02)
		tween.tween_property(spike, "position:y", pos.y + height * 0.4, 0.1)
		tween.tween_interval(0.7)
		tween.tween_property(spike, "position:y", pos.y - height, 0.4)
		tween.tween_callback(spike.queue_free)


## Шипы, пронзающие землю внутри круга.
static func spikes(parent: Node, pos: Vector3, color: Color, radius: float) -> void:
	var mat := FxMaterials.rock(color)
	for i in 9:
		var away := sqrt(i / 9.0) * radius * 0.85
		var at := pos + Vector3(cos(i * 2.4), 0, sin(i * 2.4)) * away
		if FxMaterials.blocks_view(parent, at):
			continue
		var height := randf_range(1.4, 2.6) * (1.3 - away / radius * 0.5)
		var spike := MeshInstance3D.new()
		spike.mesh = FxMaterials.spike()
		spike.material_override = mat
		parent.add_child(spike)
		spike.global_position = at + Vector3.DOWN * height * 0.5
		spike.rotation = Vector3(randf_range(-0.25, 0.25), randf() * TAU, randf_range(-0.25, 0.25))
		spike.scale = Vector3(height * 0.3, height, height * 0.3)
		var tween := spike.create_tween()
		tween.tween_property(spike, "position:y", at.y + height * 0.4, 0.08)
		tween.tween_interval(0.5)
		tween.tween_property(spike, "position:y", at.y - height, 0.35)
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
	node.mesh = FxMaterials.box()
	var mat := FxMaterials.glow(color, 5.0)
	node.material_override = mat
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(node)
	node.global_position = (from + to) * 0.5
	var dir := to - from
	node.look_at(to, Vector3.RIGHT if absf(dir.normalized().y) > 0.95 else Vector3.UP)
	node.scale = Vector3(width, width, dir.length())
	var tween := node.create_tween()
	tween.tween_property(node, "scale:x", width * 0.05, time)
	tween.parallel().tween_property(node, "scale:y", width * 0.05, time)
	tween.tween_callback(node.queue_free)


## Взрыв сектором вперёд.
static func cone_blast(
	parent: Node, from: Vector3, forward: Vector3, reach: float, half_angle: float, color: Color
) -> void:
	for i in 9:
		var dir := forward.rotated(Vector3.UP, randf_range(-half_angle, half_angle) * 0.8)
		Fx.burst(parent, from + dir * randf_range(1.5, reach), color, randf_range(0.8, 2.0), 0.4)


## Песок стягивается вокруг тела и сжимается.
static func coffin(victim: Enemy, color: Color, time: float) -> void:
	var shell := MeshInstance3D.new()
	shell.mesh = FxMaterials.ball()
	shell.material_override = FxMaterials.rock(color)
	var height := victim.data.height
	shell.position.y = height * 0.5
	shell.scale = Vector3(height, height, height) * 1.3
	victim.add_child(shell)
	Fx.dust(victim.get_parent(), victim.global_position, 1.2 + victim.data.radius, color)
	var girth := victim.data.radius * 2.0 + 0.5
	var tween := shell.create_tween()
	(
		tween
		. tween_property(shell, "scale", Vector3(girth, height * 1.1, girth), time * 0.6)
		. set_trans(Tween.TRANS_BACK)
		. set_ease(Tween.EASE_OUT)
	)
	tween.tween_property(shell, "scale", Vector3(girth, height, girth) * 0.75, time * 0.4)
	tween.tween_callback(shell.queue_free)


## Вращающийся купол вокруг вампира.
static func dome(body: Node3D, color: Color, accent: Color, radius: float, time: float) -> void:
	var shell := MeshInstance3D.new()
	shell.mesh = FxMaterials.ball()
	shell.material_override = FxMaterials.energy(color, 1.3, 0.06)
	shell.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	shell.position.y = 1.0
	shell.scale = Vector3.ONE * radius
	body.add_child(shell)
	var tween := shell.create_tween()
	tween.tween_property(shell, "scale", Vector3.ONE * radius * 2.0, time * 0.4)
	tween.parallel().tween_property(shell, "rotation:y", TAU, time)
	tween.tween_callback(shell.queue_free)
	Fx.shockwave(body.get_parent(), body.global_position, color, radius, accent)


## Отпечаток ладони из света.
static func palms(
	parent: Node, center: Vector3, color: Color, accent: Color, forward: Vector3
) -> void:
	var side := forward.cross(Vector3.UP)
	for i in 2:
		var at := center + side * randf_range(-1.2, 1.2) + Vector3.UP * randf_range(-0.6, 0.7)
		Fx.runes(parent, at, color, accent, 0.45, 0.25, -forward)
		streak(parent, at - forward * 1.4, at, color, 0.05, 0.16)


## Костяная кисть с растопыренными пальцами, ладонь смотрит вверх.
static func hand_mesh() -> ArrayMesh:
	if _hand:
		return _hand
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	_bone(surface, Vector3(0, -0.4, 0), Vector3(0, 0.75, 0), 0.05)
	_bone(surface, Vector3(0.11, -0.4, 0.02), Vector3(0.06, 0.7, 0.03), 0.035)
	for i in 5:
		var spread := (i - 2) * 0.32
		var palm := Vector3(sin(spread) * 0.17, 0.92, 0)
		var joint := palm + Vector3(sin(spread) * 0.2, 0.2, 0.05)
		_bone(surface, Vector3(0, 0.72, 0), palm, 0.045)
		_bone(surface, palm, joint, 0.035)
		_bone(surface, joint, joint + Vector3(sin(spread) * 0.05, 0.08, 0.17), 0.028)
	_hand = surface.commit()
	return _hand


static func _bone(surface: SurfaceTool, from: Vector3, to: Vector3, radius: float) -> void:
	var mesh := CapsuleMesh.new()
	mesh.radius = radius
	mesh.height = from.distance_to(to) + radius * 2.0
	mesh.radial_segments = 6
	mesh.rings = 1
	var turn := Basis(Quaternion(Vector3.UP, (to - from).normalized()))
	surface.append_from(mesh, 0, Transform3D(turn, (from + to) * 0.5))
