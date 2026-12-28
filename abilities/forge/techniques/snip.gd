class_name SnipTechnique
extends Technique
## Стрижка: перед вампиром раскрываются огромные ножницы и дважды смыкаются.
## Чем сильнее ранена жертва между лезвиями, тем больнее.

const MODEL := preload("res://assets/models/scissors.glb")
const LENGTH := 1.2
const HEIGHT := 0.95
## Кольца ножниц остаются за спиной, перед глазами одни лезвия.
const AHEAD := -1.7
const LIFT := 0.12
const OPEN := 0.75
const SNIPS := 2
## Доля взмаха, на которой лезвия смыкаются.
const CLOSE_AT := 0.6

var _blades: Node3D
var _jaws: WeaponJoints
var _snipped := 0


func _begin() -> void:
	global_position = context.position() + Vector3.UP * HEIGHT
	_blades = take(MODEL)
	_jaws = WeaponJoints.new(_blades)
	_place()
	lamp(self)


func _process(_delta: float) -> void:
	_place()


func _work(_delta: float) -> void:
	var beat := spec.duration / SNIPS
	if _snipped < SNIPS and age >= beat * (_snipped + CLOSE_AT):
		_snipped += 1
		_snip()


## Ножницы держатся перед вампиром, пока режут.
func _place() -> void:
	var way := context.forward()
	var beat := fposmod(age / spec.duration * SNIPS, 1.0)
	var size := spec.size / LENGTH * smoothstep(0.0, 0.08, age)
	if not context.is_remote():
		global_position = (context.position() + context.caster.visual_lag() + Vector3.UP * HEIGHT)
	var tip := (way + Vector3.UP * LIFT).normalized()
	aim(_blades, global_position + way * AHEAD, tip, Vector3.UP, maxf(size, 0.01))
	_jaws.open_jaws(OPEN * smoothstep(0.0, 0.35, beat) * (1.0 - smoothstep(0.48, CLOSE_AT, beat)))


func _snip() -> void:
	var way := context.forward()
	var tip := global_position + (way + Vector3.UP * LIFT) * spec.size
	SpellFx.streak(world(), global_position + way * 2.0, tip, color_of(_snipped), 0.06, 0.25)
	Slash.cut(world(), global_position, way, 0.0, color_of(_snipped + 1), spec.size)
	EventBus.impact.emit(tip, 0.45)
	for enemy in Targeting.in_cone(get_tree(), context.position(), way, spec.size + 1.0, OPEN):
		var wound := 1.0 - enemy.health.current / enemy.health.maximum
		hit(enemy, 1.0 + wound, Vector3.ZERO)
		spark(enemy.center(), 1.1, _snipped)
