class_name Wardrobe
## Материалы, сыгравшие на репетиции. Встроенный материал, которым никто не пользуется,
## теряет собранный шейдер, и посреди боя его пришлось бы собирать заново. Шейдер у материалов
## с одинаковыми переключателями общий, поэтому из каждого набора хватает одного.

## Свойства, от которых зависит текст шейдера. Цвета и числа меняются без пересборки.
const SWITCHES: Array[Variant.Type] = [TYPE_BOOL, TYPE_INT, TYPE_OBJECT]

static var _kept: Dictionary[Array, BaseMaterial3D] = {}
static var _seen: Dictionary[int, bool] = {}
static var _switches: Array[StringName] = []


static func size() -> int:
	return _kept.size()


static func knows(material: BaseMaterial3D) -> bool:
	return _kept.has(_look_of(material))


static func keep_all(shown: GeometryInstance3D) -> void:
	for material in materials(shown):
		if _seen.has(material.get_instance_id()):
			continue
		_seen[material.get_instance_id()] = true
		var look := _look_of(material)
		if not _kept.has(look):
			_kept[look] = material


## Всё встроенное, во что одет узел. Свои шейдеры живут вместе со скриптами, их хранить незачем.
static func materials(shown: GeometryInstance3D) -> Array[BaseMaterial3D]:
	var all: Array[Material] = [shown.material_override, shown.material_overlay]
	var mesh := _mesh_of(shown)
	if mesh:
		for i in mesh.get_surface_count():
			all.append(mesh.surface_get_material(i))
	var found: Array[BaseMaterial3D] = []
	for material in all:
		if material is BaseMaterial3D:
			found.append(material)
	return found


static func _mesh_of(shown: GeometryInstance3D) -> Mesh:
	if shown is MeshInstance3D:
		return (shown as MeshInstance3D).mesh
	if shown is CPUParticles3D:
		return (shown as CPUParticles3D).mesh
	var many := shown as MultiMeshInstance3D
	return many.multimesh.mesh if many and many.multimesh else null


static func _look_of(material: BaseMaterial3D) -> Array:
	if _switches.is_empty():
		for property in ClassDB.class_get_property_list(&"BaseMaterial3D"):
			if property.type in SWITCHES and property.usage & PROPERTY_USAGE_STORAGE:
				_switches.append(property.name)
	var look := []
	for switch in _switches:
		var value: Variant = material.get(switch)
		look.append(value != null if value == null or value is Object else value)
	return look
