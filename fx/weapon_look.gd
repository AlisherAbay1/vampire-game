class_name WeaponLook
## Как одето оружие: железо и раскалённые кромки двух цветов. Одинаково и в кулаке, и в полёте.

const HOT := preload("res://fx/shaders/blade.gdshader")


## У самых глаз ровное свечение слепит, поэтому раскалены только кромки, жилы и руны.
## Первая сила горит на одной половине оружия, вторая на другой.
static func heat(mesh: MeshInstance3D, first: Color, second: Color, is_forged := true) -> void:
	for i in mesh.mesh.get_surface_count():
		var source := mesh.mesh.surface_get_material(i) as BaseMaterial3D
		if source == null:
			continue
		var tint := first
		match StringName(source.resource_name):
			CreatureSkin.GLOW:
				pass
			CreatureSkin.SECOND_GLOW:
				tint = second
			_:
				continue
		var hot := ShaderMaterial.new()
		hot.shader = HOT
		hot.set_shader_parameter(&"tint", tint)
		hot.set_shader_parameter(&"heat", 1.0 if is_forged else 0.0)
		mesh.set_surface_override_material(i, hot)


## Цвет, которым модель светится сама по себе.
static func own_color(mesh: MeshInstance3D) -> Color:
	for i in mesh.mesh.get_surface_count():
		var source := mesh.mesh.surface_get_material(i) as BaseMaterial3D
		if source and source.resource_name == CreatureSkin.GLOW:
			return source.emission
	return Color.WHITE


## То же оружие в мире: брошенное, выросшее до небес или вонзённое в землю.
static func loose(parent: Node, model: PackedScene, first: Color, second: Color) -> Node3D:
	var body: Node3D = model.instantiate()
	parent.add_child(body)
	for mesh: MeshInstance3D in body.find_children("*", "MeshInstance3D", true, false):
		mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		CreatureSkin.apply(mesh)
		heat(mesh, first, second)
	return body
