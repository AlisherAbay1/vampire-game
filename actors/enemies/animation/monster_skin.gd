class_name MonsterSkin
extends RefCounted
## Окраска тела: вспышка от раны, иней, кромка слуги, тень и сгорание в пепел.

const FLASH_FADE := 6.0

var _mesh: MeshInstance3D
var _overlay := StandardMaterial3D.new()
var _flash := 0.0
var _frozen := false
var _aura: ShaderMaterial
var _coat: ShaderMaterial


func _init(mesh: MeshInstance3D) -> void:
	_mesh = mesh
	_overlay.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_overlay.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	CreatureSkin.apply(_mesh)


func update(delta: float) -> void:
	if _flash > 0.0:
		_flash = move_toward(_flash, 0.0, delta * FLASH_FADE)
		_refresh()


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
	_mesh.material_override = FxMaterials.energy(color, 3.0, 0.25)


func burn(time: float) -> void:
	CreatureSkin.burn(_mesh, time)


func _refresh() -> void:
	if _flash > 0.0:
		_overlay.albedo_color = Color(1.0, 0.45, 0.4, _flash * 0.38)
	elif _frozen:
		_overlay.albedo_color = Color(0.55, 0.85, 1.0, 0.55)
	else:
		_overlay.albedo_color = Color.TRANSPARENT
	var calm := _coat if _coat else _aura
	_mesh.material_overlay = _overlay if _overlay.albedo_color.a > 0.0 else calm
