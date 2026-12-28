class_name WorkDelivery
extends AbilityDelivery
## Сила, рождённая слиянием двух заклинаний: выпускает в мир одно творение (Working).
## Какое именно, решает work, остальное это его числа.

const LEAP_AHEAD := 4.0
const SHORT_LIFE := 0.5

@export var work: GDScript
## К какому семейству относится само творение, когда его сливают дальше.
@export var kin := Family.FIELD
## Радиус, размах или размер, смотря по творению.
@export var size := 3.0
@export var reach := 18.0
@export var amount := 4
@export var duration := 5.0
## Сколько полных ударов творение обычно наносит одной цели. Урон слияния делится на них.
@export var blows := 6.0
## Уносит с собой самого вампира.
@export var leaps := false

## Вырывается из сосуда, а не из рук: вампира никуда не уносит.
var _is_short := false


func cast(context: CastContext) -> void:
	if _is_short and leaps and not context.is_remote():
		context = context.landed(self, context.position() + context.forward() * LEAP_AHEAD)
	var working: Working = work.new()
	working.context = context
	working.spec = self
	context.world().add_child(working)


func family() -> Family:
	return kin


func strikes() -> float:
	return blows


func shortened() -> AbilityDelivery:
	var copy: WorkDelivery = super()
	copy.duration = duration * SHORT_LIFE
	copy.blows = blows * SHORT_LIFE
	copy._is_short = true
	return copy


func _grow(factor: float) -> void:
	var share := 1.0 + (factor - 1.0) * 0.6
	size *= share
	reach *= share
	amount = roundi(amount * share)
	duration *= share
	blows *= share
