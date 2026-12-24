class_name FirstPersonArms
extends Node3D
## Руки вампира и призванное оружие перед камерой. Только показывает, урон не считает.

const LEFT := Vector3(-0.25, -0.25, -0.5)
const RIGHT := Vector3(0.25, -0.25, -0.5)

var reaching := false

var _left: Node3D
var _right: Node3D
var _grip: Node3D
var _blade: Node3D
var _weapon: WeaponData
var _light: OmniLight3D
var _walk := 0.0
var _sway := Vector2.ZERO
var _swing := 1.0
var _swing_side := 1.0
var _cast := 0.0
var _reach := 0.0
var _draw := 0.0


func _ready() -> void:
	_left = _load("arm_l", self)
	_right = _load("arm_r", self)
	_grip = _load("arm_r_grip", self)
	_light = OmniLight3D.new()
	_light.omni_range = 9.0
	_light.position = Vector3(0, 0.5, -0.4)
	_grip.add_child(_light)
	var fill := OmniLight3D.new()
	fill.light_color = Color(0.75, 0.75, 1.0)
	fill.light_energy = 0.35
	fill.omni_range = 1.6
	fill.position = Vector3(0, 0.25, 0.1)
	add_child(fill)
	# Ночное зрение вампира: слабый свет вокруг, чтобы враги не терялись в темноте.
	var sight := OmniLight3D.new()
	sight.light_color = Color(0.8, 0.78, 1.0)
	sight.light_energy = 1.3
	sight.light_specular = 0.2
	sight.omni_range = 20.0
	sight.omni_attenuation = 0.7
	sight.position = Vector3(0, 0.6, 0)
	add_child(sight)


## Взмах: руки бьют по очереди, оружие ходит из стороны в сторону.
func swing(weapon: WeaponData) -> void:
	_swing = 0.0
	_swing_side = -_swing_side
	_slash_marks(weapon)


## Берёт оружие в руку. Для когтей рука пустая.
func hold(weapon: WeaponData) -> void:
	_weapon = weapon
	if weapon.is_claws():
		return
	if _blade:
		_blade.queue_free()
	_blade = _attach(weapon.model, _grip)
	_blade.position = Vector3(0.0, -0.028, -0.095)
	_light.light_color = weapon.light_color


func cast() -> void:
	_cast = 1.0


func look(offset: Vector2) -> void:
	_sway = (_sway + offset * 0.0006).clampf(-0.05, 0.05)


func animate(speed: float, delta: float) -> void:
	var armed := _weapon != null and not _weapon.is_claws()
	_walk += speed * delta * 1.5
	_swing = minf(_swing + delta * 3.4, 1.0)
	_cast = move_toward(_cast, 0.0, delta * 2.8)
	_reach = move_toward(_reach, 1.0 if reaching else 0.0, delta * 7.0)
	_draw = move_toward(_draw, 1.0 if armed else 0.0, delta * 5.0)
	_sway = _sway.lerp(Vector2.ZERO, minf(delta * 8.0, 1.0))
	var share := clampf(speed / 8.0, 0.0, 1.0)
	position = Vector3(
		cos(_walk) * 0.012 * share - _sway.x, -absf(sin(_walk)) * 0.018 * share + _sway.y, 0
	)

	_right.visible = _draw < 0.5
	_grip.visible = _draw >= 0.5
	_light.light_energy = _draw * (2.2 + sin(_walk * 3.0 + Time.get_ticks_msec() * 0.02) * 0.3)

	var arc := sin(_swing * PI) if _swing < 1.0 else 0.0
	var sweep := smoothstep(0.1, 0.6, _swing) * 2.0 - 1.0
	var thrust := sin(_cast * PI * 0.5)
	_pose(
		_left,
		LEFT,
		1.0,
		arc if _swing_side < 0.0 and not armed else 0.0,
		sweep,
		maxf(thrust, _reach)
	)
	_pose(_right, RIGHT, -1.0, arc if _swing_side > 0.0 else 0.0, sweep, _reach)
	# Меч проходит через весь экран.
	_grip.position = (
		RIGHT
		+ Vector3(-0.14 + _swing_side * sweep * 0.2, 0.08, -0.16) * arc
		+ Vector3.DOWN * (1.0 - _draw) * 0.6
	)
	_grip.rotation = Vector3(-0.1 * arc, 0.15 - _swing_side * sweep * 0.15 * arc, 0)
	# Клинок крутится в кисти, чтобы предплечье не закрывало обзор.
	if _blade:
		_blade.rotation = Vector3(-0.5 - 0.5 * arc, 0, 0.12 - _swing_side * sweep * 1.4 * arc)


func _pose(
	hand: Node3D, rest: Vector3, inward: float, arc: float, sweep: float, forward: float
) -> void:
	hand.position = (
		rest
		+ Vector3(inward * (0.1 + sweep * 0.22), 0.22 - sweep * 0.2, -0.2) * arc
		+ Vector3(inward * 0.1, 0.12, -0.18) * forward
	)
	hand.rotation = (
		Vector3(0.15, -inward * 0.18, 0)
		+ Vector3(0.7 - sweep * 0.9, -inward * sweep * 0.5, inward * 0.6) * arc
		+ Vector3(0.45, 0, 0) * forward
	)


## Следы когтей в воздухе.
func _slash_marks(weapon: WeaponData) -> void:
	var sword := not weapon.is_claws()
	var node := MeshInstance3D.new()
	var mesh := ImmediateMesh.new()
	var mat := Fx.glow_material(weapon.trail_color, 3.0)
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	var count := 1 if sword else 4
	for line in count:
		mesh.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP, mat)
		for i in 15:
			var t := i / 14.0
			var angle := lerpf(-0.9, 0.9, t)
			var width := sin(t * PI) * (0.14 if sword else 0.022)
			var x := sin(angle) * (1.0 if sword else 0.55) * _swing_side
			var y := -angle * (0.12 if sword else 0.32) + (line - count * 0.5) * 0.085
			mesh.surface_add_vertex(Vector3(x, y + width, -cos(angle) * 1.15))
			mesh.surface_add_vertex(Vector3(x, y - width * 0.3, -cos(angle) * 1.15))
		mesh.surface_end()
	node.mesh = mesh
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(node)
	var tween := node.create_tween()
	tween.tween_interval(0.05)
	tween.tween_property(mat, "albedo_color:a", 0.0, 0.16)
	tween.tween_callback(node.queue_free)


func _load(model_name: String, parent: Node3D) -> Node3D:
	return _attach(load("res://assets/models/%s.glb" % model_name), parent)


func _attach(scene: PackedScene, parent: Node3D) -> Node3D:
	var node: Node3D = scene.instantiate()
	parent.add_child(node)
	for mesh: MeshInstance3D in node.find_children("*", "MeshInstance3D", true, false):
		mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		# Скелет сдвигает границы видимости, рукам отсечение ни к чему.
		mesh.extra_cull_margin = 2.0
	return node
