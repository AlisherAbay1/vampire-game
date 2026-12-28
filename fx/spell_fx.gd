class_name SpellFx
## Разовые эффекты заклинаний и клинков: молнии, лёд, росчерки, поток силы.

const SPARK_SIZE := 0.14
const PALM := preload("res://assets/fx/palm.png")

static var _hand: ArrayMesh


## Поток энергии от врага к вампиру.
static func drain(parent: Node, from: Vector3, target: Node3D, color: Color, time: float) -> void:
	var mat := FxMaterials.glow(color, 4.0)
	# Тот, к кому течёт кровь, может погибнуть раньше, чем она дотечёт.
	var goal: WeakRef = weakref(target)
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
			var drinker := goal.get_ref() as Node3D
			if drinker:
				var end := drinker.global_position + Vector3.UP * 1.0
				orb.global_position = start.lerp(end, t * 0.85) + bend * sin(t * PI) * 0.6
				orb.scale = Vector3.ONE * SPARK_SIZE * (1.0 - t * 0.7)
		var tween := orb.create_tween()
		tween.tween_interval(time * 0.6 * i / 10.0)
		tween.tween_method(move, 0.0, 1.0, time * 0.4)
		tween.tween_callback(orb.queue_free)


## Ледяные иглы, вырастающие веером из земли.
static func ice_wave(
	parent: Node, pos: Vector3, forward: Vector3, reach: float, spread: float
) -> void:
	var mat := FxMaterials.ice(Color(0.5, 0.85, 1.0))
	Puffs.cloud(parent, pos + forward * reach * 0.5, Blast.MIST, reach * 0.3, 1.1, 0.2, 0.25)
	for i in 34:
		var distance := randf_range(1.5, reach)
		var dir := forward.rotated(Vector3.UP, randf_range(-spread, spread))
		var spike := MeshInstance3D.new()
		var width := randf_range(0.3, 0.7)
		var height := randf_range(0.8, 2.6)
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


## Песок стягивается вокруг тела и сжимается.
static func coffin(victim: Enemy, color: Color, time: float) -> void:
	var shell := MeshInstance3D.new()
	shell.mesh = FxMaterials.ball()
	shell.material_override = FxMaterials.stone(color)
	# Песок летит к телу со всех сторон.
	var sand := Puffs.trail(Puffs.smoke_mesh(1.3, color, 0.7), 26, 0.6)
	sand.local_coords = true
	sand.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE_SURFACE
	sand.emission_sphere_radius = 1.6
	sand.radial_accel_min = -9.0
	sand.radial_accel_max = -5.0
	sand.tangential_accel_min = 6.0
	sand.tangential_accel_max = 10.0
	shell.add_child(sand)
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


## Удар ладонью: светящийся отпечаток вылетает вперёд и гаснет.
static func palms(
	parent: Node, center: Vector3, color: Color, accent: Color, forward: Vector3
) -> void:
	var side := forward.cross(Vector3.UP)
	for i in 2:
		var at := center + side * randf_range(-2.0, 2.0) + Vector3.UP * randf_range(-0.8, 0.9)
		var hand := Fx.prop(parent, FxMaterials.plane(), _palm(color), at - forward * 0.6)
		var size := randf_range(0.4, 0.65)
		var turn := Basis.looking_at(forward) * Basis(Vector3.RIGHT, PI * 0.5)
		var mirror := 1.0 if i == 0 else -1.0
		hand.basis = turn * Basis(Vector3.UP, randf_range(-0.35, 0.35))
		hand.scale = Vector3(size * mirror, 1, size)
		var tween := hand.create_tween().set_parallel()
		tween.tween_property(hand, "global_position", at + forward * 0.8, 0.16)
		tween.tween_property(hand, "transparency", 1.0, 0.14).set_delay(0.14)
		tween.chain().tween_callback(hand.queue_free)
		if randf() < 0.35:
			Blast.play(parent, at + forward * 0.8, Matter.Kind.SPIRIT, color, accent, 0.5)


static func _palm(color: Color) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	mat.albedo_texture = PALM
	mat.albedo_color = color * 1.05
	mat.albedo_color.a = 1.0
	return mat


## Струя огня из рук: языки летят сектором и тают.
static func fire_cone(
	parent: Node,
	from: Vector3,
	forward: Vector3,
	reach: float,
	half_angle: float,
	paint: AbilityData
) -> void:
	for i in 7:
		var share := (i + 1) / 7.0
		var dir := forward.rotated(Vector3.UP, randf_range(-half_angle, half_angle) * 0.7)
		var spot := from + dir * reach * share
		var size := lerpf(0.7, 2.0, share)
		var tween := parent.create_tween()
		tween.tween_interval(share * 0.14)
		tween.tween_callback(
			Blast.play.bind(parent, spot, Matter.of(paint), paint.color, paint.second_color(), size)
		)


## Невидимая сила: кольца сжатого воздуха несутся вперёд и рвут землю.
static func force_cone(
	parent: Node, from: Vector3, forward: Vector3, reach: float, color: Color, accent: Color
) -> void:
	var core := FxMaterials.two_color(FxMaterials.SWIRL, color, accent, 1.4)
	var ball := Fx.prop(parent, FxMaterials.ball(), core, from + forward * 1.8)
	ball.scale = Vector3.ONE * 0.5
	var fly := ball.create_tween().set_parallel()
	fly.tween_property(ball, "global_position", from + forward * reach, 0.5)
	fly.tween_property(ball, "scale", Vector3.ONE * 3.4, 0.5)
	fly.tween_method(Fx.fader(core), 1.0, 0.0, 0.2).set_delay(0.3)
	fly.chain().tween_callback(ball.queue_free)
	for i in 4:
		var mat := FxMaterials.two_color(FxMaterials.WAVE, color, accent, 1.6)
		var ring := Fx.prop(parent, FxMaterials.plane(), mat, from + forward * (1.5 + i * 0.8))
		ring.basis = Basis.looking_at(forward) * Basis(Vector3.RIGHT, PI * 0.5)
		ring.scale = Vector3.ONE * 0.4
		var tween := ring.create_tween().set_parallel()
		var end := from + forward * reach * (0.45 + i * 0.18)
		tween.tween_property(ring, "global_position", end, 0.4).set_ease(Tween.EASE_OUT)
		tween.tween_property(ring, "scale", Vector3.ONE * (1.6 + i * 0.7), 0.4)
		tween.tween_method(Fx.fader(mat), 1.0, 0.0, 0.4)
		tween.chain().tween_callback(ring.queue_free)
	for i in 3:
		var spot := from + forward * reach * (i + 1) / 3.5 + Vector3.DOWN * 0.8
		Puffs.cloud(parent, spot, Blast.DUST.lerp(color, 0.3), 1.2, 0.9, 1.0, 0.35)


## Цепь с крюком: звенья натягиваются от руки до цели и осыпаются.
static func chain(parent: Node, from: Vector3, to: Vector3, color: Color) -> void:
	var links := MultiMesh.new()
	links.transform_format = MultiMesh.TRANSFORM_3D
	links.mesh = _link(color)
	var way := to - from
	var count := clampi(int(way.length() / 0.17), 3, 220)
	links.instance_count = count
	var turn := Basis.looking_at(
		way.normalized(), Vector3.RIGHT if absf(way.normalized().y) > 0.95 else Vector3.UP
	)
	for i in count:
		var place := way * (i + 0.5) / count + Vector3.DOWN * sin(PI * i / count) * 0.25
		# Звенья продеты друг в друга, каждое следующее повёрнуто на четверть.
		links.set_instance_transform(
			i, Transform3D(turn * Basis(Vector3.BACK, i * PI * 0.5), place)
		)
	var node := MultiMeshInstance3D.new()
	node.multimesh = links
	parent.add_child(node)
	node.global_position = from
	var hook := Fx.prop(node, FxShapes.icicle(color), FxMaterials.sheet(color, 0.6), to)
	hook.basis = turn.scaled(Vector3.ONE * 0.7)
	links.visible_instance_count = 0
	var tween := node.create_tween()
	tween.tween_property(links, "visible_instance_count", count, 0.07)
	tween.tween_interval(0.3)
	tween.tween_property(node, "position:y", node.position.y - 1.4, 0.18).set_ease(Tween.EASE_IN)
	tween.tween_callback(node.queue_free)
	Fx.sparks(parent, to, color, 1.4)


static func _link(color: Color) -> Mesh:
	return FxMaterials.cached(
		[&"link", color],
		func() -> Mesh:
			var ring := TorusMesh.new()
			ring.inner_radius = 0.045
			ring.outer_radius = 0.075
			ring.rings = 10
			ring.ring_segments = 5
			var surface := SurfaceTool.new()
			surface.begin(Mesh.PRIMITIVE_TRIANGLES)
			surface.append_from(
				ring, 0, Transform3D(Basis.from_scale(Vector3(0.8, 1, 1.6)), Vector3.ZERO)
			)
			var steel := FxMaterials.sheet(color, 0.35)
			steel.metallic = 0.7
			steel.roughness = 0.3
			surface.set_material(steel)
			return surface.commit()
	)


## Костяная кисть с растопыренными пальцами, ладонь смотрит вверх.
static func hand_mesh() -> ArrayMesh:
	if _hand:
		return _hand
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	_bone(surface, Vector3(-0.05, -0.4, 0), Vector3(-0.045, 0.6, 0), 0.055)
	_bone(surface, Vector3(0.07, -0.4, 0.02), Vector3(0.05, 0.6, 0.02), 0.04)
	for i in 4:
		var spread := (i - 1.5) * 0.2
		var knuckle := Vector3(spread * 0.75, 0.9 - absf(spread) * 0.15, 0.0)
		_bone(surface, Vector3(spread * 0.3, 0.63, 0), knuckle, 0.05)
		_finger(surface, knuckle, spread, 0.17 - absf(spread) * 0.12)
	_bone(surface, Vector3(-0.08, 0.63, 0), Vector3(-0.23, 0.76, -0.05), 0.048)
	_finger(surface, Vector3(-0.23, 0.76, -0.05), -0.75, 0.13)
	_hand = surface.commit()
	return _hand


## Три сустава загибаются вперёд, на конце коготь.
static func _finger(surface: SurfaceTool, root: Vector3, spread: float, length: float) -> void:
	var at := root
	for joint in 3:
		var bend := 0.15 + joint * 0.5
		var way := Vector3(sin(spread) * 1.1, cos(bend), -sin(bend)).normalized()
		var next := at + way * length * (1.0 - joint * 0.18)
		_bone(surface, at, next, 0.042 - joint * 0.011)
		at = next


static func _bone(surface: SurfaceTool, from: Vector3, to: Vector3, radius: float) -> void:
	var mesh := CapsuleMesh.new()
	mesh.radius = radius
	mesh.height = from.distance_to(to) + radius * 2.0
	mesh.radial_segments = 6
	mesh.rings = 1
	var turn := Basis(Quaternion(Vector3.UP, (to - from).normalized()))
	surface.append_from(mesh, 0, Transform3D(turn, (from + to) * 0.5))
