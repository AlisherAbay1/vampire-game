class_name HarvestWork
extends Working
## Поле Кукурузного барона: из мостовой встают стебли и сами обстреливают врагов початками.
## Кто погиб среди стеблей, прорастает новым. Под конец урожай лопается весь разом.

const GOLDEN_ANGLE := 2.4
const RISE := 0.4
const PAUSE := 1.0
const COB := 0.16
## Перед самым лицом кукуруза не растёт: за ней не видно врагов.
const CLEARING := 2.0
## Гуще поле уже не растёт.
const MOST := 26
## Столько взрывов попкорна видно в конце, остальные стебли просто осыпаются.
const POPS := 8


class Stalk:
	var body: MeshInstance3D
	var rest := 0.0


var _stalks: Array[Stalk] = []
var _volley := Volley.new()


func _begin() -> void:
	global_position = ground(ahead(spec.size + CLEARING))
	mourn()
	_volley.on_land = _on_cob_landed
	add_child(_volley)
	for i in spec.amount:
		var away := sqrt((i + 0.5) / spec.amount) * spec.size
		var angle := i * GOLDEN_ANGLE
		_sprout(global_position + Vector3(cos(angle), 0, sin(angle)) * away)
	Fx.shockwave(world(), global_position, color(), spec.size, accent())
	EventBus.impact.emit(global_position, 0.5)


func _sprout(at: Vector3) -> void:
	if _stalks.size() >= MOST or is_walled(global_position + Vector3.UP, at + Vector3.UP):
		return
	var stalk := Stalk.new()
	stalk.body = Fx.part(self, CornFx.stalk_mesh())
	stalk.body.global_position = ground(at)
	stalk.body.rotation = Vector3(randf_range(-0.1, 0.1), randf() * TAU, randf_range(-0.1, 0.1))
	stalk.rest = RISE + randf() * PAUSE
	var size := randf_range(0.85, 1.25)
	stalk.body.scale = Vector3(size, 0.02, size)
	var grow := stalk.body.create_tween()
	grow.tween_property(stalk.body, "scale:y", size, RISE).set_trans(Tween.TRANS_BACK).set_ease(
		Tween.EASE_OUT
	)
	_stalks.append(stalk)


func _work(delta: float) -> void:
	for grave in fresh_graves(global_position, spec.size * 1.5):
		_sprout(grave)
		burst(grave + Vector3.UP * 0.6, 1.8)
		hit_area(grave, 2.6, 1.0)
	for i in _stalks.size():
		var stalk := _stalks[i]
		stalk.rest -= delta
		stalk.body.rotation.z = sin(age * 2.0 + i) * 0.05
		if stalk.rest <= 0.0:
			_shoot(stalk, i)


func _shoot(stalk: Stalk, index: int) -> void:
	stalk.rest = PAUSE * randf_range(0.8, 1.2)
	var top := stalk.body.global_position + Vector3.UP * 1.8 * stalk.body.scale.y
	var prey := quarry(top, spec.reach)
	if prey:
		_volley.launch(token(COB, index), top, prey, index)


func _on_cob_landed(prey: Enemy, at: Vector3, index: int) -> void:
	spark(at, 0.8, index)
	if prey:
		hit(prey)


func _finish() -> void:
	for i in mini(_stalks.size(), POPS):
		var stalk := _stalks[i * _stalks.size() / POPS if _stalks.size() > POPS else i]
		spark(stalk.body.global_position + Vector3.UP * 1.4, 2.4, i)
	Fx.shockwave(world(), global_position, color(), spec.size * 1.3, accent())
	EventBus.impact.emit(global_position, 0.9)
	hit_area(global_position, spec.size * 1.3, 0.5 * _stalks.size(), 12.0)
