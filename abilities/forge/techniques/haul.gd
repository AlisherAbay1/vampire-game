class_name HaulTechnique
extends Technique
## Рывок цепи: груз кистеня летит в прицел, цепляет всех вокруг серпами,
## тащит к вампиру и с размаху бьёт о землю.

const BALL := preload("res://assets/models/flail_ball.glb")
const OUT_TIME := 0.18
const HAUL_FORCE := 26.0
const STOP := 3.0
const THICKNESS := 1.25

var _from := Vector3.ZERO
var _goal := Vector3.ZERO
var _ball: Node3D
var _chain: ChainLine
var _hooked: Array[Enemy] = []
var _has_landed := false


func _begin() -> void:
	_from = context.hand()
	_goal = _from + (context.aim_point(spec.reach) - _from).limit_length(spec.reach)
	global_position = _from
	_ball = take(BALL)
	_chain = ChainLine.create(self, Color(0.55, 0.52, 0.56))
	lamp(self)
	_pose()


func _process(delta: float) -> void:
	super(delta)
	_ball.rotate_y(delta * 14.0)


func _work(_delta: float) -> void:
	if age < OUT_TIME:
		global_position = _from.lerp(_goal, age / OUT_TIME)
	else:
		if not _has_landed:
			_catch()
		_haul()
	_pose()


## Серпы впиваются во всех, кто оказался рядом.
func _catch() -> void:
	_has_landed = true
	global_position = _goal
	burst(_goal, spec.size * 0.7)
	EventBus.impact.emit(_goal, 0.4)
	for enemy in foes(_goal, spec.size):
		_hooked.append(enemy)
		hit(enemy)


func _haul() -> void:
	var share := (age - OUT_TIME) / (spec.duration - OUT_TIME)
	var rest := ground(ahead(STOP)) + Vector3.UP * 0.7
	# Груз возвращается по дуге и падает сверху.
	var lift := Vector3.UP * sin(PI * share) * 2.2
	global_position = _goal.lerp(rest, share * share * (3.0 - 2.0 * share)) + lift
	_hooked = alive(_hooked)
	for enemy in _hooked:
		var way := global_position - enemy.global_position
		way.y = 0.0
		enemy.mover.push(way.limit_length(1.0) * HAUL_FORCE)


func _pose() -> void:
	_ball.scale = Vector3.ONE * spec.size * 0.75
	_chain.stretch(context.hand(), global_position, THICKNESS, 0.4)


func _finish() -> void:
	var at := ground(global_position)
	NovaFx.quake(world(), at, color(), spec.size)
	burst(at + Vector3.UP * 0.5, spec.size)
	EventBus.impact.emit(at, 0.9)
	hit_area(at, spec.size * 1.1, 1.6, 5.0)
