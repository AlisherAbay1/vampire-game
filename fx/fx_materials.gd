class_name FxMaterials
## Материалы и сетки, из которых собраны эффекты.

const ENERGY := preload("res://fx/shaders/energy.gdshader")
const RUNES := preload("res://fx/shaders/rune_circle.gdshader")
const WAVE := preload("res://fx/shaders/wave_ring.gdshader")
const AURA := preload("res://fx/shaders/aura.gdshader")
const BEAM := preload("res://fx/shaders/beam.gdshader")
const ICE := preload("res://fx/shaders/ice.gdshader")
const WATER := preload("res://fx/shaders/water.gdshader")
const FIREBALL := preload("res://fx/shaders/fireball.gdshader")
const VOID := preload("res://fx/shaders/void_orb.gdshader")
const SWIRL := preload("res://fx/shaders/swirl.gdshader")
const ARC := preload("res://fx/shaders/arc.gdshader")
const MAX_MESHES := 900
## Ближе этого к камере крупные предметы эффектов не ставятся.
const VIEW_GAP := 1.5

static var _auras: Dictionary[Color, ShaderMaterial] = {}
static var _soft_texture: GradientTexture2D
static var _ball: SphereMesh
static var _spike: CylinderMesh
static var _tube: CylinderMesh
static var _plane: PlaneMesh
static var _box: BoxMesh
static var _pebble: SphereMesh
static var _shrink: Curve
static var _swell: Curve
static var _linger: Curve
## Сетки частиц по виду и цвету: одинаковые вспышки не создают их заново.
static var _meshes: Dictionary[Array, Mesh] = {}


static func glow(color: Color, energy := 2.5) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mat.emission_enabled = true
	mat.emission = Color(color.r, color.g, color.b)
	mat.emission_energy_multiplier = energy
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	return mat


## Камень с раскалённым отливом.
static func rock(color: Color) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.16, 0.14, 0.15).lerp(color, 0.12)
	mat.roughness = 0.95
	mat.emission_enabled = true
	mat.emission = color
	mat.emission_energy_multiplier = 0.25
	return mat


## Шар энергии с яркой кромкой. core задаёт плотность середины.
static func energy(color: Color, energy := 3.0, core := 0.3) -> ShaderMaterial:
	var mat := ShaderMaterial.new()
	mat.shader = ENERGY
	mat.set_shader_parameter(&"tint", color)
	mat.set_shader_parameter(&"energy", energy)
	mat.set_shader_parameter(&"core", core)
	return mat


## Мягкое пятно, которое всегда смотрит на камеру: для дыма, искр и следов.
static func puff_mesh(size: float, color: Color, energy := 1.5) -> QuadMesh:
	var key := [&"puff", size, color, energy]
	if _meshes.has(key):
		return _meshes[key]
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
	# Клуб дыма вплотную к глазам не закрывает обзор.
	mat.distance_fade_mode = BaseMaterial3D.DISTANCE_FADE_PIXEL_ALPHA
	mat.distance_fade_min_distance = 0.4
	mat.distance_fade_max_distance = 3.5
	var mesh := QuadMesh.new()
	mesh.size = Vector2.ONE * size
	mesh.material = mat
	return _remember(key, mesh)


## Материал для плоских и трубчатых эффектов с двумя цветами.
static func two_color(shader: Shader, color: Color, accent: Color, energy: float) -> ShaderMaterial:
	var mat := ShaderMaterial.new()
	mat.shader = shader
	mat.set_shader_parameter(&"tint", Color(color, 1.0))
	mat.set_shader_parameter(&"accent", Color(accent, 1.0))
	mat.set_shader_parameter(&"energy", energy)
	return mat


## Общий шар единичного диаметра. Граней в меру: эффекты живут доли секунды.
static func ball() -> SphereMesh:
	if _ball == null:
		_ball = SphereMesh.new()
		_ball.radial_segments = 24
		_ball.rings = 12
	return _ball


## Шарик из малого числа граней для мелких деталей.
static func pebble() -> SphereMesh:
	if _pebble == null:
		_pebble = SphereMesh.new()
		_pebble.radial_segments = 8
		_pebble.rings = 4
	return _pebble


## Общий шип: основание единичного диаметра, единичная высота.
static func spike() -> CylinderMesh:
	if _spike == null:
		_spike = CylinderMesh.new()
		_spike.top_radius = 0.0
		_spike.bottom_radius = 0.5
		_spike.height = 1.0
		_spike.radial_segments = 6
		_spike.rings = 1
	return _spike


## Общая труба без крышек: единичный радиус и единичная высота.
static func tube() -> CylinderMesh:
	if _tube == null:
		_tube = CylinderMesh.new()
		_tube.top_radius = 1.0
		_tube.bottom_radius = 1.0
		_tube.height = 1.0
		_tube.cap_top = false
		_tube.cap_bottom = false
	return _tube


## Общий лежачий квадрат, от середины до края единица.
static func plane() -> PlaneMesh:
	if _plane == null:
		_plane = PlaneMesh.new()
		_plane.size = Vector2(2, 2)
	return _plane


static func box() -> BoxMesh:
	if _box == null:
		_box = BoxMesh.new()
	return _box


## Частица тает от полного размера до нуля.
static func shrink() -> Curve:
	if _shrink == null:
		_shrink = Curve.new()
		_shrink.add_point(Vector2(0, 1))
		_shrink.add_point(Vector2(1, 0))
	return _shrink


## Дым раздувается, пока не растает.
static func swell() -> Curve:
	if _swell == null:
		_swell = Curve.new()
		_swell.add_point(Vector2(0, 0.45))
		_swell.add_point(Vector2(1, 1))
	return _swell


## Обломок почти весь полёт целый и исчезает в конце.
static func linger() -> Curve:
	if _linger == null:
		_linger = Curve.new()
		_linger.add_point(Vector2(0, 1))
		_linger.add_point(Vector2(0.7, 0.9))
		_linger.add_point(Vector2(1, 0))
	return _linger


## Летящая искра.
static func spark_mesh(color: Color) -> BoxMesh:
	var key := [&"spark", color]
	if not _meshes.has(key):
		var needle := BoxMesh.new()
		needle.size = Vector3(0.035, 0.3, 0.035)
		needle.material = glow(color.lightened(0.35), 5.0)
		_remember(key, needle)
	return _meshes[key]


## Капля крови.
static func drop_mesh(color: Color) -> SphereMesh:
	var key := [&"drop", color]
	if not _meshes.has(key):
		var drop := SphereMesh.new()
		drop.radius = 0.05
		drop.height = 0.18
		drop.radial_segments = 6
		drop.rings = 3
		drop.material = wet(color)
		_remember(key, drop)
	return _meshes[key]


## Пустые глазницы.
static func dark() -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.02, 0.02, 0.03)
	return mat


static func bone(color: Color) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.5, 0.45, 0.36)
	mat.roughness = 0.7
	mat.emission_enabled = true
	mat.emission = color
	mat.emission_energy_multiplier = 0.15
	return mat


## Сетка по ключу: строится один раз, дальше берётся готовая.
static func cached(key: Array, build: Callable) -> Mesh:
	return _meshes[key] if _meshes.has(key) else _remember(key, build.call())


static func ice(color: Color) -> ShaderMaterial:
	var mat := ShaderMaterial.new()
	mat.shader = ICE
	mat.set_shader_parameter(&"tint", Color(color, 1.0))
	return mat


## clear: 1 вода, 0 густая кровь. crest: есть ли пенный гребень.
static func water(color: Color, foam: Color, clear := 1.0, crest := 1.0) -> ShaderMaterial:
	var mat := ShaderMaterial.new()
	mat.shader = WATER
	mat.set_shader_parameter(&"tint", Color(color, 1.0))
	mat.set_shader_parameter(&"foam", Color(foam, 1.0))
	mat.set_shader_parameter(&"clear", clear)
	mat.set_shader_parameter(&"crest", crest)
	return mat


static func stone(color: Color) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.3, 0.26, 0.23).lerp(color, 0.35)
	mat.roughness = 0.95
	mat.emission_enabled = true
	mat.emission = mat.albedo_color
	mat.emission_energy_multiplier = 0.12
	return mat


## Тонкая двусторонняя вещь: перо, лепесток, перепонка крыла.
static func sheet(color: Color, energy: float) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	mat.roughness = 0.6
	mat.emission_enabled = true
	mat.emission = color
	mat.emission_energy_multiplier = energy
	return mat


static func _remember(key: Array, mesh: Mesh) -> Mesh:
	if _meshes.size() >= MAX_MESHES:
		# Уходит самая старая: сброс всех разом заставил бы строить их заново посреди боя.
		for oldest: Array in _meshes:
			_meshes.erase(oldest)
			break
	_meshes[key] = mesh
	return mesh


## Кромка поверх модели. Одна на всех существ одного цвета.
static func aura(color: Color) -> ShaderMaterial:
	if not _auras.has(color):
		var mat := ShaderMaterial.new()
		mat.shader = AURA
		mat.set_shader_parameter(&"tint", color)
		_auras[color] = mat
	return _auras[color]


## Крупная вещь растворяется у самых глаз, чтобы не закрыть собой весь вид.
static func clear_of_eyes(mat: StandardMaterial3D) -> StandardMaterial3D:
	mat.distance_fade_mode = BaseMaterial3D.DISTANCE_FADE_PIXEL_DITHER
	mat.distance_fade_min_distance = 1.0
	mat.distance_fade_max_distance = 3.5
	return mat


static func wet(color: Color) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mat.roughness = 0.15
	mat.emission_enabled = true
	mat.emission = color
	mat.emission_energy_multiplier = 0.35
	return mat


## Предмет, выросший прямо перед камерой, закрыл бы весь экран.
static func blocks_view(parent: Node, at: Vector3) -> bool:
	var eye := parent.get_viewport().get_camera_3d()
	if eye == null:
		return false
	var away := eye.global_position - at
	return Vector2(away.x, away.z).length() < VIEW_GAP
