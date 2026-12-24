class_name BloodOverlay
extends ColorRect
## Кровь по краям экрана: всплеск от раны, пульс при малом здоровье, жар в ярости.

const FAINT_SHARE := 0.35
const FADE := 1.1

var _splash := 0.0
var _faint := 0.0
var _rage := 0.0
var _time := 0.0

@onready var _material: ShaderMaterial = material


func bind(player: Player) -> void:
	player.damaged.connect(func(_angle: float) -> void: _splash = minf(_splash + 0.55, 1.0))
	player.health.changed.connect(
		func(current: float, maximum: float) -> void:
			_faint = clampf(1.0 - current / (maximum * FAINT_SHARE), 0.0, 1.0)
	)
	player.thirst.mood_changed.connect(
		func(mood: BloodThirst.Mood) -> void:
			_rage = 1.0 if mood == BloodThirst.Mood.FRENZY else 0.0
	)


func _process(delta: float) -> void:
	_time += delta
	_splash = move_toward(_splash, 0.0, delta * FADE)
	var pulse := _faint * (0.55 + 0.25 * sin(_time * 6.6))
	_material.set_shader_parameter(&"amount", maxf(_splash, pulse))
	_material.set_shader_parameter(&"rage", _rage * (0.5 + 0.15 * sin(_time * 9.0)))
