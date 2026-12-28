class_name FirstPersonArms
extends Node3D
## Руки вампира перед камерой. Только показывает, урон не считает. Оружие держит HeldBlade.
## Движения рук складываются: покой и шаг, жест колдовства, удар.

const LEFT := Vector3(-0.25, -0.25, -0.5)
const RIGHT := Vector3(0.25, -0.25, -0.5)
## Лишние руки: верхняя и нижняя пара.
const UPPER := Vector3(0.44, 0.13, -0.62)
const LOWER := Vector3(0.52, -0.3, -0.62)
const EXTRA_DELAY := 0.06
## На сколько градусов дуга лишних рук выше или ниже главной.
const EXTRA_ROLL := 34.0

## Руки тянутся к жертве.
var reaching := false
## Рука опирается о стену: -1 слева, 1 справа, 0 нет.
var bracing := 0.0

var _left: VampireArm
var _right: VampireArm
var _extra: Array[VampireArm] = []
var _weapon: WeaponData
var _aura: OmniLight3D

var _walk := 0.0
var _time := 0.0
var _sway := Vector2.ZERO
var _fall := 0.0
var _swing: ArmSwing
## Тот же удар другой рукой и ударами лишних пар. Считаются один раз на удар.
var _mirror: ArmSwing
var _echoes: Dictionary[Vector2i, ArmSwing] = {}
var _swing_time := 0.0
var _hold_time := 0.0
var _gesture := AbilityData.Gesture.PUSH
var _gesture_time := CastGesture.DURATION
var _reach := 0.0
var _brace := 0.0


func _ready() -> void:
	_left = _add_arm(-1.0)
	_right = _add_arm(1.0)
	_aura = _lamp(Vector3(-0.1, -0.1, -0.7), Color.WHITE, 0.0, 7.0)
	_lamp(Vector3(0, 0.25, 0.1), Color(0.75, 0.75, 1.0), 0.35, 1.6)
	# Ночное зрение вампира: слабый свет вокруг, чтобы враги не терялись в темноте.
	var sight := _lamp(Vector3(0, 0.6, 0), Color(0.8, 0.78, 1.0), 1.3, 20.0)
	sight.light_specular = 0.2
	sight.light_cull_mask &= ~HandRig.LAYER
	sight.omni_attenuation = 0.7


func swing(weapon: WeaponData, data: SwingData) -> void:
	var side := -1.0 if data.hand == SwingData.Hand.LEFT else 1.0
	_swing = ArmSwing.new(data, side, not weapon.is_claws())
	_mirror = _swing.mirrored()
	_echoes.clear()
	_swing_time = 0.0
	if data.kind == SwingData.Kind.THRUST:
		_stab_streak(weapon)
		return
	_trail(_swing, weapon)
	if data.hand == SwingData.Hand.BOTH:
		_trail(_mirror, weapon)


## Рука вязнет в теле врага: чем тяжелее удар, тем дольше.
func hold_frame(time: float) -> void:
	_hold_time = time


## Берёт оружие в руку. Для когтей рука пустая.
func hold(weapon: WeaponData) -> void:
	_weapon = weapon
	_right.hold(weapon)
	_left.hold(weapon.offhand)
	for arm in _extra:
		arm.hold(weapon)


## Оружие брошено: оно соберётся в руках заново.
func toss() -> void:
	for arm in _all():
		arm.toss()


## Тело изменилось: лишние руки, другая кожа и кисти.
func reshape(body: PlayerBody) -> void:
	var wanted := body.extra_pairs() * 2
	while _extra.size() > wanted:
		_extra.pop_back().queue_free()
	while _extra.size() < wanted:
		var arm := _add_arm(-1.0 if _extra.size() % 2 == 0 else 1.0)
		if _weapon:
			arm.hold(_weapon)
		_extra.append(arm)
	var coat := body.coat()
	var left_hand: PackedScene = null
	var right_hand: PackedScene = null
	for form in body.forms():
		left_hand = form.left_hand if form.left_hand else left_hand
		right_hand = form.right_hand if form.right_hand else right_hand
	for arm in _all():
		arm.stretch = body.stretch()
		arm.change_hand(left_hand if arm.side < 0.0 else right_hand)
		arm.wear(coat)


## Жест и магический круг у ладони.
func cast(ability: AbilityInstance) -> void:
	var data := ability.data
	_gesture = data.gesture
	_gesture_time = 0.0
	_aura.light_color = data.color
	_aura.light_energy = 0.9
	var palm := to_global(Vector3(-0.1, -0.08, -0.85))
	Fx.runes(self, palm, data.color, data.second_color(), 0.15, 0.5, global_basis.z)
	if CastGesture.is_two_handed(_gesture) and not _right.is_armed():
		var other := to_global(Vector3(0.16, -0.08, -0.85))
		Fx.runes(self, other, data.color, data.second_color(), 0.15, 0.5, global_basis.z)


func look(offset: Vector2) -> void:
	_sway = (_sway + offset * 0.0006).clampf(-0.06, 0.06)


## velocity: скорость игрока в его координатах.
func animate(velocity: Vector3, grounded: bool, delta: float) -> void:
	_advance(velocity, grounded, delta)
	_sway_with_body(velocity)
	_pose_arms()
	_pose_extra()


func _advance(velocity: Vector3, grounded: bool, delta: float) -> void:
	_time += delta
	var speed := Vector2(velocity.x, velocity.z).length() if grounded else 0.0
	_walk += speed * delta * 1.5
	_sway = _sway.lerp(Vector2.ZERO, minf(delta * 8.0, 1.0))
	_fall = lerpf(_fall, clampf(velocity.y * 0.008, -0.12, 0.1), minf(delta * 8.0, 1.0))
	_gesture_time += delta
	_aura.light_energy = move_toward(_aura.light_energy, 0.0, delta * 5.0)
	_reach = move_toward(_reach, 1.0 if reaching else 0.0, delta * 7.0)
	_brace = lerpf(_brace, bracing, minf(delta * 10.0, 1.0))
	for arm in _all():
		arm.update(delta)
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


func _pose_arms() -> void:
	var gesturing := _gesture_time < CastGesture.DURATION
	var left := _rest(LEFT, -1.0)
	var left_curl := 0.15
	var right := _rest(RIGHT, 1.0)
	var right_curl := 0.15
	if gesturing:
		var key := CastGesture.sample(_gesture, _gesture_time)
		var turn: Vector3 = key.rotation
		var place: Vector3 = key.position
		if not _left.is_armed():
			left = Transform3D(Basis.from_euler(turn), place)
			left_curl = key.curl
		if CastGesture.is_two_handed(_gesture) and not _right.is_armed():
			var mirrored := Basis.from_euler(turn * Vector3(1, -1, -1))
			right = Transform3D(mirrored, place * Vector3(-1, 1, 1))
			right_curl = key.curl
	left_curl = lerpf(left_curl, 0.9, _reach * (0.5 + 0.5 * sin(_time * 14.0)))
	_left.pose(left, left_curl, _swing_of(-1.0), _swing_time)
	_right.pose(right, right_curl, _swing_of(1.0), _swing_time)


## Лишние руки держатся веером по бокам и бьют вслед за главными.
func _pose_extra() -> void:
	for i in _extra.size():
		var arm := _extra[i]
		var pair := i / 2
		var above := pair % 2 == 0
		# Клинки лишних рук расходятся веером и не закрывают врага.
		var splay := arm.side * (-0.55 if arm.is_armed() else 0.0)
		var wave := sin(_time * 1.9 + i * 1.3) * 0.02
		var place := UPPER if above else LOWER
		place = Vector3(place.x * arm.side, place.y + wave, place.z)
		var turn := Vector3(
			0.5 if above else 0.2, arm.side * 0.35, splay + arm.side * (0.5 if above else -0.3)
		)
		var rest := Transform3D(Basis.from_euler(turn), place)
		var delay := EXTRA_DELAY * (pair + 1)
		arm.pose(rest, 0.2, _echo(arm.side, above), maxf(_swing_time - delay, 0.0))


## Удар лишней руки: дуга выше или ниже главной.
func _echo(side: float, above: bool) -> ArmSwing:
	if _swing == null:
		return null
	var key := Vector2i(int(side), int(above))
	if not _echoes.has(key):
		var main := _swing_of(side)
		_echoes[key] = (main if main else _mirror).shifted(EXTRA_ROLL if above else -EXTRA_ROLL)
	return _echoes[key]


## Удар, который достался руке с этой стороны, или null.
func _swing_of(side: float) -> ArmSwing:
	if _swing == null:
		return null
	if _is_both():
		return _swing if side > 0.0 else _mirror
	var swings_left := _swing.data.hand == SwingData.Hand.LEFT
	return _swing if swings_left == (side < 0.0) else null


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


func _trail(path: ArmSwing, weapon: WeaponData) -> void:
	for trail in SlashTrail.of(path, weapon):
		add_child(trail)
		trail.play(path)


func _stab_streak(weapon: WeaponData) -> void:
	var delay := _swing.strike_start()
	var from := Vector3(0.08, -0.12, -0.9)
	var tween := create_tween()
	tween.tween_interval(delay)
	tween.tween_callback(
		func() -> void:
			var world := owner.get_parent()
			var end := to_global(from + Vector3.FORWARD * weapon.reach)
			SpellFx.streak(world, to_global(from), end, weapon.trail_tint(), 0.07, 0.25)
			if not weapon.halves.is_empty():
				var beside := to_global(from + Vector3(0.07, 0.03, 0))
				SpellFx.streak(world, beside, end, weapon.trail_tint(1), 0.045, 0.3)
	)


func _add_arm(side: float) -> VampireArm:
	var arm := VampireArm.new(side)
	add_child(arm)
	return arm


func _all() -> Array[VampireArm]:
	var arms: Array[VampireArm] = [_left, _right]
	arms.append_array(_extra)
	return arms


func _lamp(at: Vector3, color: Color, energy: float, reach: float) -> OmniLight3D:
	var lamp := OmniLight3D.new()
	lamp.position = at
	lamp.light_color = color
	lamp.light_energy = energy
	lamp.omni_range = reach
	add_child(lamp)
	return lamp
