class_name BloodSpring
extends Area3D
## Источник крови: лечит стоящего в нём вампира, пока не иссякнет, потом долго наполняется.

const DEPTH := 1.6
## Сколько полных запасов здоровья в полном источнике.
const VOLUME := 0.4
## Какую долю здоровья он отдаёт за секунду.
const FLOW := 0.16
const REFILL_TIME := 75.0
const COLOR := Color(1.0, 0.07, 0.12)

## 1 полон, 0 пуст.
var fullness := 1.0

var _is_dry := false
var _surface: MeshInstance3D
var _light: OmniLight3D


## at: гладь полного источника. sink: на сколько она опускается, когда он пуст.
static func create(at: Vector3, radius: float) -> BloodSpring:
	var spring := BloodSpring.new()
	var shape := CylinderShape3D.new()
	shape.radius = radius
	shape.height = DEPTH
	var collision := CollisionShape3D.new()
	collision.shape = shape
	spring.add_child(collision)
	spring.position = at
	spring.collision_layer = 0
	spring.collision_mask = Layers.PLAYER
	spring._surface = ZoneLook.puddle(radius, COLOR.darkened(0.35), COLOR.lightened(0.25))
	spring.add_child(spring._surface)
	spring._light = OmniLight3D.new()
	spring._light.light_color = COLOR
	spring._light.omni_range = radius * 3.0 + 6.0
	spring._light.position.y = 1.6
	spring._light.distance_fade_enabled = true
	spring._light.distance_fade_begin = 70.0
	spring.add_child(spring._light)
	return spring


func _physics_process(delta: float) -> void:
	if _is_dry:
		_refill(delta)
	else:
		for player: Player in get_overlapping_bodies():
			_pour(player, delta)
	_surface.visible = not _is_dry
	_light.light_energy = move_toward(_light.light_energy, 0.3 if _is_dry else 3.0, delta * 3.0)


func _pour(player: Player, delta: float) -> void:
	if player.health.share() >= 1.0 or player.is_dead():
		return
	if fullness >= 1.0:
		Sound.play(&"blood_magic", global_position)
		EventBus.notice.emit("Источник крови: стой и пей", COLOR.lightened(0.4))
	var sip := minf(FLOW / VOLUME * delta, fullness)
	fullness -= sip
	player.health.heal(sip * VOLUME * player.health.maximum)
	if fullness <= 0.0:
		_is_dry = true
		EventBus.notice.emit("Источник иссяк", COLOR.lightened(0.4))


func _refill(delta: float) -> void:
	fullness = minf(fullness + delta / REFILL_TIME, 1.0)
	_is_dry = fullness < 1.0
