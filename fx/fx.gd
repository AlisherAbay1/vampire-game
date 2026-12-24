class_name Fx
## Простые визуальные эффекты без внешних файлов.

const ENERGY := preload("res://fx/shaders/energy.gdshader")
const RUNES := preload("res://fx/shaders/rune_circle.gdshader")
const WAVE := preload("res://fx/shaders/wave_ring.gdshader")
const BEAM := preload("res://fx/shaders/beam.gdshader")
## Больше вспышек света разом видеокарте ни к чему.
const MAX_FLASHES := 6
const BLOOD := Color(0.62, 0.0, 0.03)

static var _soft_texture: GradientTexture2D
static var _flashes := 0


static func glow_material(color: Color, energy := 2.5) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mat.emission_enabled = true
	mat.emission = Color(color.r, color.g, color.b)
	mat.emission_energy_multiplier = energy
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	return mat


## Камень с раскалённым отливом.
static func rock_material(color: Color) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.16, 0.14, 0.15).lerp(color, 0.12)
	mat.roughness = 0.95
	mat.emission_enabled = true
	mat.emission = color
	mat.emission_energy_multiplier = 0.25
	return mat


## Шар энергии с яркой кромкой. core задаёт плотность середины.
static func energy_material(color: Color, energy := 3.0, core := 0.3) -> ShaderMaterial:
	var mat := ShaderMaterial.new()
	mat.shader = ENERGY
	mat.set_shader_parameter(&"tint", color)
	mat.set_shader_parameter(&"energy", energy)
	mat.set_shader_parameter(&"core", core)
	return mat


## Мягкое пятно, которое всегда смотрит на камеру: для дыма, искр и следов.
static func puff_mesh(size: float, color: Color, energy := 1.5) -> QuadMesh:
	if _soft_texture == null:
		var gradient := Gradient.new()
		gradient.colors = [Color.WHITE, Color(1, 1, 1, 0)]
		_soft_texture = GradientTexture2D.new()
		_soft_texture.gradient = gradient
		_soft_texture.fill = GradientTexture2D.FILL_RADIAL
		_soft_texture.fill_from = Vector2(0.5, 0.5)
		_soft_texture.fill_to = Vector2(0.5, 0.0)
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.albedo_color = Color(color.r * energy, color.g * energy, color.b * energy, color.a)
	mat.albedo_texture = _soft_texture
	mat.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	mat.billboard_keep_scale = true
	mat.vertex_color_use_as_albedo = true
	var mesh := QuadMesh.new()
	mesh.size = Vector2.ONE * size
	mesh.material = mat
	return mesh


## Материал для плоских и трубчатых эффектов с двумя цветами.
static func two_color(shader: Shader, color: Color, accent: Color, energy: float) -> ShaderMaterial:
	var mat := ShaderMaterial.new()
	mat.shader = shader
	mat.set_shader_parameter(&"tint", Color(color, 1.0))
	mat.set_shader_parameter(&"accent", Color(accent, 1.0))
	mat.set_shader_parameter(&"energy", energy)
	return mat


## Вспышка: шар энергии, ослепительная середина, искры и свет.
static func burst(parent: Node, pos: Vector3, color: Color, radius: float, time := 0.35) -> void:
	var sphere := MeshInstance3D.new()
	sphere.mesh = SphereMesh.new()
	var mat := energy_material(color, 1.7, 0.12)
	sphere.material_override = mat
	sphere.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(sphere)
	sphere.global_position = pos
	sphere.scale = Vector3.ONE * 0.2
	var tween := sphere.create_tween().set_parallel()
	(
		tween
		. tween_property(sphere, "scale", Vector3.ONE * radius * 2.0, time)
		. set_ease(Tween.EASE_OUT)
		. set_trans(Tween.TRANS_CUBIC)
	)
	tween.tween_method(_fader(mat), 1.0, 0.0, time)
	tween.chain().tween_callback(sphere.queue_free)
	var core := MeshInstance3D.new()
	core.mesh = puff_mesh(1.0, Color(color.lerp(Color.WHITE, 0.4), 0.8), 1.2)
	core.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	sphere.add_child(core)
	core.create_tween().tween_property(core, "scale", Vector3.ONE * 0.05, time * 0.7)
	if radius > 0.8:
		sparks(parent, pos, color, radius)
		flash(parent, pos, color, radius * 3.0, time)


## Искры, которые летят во все стороны и падают.
static func sparks(parent: Node, pos: Vector3, color: Color, radius: float) -> void:
	var p := CPUParticles3D.new()
	var needle := BoxMesh.new()
	needle.size = Vector3(0.035, 0.3, 0.035)
	needle.material = glow_material(color.lightened(0.35), 5.0)
	p.mesh = needle
	p.particle_flag_align_y = true
	p.amount = clampi(int(radius * 7.0), 8, 36)
	p.lifetime = 0.55
	p.spread = 180.0
	p.initial_velocity_min = radius * 2.0
	p.initial_velocity_max = radius * 4.5 + 2.0
	p.gravity = Vector3.DOWN * 12.0
	_shrinking(p)
	_play_once(p, parent, pos)


## Короткая вспышка света, которая освещает стены вокруг.
static func flash(parent: Node, pos: Vector3, color: Color, reach: float, time := 0.3) -> void:
	if _flashes >= MAX_FLASHES:
		return
	_flashes += 1
	var light := OmniLight3D.new()
	light.light_color = color
	light.light_energy = 1.6
	light.omni_range = clampf(reach, 4.0, 18.0)
	light.tree_exited.connect(func() -> void: _flashes -= 1)
	parent.add_child(light)
	light.global_position = pos + Vector3.UP * 1.5
	var tween := light.create_tween()
	tween.tween_property(light, "light_energy", 0.0, time)
	tween.tween_callback(light.queue_free)


## Кольцо ударной волны на земле.
static func shockwave(
	parent: Node, pos: Vector3, color: Color, radius: float, accent := Color.WHITE
) -> void:
	var mat := two_color(WAVE, color, accent, 1.1)
	var ring := _flat_quad(parent, pos + Vector3.UP * 0.12, mat)
	ring.scale = Vector3.ONE * 0.3
	var tween := ring.create_tween().set_parallel()
	(
		tween
		. tween_property(ring, "scale", Vector3.ONE * radius, 0.45)
		. set_ease(Tween.EASE_OUT)
		. set_trans(Tween.TRANS_CUBIC)
	)
	tween.tween_method(_fader(mat), 1.0, 0.0, 0.5)
	tween.chain().tween_callback(ring.queue_free)
	if radius > 3.0:
		dust(parent, pos, radius * 0.6, color.lerp(Color(0.4, 0.37, 0.36), 0.75))


## Магический круг. normal: куда он смотрит, по умолчанию лежит на земле.
static func runes(
	parent: Node,
	pos: Vector3,
	color: Color,
	accent: Color,
	radius: float,
	time := 0.7,
	normal := Vector3.UP
) -> MeshInstance3D:
	var mat := two_color(RUNES, color, accent, 1.5)
	mat.set_shader_parameter(&"points", float(randi_range(5, 8)))
	mat.set_shader_parameter(&"seed", randf() * 100.0)
	mat.set_shader_parameter(&"fade", 0.0)
	var circle := _flat_quad(parent, pos, mat)
	if normal != Vector3.UP:
		circle.quaternion = Quaternion(Vector3.UP, normal.normalized())
	circle.scale = Vector3.ONE * radius * 0.2
	var grow := circle.create_tween()
	(
		grow
		. tween_property(circle, "scale", Vector3.ONE * radius, minf(time * 0.35, 0.3))
		. set_trans(Tween.TRANS_BACK)
		. set_ease(Tween.EASE_OUT)
	)
	var fade := circle.create_tween()
	fade.tween_method(_fader(mat), 0.0, 1.0, minf(time * 0.2, 0.15))
	fade.tween_interval(time * 0.45)
	fade.tween_method(_fader(mat), 1.0, 0.0, time * 0.35)
	fade.tween_callback(circle.queue_free)
	return circle


## Клубы пыли, расползающиеся по земле.
static func dust(parent: Node, pos: Vector3, radius: float, color: Color) -> void:
	var p := CPUParticles3D.new()
	p.mesh = puff_mesh(1.7, Color(color, 0.4), 0.8)
	p.amount = clampi(int(radius * 6.0), 8, 30)
	p.lifetime = 1.0
	p.emission_shape = CPUParticles3D.EMISSION_SHAPE_RING
	p.emission_ring_axis = Vector3.UP
	p.emission_ring_radius = radius
	p.emission_ring_inner_radius = radius * 0.3
	p.emission_ring_height = 0.2
	p.direction = Vector3.UP
	p.spread = 70.0
	p.initial_velocity_max = 2.2
	p.gravity = Vector3.UP * 0.6
	_shrinking(p)
	_play_once(p, parent, pos + Vector3.UP * 0.3)


## Столб света от земли вверх.
static func pillar(
	parent: Node, pos: Vector3, color: Color, accent: Color, radius: float, height: float
) -> void:
	var mat := two_color(BEAM, color, accent, 0.9)
	mat.set_shader_parameter(&"length_scale", height)
	var column := MeshInstance3D.new()
	var mesh := CylinderMesh.new()
	mesh.top_radius = 1.0
	mesh.bottom_radius = 1.0
	mesh.height = height
	mesh.cap_top = false
	mesh.cap_bottom = false
	column.mesh = mesh
	column.material_override = mat
	column.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(column)
	column.global_position = pos + Vector3.UP * height * 0.5
	column.scale = Vector3(radius, 1, radius)
	var tween := column.create_tween()
	tween.tween_property(column, "scale", Vector3(0.02, 1, 0.02), 0.45).set_ease(Tween.EASE_IN)
	tween.tween_callback(column.queue_free)


static func _flat_quad(parent: Node, pos: Vector3, material: Material) -> MeshInstance3D:
	var node := MeshInstance3D.new()
	var mesh := PlaneMesh.new()
	mesh.size = Vector2(2, 2)
	node.mesh = mesh
	node.material_override = material
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(node)
	node.global_position = pos
	return node


static func _fader(mat: ShaderMaterial) -> Callable:
	return func(value: float) -> void: mat.set_shader_parameter(&"fade", value)


static func _shrinking(p: CPUParticles3D) -> void:
	var curve := Curve.new()
	curve.add_point(Vector2(0, 1))
	curve.add_point(Vector2(1, 0))
	p.scale_amount_curve = curve


static func _play_once(p: CPUParticles3D, parent: Node, pos: Vector3) -> void:
	p.one_shot = true
	p.explosiveness = 0.95
	p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(p)
	p.global_position = pos
	p.finished.connect(p.queue_free)
	p.emitting = true


## Кровь из раны: струя по ходу удара и лужа на земле.
static func blood(parent: Node3D, pos: Vector3, push: Vector3, color: Color, amount: float) -> void:
	var drops := CPUParticles3D.new()
	var drop := SphereMesh.new()
	drop.radius = 0.05
	drop.height = 0.18
	drop.radial_segments = 6
	drop.rings = 3
	drop.material = _wet_material(color)
	drops.mesh = drop
	drops.particle_flag_align_y = true
	drops.amount = clampi(int(amount * 20.0), 10, 40)
	drops.lifetime = 0.7
	var along := push.normalized() if push.length() > 0.1 else Vector3.UP
	drops.direction = (along + Vector3.UP * 0.5).normalized()
	drops.spread = 38.0
	drops.initial_velocity_min = 2.0
	drops.initial_velocity_max = 5.0 + push.length() * 0.35
	drops.gravity = Vector3.DOWN * 18.0
	drops.scale_amount_min = 0.4
	drops.scale_amount_max = 1.3
	_shrinking(drops)
	_play_once(drops, parent, pos)
	BloodStain.spill(parent, pos + along * randf_range(0.2, 1.2), color, amount)


static func _wet_material(color: Color) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mat.roughness = 0.15
	mat.emission_enabled = true
	mat.emission = color
	mat.emission_energy_multiplier = 0.35
	return mat


## Разлетающиеся капли.
static func splash(parent: Node, pos: Vector3, color: Color, amount := 14) -> void:
	var p := CPUParticles3D.new()
	p.mesh = puff_mesh(0.22, color, 1.3)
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
