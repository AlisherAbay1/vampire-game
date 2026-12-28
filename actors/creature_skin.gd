class_name CreatureSkin
## Одевает импортированные модели в материал с мелким рельефом.
## Вид поверхности определяется именем материала из tools/sculpt.py.

const SHADER := preload("res://actors/shaders/creature.gdshader")
const ASH_SHADER := preload("res://actors/shaders/creature_ash.gdshader")
const GHOST_SHADER := preload("res://actors/shaders/creature_ghost.gdshader")
const STYLES: Array[StringName] = [
	&"skin", &"cloth", &"leather", &"metal", &"bone", &"stone", &"ice", &"jelly"
]
const GLOW := &"glow"
## Вторая половина выкованного оружия светится отдельно от первой.
const SECOND_GLOW := &"glow_second"

static var _materials: Dictionary[StringName, ShaderMaterial] = {}
## Призрачная пара каждой шкуры: сквозь неё видно, поэтому обычная быстрее.
static var _ghosts: Dictionary[ShaderMaterial, ShaderMaterial] = {}


static func apply(instance: MeshInstance3D) -> void:
	for i in instance.mesh.get_surface_count():
		var source := instance.mesh.surface_get_material(i) as BaseMaterial3D
		if source and source.resource_name not in [GLOW, SECOND_GLOW]:
			instance.set_surface_override_material(i, _material_for(source))


## Делает шкуру призрачной. Глаза и жилы светятся как прежде.
static func haunt(instance: MeshInstance3D) -> void:
	for i in instance.mesh.get_surface_count():
		var skin := instance.get_surface_override_material(i) as ShaderMaterial
		if skin == null:
			continue
		if not _ghosts.has(skin):
			var ghost: ShaderMaterial = skin.duplicate()
			ghost.shader = GHOST_SHADER
			_ghosts[skin] = ghost
		instance.set_surface_override_material(i, _ghosts[skin])


## Тело рассыпается пеплом за time секунд.
static func burn(instance: MeshInstance3D, time: float) -> void:
	instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var tween := instance.create_tween().set_parallel()
	for i in instance.mesh.get_surface_count():
		var skin := instance.get_surface_override_material(i) as ShaderMaterial
		if skin:
			var ash: ShaderMaterial = skin.duplicate()
			ash.shader = ASH_SHADER
			instance.set_surface_override_material(i, ash)
			tween.tween_method(
				func(share: float) -> void: ash.set_shader_parameter(&"burnt", share),
				0.0,
				1.0,
				time
			)
		else:
			var glow: BaseMaterial3D = instance.mesh.surface_get_material(i).duplicate()
			glow.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			instance.set_surface_override_material(i, glow)
			tween.tween_property(glow, "albedo_color:a", 0.0, time * 0.7)
			tween.tween_property(glow, "emission_energy_multiplier", 0.0, time * 0.7)


static func _material_for(source: BaseMaterial3D) -> ShaderMaterial:
	var style := StringName(source.resource_name)
	if not _materials.has(style):
		var material := ShaderMaterial.new()
		material.shader = SHADER
		material.set_shader_parameter(&"style", maxi(STYLES.find(style), 0))
		material.set_shader_parameter(&"roughness", source.roughness)
		material.set_shader_parameter(&"metallic", source.metallic)
		_materials[style] = material
	return _materials[style]
