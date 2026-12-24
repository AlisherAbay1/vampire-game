class_name SkyLook
## Внешность ударов с неба: что падает, чем отмечено место и что остаётся после удара.

const MOON := preload("res://fx/shaders/moon.gdshader")
## Сколько клинок торчит в земле.
const STUCK_TIME := 1.6


## Круг на земле предупреждает, куда придётся удар. Клинки и кости вылетают из круга в небе.
static func warn(strike: SkyStrike) -> void:
	var world := strike.get_parent()
	var at := strike.global_position
	var time := strike.delay + 0.25
	if strike.look in [SkyStrike.Look.BLADE, SkyStrike.Look.BONE]:
		var gate := at + Vector3.UP * SkyStrike.HEIGHT * 0.55
		Fx.runes(world, gate, strike.color, strike.accent, strike.radius * 0.6, time)
		return
	Fx.runes(world, at, strike.color, strike.accent, strike.radius, time)
	if strike.look == SkyStrike.Look.BEAST:
		var sky := at + Vector3.UP * SkyStrike.HEIGHT
		Puffs.cloud(world, sky, Color(0.25, 0.27, 0.38), strike.radius * 1.6, 1.6, 0.0, 0.8)


static func body(strike: SkyStrike) -> Node3D:
	var color := strike.color
	var accent := Matter.heart(strike.matter, strike.accent)
	var radius := strike.radius
	match strike.look:
		SkyStrike.Look.METEOR:
			var rock := FxMaterials.two_color(FxMaterials.FIREBALL, color, accent, 1.4)
			rock.set_shader_parameter(&"heat", 0.35)
			var stone := _part(FxMaterials.ball(), rock, Vector3.ONE * radius * 0.75)
			var tail := Puffs.flame_mesh(radius * 0.8, color, accent.lerp(Color.YELLOW, 0.3))
			stone.add_child(Puffs.trail(tail, 34, 0.55, 0.3))
			stone.add_child(
				Puffs.trail(Puffs.smoke_mesh(radius * 0.8, Blast.SOOT, 0.5), 16, 1.1, 0.3)
			)
			return stone
		SkyStrike.Look.BLADE:
			return _part(FxShapes.sword(color), null, Vector3.ONE * _blade_length(strike))
		SkyStrike.Look.BONE:
			var spear := _part(
				FxShapes.bone_spear(color), null, Vector3.ONE * _blade_length(strike)
			)
			spear.rotation.x = -PI * 0.5
			return spear
		SkyStrike.Look.MOON:
			var mat := ShaderMaterial.new()
			mat.shader = MOON
			mat.set_shader_parameter(&"tint", color)
			var moon := _part(FxMaterials.ball(), mat, Vector3.ONE * radius * 1.1)
			var haze := Puffs.flame_mesh(radius * 0.5, color, strike.accent)
			moon.add_child(Puffs.trail(haze, 30, 0.8, 0.45))
			return moon
		SkyStrike.Look.SUN:
			var fire := FxMaterials.two_color(FxMaterials.FIREBALL, color, accent, 1.2)
			var sun := _part(FxMaterials.ball(), fire, Vector3.ONE * radius * 0.7)
			var crown := Puffs.flame_mesh(radius * 0.45, color, accent)
			sun.add_child(Puffs.trail(crown, 40, 0.7, 0.45))
			return sun
		SkyStrike.Look.EXPLOSION:
			var charge := FxMaterials.two_color(FxMaterials.FIREBALL, color, accent, 1.6)
			return _part(FxMaterials.ball(), charge, Vector3.ONE * 0.1)
		SkyStrike.Look.BEAST:
			var skin := FxMaterials.energy(color, 3.0, 0.6)
			var head := SerpentLook.head(color.lightened(0.6), skin)
			head.scale = Vector3.ONE * radius * 0.45
			head.rotation.x = -PI * 0.45
			return head
	return null


## Насколько выше земли останавливается тело.
static func rest(strike: SkyStrike) -> float:
	match strike.look:
		SkyStrike.Look.BLADE:
			return _blade_length(strike) * 0.36
		SkyStrike.Look.BONE:
			return _blade_length(strike) * 0.3
	return 0.0


static func land(strike: SkyStrike) -> void:
	var world := strike.get_parent()
	var at := strike.global_position
	var color := strike.color
	var accent := strike.accent
	var radius := strike.radius
	var up := at + Vector3.UP * 0.5
	match strike.look:
		SkyStrike.Look.BLADE, SkyStrike.Look.BONE:
			_stick(strike)
			Puffs.cloud(world, at, Blast.DUST.lerp(color, 0.2), radius * 0.5, 0.9, 0.6, 0.4)
			Fx.sparks(world, up, color, radius)
			NovaFx.ground_mark(world, at, color, radius, 1.4, 0.0)
		SkyStrike.Look.LIGHTNING:
			_bolt(world, at, color, radius)
		SkyStrike.Look.BEAST:
			for i in 5:
				_bolt(world, at + _around(i / 5.0) * radius * 0.6, color, radius)
			Blast.play(world, up, Matter.Kind.LIGHTNING, color, accent, radius)
			Fx.pillar(world, at, color, accent, radius * 0.4, SkyStrike.HEIGHT)
			Fx.shockwave(world, at, color, radius * 1.4, accent)
		SkyStrike.Look.EXPLOSION, SkyStrike.Look.SUN:
			_mushroom(strike)
		SkyStrike.Look.MOON:
			NovaFx.quake(world, at, color, radius)
			Blast.play(world, up, Matter.Kind.BLOOD, color, accent, radius * 0.9)
			Fx.pillar(world, at, color, accent, radius * 0.4, SkyStrike.HEIGHT)
		_:
			Blast.play(world, up, Matter.Kind.FIRE, color, accent, radius * 0.9)
			Puffs.chunks(world, up, FxShapes.rock(color, 0.4), radius * 4.0, 9.0)
			NovaFx.ground_mark(world, at, color, radius * 1.2, 2.0, 0.0)
			Fx.shockwave(world, at, color, radius * 1.2, accent)


static func _bolt(world: Node, at: Vector3, color: Color, radius: float) -> void:
	var sky := at + Vector3(randf_range(-4, 4), SkyStrike.HEIGHT, randf_range(-4, 4))
	Lightning.strike(world, sky, at, color, 0.16, 0.4)
	Lightning.crackle(world, at + Vector3.UP * 0.3, color, radius, 3)
	Fx.flash(world, at + Vector3.UP, color, radius * 4.0, 0.3)
	Fx.sparks(world, at + Vector3.UP * 0.3, color, radius)
	NovaFx.ground_mark(world, at, color, radius * 0.9, 1.2, 0.0)


## Огромный взрыв: шар огня, столб, шляпа из дыма и волны по земле.
static func _mushroom(strike: SkyStrike) -> void:
	var world := strike.get_parent()
	var at := strike.global_position
	var color := strike.color
	var accent := Matter.heart(strike.matter, strike.accent)
	var radius := strike.radius
	Blast.play(
		world, at + Vector3.UP * radius * 0.2, Matter.Kind.FIRE, color, accent, radius * 0.75
	)
	var fire := FxMaterials.two_color(FxMaterials.FIREBALL, color, accent, 1.4)
	Blast.swell(world, at, FxMaterials.ball(), fire, radius * 1.5, 0.45)
	Puffs.chunks(world, at + Vector3.UP, FxShapes.rock(color, 0.5), 40, 8.0 + radius, 1.0, 1.4)
	NovaFx.ground_mark(world, at, color, radius, 3.0, 0.0)
	Fx.shockwave(world, at, color, radius * 1.2, accent)
	var rise := world.create_tween()
	for i in 3:
		var top := at + Vector3.UP * radius * (0.45 + i * 0.35)
		var size := radius * (0.4 + (0.35 if i == 2 else 0.0))
		rise.tween_callback(Puffs.flames.bind(world, top, color, accent, size, 0.9))
		rise.tween_callback(Puffs.cloud.bind(world, top, Blast.SOOT, size, 2.2, 1.5, 0.5))
		rise.tween_interval(0.09)
	rise.tween_callback(Fx.shockwave.bind(world, at, accent, radius * 0.9, color))


## Клинок остаётся торчать в земле и медленно тает.
static func _stick(strike: SkyStrike) -> void:
	var blade := body(strike) as MeshInstance3D
	var at := strike.global_position + Vector3.UP * rest(strike)
	strike.get_parent().add_child(blade)
	blade.global_position = at
	blade.rotation += Vector3(randf_range(-0.25, 0.25), randf() * TAU, randf_range(-0.25, 0.25))
	var tween := blade.create_tween()
	tween.tween_interval(STUCK_TIME)
	tween.tween_property(blade, "position:y", at.y - _blade_length(strike), 0.4)
	tween.tween_callback(blade.queue_free)


static func _blade_length(strike: SkyStrike) -> float:
	return clampf(strike.radius * 1.5, 2.8, 5.5)


static func _around(share: float) -> Vector3:
	return Vector3.FORWARD.rotated(Vector3.UP, TAU * share)


static func _part(mesh: Mesh, material: Material, size: Vector3) -> MeshInstance3D:
	var part := MeshInstance3D.new()
	part.mesh = mesh
	part.material_override = material
	part.scale = size
	part.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return part
