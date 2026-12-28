class_name BodySounds
extends Node
## Звуки тела вампира: шаги, прыжки, крылья и стук сердца от голода или ран.

const STRIDE := 2.6
const FAINT_SHARE := 0.3
const HEARTBEAT := 0.95

@export var player: Player

var _walked := 0.0
var _until_beat := 0.0


func _ready() -> void:
	player.motor.jumped.connect(Sound.play.bind(&"jump"))
	player.motor.landed.connect(_on_landed)
	player.motor.state_changed.connect(_on_state_changed)
	player.thirst.mood_changed.connect(_on_mood_changed)


func _physics_process(delta: float) -> void:
	if player.is_dead():
		return
	_step(delta)
	_until_beat -= delta
	if _until_beat <= 0.0 and _is_faint():
		_until_beat = HEARTBEAT
		Sound.play(&"heartbeat")


func _is_faint() -> bool:
	var hungry := player.thirst.mood >= BloodThirst.Mood.HUNGRY
	return hungry or player.health.current < player.health.maximum * FAINT_SHARE


func _step(delta: float) -> void:
	if not (player.is_on_floor() or player.motor.is_in(&"WallRun")):
		return
	_walked += player.velocity.length() * delta
	if _walked >= STRIDE:
		_walked = 0.0
		Sound.play(&"step", Sound.NOWHERE, 1.0, -4.0)


func _on_landed(fall_speed: float) -> void:
	Sound.play(&"land", Sound.NOWHERE, 1.0, clampf(fall_speed - 16.0, -10.0, 0.0))


func _on_state_changed(state: StringName) -> void:
	if state == &"Bat":
		Sound.play(&"bat")
	elif state == &"Dash":
		Sound.play(&"dash")


func _on_mood_changed(mood: BloodThirst.Mood) -> void:
	if mood == BloodThirst.Mood.FRENZY:
		Sound.play(&"frenzy")
