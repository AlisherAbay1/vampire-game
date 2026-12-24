class_name Puffs
## Живые частицы: языки пламени, клубы дыма, осколки и струи. Огонь и дым это
## листы кадров из assets/fx, их рисует tools/fx_textures.py.

const FLIPBOOK := preload("res://fx/shaders/flipbook.gdshader")
const FLAME := preload("res://assets/fx/flame.png")
const SMOKE := preload("res://assets/fx/smoke.png")
## Больше частиц в одной вспышке глаз не различит.
const MAX_AMOUNT := 48


static func flame_mesh(size: float, color: Color, accent: Color, energy := 1.35) -> Mesh:
	var dark := accent.get_luminance() < 0.12
	return _sheet_mesh(FLAME, size, color, accent, energy, 0.95, 0.0 if dark else 0.4, 0.0)


static func smoke_mesh(size: float, color: Color, density := 0.55, energy := 1.0) -> Mesh:
	return _sheet_mesh(SMOKE, size, color.darkened(0.45), color, energy, density, 0.0, 1.0)


## Вспышка пламени: языки разлетаются от середины и тянутся вверх.
static func flames(
	parent: Node, pos: Vector3, color: Color, accent: Color, radius: float, time := 0.6
) -> void:
	var p := _puff(flame_mesh(radius * 1.05, color, accent), radius * 6.0 + 6.0, time)
	p.emission_sphere_radius = radius * 0.4
	p.initial_velocity_min = radius * 0.5
	p.initial_velocity_max = radius * 1.7
	p.gravity = Vector3.UP * radius * 1.6
	p.angle_min = -35.0
	p.angle_max = 35.0
	p.explosiveness = 0.88
	_start(p, parent, pos)


## Клубы дыма, пыли или тумана. rise: как быстро поднимаются.
static func cloud(
	parent: Node,
	pos: Vector3,
	color: Color,
	radius: float,
	time := 1.2,
	rise := 1.2,
	density := 0.5
) -> void:
	var p := _puff(smoke_mesh(radius * 1.1, color, density), radius * 3.0 + 5.0, time)
	p.emission_sphere_radius = radius * 0.5
	p.initial_velocity_min = radius * 0.3
	p.initial_velocity_max = radius * 0.9
	p.gravity = Vector3.UP * rise
	p.scale_amount_curve = FxMaterials.swell()
	_start(p, parent, pos)


## Твёрдые обломки или капли, которые разлетаются и падают.
static func chunks(
	parent: Node, pos: Vector3, mesh: Mesh, amount: float, force: float, up := 1.0, time := 0.9
) -> void:
	var p := CPUParticles3D.new()
	p.mesh = mesh
	p.amount = clampi(int(amount), 4, MAX_AMOUNT)
	p.lifetime = time
	p.direction = Vector3.UP
	p.spread = 80.0 if up > 0.5 else 180.0
	p.initial_velocity_min = force * 0.45
	p.initial_velocity_max = force
	p.gravity = Vector3.DOWN * 16.0
	p.angle_max = 360.0
	p.angular_velocity_min = -500.0
	p.angular_velocity_max = 500.0
	p.scale_amount_min = 0.4
	p.scale_amount_max = 1.2
	p.scale_amount_curve = FxMaterials.linger()
	_start(p, parent, pos)


## Струи: капли, вытянутые по полёту.
static func spray(
	parent: Node, pos: Vector3, color: Color, amount: float, force: float, dir := Vector3.UP
) -> void:
	var p := CPUParticles3D.new()
	p.mesh = FxShapes.drop(color)
	p.particle_flag_align_y = true
	p.amount = clampi(int(amount), 6, MAX_AMOUNT)
	p.lifetime = 0.75
	p.direction = dir
	p.spread = 58.0
	p.initial_velocity_min = force * 0.4
	p.initial_velocity_max = force
	p.gravity = Vector3.DOWN * 15.0
	p.scale_amount_min = 0.5
	p.scale_amount_max = 1.5
	p.scale_amount_curve = FxMaterials.linger()
	_start(p, parent, pos)


## Шлейф за летящим телом: частицы остаются там, где оно прошло.
static func trail(mesh: Mesh, amount: int, time: float, spread := 0.1) -> CPUParticles3D:
	var p := _puff(mesh, amount, time)
	p.one_shot = false
	p.explosiveness = 0.0
	p.local_coords = false
	p.emission_sphere_radius = spread
	p.initial_velocity_max = 0.6
	p.scale_amount_curve = FxMaterials.shrink()
	return p


static func _puff(mesh: Mesh, amount: float, time: float) -> CPUParticles3D:
	var p := CPUParticles3D.new()
	p.mesh = mesh
	p.amount = clampi(int(amount), 5, MAX_AMOUNT)
	p.lifetime = time
	p.lifetime_randomness = 0.3
	p.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
	p.direction = Vector3.UP
	p.spread = 180.0
	p.angle_max = 360.0
	p.scale_amount_min = 0.6
	p.scale_amount_max = 1.15
	p.gravity = Vector3.ZERO
	p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return p


static func _start(p: CPUParticles3D, parent: Node, pos: Vector3) -> void:
	p.one_shot = true
	p.explosiveness = maxf(p.explosiveness, 0.9)
	p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(p)
	p.global_position = pos
	p.finished.connect(p.queue_free)
	p.emitting = true


static func _sheet_mesh(
	sheet: Texture2D,
	size: float,
	color: Color,
	accent: Color,
	energy: float,
	density: float,
	white: float,
	smoke: float
) -> Mesh:
	# Размер округлён, чтобы вспышки почти одного размера делили одну сетку.
	var rounded := maxf(snappedf(size, 0.1), 0.1)
	var key := [sheet, rounded, color, accent, energy, density]
	return FxMaterials.cached(
		key,
		func() -> Mesh:
			var mat := FxMaterials.two_color(FLIPBOOK, color, accent, energy)
			mat.set_shader_parameter(&"sheet", sheet)
			mat.set_shader_parameter(&"density", density)
			mat.set_shader_parameter(&"white", white)
			mat.set_shader_parameter(&"smoke", smoke)
			var quad := QuadMesh.new()
			quad.size = Vector2.ONE * rounded * 2.0
			quad.material = mat
			return quad
	)
