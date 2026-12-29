class_name MonsterSkin
extends RefCounted
## Окраска тела: вспышка от раны, иней, кромка слуги, тень и сгорание в пепел.
## У твари две фигуры на одних костях: подробная вблизи и простая издали, видна всегда одна.
## Тень всегда от простой: по силуэту на мостовой их не отличить.

const FLASH_FADE := 6.0

## Насколько тело прозрачно: 0 обычное, 1 невидимое.
var faded := 0.0

var _meshes: Array[MeshInstance3D] = []
var _near: MeshInstance3D
var _far: MeshInstance3D
var _overlay := StandardMaterial3D.new()
var _casts := true
var _is_ash := false
var _flash := 0.0
var _frozen := false
var _aura: ShaderMaterial
var _coat: ShaderMaterial


func _init(near: MeshInstance3D, far: MeshInstance3D) -> void:
	_near = near
	_far = far
	_meshes = [near, far]
	_near.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_show_figures()
	_overlay.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_overlay.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_dress(CreatureSkin.apply)


func update(delta: float) -> void:
	if _flash > 0.0:
		_flash = move_toward(_flash, 0.0, delta * FLASH_FADE)
		_refresh()


func cast_shadow(casts: bool) -> void:
	if casts != _casts and not _is_ash:
		_casts = casts
		_show_figures()


func is_simple() -> bool:
	return not _near.visible


## Издали простой фигуры хватает, а видеокарте с ней в семь раз меньше работы.
func simplify(is_far: bool) -> void:
	if is_far != is_simple():
		_near.visible = not is_far
		_show_figures()
		_refresh()


func fade(share: float) -> void:
	if share > 0.0 and faded <= 0.0:
		_dress(CreatureSkin.haunt)
	elif share <= 0.0 and faded > 0.0:
		_dress(CreatureSkin.apply)
	faded = share
	if faded > 0.0:
		for mesh in _meshes:
			mesh.set_instance_shader_parameter(&"fade", faded)


func flash() -> void:
	_flash = 1.0


func set_frozen(frozen: bool) -> void:
	_frozen = frozen
	_refresh()


## Прозрачный цвет убирает кромку.
func set_aura(color: Color) -> void:
	_aura = null if color.a == 0.0 else FxMaterials.aura(color)
	_refresh()


## Чужая природа поверх собственной кожи. Она важнее кромки слуги.
func set_coat(coat: ShaderMaterial) -> void:
	_coat = coat
	_refresh()


func make_shadow(color: Color) -> void:
	var shade := FxMaterials.energy(color, 3.0, 0.25)
	for mesh in _meshes:
		mesh.material_override = shade


func burn(time: float) -> void:
	cast_shadow(false)
	_is_ash = true
	_dress(CreatureSkin.burn.bind(time))


func _refresh() -> void:
	if _flash > 0.0:
		_overlay.albedo_color = Color(1.0, 0.45, 0.4, _flash * 0.38)
	elif _frozen:
		_overlay.albedo_color = Color(0.55, 0.85, 1.0, 0.55)
	else:
		_overlay.albedo_color = Color.TRANSPARENT
	var calm := _coat if _coat else _aura
	var cover: Material = _overlay if _overlay.albedo_color.a > 0.0 else calm
	_near.material_overlay = cover
	_far.material_overlay = cover if is_simple() else null


func _show_figures() -> void:
	_far.visible = is_simple() or _casts
	if not _casts:
		_far.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	elif is_simple():
		_far.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	else:
		_far.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY


func _dress(how: Callable) -> void:
	for mesh in _meshes:
		how.call(mesh)
