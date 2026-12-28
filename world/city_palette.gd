class_name CityPalette
extends RefCounted
## Материалы города по именам. Все одноцветные рисует один шейдер по общей палитре,
## чтобы их детали помещались в одну пачку.

const FACADE_SHADER := preload("res://world/facade.gdshader")
const FOLIAGE_SHADER := preload("res://world/foliage.gdshader")
const PAINT_SHADER := preload("res://world/paint.gdshader")
const SWAY_SHADER := preload("res://world/sway.gdshader")
const GROUND_SHADER := preload("res://world/ground.gdshader")
## Стены по стилям: в каждом несколько цветов, чтобы дома не повторялись.
const WALLS: Dictionary[CityKit.Facade, Array] = {
	CityKit.Facade.FLATS:
	[
		Color(0.24, 0.17, 0.2),
		Color(0.3, 0.17, 0.14),
		Color(0.17, 0.2, 0.28),
		Color(0.27, 0.24, 0.2),
		Color(0.16, 0.22, 0.21)
	],
	CityKit.Facade.GLASS: [Color(0.07, 0.08, 0.13), Color(0.1, 0.07, 0.14), Color(0.06, 0.1, 0.12)],
	CityKit.Facade.GOTHIC: [Color(0.3, 0.27, 0.3), Color(0.24, 0.2, 0.25), Color(0.36, 0.29, 0.24)],
	CityKit.Facade.BRICK: [Color(0.3, 0.13, 0.1), Color(0.24, 0.16, 0.13)],
}
const WINDOW_LIGHT: Dictionary[CityKit.Facade, Color] = {
	CityKit.Facade.FLATS: Color(1.0, 0.72, 0.38),
	CityKit.Facade.GLASS: Color(0.55, 0.75, 1.0),
	CityKit.Facade.GOTHIC: Color(1.0, 0.5, 0.2),
	CityKit.Facade.BRICK: Color(1.0, 0.6, 0.15),
}
const LIT_SHARE: Dictionary[CityKit.Facade, float] = {
	CityKit.Facade.FLATS: 0.3,
	CityKit.Facade.GLASS: 0.24,
	CityKit.Facade.GOTHIC: 0.4,
	CityKit.Facade.BRICK: 0.35
}

## Номер кладки в facade.gdshader: у неё нет окон, поэтому её нет среди фасадов.
const MASONRY_STYLE := 4
const PAINT := "paint"
## Столько цветов вмещает paint.gdshader.
const PALETTE_SIZE := 128

var _materials: Dictionary[String, Material] = {}
## Имя одноцветного материала -> отделка и номер цвета, как их ждёт шейдер.
var _paints: Dictionary[String, Color] = {}
var _colors := PackedColorArray()


## shine: собственный свет поверх освещения, для кристаллов и призраков.
func flat(name: String, color: Color, roughness := 0.8, metallic := 0.0, shine := 0.0) -> String:
	return _paint(name, color, Color(roughness, metallic, shine))


func glow(name: String, color: Color, energy := 4.0) -> String:
	return _paint(name, color, Color(1.0, 0.0, energy))


func facade(style: CityKit.Facade, index: int) -> String:
	var name := "facade%d_%d" % [style, index]
	if not _materials.has(name):
		var material := ShaderMaterial.new()
		material.shader = FACADE_SHADER
		material.set_shader_parameter(&"style", style)
		material.set_shader_parameter(&"wall_color", WALLS[style][index])
		material.set_shader_parameter(&"light_color", WINDOW_LIGHT[style])
		material.set_shader_parameter(&"lit_share", LIT_SHARE[style])
		_materials[name] = material
	return name


## Глухая каменная кладка любого цвета.
func masonry(name: String, color: Color) -> String:
	if not _materials.has(name):
		var material := ShaderMaterial.new()
		material.shader = FACADE_SHADER
		material.set_shader_parameter(&"style", MASONRY_STYLE)
		material.set_shader_parameter(&"wall_color", color)
		_materials[name] = material
	return name


## Листва ли это: её рваному краю хватает сетки попроще.
func is_leafy(material: String) -> bool:
	var shader := _materials.get(material) as ShaderMaterial
	return shader != null and shader.shader == FOLIAGE_SHADER


func foliage(name: String, color: Color) -> String:
	if not _materials.has(name):
		var material := ShaderMaterial.new()
		material.shader = FOLIAGE_SHADER
		material.set_shader_parameter(&"color", color)
		_materials[name] = material
	return name


## Листья на ветру: у корня color, у верхушки tip.
func sway(name: String, color: Color, tip: Color) -> String:
	if not _materials.has(name):
		var material := ShaderMaterial.new()
		material.shader = SWAY_SHADER
		material.set_shader_parameter(&"color", color)
		material.set_shader_parameter(&"tip_color", tip)
		_materials[name] = material
	return name


func ground(name: String, style: CityKit.Ground, color: Color) -> String:
	if not _materials.has(name):
		var material := ShaderMaterial.new()
		material.shader = GROUND_SHADER
		material.set_shader_parameter(&"style", style)
		material.set_shader_parameter(&"color", color)
		_materials[name] = material
	return name


func material(name: String) -> Material:
	return _materials[name]


## В какую пачку попадёт деталь из этого материала.
func batch(name: String) -> String:
	return PAINT if _paints.has(name) else name


## Отделка и номер цвета одноцветного материала.
func finish(name: String) -> Color:
	return _paints[name]


## Отдаёт шейдеру накопленные цвета.
func commit() -> void:
	if not _materials.has(PAINT):
		return
	var colors := _colors.duplicate()
	colors.resize(PALETTE_SIZE)
	_materials[PAINT].set_shader_parameter(&"palette", colors)


func _paint(name: String, color: Color, finish: Color) -> String:
	if not _paints.has(name):
		assert(_colors.size() < PALETTE_SIZE, "Палитра в paint.gdshader кончилась")
		_paints[name] = Color(finish.r, finish.g, finish.b, _colors.size())
		_colors.append(color)
	if not _materials.has(PAINT):
		var material := ShaderMaterial.new()
		material.shader = PAINT_SHADER
		_materials[PAINT] = material
	return name
