class_name FirstPersonArms
extends Node3D
## Руки вампира и призванное оружие перед камерой. Только показывает, урон не считает.
## Движения рук складываются: покой и шаг, жест колдовства, удар.

const LEFT := Vector3(-0.25, -0.25, -0.5)
const RIGHT := Vector3(0.25, -0.25, -0.5)
const FIST := Vector3(0.0, -0.028, -0.095)
const REST_BLADE := Vector3(-0.5, 0, 0.12)
const CLAW_REACH := 0.52
const BLADE_REACH := 0.52
const BLADE_LENGTH := 1.0

## Руки тянутся к жертве.
var reaching := false
## Рука опирается о стену: -1 слева, 1 справа, 0 нет.
var bracing := 0.0

var _left: HandRig
var _right: HandRig
var _grip: HandRig
var _blade: Node3D
var _weapon: WeaponData
var _light: OmniLight3D
var _aura: OmniLight3D

var _walk := 0.0
var _time := 0.0
var _sway := Vector2.ZERO
var _fall := 0.0
var _swing: ArmSwing
var _swing_time := 0.0
var _hold_time := 0.0
var _gesture := AbilityData.Gesture.PUSH
var _gesture_time := CastGesture.DURATION
var _reach := 0.0
var _draw := 0.0
var _brace := 0.0


func _ready() -> void:
	_left = _hand("arm_l", -1.0)
	_right = _hand("arm_r", 1.0)
	_grip = _hand("arm_r_grip", 1.0)
	_light = _lamp(_grip, Vector3(0, 0.5, -0.4), Color.WHITE, 0.0, 9.0)
	_aura = _lamp(self, Vector3(-0.1, -0.1, -0.7), Color.WHITE, 0.0, 7.0)
	_lamp(self, Vector3(0, 0.25, 0.1), Color(0.75, 0.75, 1.0), 0.35, 1.6)
	# Ночное зрение вампира: слабый свет вокруг, чтобы враги не терялись в темноте.
	var sight := _lamp(self, Vector3(0, 0.6, 0), Color(0.8, 0.78, 1.0), 1.3, 20.0)
	sight.light_specular = 0.2
	sight.light_cull_mask &= ~HandRig.LAYER
	_light.light_cull_mask &= ~HandRig.LAYER
	sight.omni_attenuation = 0.7


func swing(weapon: WeaponData, data: SwingData) -> void:
	_swing = ArmSwing.new(data, -1.0 if data.hand == SwingData.Hand.LEFT else 1.0)
	_swing_time = 0.0
	if data.kind == SwingData.Kind.THRUST:
		_stab_streak(weapon)
		return
	_trail(_swing, weapon)
	if data.hand == SwingData.Hand.BOTH:
		_trail(_mirrored(_swing), weapon)


## Рука вязнет в теле врага: чем тяжелее удар, тем дольше.
func hold_frame(time: float) -> void:
	_hold_time = time


## Берёт оружие в руку. Для когтей рука пустая.
func hold(weapon: WeaponData) -> void:
	_weapon = weapon
	if weapon.is_claws():
		return
	if _blade:
		_blade.queue_free()
	_blade = weapon.model.instantiate()
	_grip.add_child(_blade)
	for mesh: MeshInstance3D in _blade.find_children("*", "MeshInstance3D", true, false):
		HandRig.prepare(mesh)
	_light.light_color = weapon.light_color


## Жест и магический круг у ладони.
func cast(ability: AbilityInstance) -> void:
	var data := ability.data
	_gesture = data.gesture
	_gesture_time = 0.0
	_aura.light_color = data.color
	_aura.light_energy = 0.9
	var palm := to_global(Vector3(-0.1, -0.08, -0.85))
	Fx.runes(self, palm, data.color, data.second_color(), 0.15, 0.5, global_basis.z)
	if CastGesture.is_two_handed(_gesture) and not _is_armed():
		var other := to_global(Vector3(0.16, -0.08, -0.85))
		Fx.runes(self, other, data.color, data.second_color(), 0.15, 0.5, global_basis.z)


func look(offset: Vector2) -> void:
	_sway = (_sway + offset * 0.0006).clampf(-0.06, 0.06)


## velocity: скорость игрока в его координатах.
func animate(velocity: Vector3, grounded: bool, delta: float) -> void:
	_advance(velocity, grounded, delta)
	_sway_with_body(velocity)
	_right.visible = _draw < 0.5
	_grip.visible = not _right.visible
	_pose_left()
	_pose_right()
	_pose_blade()


func _is_armed() -> bool:
	return _weapon != null and not _weapon.is_claws()


func _advance(velocity: Vector3, grounded: bool, delta: float) -> void:
	_time += delta
	var speed := Vector2(velocity.x, velocity.z).length() if grounded else 0.0
	_walk += speed * delta * 1.5
	_sway = _sway.lerp(Vector2.ZERO, minf(delta * 8.0, 1.0))
	_fall = lerpf(_fall, clampf(velocity.y * 0.008, -0.12, 0.1), minf(delta * 8.0, 1.0))
	_gesture_time += delta
	_aura.light_energy = move_toward(_aura.light_energy, 0.0, delta * 5.0)
	_reach = move_toward(_reach, 1.0 if reaching else 0.0, delta * 7.0)
	_draw = move_toward(_draw, 1.0 if _is_armed() else 0.0, delta * 5.0)
	_brace = lerpf(_brace, bracing, minf(delta * 10.0, 1.0))
	_light.light_energy = _draw * (2.2 + sin(_time * 20.0) * 0.3)
	if _hold_time > 0.0:
		_hold_time -= delta
	elif _swing:
		_swing_time += delta
		if _swing_time >= _swing.data.duration:
			_swing = null


## Шаг, дыхание, отставание от поворота головы и подбрасывание в прыжке.
func _sway_with_body(velocity: Vector3) -> void:
	var share := clampf(Vector2(velocity.x, velocity.z).length() / 8.0, 0.0, 1.3)
	var breath := sin(_time * 1.6) * 0.004
	position = Vector3(
		cos(_walk) * 0.016 * share - _sway.x,
		-absf(sin(_walk)) * 0.024 * share + _sway.y - _fall + breath,
		0
	)
	rotation = Vector3(_sway.y * 1.2, -_sway.x * 1.5, -_sway.x * 2.0 + cos(_walk) * 0.012 * share)


func _pose_left() -> void:
	var rest := _rest(LEFT, -1.0)
	var curl := 0.15
	if _gesture_time < CastGesture.DURATION:
		var key := CastGesture.sample(_gesture, _gesture_time)
		rest = Transform3D(Basis.from_euler(key.rotation), key.position)
		curl = key.curl
	_left.transform = rest
	_left.curl = lerpf(curl, 0.9, _reach * (0.5 + 0.5 * sin(_time * 14.0)))
	if _swing and _swing.data.hand != SwingData.Hand.RIGHT:
		_apply_swing(_left, _mirrored(_swing) if _is_both() else _swing, CLAW_REACH)


func _pose_right() -> void:
	_right.transform = _rest(RIGHT, 1.0)
	_right.curl = 0.15
	if _gesture_time < CastGesture.DURATION and CastGesture.is_two_handed(_gesture):
		var key := CastGesture.sample(_gesture, _gesture_time)
		var turn: Vector3 = key.rotation
		var place: Vector3 = key.position
		_right.transform = Transform3D(
			Basis.from_euler(turn * Vector3(1, -1, -1)), place * Vector3(-1, 1, 1)
		)
		_right.curl = key.curl
	_grip.transform = _rest(RIGHT + Vector3.DOWN * (1.0 - _draw) * 0.6, 1.0)
	if _swing and _swing.data.hand != SwingData.Hand.LEFT:
		_apply_swing(_right, _swing, CLAW_REACH)
		_apply_swing(_grip, _swing, BLADE_REACH)


func _pose_blade() -> void:
	if _blade == null:
		return
	# Доставая оружие, вампир прокручивает его в кисти.
	var spin := (1.0 - _draw) * TAU
	_blade.transform = Transform3D(Basis.from_euler(REST_BLADE + Vector3(-spin, 0, 0)), FIST)
	if _swing:
		var progress := _swing_time / _swing.data.duration
		var wanted := _grip.basis.inverse() * _swing.blade(progress)
		_blade.transform = _blade.transform.interpolate_with(
			Transform3D(wanted, FIST), _swing.weight(progress)
		)


func _apply_swing(hand: HandRig, path: ArmSwing, reach: float) -> void:
	var progress := _swing_time / path.data.duration
	var share := path.weight(progress)
	hand.transform = hand.transform.interpolate_with(path.hand(progress, reach), share)
	hand.curl = lerpf(hand.curl, -0.35, share)


## Положение без дела: на бегу руки ходят, у стены одна упирается.
func _rest(place: Vector3, side: float) -> Transform3D:
	var turn := Vector3(0.15 + sin(_time * 1.6) * 0.02, side * 0.18, 0)
	var forward := _reach
	place += Vector3(-side * 0.1, 0.12, -0.18) * forward
	turn.x += 0.45 * forward
	var brace := maxf(_brace * side, 0.0)
	place = place.lerp(Vector3(side * 0.48, -0.06, -0.5), brace)
	turn = turn.lerp(Vector3(0.5, -side * 0.5, side * 1.1), brace)
	return Transform3D(Basis.from_euler(turn), place)


func _is_both() -> bool:
	return _swing.data.hand == SwingData.Hand.BOTH


func _mirrored(path: ArmSwing) -> ArmSwing:
	var data: SwingData = path.data.duplicate()
	data.roll_degrees = -data.roll_degrees
	data.from_degrees = -data.from_degrees
	data.to_degrees = -data.to_degrees
	return ArmSwing.new(data, -1.0)


func _trail(path: ArmSwing, weapon: WeaponData) -> void:
	var color := weapon.trail_color
	var trail := (
		SlashTrail.claws(path, color, 0.95, 0.3)
		if weapon.is_claws()
		else SlashTrail.blade(path, color, BLADE_REACH, BLADE_LENGTH)
	)
	add_child(trail)
	trail.play(path)


func _stab_streak(weapon: WeaponData) -> void:
	var delay := _swing.strike_start()
	var from := Vector3(0.08, -0.12, -0.9)
	var tween := create_tween()
	tween.tween_interval(delay)
	tween.tween_callback(
		func() -> void:
			var end := to_global(from + Vector3.FORWARD * weapon.reach)
			SpellFx.streak(get_viewport(), to_global(from), end, weapon.trail_color, 0.07, 0.25)
	)


func _hand(model_name: String, side: float) -> HandRig:
	var rig := HandRig.create(load("res://assets/models/%s.glb" % model_name), side)
	add_child(rig)
	return rig


func _lamp(parent: Node3D, at: Vector3, color: Color, energy: float, reach: float) -> OmniLight3D:
	var lamp := OmniLight3D.new()
	lamp.position = at
	lamp.light_color = color
	lamp.light_energy = energy
	lamp.omni_range = reach
	parent.add_child(lamp)
	return lamp
