class_name WhirlTechnique
extends Technique
## Круговерть: двулезвие вырастает и описывает круги вокруг вампира, всё шире и шире.

const MODEL := preload("res://assets/models/twinblade.glb")
const LENGTH := 1.0
const TURNS := 3.5
const HEIGHT := 0.8
const START := 0.35
const PASS := 0.15

var _hub: Node3D


func _begin() -> void:
	bearer = context.anchor()
	global_position = bearer.global_position
	_hub = rotor(MODEL, LENGTH)
	_hub.position.y = HEIGHT
	_turn()
	lamp(self, spec.size * 1.5)
	Fx.shockwave(world(), global_position, color(), spec.size, accent())


func _process(delta: float) -> void:
	super(delta)
	_turn()


func _work(_delta: float) -> void:
	var tip := _hub.global_basis.z
	for i in 2:
		var way := tip if i == 0 else -tip
		graze_line(_hub.global_position + way * 0.1, _hub.global_position + way, 0.8, 1.0, PASS)


func _finish() -> void:
	for i in 2:
		Slash.arc(
			world(),
			_hub.global_position,
			Basis(Vector3.UP, _hub.rotation.y + PI * i),
			color_of(i),
			spec.size * 1.15,
			3.0
		)
	EventBus.impact.emit(global_position, 0.35)


## Плавно, раз в кадр: лопасть слишком быстра, чтобы крутить её раз в шаг физики.
func _turn() -> void:
	var share := clampf(age / spec.duration, 0.0, 1.0)
	_hub.rotation.y = -TAU * TURNS * share
	_hub.scale = Vector3.ONE * spec.size * lerpf(START, 1.0, ease(share, 0.5))
