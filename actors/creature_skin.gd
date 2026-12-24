class_name CreatureSkin
## Одевает импортированные модели в материал с мелким рельефом.
## Вид поверхности определяется именем материала из tools/sculpt.py.

const SHADER := preload("res://actors/creature.gdshader")
const STYLES: Array[StringName] = [
	&"skin", &"cloth", &"leather", &"metal", &"bone", &"stone", &"ice", &"jelly"
]
const GLOW := &"glow"

static var _materials: Dictionary[StringName, ShaderMaterial] = {}


static func apply(instance: MeshInstance3D) -> void:
	for i in instance.mesh.get_surface_count():
		var source := instance.mesh.surface_get_material(i) as BaseMaterial3D
		if source and source.resource_name != GLOW:
			instance.set_surface_override_material(i, _material_for(source))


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
