class_name Geyser
extends Node3D
## Гейзер: ворчит, очерчивает круг и бьёт вверх. Толпу ошпаривает, вампира подбрасывает
## на высоту крыши, поэтому врагов выгодно заманить к нему.

const WARNING := 1.3
const LAUNCH := 17.0
const HEIGHT := 9.0
const HARM := 0.3
## Дальше этого от вампира гейзеры спят.
const AWAKE := 70.0

var _matter := Matter.Kind.WATER
var _color := Color.WHITE
var _accent := Color.WHITE
var _radius := 2.4
## Сколько урона получает вампир: пар безвреден, лава нет.
var _burn := 0.0
var _rest := randf_range(3.0, 9.0)
var _is_warning := false


static func create(
	at: Vector3, matter: Matter.Kind, color: Color, accent: Color, burn := 0.0, radius := 2.4
) -> Geyser:
	var geyser := Geyser.new()
	geyser.position = at
	geyser._matter = matter
	geyser._color = color
	geyser._accent = accent
	geyser._burn = burn
	geyser._radius = radius
	return geyser


func _physics_process(delta: float) -> void:
	_rest -= delta
	if _rest > 0.0:
		return
	if _is_warning:
		erupt()
	elif _is_player_near():
		warn()
	else:
		_rest = 1.0


func warn() -> void:
	_is_warning = true
	_rest = WARNING
	var ring := Hazard.new()
	ring.radius = _radius
	ring.delay = WARNING
	ring.color = _color
	ring.place(get_parent(), global_position)
	Sound.play(&"rumble", global_position, 1.0, -4.0)


func erupt() -> void:
	_is_warning = false
	_rest = randf_range(6.0, 12.0)
	var world := get_parent()
	Fx.pillar(world, global_position, _color, _accent, _radius * 0.7, HEIGHT)
	Blast.play(world, global_position + Vector3.UP * 0.6, _matter, _color, _accent, _radius)
	Puffs.spray(world, global_position, _color, 40, 17.0)
	Sound.play(&"geyser", global_position)
	EventBus.impact.emit(global_position, 0.35)
	WorldHarm.burst(get_tree(), global_position, _radius, HARM, _burn, Vector3.UP * LAUNCH)
	var player: Player = get_tree().get_first_node_in_group(&"player")
	if player and _reaches(player):
		player.velocity.y = LAUNCH
		player.motor.refresh_air()


func _reaches(player: Player) -> bool:
	var to := player.global_position - global_position
	return absf(to.y) < 3.0 and Vector2(to.x, to.z).length() < _radius


func _is_player_near() -> bool:
	var player: Node3D = get_tree().get_first_node_in_group(&"player")
	return player != null and player.global_position.distance_to(global_position) < AWAKE
