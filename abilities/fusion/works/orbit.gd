class_name OrbitWork
extends Working
## Спутники: сгустки обеих сил ходят вокруг вампира, сами срываются на подошедших
## и через миг вырастают снова. Начинают они с залпа: силу видно сразу, а не когда кто-то подойдёт.

## Чуть ниже глаз: от первого лица видно и тех, что проплывают впереди.
const HEIGHT := 1.3
const SPIN := 2.2
const PAUSE := 0.4
const SALVO_PAUSE := 0.12
const REGROW := 1.3

var _moons: Array[Node3D] = []
## Сколько секунд до возвращения каждого спутника.
var _away: PackedFloat32Array = []
var _pause := 0.25
## Сколько выстрелов залпа ещё осталось.
var _salvo := 0


func _begin() -> void:
	bearer = context.anchor()
	_salvo = spec.amount
	for i in spec.amount:
		var moon := Node3D.new()
		moon.add_child(token(0.42, i))
		add_child(moon)
		add_child(Ribbon.create(moon, color_of(i), 0.16))
		_moons.append(moon)
		_away.append(0.0)
	lamp(self)


func _work(delta: float) -> void:
	_pause -= delta
	for i in _moons.size():
		_away[i] = maxf(_away[i] - delta, 0.0)
		var angle := age * SPIN + TAU * i / _moons.size()
		var lift := HEIGHT + sin(age * 2.0 + i * 1.7) * 0.5
		_moons[i].position = Vector3(cos(angle), 0, sin(angle)) * spec.size + Vector3.UP * lift
		_moons[i].scale = Vector3.ONE * clampf(1.0 - _away[i] / REGROW, 0.01, 1.0)
		if _away[i] > 0.0:
			continue
		for enemy in foes(_moons[i].global_position, 0.7):
			if graze(enemy, 0.5, Vector3.ZERO, 0.6):
				spark(_moons[i].global_position, 0.8, i)
	if _pause <= 0.0:
		_send_nearest()


## Срывается тот спутник, который сейчас ближе к жертве. Задние ждут, пока выйдут вперёд:
## иначе они летели бы сквозь самого вампира и закрывали ему вид.
func _send_nearest() -> void:
	var prey := quarry(global_position + Vector3.UP, spec.reach)
	if prey == null:
		return
	var best := -1
	var way := prey.global_position - global_position
	for i in _moons.size():
		if _away[i] > 0.0 or _moons[i].position.dot(way) < 0.0:
			continue
		if best < 0 or _gap(i, prey) < _gap(best, prey):
			best = i
	if best < 0:
		return
	_salvo -= 1
	_pause = SALVO_PAUSE if _salvo > 0 else PAUSE
	_away[best] = REGROW
	var from := _moons[best].global_position
	spark(from, 0.7, best)
	var shot := Projectile.new()
	shot.shape = SOLID.get(matter_of(best), Projectile.Shape.ORB)
	shot.matter = matter_of(best)
	shot.color = color_of(best)
	shot.accent = color_of(best + 1)
	shot.size = 0.36
	shot.prey = prey
	shot.homing = 9.0
	shot.velocity = (from - global_position - Vector3.UP).normalized() * 6.0
	shot.velocity += (prey.center() - from).normalized() * 18.0
	shot.lifetime = 2.0
	shot.target_mask = Layers.ENEMIES
	# Снаряд может пережить сами спутники, поэтому он помнит только применение.
	var cast := context
	shot.impact = func(_point: Vector3, collider: Object) -> void:
		if collider is Enemy:
			cast.strike(collider, 1.0, shot.velocity.normalized() * 5.0)
	shot.launch(world(), from)


func _gap(index: int, prey: Enemy) -> float:
	return _moons[index].global_position.distance_to(prey.center())
