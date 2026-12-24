class_name NovaFx
## Волны вокруг вампира: водяное колесо, мороз, разлом земли, кровь, души, око, часы.

enum Look { SHOCKWAVE, WATER, FROST, QUAKE, BLOOD, SOULS, EYE, CLOCK, DOME }

const EYE := preload("res://fx/shaders/eye.gdshader")
const CLOCK := preload("res://fx/shaders/clock.gdshader")
const GROUND := preload("res://fx/shaders/ground_mark.gdshader")
## Дальше этого наледь и трещины не рисуются: под ногами их и так видно.
const MAX_GROUND := 24.0
const CRYSTALS := 70


## body: кто колдует, victims: кого задело.
static func play(
	look: Look,
	body: Node3D,
	ability: AbilityData,
	radius: float,
	time: float,
	victims: Array[Enemy]
) -> void:
	var world := body.get_parent()
	var at := body.global_position
	var color := ability.color
	var accent := ability.second_color()
	match look:
		Look.WATER:
			_water_wheel(body, color, radius)
		Look.FROST:
			_frost(world, at, color, radius)
		Look.QUAKE:
			quake(world, at, color, radius)
		Look.BLOOD:
			_blood_storm(body, color, radius, victims)
		Look.SOULS:
			_souls(body, color, accent, radius, victims)
		Look.EYE:
			_eye(body, color, radius)
		Look.CLOCK:
			_clock(body, color, accent, radius)
		Look.DOME:
			_dome(body, color, accent, radius, time)
		_:
			Fx.shockwave(world, at, color, radius, accent)
			Blast.play(world, at + Vector3.UP, Matter.of(ability), color, accent, radius * 0.4)


## Две волны с пенным гребнем бегут по кругу, от них летят брызги.
static func _water_wheel(body: Node3D, color: Color, radius: float) -> void:
	var world := body.get_parent()
	for i in 2:
		var mat := FxMaterials.water(color, Blast.FOAM)
		mat.set_shader_parameter(&"grain", Vector2(20.0, 4.0))
		mat.set_shader_parameter(&"taper", 1.0)
		var wave := Fx.prop(
			body, FxShapes.arc(5.0, 0.62, 0.34), mat, body.global_position + Vector3.UP * 0.25
		)
		wave.rotation = Vector3(0.16 - i * 0.3, PI * i, 0.1)
		wave.scale = Vector3(radius, radius, radius) * 0.35
		var tween := wave.create_tween().set_parallel()
		(
			tween
			. tween_property(wave, "scale", Vector3.ONE * radius * (1.0 - i * 0.25), 0.55)
			. set_ease(Tween.EASE_OUT)
			. set_trans(Tween.TRANS_CUBIC)
		)
		var turn := -TAU * (1.1 - i * 0.2)
		tween.tween_property(wave, "rotation:y", turn, 0.7).as_relative()
		tween.tween_method(Fx.fader(mat), 1.0, 0.0, 0.25).set_delay(0.45)
		tween.chain().tween_callback(wave.queue_free)
	for i in 5:
		var out := Vector3.FORWARD.rotated(Vector3.UP, TAU * i / 5.0) * radius * 0.7
		var spot := body.global_position + out + Vector3.UP * 0.5
		var along := out.normalized().cross(Vector3.UP) + Vector3.UP
		Puffs.spray(world, spot, color.lightened(0.3), 14, 7.0, along)
	Puffs.cloud(
		world, body.global_position, color.lerp(Blast.FOAM, 0.5), radius * 0.6, 0.8, 0.3, 0.2
	)


## Наледь растекается по земле, из неё встают кристаллы.
static func _frost(world: Node, at: Vector3, color: Color, radius: float) -> void:
	var wide := minf(radius, MAX_GROUND)
	ground_mark(world, at, color, wide, 2.6, 1.0)
	Puffs.cloud(world, at + Vector3.UP * 0.4, Blast.MIST, wide * 0.35, 1.6, 0.2, 0.22)
	Fx.shockwave(world, at, color, radius, Blast.FOAM)
	Crystals.grow(world, at, color, wide, CRYSTALS)


## Земля трескается, по кругу вылетают глыбы.
static func quake(world: Node, at: Vector3, color: Color, radius: float) -> void:
	ground_mark(world, at, color, radius * 1.15, 2.2, 0.0)
	Fx.shockwave(world, at, color, radius)
	var rock := FxShapes.rock(color, 0.38)
	for i in 6:
		var out := Vector3.FORWARD.rotated(Vector3.UP, TAU * (i + 0.5) / 6.0) * radius * 0.6
		Puffs.chunks(world, at + out, rock, 7, 9.0, 1.0, 1.1)
		Puffs.cloud(world, at + out, Blast.DUST, 1.3, 1.3, 0.8, 0.4)


## Кровь стекается к вампиру струями и закручивается вокруг него.
static func _blood_storm(body: Node3D, color: Color, radius: float, victims: Array[Enemy]) -> void:
	var world := body.get_parent()
	var dark := color.lerp(Fx.BLOOD, 0.65)
	for i in 2:
		var mat := FxMaterials.water(dark, color, 0.15)
		mat.set_shader_parameter(&"taper", 1.0)
		var place := body.global_position + Vector3.UP * (0.35 + i * 0.5)
		var ring := Fx.prop(body, FxShapes.arc(5.4, 0.72, 0.16), mat, place)
		ring.rotation = Vector3(0.12 - 0.25 * i, i * 2.0, 0.08)
		ring.scale = Vector3.ONE * radius
		var tween := ring.create_tween().set_parallel()
		tween.tween_property(ring, "scale", Vector3.ONE * radius * 0.3, 0.6).set_ease(Tween.EASE_IN)
		tween.tween_property(ring, "rotation:y", -TAU * 0.8, 0.6).as_relative()
		tween.tween_method(Fx.fader(mat), 1.0, 0.0, 0.15).set_delay(0.45)
		tween.chain().tween_callback(ring.queue_free)
	for victim in victims.slice(0, 10):
		Streams.blood(world, victim.center(), body, dark, color)
		Puffs.spray(world, victim.center(), dark, 12, 5.0)


static func _souls(
	body: Node3D, color: Color, accent: Color, radius: float, victims: Array[Enemy]
) -> void:
	var world := body.get_parent()
	Fx.shockwave(world, body.global_position, color, radius, accent)
	for victim in victims.slice(0, 8):
		Streams.soul(world, victim.center(), body, color, accent)
	# Даже без жертв из земли поднимаются неприкаянные.
	for i in 4:
		var out := (
			Vector3.FORWARD.rotated(Vector3.UP, TAU * randf()) * radius * randf_range(0.4, 0.8)
		)
		Streams.soul(world, body.global_position + out, body, color, accent)


## Огромный глаз раскрывается в небе перед вампиром.
static func _eye(body: Node3D, color: Color, radius: float) -> void:
	var world := body.get_parent()
	var mat := ShaderMaterial.new()
	mat.shader = EYE
	mat.set_shader_parameter(&"tint", Color(color, 1.0))
	var place := body.global_position - body.global_basis.z * 16.0 + Vector3.UP * 7.5
	var eye := Fx.prop(world, FxMaterials.plane(), mat, place)
	var watcher := body.get_viewport().get_camera_3d().global_position
	eye.basis = Basis.looking_at(place - watcher) * Basis(Vector3.RIGHT, PI * 0.5)
	eye.scale = Vector3.ONE * 6.5
	var lid := func(value: float) -> void: mat.set_shader_parameter(&"open", value)
	var spin := func(value: float) -> void: mat.set_shader_parameter(&"spin", value)
	lid.call(0.0)
	eye.create_tween().tween_method(spin, 0.0, TAU * 1.5, 1.7).set_ease(Tween.EASE_OUT)
	var tween := eye.create_tween()
	tween.tween_method(lid, 0.0, 1.0, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_interval(0.95)
	tween.tween_method(lid, 1.0, 0.0, 0.2)
	tween.tween_callback(eye.queue_free)
	Fx.flash(world, place, color, 18.0, 1.0)
	Fx.shockwave(world, body.global_position, color, minf(radius, 20.0))


## Циферблат под ногами и второй впереди: стрелки мчатся и встают, время тоже.
static func _clock(body: Node3D, color: Color, accent: Color, radius: float) -> void:
	var world := body.get_parent()
	var front := -body.global_basis.z
	var ground := body.global_position + Vector3.UP * 0.12
	_dial(world, ground, Basis(Vector3.UP, body.rotation.y), color, accent, minf(radius, 11.0))
	var place := body.global_position + front * 15.0 + Vector3.UP * 6.0
	var facing := Basis.looking_at(front) * Basis(Vector3.RIGHT, PI * 0.5)
	_dial(world, place, facing, color, accent, 5.5)
	var mat := FxMaterials.energy(color, 1.0, 0.0)
	Blast.swell(world, ground, FxMaterials.ball(), mat, minf(radius, 30.0) * 2.0, 0.9)
	Fx.flash(world, ground, color, 18.0, 0.8)


static func _dial(
	world: Node, at: Vector3, turn: Basis, color: Color, accent: Color, size: float
) -> void:
	var mat := FxMaterials.two_color(CLOCK, color, accent, 1.5)
	var dial := Fx.prop(world, FxMaterials.plane(), mat, at)
	dial.basis = turn.scaled(Vector3.ONE * size)
	var hands := func(value: float) -> void: mat.set_shader_parameter(&"hands", value)
	var stop := dial.create_tween()
	stop.tween_method(hands, 0.0, 2.2, 1.1).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUART)
	var tween := dial.create_tween()
	tween.tween_method(Fx.fader(mat), 0.0, 1.0, 0.15)
	tween.tween_interval(1.7)
	tween.tween_method(Fx.fader(mat), 1.0, 0.0, 0.5)
	tween.tween_callback(dial.queue_free)


## Вращающийся купол из светлых нитей. Сквозь него видно врагов.
static func _dome(body: Node3D, color: Color, accent: Color, radius: float, time: float) -> void:
	var mat := FxMaterials.two_color(FxMaterials.SWIRL, color, accent, 1.1)
	mat.set_shader_parameter(&"core", 0.0)
	mat.set_shader_parameter(&"open_top", 0.4)
	var at := body.global_position + Vector3.UP
	var shell := Blast.swell(body, at, FxMaterials.ball(), mat, radius * 2.0, time + 0.3)
	shell.scale = Vector3.ONE * radius * 1.4
	var world := body.get_parent()
	for i in 2:
		var tilt := Basis.from_euler(Vector3(0.15 - i * 0.3, randf() * TAU, 0.1))
		Slash.arc(world, at, tilt, accent, radius * (0.8 + i * 0.25), 5.0, 0.35, 0.25)
	Fx.shockwave(world, body.global_position, color, radius, accent)


## След на земле: frost 0 трещины, 1 наледь.
static func ground_mark(
	world: Node, at: Vector3, color: Color, radius: float, time: float, frost: float
) -> void:
	var mat := ShaderMaterial.new()
	mat.shader = GROUND
	mat.set_shader_parameter(&"tint", Color(color, 1.0))
	mat.set_shader_parameter(&"radius", radius)
	mat.set_shader_parameter(&"frost", frost)
	var mark := Fx.prop(world, FxMaterials.plane(), mat, at + Vector3.UP * 0.07)
	mark.scale = Vector3(radius, 1, radius)
	var spread := func(value: float) -> void: mat.set_shader_parameter(&"spread", value)
	mark.create_tween().tween_method(spread, 0.0, 1.3, 0.35 if frost == 0.0 else 0.7)
	var tween := mark.create_tween()
	tween.tween_interval(time * 0.7)
	tween.tween_method(Fx.fader(mat), 1.0, 0.0, time * 0.3)
	tween.tween_callback(mark.queue_free)
