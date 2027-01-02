class_name SealLook
## Внешность печатей: столб света, который видно поверх крыш.

const BEAM := preload("res://fx/shaders/seal_beam.gdshader")


static func beam(color: Color, radius: float, height: float) -> MeshInstance3D:
	var mat := ShaderMaterial.new()
	mat.shader = BEAM
	mat.set_shader_parameter(&"tint", color)
	var column := MeshInstance3D.new()
	column.mesh = FxMaterials.tube()
	column.material_override = mat
	column.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	column.scale = Vector3(radius, height, radius)
	column.position.y = height * 0.5
	return column


static func paint(column: MeshInstance3D, color: Color, energy: float) -> void:
	var mat: ShaderMaterial = column.material_override
	mat.set_shader_parameter(&"tint", color)
	mat.set_shader_parameter(&"energy", energy)
