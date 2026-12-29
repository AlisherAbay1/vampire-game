class_name CreatureSkin
## Одевает импортированные модели в материал с мелким рельефом. Он один на всех: чем покрыта
## каждая точка тела, записано в самой модели, её готовит tools/pack_model.py.

const SHADER := preload("res://actors/shaders/creature.gdshader")
const ASH_SHADER := preload("res://actors/shaders/creature_ash.gdshader")
const GHOST_SHADER := preload("res://actors/shaders/creature_ghost.gdshader")
const BODY := &"creature"
## У оружия светящиеся кромки лежат отдельно, их красит WeaponLook.
const GLOW := &"glow"
## Вторая половина выкованного оружия светится отдельно от первой.
const SECOND_GLOW := &"glow_second"

static var _skins: Dictionary[Shader, ShaderMaterial] = {}


static func apply(instance: MeshInstance3D) -> void:
	_dress(instance, SHADER)


## Делает шкуру призрачной. Глаза и жилы светятся как прежде.
static func haunt(instance: MeshInstance3D) -> void:
	_dress(instance, GHOST_SHADER)


## Тело рассыпается пеплом за time секунд.
static func burn(instance: MeshInstance3D, time: float) -> void:
	_dress(instance, ASH_SHADER)
	instance.set_instance_shader_parameter(&"burnt", 0.0)
	var tween := instance.create_tween()
	tween.tween_property(instance, "instance_shader_parameters/burnt", 1.0, time).from(0.0)


static func _dress(instance: MeshInstance3D, shader: Shader) -> void:
	for i in instance.mesh.get_surface_count():
		var source := instance.mesh.surface_get_material(i)
		if source and source.resource_name == BODY:
			instance.set_surface_override_material(i, _skin(shader))


static func _skin(shader: Shader) -> ShaderMaterial:
	if not _skins.has(shader):
		var skin := ShaderMaterial.new()
		skin.shader = shader
		_skins[shader] = skin
	return _skins[shader]
