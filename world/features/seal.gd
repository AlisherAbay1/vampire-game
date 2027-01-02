class_name Seal
extends Node3D
## Печать владыки: маленькое солнце над рунами и столб света до неба. Сломанная истекает кровью.

enum Mood { WAITING, ASLEEP, BUSY, TAKEN }

const GOLD := Color(1.0, 0.72, 0.25)
const BLOOD := Color(1.0, 0.08, 0.14)
const COLORS: Dictionary[Mood, Color] = {
	Mood.WAITING: GOLD,
	Mood.ASLEEP: Color(0.5, 0.42, 0.34),
	Mood.BUSY: Color(1.0, 0.88, 0.55),
	Mood.TAKEN: BLOOD,
}
## Насколько ярок столб.
const POWER: Dictionary[Mood, float] = {
	Mood.WAITING: 1.0, Mood.ASLEEP: 0.35, Mood.BUSY: 0.6, Mood.TAKEN: 0.45
}
const RUNES := 4.5
const SUN_HEIGHT := 4.2
const SUN_SIZE := 1.7
const BEAM_RADIUS := 1.6
const BEAM_HEIGHT := 90.0
const SPRING_RADIUS := 2.6

var mood := Mood.WAITING:
	set(new_mood):
		if new_mood != mood:
			mood = new_mood
			_repaint()

var _sun: MeshInstance3D
var _beam: MeshInstance3D
var _circle: MeshInstance3D
var _light: OmniLight3D
var _time := 0.0


static func create(at: Vector3) -> Seal:
	var seal := Seal.new()
	seal.position = at
	return seal


func _ready() -> void:
	var runes := FxMaterials.two_color(FxMaterials.RUNES, GOLD, Color.WHITE, 1.2)
	_circle = Fx.part(self, FxMaterials.plane(), runes)
	_circle.scale = Vector3.ONE * RUNES
	_circle.position.y = 0.12
	var fire := FxMaterials.two_color(FxMaterials.FIREBALL, GOLD, GOLD.lightened(0.5), 1.8)
	_sun = Fx.part(self, FxMaterials.ball(), fire)
	_sun.scale = Vector3.ONE * SUN_SIZE
	_beam = SealLook.beam(GOLD, BEAM_RADIUS, BEAM_HEIGHT)
	add_child(_beam)
	_light = OmniLight3D.new()
	_light.omni_range = 14.0
	_light.position.y = 3.0
	_light.distance_fade_enabled = true
	_light.distance_fade_begin = 60.0
	add_child(_light)
	_repaint()


func _process(delta: float) -> void:
	_time += delta
	_sun.position.y = SUN_HEIGHT + sin(_time * 1.3) * 0.3


## Печать сломана: солнце лопается, а на его месте остаётся кровь, которая лечит.
func shatter() -> void:
	mood = Mood.TAKEN
	_sun.visible = false
	var heart := global_position + Vector3.UP * SUN_HEIGHT
	Blast.play(get_parent(), heart, Matter.Kind.BLOOD, BLOOD, GOLD, 5.0)
	Fx.shockwave(get_parent(), global_position, BLOOD, 16.0, GOLD)
	Fx.pillar(get_parent(), global_position, BLOOD, GOLD, 3.0, 40.0)
	EventBus.impact.emit(global_position, 1.0)
	var spring := BloodSpring.create(Vector3.UP * 0.1, SPRING_RADIUS)
	add_child(spring)


func _repaint() -> void:
	# До выхода на сцену красить ещё нечего.
	if _beam == null:
		return
	var color := COLORS[mood]
	SealLook.paint(_beam, color, POWER[mood])
	for part: MeshInstance3D in [_circle, _sun]:
		(part.material_override as ShaderMaterial).set_shader_parameter(&"tint", color)
	_light.light_color = color
	_light.light_energy = 0.8 if mood == Mood.ASLEEP else 2.2
