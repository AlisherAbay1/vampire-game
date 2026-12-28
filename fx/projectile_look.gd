class_name ProjectileLook
## Внешность снарядов: тело по форме, кольца вокруг крупных сфер и след из частиц.


static func body(projectile: Projectile) -> Node3D:
	var color := projectile.color
	var accent := projectile.accent
	var size := projectile.size
	var node: Node3D
	match projectile.shape:
		Projectile.Shape.BLADE:
			node = _blade(projectile)
		Projectile.Shape.NEEDLE:
			var needle := _part(FxMaterials.spike(), FxMaterials.glow(color, 2.0))
			needle.rotation.x = -PI * 0.5
			needle.scale = Vector3(size * 0.7, size * 5.0, size * 0.7)
			node = needle
		Projectile.Shape.BIRD:
			node = _part(_bird(size), FxMaterials.bone(color))
		Projectile.Shape.SKULL:
			node = _spinning(skull(size, color), 1.0, Vector3(0, 7, 0))
		Projectile.Shape.ROCK:
			node = _part(_rock(size), FxMaterials.rock(color))
		Projectile.Shape.COB:
			var cob := _part(CornFx.cob_mesh(), null, size * 4.0)
			cob.rotation.x = -PI * 0.5
			node = cob
		Projectile.Shape.KERNEL:
			var kernel := _part(FxMaterials.ball(), FxMaterials.glow(color, 0.8))
			kernel.scale = Vector3(1.6, 1.3, 2.2) * size
			node = kernel
		Projectile.Shape.BAT:
			node = _bat(size, color, accent)
		Projectile.Shape.FEATHER:
			var feather := _spinning(FxShapes.feather(color, accent), size * 5.0, Vector3(0, 0, 9))
			# Наклонено, иначе от первого лица перо видно ребром.
			(feather.get_child(0) as Node3D).rotation.x = 0.6
			node = feather
		Projectile.Shape.PETAL:
			node = _spinning(FxShapes.petal(color), size * 2.6, Vector3(3, 5, 7))
		Projectile.Shape.ICICLE:
			node = _spinning(FxShapes.icicle(color), size * 6.0, Vector3(0, 0, 3))
		Projectile.Shape.BONE:
			node = _spinning(FxShapes.bone_spear(color), size * 5.0, Vector3(0, 0, 5))
		Projectile.Shape.IMP:
			node = _imp(size, color, accent)
		Projectile.Shape.SHURIKEN:
			node = _shuriken(size, color, accent)
		Projectile.Shape.KEG:
			node = _tumbling(BeerFx.keg(), size * 2.4)
		_:
			node = _sphere(projectile)
	return node


static func _sphere(projectile: Projectile) -> Node3D:
	return orb(projectile.matter, projectile.color, projectile.accent, projectile.size)


## Шар показывает, из чего он: огонь, тьма, вихрь, вода, лёд.
static func orb(matter: Matter.Kind, color: Color, accent: Color, size: float) -> Node3D:
	var mat: ShaderMaterial
	match matter:
		Matter.Kind.FIRE, Matter.Kind.BLACK_FIRE:
			mat = FxMaterials.two_color(FxMaterials.FIREBALL, color, accent, 1.2)
		Matter.Kind.SHADOW:
			mat = FxMaterials.two_color(FxMaterials.VOID, color, accent, 2.6)
		Matter.Kind.WIND, Matter.Kind.SPIRIT:
			mat = FxMaterials.two_color(FxMaterials.SWIRL, color, Color.WHITE, 0.9)
		Matter.Kind.WATER, Matter.Kind.BLOOD:
			var clear := 1.0 if matter == Matter.Kind.WATER else 0.0
			mat = FxMaterials.water(color, accent, clear, 0.0)
		Matter.Kind.ICE:
			mat = FxMaterials.ice(color)
		_:
			mat = FxMaterials.energy(color, 3.0, 0.9)
	var node := _part(FxMaterials.ball(), mat, size * 2.0)
	if size >= 0.45 and matter == Matter.Kind.SHADOW:
		node.add_child(_halo(size, color))
	return node


## Осколки света кружат вокруг крупного сгустка и втягиваются внутрь.
static func _halo(size: float, color: Color) -> CPUParticles3D:
	var p := CPUParticles3D.new()
	p.mesh = FxMaterials.spark_mesh(color)
	p.particle_flag_align_y = true
	p.amount = 30
	p.lifetime = 0.5
	p.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE_SURFACE
	p.emission_sphere_radius = 1.5
	p.radial_accel_min = -8.0 * size
	p.radial_accel_max = -5.0 * size
	p.tangential_accel_min = 6.0
	p.tangential_accel_max = 9.0
	p.gravity = Vector3.ZERO
	p.scale_amount_curve = FxMaterials.shrink()
	return p


## Летящий разрез: дуга со светлой кромкой и шлейфом.
static func _blade(projectile: Projectile) -> MeshInstance3D:
	var mat := FxMaterials.two_color(FxMaterials.ARC, projectile.color, projectile.accent, 2.6)
	mat.set_shader_parameter(&"head", 1.05)
	var node := _part(FxShapes.arc(2.6, 0.45), mat, projectile.size * 1.35)
	node.rotation.z = randf_range(-0.7, 0.7)
	return node


## Мышь машет крыльями.
static func _bat(size: float, color: Color, accent: Color) -> Node3D:
	var bat := Node3D.new()
	var skin := color.lerp(Color(0.07, 0.02, 0.06), 0.5)
	bat.add_child(_part(FxShapes.bat_body(skin, accent.lerp(Color.RED, 0.7).lightened(0.2)), null))
	for side: float in [-1.0, 1.0]:
		var shoulder := Node3D.new()
		var wing := _part(FxShapes.bat_wing(skin.lerp(color, 0.2)), null)
		wing.scale.x = side
		shoulder.add_child(wing)
		bat.add_child(shoulder)
		var flap := shoulder.create_tween().set_loops()
		flap.tween_property(shoulder, "rotation:z", 0.75 * side, 0.09)
		flap.tween_property(shoulder, "rotation:z", -0.55 * side, 0.11)
	bat.scale = Vector3.ONE * size * randf_range(3.2, 4.4)
	# Стая летит вразнобой, каждая мышь порхает вокруг своего пути.
	var holder := Node3D.new()
	holder.add_child(bat)
	var flutter := bat.create_tween().set_loops().set_trans(Tween.TRANS_SINE)
	for step in 3:
		var drift := Vector3(randf_range(-1, 1), randf_range(-1, 1), 0) * size * 4.0
		flutter.tween_property(bat, "position", drift, randf_range(0.15, 0.3))
	return holder


## Огненный бес: рожки, горящие глаза и пасть в клубке пламени.
static func _imp(size: float, color: Color, accent: Color) -> Node3D:
	var mat := FxMaterials.two_color(FxMaterials.FIREBALL, color, accent, 0.9)
	mat.set_shader_parameter(&"white", 0.0)
	var imp := _part(FxMaterials.ball(), mat, size * 2.0)
	var dark := FxMaterials.dark()
	var bright := FxMaterials.glow(Color(1.0, 0.95, 0.6), 4.0)
	for side: float in [-1.0, 1.0]:
		var horn := _part(FxMaterials.spike(), dark)
		horn.position = Vector3(0.28 * side, 0.52, 0)
		horn.rotation.z = -0.45 * side
		horn.scale = Vector3(0.2, 0.5, 0.2)
		imp.add_child(horn)
		for look: float in [-1.0, 1.0]:
			var eye := _part(FxMaterials.pebble(), bright)
			eye.position = Vector3(0.18 * side, 0.1, 0.44 * look)
			eye.scale = Vector3(0.17, 0.12, 0.12)
			eye.rotation.z = 0.5 * side
			imp.add_child(eye)
	return imp


## Вихревая сфера в кольце бешено вращающихся лезвий.
static func _shuriken(size: float, color: Color, accent: Color) -> Node3D:
	var core := FxMaterials.two_color(FxMaterials.SWIRL, color, Color.WHITE, 1.1)
	var ball := _part(FxMaterials.ball(), core, size * 1.3)
	var edge := FxMaterials.two_color(FxMaterials.ARC, accent, accent, 1.2)
	var steel := FxMaterials.glow(Color(color.lerp(Color.WHITE, 0.5), 0.55), 1.2)
	steel.cull_mode = BaseMaterial3D.CULL_DISABLED
	var wheel := _spinning(FxShapes.shuriken(), 2.6, Vector3(0, 26, 0))
	(wheel.get_child(0) as MeshInstance3D).material_override = steel
	wheel.rotation.z = 0.25
	ball.add_child(wheel)
	var ring := _part(FxShapes.arc(TAU * 0.95, 0.8), edge, 2.7)
	edge.set_shader_parameter(&"head", 1.05)
	ball.add_child(ring)
	return ball


## Предмет, который крутится в полёте. speed: радианы в секунду по осям.
static func _spinning(mesh: Mesh, size: float, speed: Vector3) -> Node3D:
	var holder := Node3D.new()
	var body := _part(mesh, null, size)
	holder.add_child(body)
	var tween := body.create_tween().set_loops()
	tween.tween_property(body, "rotation", speed, 1.0).as_relative()
	return holder


## Готовая вещь, которая кувыркается в полёте.
static func _tumbling(thing: Node3D, size: float) -> Node3D:
	var holder := Node3D.new()
	holder.add_child(thing)
	thing.scale = Vector3.ONE * size
	var tween := thing.create_tween().set_loops()
	tween.tween_property(thing, "rotation", Vector3(7, 0, 2), 1.0).as_relative()
	return holder


static func _part(mesh: Mesh, material: Material, size := 1.0) -> MeshInstance3D:
	var node := MeshInstance3D.new()
	node.mesh = mesh
	node.material_override = material
	node.scale = Vector3.ONE * size
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return node


## Ширина ленты в размерах снаряда. За мелкими вещами она тонкая, чтобы было видно их самих,
## а за огнём тянется пламя, лента ему не нужна.
static func ribbon_share(projectile: Projectile) -> float:
	match projectile.shape:
		Projectile.Shape.COB, Projectile.Shape.KERNEL:
			return 0.15
		Projectile.Shape.ICICLE, Projectile.Shape.NEEDLE:
			return 0.25
		Projectile.Shape.FEATHER, Projectile.Shape.PETAL:
			return 0.0
		Projectile.Shape.BONE:
			return 0.12
		Projectile.Shape.ROCK, Projectile.Shape.BAT, Projectile.Shape.IMP, Projectile.Shape.KEG:
			return 0.0
		Projectile.Shape.BLADE, Projectile.Shape.SKULL:
			return 0.0
	match projectile.matter:
		Matter.Kind.FIRE, Matter.Kind.BLACK_FIRE, Matter.Kind.SHADOW:
			return 0.0
	return 0.45


## Что снаряд оставляет за собой: пламя, дым, иней, капли. null значит ничего.
static func trail(projectile: Projectile) -> CPUParticles3D:
	var color := projectile.color
	var accent := projectile.accent
	var size := projectile.size
	var trace: CPUParticles3D
	match projectile.shape:
		Projectile.Shape.KERNEL, Projectile.Shape.BLADE, Projectile.Shape.BONE:
			pass
		Projectile.Shape.KEG:
			trace = Puffs.trail(FxShapes.drop(BeerFx.AMBER), 14, 0.5, size * 0.5)
		Projectile.Shape.PETAL:
			trace = _litter(FxShapes.petal(color), size * 1.6)
		Projectile.Shape.FEATHER:
			trace = _litter(FxShapes.feather(color, accent), size * 1.8)
		Projectile.Shape.BAT:
			trace = Puffs.trail(Puffs.smoke_mesh(size * 1.6, color.darkened(0.6), 0.35), 8, 0.4)
		Projectile.Shape.SKULL:
			trace = Puffs.trail(
				Puffs.flame_mesh(size * 1.7, color, accent, 1.2), 18, 0.55, size * 0.4
			)
		_:
			trace = _matter_trail(projectile)
	return trace


## След шара и прочих тел решает то, из чего они сделаны.
static func _matter_trail(projectile: Projectile) -> CPUParticles3D:
	var color := projectile.color
	var accent := projectile.accent
	var size := projectile.size
	match projectile.matter:
		Matter.Kind.FIRE, Matter.Kind.BLACK_FIRE:
			var heart := Matter.heart(projectile.matter, accent)
			var flame := Puffs.flame_mesh(size * 1.3, color, heart)
			return Puffs.trail(flame, 22, 0.45, size * 0.5)
		Matter.Kind.SHADOW:
			var gloom := Puffs.flame_mesh(size * 1.1, color, Color(0.02, 0, 0.03), 1.2)
			return Puffs.trail(gloom, 18, 0.5, size * 0.5)
		Matter.Kind.ICE:
			return Puffs.trail(Puffs.smoke_mesh(maxf(size, 0.2) * 1.2, Blast.MIST, 0.25), 8, 0.4)
		Matter.Kind.WATER, Matter.Kind.BLOOD:
			return Puffs.trail(FxShapes.drop(color), 14, 0.4, size * 0.6)
		Matter.Kind.DEATH, Matter.Kind.POISON:
			return Puffs.trail(Puffs.smoke_mesh(size * 1.5, color, 0.4), 12, 0.6, size * 0.4)
	var glow := FxMaterials.puff_mesh(snappedf(minf(size, 0.6) * 1.6, 0.05), Color(color, 0.7), 1.6)
	return Puffs.trail(glow, 12, 0.3)


## Мелочь, которая осыпается за снарядом и кружится.
static func _litter(mesh: Mesh, size: float) -> CPUParticles3D:
	var p := Puffs.trail(mesh, 5, 0.8, 0.3)
	p.scale_amount_min = size * 0.6
	p.scale_amount_max = size
	p.angular_velocity_max = 400.0
	p.initial_velocity_max = 1.6
	p.gravity = Vector3.DOWN * 1.2
	return p


static func _rock(size: float) -> Mesh:
	return FxMaterials.cached(
		[&"boulder", size],
		func() -> Mesh:
			var rock := SphereMesh.new()
			rock.radius = size
			rock.height = size * 1.7
			rock.radial_segments = 7
			rock.rings = 4
			return rock
	)


## Глиняная птица: тело и расправленные крылья.
static func _bird(size: float) -> Mesh:
	return FxMaterials.cached(
		[&"bird", size],
		func() -> Mesh:
			var surface := SurfaceTool.new()
			surface.begin(Mesh.PRIMITIVE_TRIANGLES)
			_append_ball(surface, size, Vector3.ZERO, Vector3(0.7, 0.6, 1.5))
			_append_ball(surface, size, Vector3(0, 0.25, -0.75), Vector3(0.45, 0.45, 0.55))
			for side: float in [-1.0, 1.0]:
				_append_ball(
					surface, size, Vector3(0.85 * side, 0.25, 0.1), Vector3(1.5, 0.12, 0.7)
				)
			return surface.commit()
	)


## Череп с глазницами и челюстью.
static func skull(size: float, color: Color) -> Mesh:
	return FxMaterials.cached(
		[&"skull", size, color],
		func() -> Mesh:
			var surface := SurfaceTool.new()
			surface.begin(Mesh.PRIMITIVE_TRIANGLES)
			_append_ball(surface, size, Vector3(0, 0.2, 0.1), Vector3(1.6, 1.6, 1.8))
			_append_ball(surface, size, Vector3(0, -0.45, -0.35), Vector3(1.0, 0.7, 1.0))
			surface.set_material(FxMaterials.bone(color))
			var mesh := surface.commit()
			var holes := SurfaceTool.new()
			holes.begin(Mesh.PRIMITIVE_TRIANGLES)
			for side: float in [-1.0, 1.0]:
				_append_ball(
					holes, size, Vector3(0.36 * side, 0.16, -0.62), Vector3(0.5, 0.46, 0.36)
				)
			_append_ball(holes, size, Vector3(0, -0.16, -0.72), Vector3(0.18, 0.26, 0.2))
			for tooth in 4:
				var at := Vector3((tooth - 1.5) * 0.2, -0.5, -0.83)
				_append_ball(holes, size, at, Vector3(0.05, 0.3, 0.1))
			holes.set_material(FxMaterials.dark())
			return holes.commit(mesh)
	)


static func _append_ball(surface: SurfaceTool, size: float, at: Vector3, extents: Vector3) -> void:
	surface.append_from(
		FxMaterials.ball(), 0, Transform3D(Basis.from_scale(extents * size), at * size)
	)
