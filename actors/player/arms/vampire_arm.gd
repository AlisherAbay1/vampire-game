class_name VampireArm
extends Node3D
## Одна рука вампира: раскрытая кисть, кулак с оружием и то, чем они покрыты.

## Дальше обычного вытянутая рука тянется от плеча этой толщиной.
const SLEEVE_RADIUS := 0.042
const SKIN := Color(0.62, 0.52, 0.55)

var side := 1.0
## Насколько дальше обычного рука достаёт в ударе, в метрах.
var stretch := 0.0

var _open: HandRig
var _grip: HandRig
var _blade: HeldBlade
var _sleeve := MeshInstance3D.new()
var _model: PackedScene
var _coat: ShaderMaterial


func _init(on_side: float) -> void:
	side = on_side
	_grip = HandRig.create(load("res://assets/models/arm_r_grip.glb"), side, side < 0.0)
	add_child(_grip)
	_blade = HeldBlade.new(_grip)
	_build_sleeve()
	change_hand(null)


## Другая кисть, например лапа зверя. null возвращает обычную.
func change_hand(model: PackedScene) -> void:
	if model == null:
		model = load("res://assets/models/arm_%s.glb" % ("l" if side < 0.0 else "r"))
	if model == _model:
		return
	_model = model
	if _open:
		_open.queue_free()
	_open = HandRig.create(model, side)
	add_child(_open)
	_open.wear(_coat)


func wear(coat: ShaderMaterial) -> void:
	_coat = coat
	_open.wear(coat)
	_grip.wear(coat)
	_sleeve.material_overlay = coat


## Берёт оружие. Для когтей и null рука пустая.
func hold(weapon: WeaponData) -> void:
	_blade.hold(weapon)


func toss() -> void:
	_blade.toss()


func is_armed() -> bool:
	return _blade.is_held()


func update(delta: float) -> void:
	_blade.update(delta)


## rest: где рука без дела, swing: удар этой руки или null.
func pose(rest: Transform3D, curl: float, swing: ArmSwing, swing_time: float) -> void:
	var holding := _blade.drawn >= 0.5
	_open.visible = not holding
	_grip.visible = holding
	var hand := _grip if holding else _open
	hand.transform = rest
	hand.curl = curl
	if holding:
		hand.position += Vector3.DOWN * (1.0 - _blade.drawn) * 0.6
	var share := 0.0
	if swing:
		var progress := swing_time / swing.data.duration
		share = swing.weight(progress)
		var reach := HeldBlade.REACH + (0.0 if holding else stretch)
		hand.transform = hand.transform.interpolate_with(swing.hand(progress, reach), share)
		hand.curl = lerpf(curl, 1.0 if stretch > 0.0 else -0.35, share)
	_blade.pose(swing, swing_time)
	_pull_sleeve(hand.position, share if not holding else 0.0)


## Растянутая рука: плоть тянется от плеча до самой кисти.
func _pull_sleeve(wrist: Vector3, share: float) -> void:
	_sleeve.visible = stretch > 0.0 and share > 0.05
	if not _sleeve.visible:
		return
	var shoulder := ArmSwing.shoulder(side)
	var way := wrist - shoulder
	_sleeve.position = shoulder + way * 0.5
	_sleeve.quaternion = Quaternion(Vector3.UP, way.normalized())
	_sleeve.scale = Vector3(1, way.length(), 1)


func _build_sleeve() -> void:
	var tube := CylinderMesh.new()
	tube.top_radius = SLEEVE_RADIUS * 0.7
	tube.bottom_radius = SLEEVE_RADIUS * 1.5
	tube.height = 1.0
	tube.radial_segments = 14
	var skin := StandardMaterial3D.new()
	skin.albedo_color = SKIN
	skin.roughness = 0.45
	_sleeve.mesh = tube
	_sleeve.material_override = skin
	_sleeve.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_sleeve.layers = HandRig.LAYER
	_sleeve.visible = false
	add_child(_sleeve)
