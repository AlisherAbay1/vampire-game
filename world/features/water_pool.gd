class_name WaterPool
extends Pool
## Вода по пояс: кто бредёт по ней, теряет скорость, и вампир, и толпа.

const SPLASH := Color(0.7, 0.85, 0.9)
const SPLASH_SPEED := 1.5

@export var color := SPLASH

var _drag := StatusEffect.new()


func _ready() -> void:
	collision_mask = Layers.PLAYER | Layers.ENEMIES
	_drag.kind = StatusEffect.Kind.SLOW
	_drag.duration = TICK * 1.6
	_drag.strength = 0.25


func _touch(actor: Actor) -> void:
	if actor is Player:
		(actor as Player).status.apply(_drag, 0.0)
		if Vector2(actor.velocity.x, actor.velocity.z).length() > SPLASH_SPEED:
			Fx.splash(get_parent(), actor.global_position + Vector3.UP * 0.5, color, 10)
			Sound.play(&"splash", actor.global_position, 1.2, -14.0)
	elif not (actor as Enemy).mover.airborne:
		(actor as Enemy).status.apply(_drag, 0.0)
