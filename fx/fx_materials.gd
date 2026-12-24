class_name FxMaterials
## Материалы и сетки, из которых собраны эффекты.

const ENERGY := preload("res://fx/shaders/energy.gdshader")
const RUNES := preload("res://fx/shaders/rune_circle.gdshader")
const WAVE := preload("res://fx/shaders/wave_ring.gdshader")
const BEAM := preload("res://fx/shaders/beam.gdshader")

static var _soft_texture: GradientTexture2D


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


static func wet(color: Color) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mat.roughness = 0.15
	mat.emission_enabled = true
	mat.emission = color
	mat.emission_energy_multiplier = 0.35
	return mat
