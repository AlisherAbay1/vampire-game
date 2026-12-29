class_name Blast
## Взрыв, который видно по его природе: огонь клубится, вода плещет, лёд разлетается
## осколками. Все способности и снаряды взрываются через play.

const FOAM := Color(0.92, 0.97, 1.0)
const SOOT := Color(0.16, 0.13, 0.13)
const DUST := Color(0.55, 0.47, 0.38)
const MIST := Color(0.78, 0.9, 1.0)


static func play(
	parent: Node, pos: Vector3, matter: Matter.Kind, color: Color, accent: Color, radius: float
) -> void:
	if FxBudget.share(parent, pos) <= 0.0:
		return
	radius = _clear_of_eyes(parent, pos, radius)
	if radius > 0.8:
		Fx.flash(parent, pos, color, radius * 3.0, 0.4)
	match matter:
		Matter.Kind.FIRE, Matter.Kind.BLACK_FIRE:
			_fire(parent, pos, color, Matter.heart(matter, accent), radius)
		Matter.Kind.WATER:
			_water(parent, pos, color, radius)
		Matter.Kind.ICE:
			_ice(parent, pos, color, radius)
		Matter.Kind.LIGHTNING:
			_glint(parent, pos, color, radius * 0.9)
			Lightning.crackle(parent, pos, color, radius * 1.1, clampi(int(radius * 2.0), 3, 6))
			Fx.sparks(parent, pos, color, radius)
		Matter.Kind.EARTH:
			_earth(parent, pos, color, radius)
		Matter.Kind.WIND:
			_wind(parent, pos, color, radius)
		Matter.Kind.BLOOD:
			_blood(parent, pos, color, radius)
		Matter.Kind.SHADOW:
			_shadow(parent, pos, color, accent, radius)
		Matter.Kind.STEEL:
			_glint(parent, pos, color, radius * 0.6)
			Slash.flurry(parent, pos, color, radius * 1.3, clampi(int(radius * 1.5), 2, 5))
			Fx.sparks(parent, pos, color, radius * 1.4)
		Matter.Kind.SPIRIT:
			_spirit(parent, pos, color, accent, radius)
		Matter.Kind.POISON:
			_poison(parent, pos, color, accent, radius)
		Matter.Kind.DEATH:
			_death(parent, pos, color, accent, radius)
		Matter.Kind.CORN:
			CornFx.popcorn(parent, pos, maxf(radius * 0.8, 1.0))
			_glint(parent, pos, color, radius * 0.7)
			Fx.sparks(parent, pos, color, radius)
		_:
			Puffs.flames(parent, pos, color, accent, radius * 0.7, 0.45)
			_glint(parent, pos, color, radius * 0.8)
			if radius > 0.8:
				Fx.sparks(parent, pos, color, radius)


static func _fire(parent: Node, pos: Vector3, color: Color, accent: Color, radius: float) -> void:
	Puffs.cloud(parent, pos + Vector3.UP * radius * 0.4, SOOT, radius * 0.8, 1.5, 2.5, 0.45)
	Puffs.flames(parent, pos, color, accent, radius * 0.85, 0.75)
	_glint(parent, pos, accent if accent.get_luminance() > 0.2 else color, radius)
	Fx.sparks(parent, pos, color, radius * 1.3)


static func _water(parent: Node, pos: Vector3, color: Color, radius: float) -> void:
	crown(parent, pos, FxMaterials.water(color, FOAM), radius)
	Puffs.spray(parent, pos, color.lightened(0.25), radius * 14.0, 4.0 + radius * 2.0)
	Puffs.cloud(parent, pos, color.lerp(FOAM, 0.6), radius * 0.6, 0.8, -1.0, 0.4)


static func _ice(parent: Node, pos: Vector3, color: Color, radius: float) -> void:
	var shard := FxShapes.shard(color, clampf(radius * 0.22, 0.25, 0.8))
	Puffs.chunks(parent, pos, shard, radius * 7.0 + 5.0, 4.0 + radius * 2.2, 0.0)
	Puffs.cloud(parent, pos, MIST, radius * 0.7, 1.0, -0.6, 0.35)
	_glint(parent, pos, color, radius * 0.6)


static func _earth(parent: Node, pos: Vector3, color: Color, radius: float) -> void:
	var rock := FxShapes.rock(color, clampf(radius * 0.09, 0.12, 0.45))
	Puffs.chunks(parent, pos, rock, radius * 6.0 + 5.0, 4.0 + radius * 2.0)
	Puffs.cloud(parent, pos, DUST.lerp(color, 0.3), radius * 0.8, 1.4, 0.8, 0.6)


static func _wind(parent: Node, pos: Vector3, color: Color, radius: float) -> void:
	Puffs.cloud(parent, pos, color.lerp(Color.WHITE, 0.4), radius * 0.7, 0.8, 1.5, 0.3)
	for i in 3:
		var tilt := Basis.from_euler(Vector3(randf_range(-0.5, 0.5), randf() * TAU, i * 0.9 - 0.9))
		Slash.arc(parent, pos, tilt, color, radius * (0.7 + i * 0.2), 4.6, 0.4)


static func _blood(parent: Node, pos: Vector3, color: Color, radius: float) -> void:
	var dark := color.lerp(Fx.BLOOD, 0.6)
	crown(parent, pos, FxMaterials.water(dark, color, 0.0), radius * 0.8)
	Puffs.spray(parent, pos, dark, radius * 14.0, 4.0 + radius * 1.6)
	Puffs.cloud(parent, pos, dark.darkened(0.3), radius * 0.6, 0.9, 0.4, 0.45)


static func _shadow(parent: Node, pos: Vector3, color: Color, accent: Color, radius: float) -> void:
	var mat := FxMaterials.two_color(FxMaterials.VOID, color, accent, 2.4)
	var orb := Fx.prop(parent, FxMaterials.ball(), mat, pos)
	orb.scale = Vector3.ONE * 0.1
	var tween := orb.create_tween()
	(
		tween
		. tween_property(orb, "scale", Vector3.ONE * radius * 1.7, 0.22)
		. set_ease(Tween.EASE_OUT)
		. set_trans(Tween.TRANS_EXPO)
	)
	tween.tween_property(orb, "scale", Vector3.ONE * 0.05, 0.28).set_ease(Tween.EASE_IN)
	tween.tween_callback(orb.queue_free)
	Puffs.flames(parent, pos, color, Color(0.02, 0, 0.03), radius * 0.8, 0.8)
	Fx.sparks(parent, pos, color, radius)


static func _spirit(parent: Node, pos: Vector3, color: Color, accent: Color, radius: float) -> void:
	_glint(parent, pos, accent, radius * 1.5)
	var mat := FxMaterials.two_color(FxMaterials.SWIRL, color, accent, 1.1)
	mat.set_shader_parameter(&"core", 0.5)
	swell(parent, pos, FxMaterials.ball(), mat, radius * 1.8, 0.45)
	Puffs.flames(parent, pos, color, accent, radius * 0.5, 0.5)
	Fx.sparks(parent, pos, color, radius * 1.3)


static func _poison(parent: Node, pos: Vector3, color: Color, accent: Color, radius: float) -> void:
	Puffs.cloud(parent, pos, color, radius * 0.8, 1.5, 1.0, 0.6)
	Puffs.flames(parent, pos, color, accent, radius * 0.5, 0.6)
	Puffs.spray(parent, pos, color, radius * 6.0, 3.0 + radius)


static func _death(parent: Node, pos: Vector3, color: Color, accent: Color, radius: float) -> void:
	Puffs.cloud(parent, pos, accent.lerp(SOOT, 0.7), radius * 0.8, 1.4, 1.4, 0.6)
	Puffs.flames(parent, pos, accent, SOOT, radius * 0.6, 0.7)
	Puffs.chunks(parent, pos, FxShapes.shard(color, 0.22), radius * 5.0, 3.0 + radius * 2.0)


## Взрыв рядом с камерой не должен проглотить её целиком: вампир обязан видеть врагов.
static func _clear_of_eyes(parent: Node, pos: Vector3, radius: float) -> float:
	var camera := parent.get_viewport().get_camera_3d()
	if camera == null:
		return radius
	return minf(radius, maxf(camera.global_position.distance_to(pos) * 0.65, 0.7))


## Стенка воды или крови, которая встаёт кольцом и опадает.
static func crown(parent: Node, pos: Vector3, mat: ShaderMaterial, radius: float) -> void:
	mat.set_shader_parameter(&"grain", Vector2(26.0, 3.0))
	mat.set_shader_parameter(&"speed", 0.5)
	var wall := Fx.prop(parent, FxShapes.crown(), mat, pos)
	wall.scale = Vector3(radius * 0.3, 0.1, radius * 0.3)
	var tween := wall.create_tween().set_parallel()
	var tall := radius * 0.6
	tween.tween_property(wall, "scale:x", radius * 1.1, 0.5).set_ease(Tween.EASE_OUT)
	tween.tween_property(wall, "scale:z", radius * 1.1, 0.5).set_ease(Tween.EASE_OUT)
	tween.tween_property(wall, "scale:y", tall, 0.2).set_ease(Tween.EASE_OUT)
	tween.tween_property(wall, "scale:y", tall * 0.15, 0.3).set_delay(0.22)
	tween.tween_method(Fx.fader(mat), 1.0, 0.0, 0.25).set_delay(0.27)
	tween.chain().tween_callback(wall.queue_free)


## Тело, которое разбухает до нужного размера и тает.
static func swell(
	parent: Node, pos: Vector3, mesh: Mesh, mat: ShaderMaterial, size: float, time: float
) -> MeshInstance3D:
	var body := Fx.prop(parent, mesh, mat, pos)
	body.scale = Vector3.ONE * size * 0.15
	var tween := body.create_tween().set_parallel()
	(
		tween
		. tween_property(body, "scale", Vector3.ONE * size, time)
		. set_ease(Tween.EASE_OUT)
		. set_trans(Tween.TRANS_CUBIC)
	)
	tween.tween_method(Fx.fader(mat), 1.0, 0.0, time * 0.6).set_delay(time * 0.4)
	tween.chain().tween_callback(body.queue_free)
	return body


## Короткий ослепительный блик.
static func _glint(parent: Node, pos: Vector3, color: Color, radius: float) -> void:
	var mesh := FxMaterials.puff_mesh(
		snappedf(maxf(radius, 0.2), 0.25) * 2.0, Color(color.lerp(Color.WHITE, 0.5), 0.9), 1.8
	)
	var core := Fx.prop(parent, mesh, null, pos)
	var tween := core.create_tween()
	tween.tween_property(core, "scale", Vector3.ONE * 0.05, 0.22).set_ease(Tween.EASE_IN)
	tween.tween_callback(core.queue_free)
