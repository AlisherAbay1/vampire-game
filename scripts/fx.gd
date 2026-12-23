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
		mesh.radius = 0.11
		mesh.height = 0.22
		orb.mesh = mesh
		orb.material_override = glow_material(color, 4.0)
		parent.add_child(orb)
		var start := from + Vector3(randf_range(-0.4, 0.4), randf_range(-0.5, 0.5), randf_range(-0.4, 0.4))
		var bend := Vector3(randf_range(-1.0, 1.0), randf_range(0.3, 1.4), randf_range(-1.0, 1.0))
		orb.global_position = start
		var move := func(t: float) -> void:
			if is_instance_valid(target):
				var end := target.global_position + Vector3.UP * 1.2
				orb.global_position = start.lerp(end, t) + bend * sin(t * PI)
		var tween := orb.create_tween()
		tween.tween_interval(time * 0.6 * i / 10.0)
		tween.tween_method(move, 0.0, 1.0, time * 0.4)
		tween.tween_callback(orb.queue_free)
