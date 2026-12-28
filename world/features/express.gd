class_name Express
extends Node3D
## То, что время от времени проносится по улице и сметает всех, кто не ушёл с дороги.
## Наследники решают, как оно выглядит и чем гудит.

const WARNING := 3.0
const TUNNEL := 16.0
const HARM := 0.45

var speed := 26.0
var damage := 26.0
## Ширина, высота и длина.
var size := Vector3(2.8, 3.4, 13.0)
var horn := &"tram"
var color := Color(1.0, 0.75, 0.3)

var _half := 0.0
var _rest := randf_range(16.0, 26.0)
var _heading := 1.0
var _is_warning := false
var _is_running := false
var _struck: Dictionary[Actor, bool] = {}
var _signals: MeshInstance3D


## line: по какой улице ехать с севера на юг. half: половина карты.
func lay(kit: CityKit, line: float, half: float) -> void:
	_half = half
	position = Vector3(line, 0, -half - TUNNEL)
	_lay_track(kit, line, half)
	var body := kit.moving(self)
	_dress(body)
	body.finish()
	_signals = Fx.part(kit.root(), FxMaterials.plane(), FxMaterials.glow(Color(color, 0.32), 1.4))
	_signals.scale = Vector3(size.x, 1, half * 2.0)
	_signals.position = Vector3(line, 0.07, 0)
	_signals.visible = false
	visible = false


## Рельсы, колея или просека.
func _lay_track(_kit: CityKit, _line: float, _half_size: float) -> void:
	pass


## Сам экипаж, нос смотрит на юг (+Z).
func _dress(_kit: CityKit) -> void:
	pass


func _physics_process(delta: float) -> void:
	if _is_running:
		_run(delta)
		return
	_rest -= delta
	if _rest > 0.0:
		_signals.visible = _is_warning and fmod(_rest, 0.5) < 0.32
	elif _is_warning:
		depart()
	else:
		_is_warning = true
		_rest = WARNING
		Sound.play(horn, _nearest_point(), 1.0, 4.0)


func depart() -> void:
	_is_warning = false
	_is_running = true
	_signals.visible = true
	_heading = -_heading
	_struck.clear()
	position.z = -_heading * (_half + TUNNEL)
	rotation.y = 0.0 if _heading > 0.0 else PI
	visible = true
	Sound.play(horn, _nearest_point(), 1.15, 4.0)


func _run(delta: float) -> void:
	position.z += _heading * speed * delta
	_sweep()
	if absf(position.z) > _half + TUNNEL and signf(position.z) == _heading:
		_is_running = false
		_signals.visible = false
		visible = false
		_rest = randf_range(24.0, 38.0)


## Каждого сбивает один раз за проезд.
func _sweep() -> void:
	for actor in WorldHarm.everyone(get_tree()):
		var to := actor.global_position - global_position
		var is_hit := (
			absf(to.x) < size.x * 0.5 + 0.35 + actor.girth()
			and absf(to.z) < size.z * 0.5 + 0.4
			and to.y < size.y
		)
		if is_hit and not _struck.has(actor):
			_struck[actor] = true
			_knock(actor, signf(to.x) if to.x != 0.0 else 1.0)


func _knock(actor: Actor, side: float) -> void:
	var push := Vector3(side * 11.0, 9.0, _heading * 12.0)
	WorldHarm.strike(actor, HARM, damage, push, global_position)
	EventBus.impact.emit(actor.global_position, 0.4)


## Гудок слышен с ближайшего к вампиру места колеи.
func _nearest_point() -> Vector3:
	var player: Node3D = get_tree().get_first_node_in_group(&"player")
	var along := player.global_position.z if player else 0.0
	return Vector3(global_position.x, 2.0, clampf(along, -_half, _half))
