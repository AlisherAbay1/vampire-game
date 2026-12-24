class_name Fx
## Простые визуальные эффекты без внешних файлов.

## Больше вспышек света разом видеокарте ни к чему.
const MAX_FLASHES := 6
const BLOOD := Color(0.62, 0.0, 0.03)

static var _flashes := 0


## Вспышка: шар энергии, ослепительная середина, искры и свет.
static func burst(parent: Node, pos: Vector3, color: Color, radius: float, time := 0.35) -> void:
	var sphere := MeshInstance3D.new()
	sphere.mesh = SphereMesh.new()
	var mat := FxMaterials.energy(color, 1.7, 0.12)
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
	core.mesh = FxMaterials.puff_mesh(1.0, Color(color.lerp(Color.WHITE, 0.4), 0.8), 1.2)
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
	needle.material = FxMaterials.glow(color.lightened(0.35), 5.0)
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
	var mat := FxMaterials.two_color(FxMaterials.WAVE, color, accent, 1.1)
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
	var mat := FxMaterials.two_color(FxMaterials.RUNES, color, accent, 1.5)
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
	p.mesh = FxMaterials.puff_mesh(1.7, Color(color, 0.4), 0.8)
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
	var mat := FxMaterials.two_color(FxMaterials.BEAM, color, accent, 0.9)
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
	drop.material = FxMaterials.wet(color)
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


## Разлетающиеся капли.
static func splash(parent: Node, pos: Vector3, color: Color, amount := 14) -> void:
	var p := CPUParticles3D.new()
	p.mesh = FxMaterials.puff_mesh(0.22, color, 1.3)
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
