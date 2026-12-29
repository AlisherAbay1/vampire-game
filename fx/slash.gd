class_name Slash
## Дуги клинков в воздухе: полумесяц прочерчивается за остриём и гаснет.


## basis поворачивает дугу: без поворота она лежит плашмя и выгнута вперёд, к -Z.
static func arc(
	parent: Node,
	center: Vector3,
	turn: Basis,
	color: Color,
	radius: float,
	sweep := 2.6,
	time := 0.28,
	thickness := 0.45
) -> void:
	var mat := FxMaterials.two_color(FxMaterials.ARC, color, color, 2.4)
	var blade := Fx.prop(parent, FxShapes.arc(sweep, 1.0 - thickness), mat, center)
	blade.basis = turn.scaled(Vector3.ONE * radius)
	var draw := func(value: float) -> void: mat.set_shader_parameter(&"head", value)
	var tween := blade.create_tween()
	draw.call(0.0)
	tween.tween_method(draw, 0.0, 1.15, time * 0.45).set_ease(Tween.EASE_OUT)
	tween.tween_method(Fx.fader(mat), 1.0, 0.0, time * 0.55)
	tween.tween_callback(blade.queue_free)


## Несколько разрезов вокруг точки под случайными углами.
static func flurry(parent: Node, center: Vector3, color: Color, radius: float, amount := 5) -> void:
	for i in FxBudget.some(parent, center, amount):
		var turn := Basis.from_euler(Vector3(randf() * TAU, randf() * TAU, randf() * TAU))
		var offset := Vector3(randf_range(-1, 1), randf_range(-0.4, 0.6), randf_range(-1, 1))
		arc(
			parent,
			center + offset * radius * 0.35,
			turn,
			color,
			radius * randf_range(0.6, 1.0),
			randf_range(1.4, 2.4),
			0.26,
			0.3
		)


## Удар перед вампиром: tilt наклоняет дугу, 0 горизонтально, PI/2 сверху вниз.
static func cut(
	parent: Node, from: Vector3, forward: Vector3, tilt: float, color: Color, reach: float
) -> void:
	# Дуга встаёт перед глазами почти плашмя к взгляду: сбоку от неё видна только черта.
	var turn := Basis.looking_at(forward) * Basis(Vector3.BACK, tilt) * Basis(Vector3.RIGHT, -1.1)
	var radius := reach * 0.42
	arc(
		parent,
		from + forward * reach * 0.45 + turn.z * radius * 0.55,
		turn,
		color,
		radius,
		2.7,
		0.34,
		0.5
	)


## Когти зверя: четыре параллельные борозды несутся вперёд и растут.
static func claws(
	parent: Node, from: Vector3, forward: Vector3, color: Color, reach: float
) -> void:
	var turn := Basis.looking_at(forward) * Basis(Vector3.BACK, 0.5) * Basis(Vector3.RIGHT, -1.2)
	for wave in 3:
		var radius := reach * (0.22 + wave * 0.12)
		var place := from + forward * reach * (0.3 + wave * 0.25)
		var swipe := parent.create_tween()
		swipe.tween_interval(wave * 0.09)
		for claw in 4:
			var shift := turn.z * radius * (0.3 + claw * 0.28)
			swipe.tween_callback(
				arc.bind(parent, place + shift, turn, color, radius, 2.2, 0.45, 0.16)
			)
