class_name BeerFeast
extends Node3D
## Пир: кружки падают с неба к лицу пьющего, он пьёт и лечится. Живёт на нём, пока идёт замах.

const NAME := "BeerFeast"
## Доля замаха, за которую кружка прилетает.
const ARRIVAL := 0.25
## Насколько кружка запрокинута к концу глотка.
const TILT := 0.95
const SPILLED := Color(1.0, 0.75, 0.3)

var attack: DrinkAttack
var drinker: Enemy

var _time := 0.0
var _healed := 0.0
var _lowest := 0.0
var _lost := 0.0
var _spilled := false
var _mugs: Array[Node3D] = []


func _ready() -> void:
	name = NAME
	_lowest = drinker.health.current
	drinker.health.changed.connect(_on_health)
	var tall := drinker.data.height
	Fx.runes(drinker.get_parent(), drinker.global_position, BeerFx.AMBER, BeerFx.FOAM, tall, 1.6)
	Sound.play(&"beer", drinker.global_position)
	var cheer := FxMaterials.puff_mesh(0.35, BeerFx.AMBER, 1.4)
	var sparkle := Puffs.trail(cheer, 30, 1.0, drinker.data.radius * 1.6)
	sparkle.position.y = tall * 0.4
	sparkle.gravity = Vector3.UP * tall
	add_child(sparkle)
	for i in attack.mugs:
		var mug := BeerFx.mug()
		mug.scale = Vector3.ONE * tall * 0.3
		add_child(mug)
		_mugs.append(mug)


func _physics_process(delta: float) -> void:
	if _spilled:
		return
	if not drinker.states.is_in(&"Windup"):
		queue_free()
		return
	_time += delta
	var share := clampf(_time / attack.windup, 0.0, 1.0)
	_carry(share)
	if share <= ARRIVAL:
		return
	var wanted := (share - ARRIVAL) / (1.0 - ARRIVAL) * attack.share * drinker.health.maximum
	drinker.health.heal(wanted - _healed)
	_healed = wanted


func is_spilled() -> bool:
	return _spilled


func finish() -> void:
	queue_free()


## Кружка спускается ко рту и запрокидывается. Вторая и третья ждут по бокам.
func _carry(share: float) -> void:
	var tall := drinker.data.height
	var turn := drinker.model.rotation.y
	var arrival := smoothstep(0.0, ARRIVAL, share)
	for i in _mugs.size():
		var turn_share := clampf(share * _mugs.size() - i, 0.0, 1.0)
		var side := (i - (_mugs.size() - 1) * 0.5) * tall * 0.42
		var at := Vector3(side * (1.0 - turn_share), tall * 0.78, -drinker.data.radius * 1.15)
		at.y += (1.0 - arrival) * tall * 1.4
		_mugs[i].position = at.rotated(Vector3.UP, turn)
		_mugs[i].rotation = Vector3(turn_share * TILT * arrival, turn, 0)


func _on_health(current: float, _maximum: float) -> void:
	_lost += maxf(_lowest - current, 0.0)
	_lowest = current
	if not _spilled and _lost >= attack.spill_share * drinker.health.maximum:
		_spill()


func _spill() -> void:
	_spilled = true
	EventBus.notice.emit("Пиво пролито!", SPILLED)
	for mug in _mugs:
		BeerFx.splash(drinker.get_parent(), mug.global_position, drinker.data.height * 0.5)
	queue_free()
