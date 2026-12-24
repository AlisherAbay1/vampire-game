class_name ArmSwing
extends RefCounted
## Считает, где рука и клинок в каждый миг удара. Всё в координатах камеры.

const WINDUP := 0.2
const STRIKE := 0.5
const RECOVER := 0.72

## Клинок сначала отстаёт от руки, потом обгоняет её.
const LAG := 1.0
const LEAD := 0.35
## Насколько клинок поднят над плоскостью удара: так его видно из глаз.
const RAISED := 0.42
## С оружием бьёт кисть: рука проходит лишь часть дуги и не пропадает из вида.
const WRIST_SHARE := 0.55

var data: SwingData
var pivot := Vector3.ZERO
## Поперёк плоскости удара.
var normal := Vector3.UP

var _side := 1.0
var _across := Vector3.RIGHT
var _armed := false


## side: 1 для правой руки, -1 для левой. armed: в руке оружие, а не когти.
func _init(swing: SwingData, side: float, armed := false) -> void:
	data = swing
	_armed = armed
	_side = side
	var roll := deg_to_rad(swing.roll_degrees)
	_across = Vector3(cos(roll), sin(roll), 0)
	normal = Vector3(-sin(roll), cos(roll), 0)
	pivot = Vector3(side * 0.1, -0.1, 0.0)


## Тот же удар левой рукой.
func mirrored() -> ArmSwing:
	return ArmSwing.new(data.mirrored(), -_side, _armed)


## Тот же удар лишней парой рук: дуга ниже или выше главной.
func shifted(roll: float) -> ArmSwing:
	var other: SwingData = data.duplicate()
	other.roll_degrees += roll * _side
	return ArmSwing.new(other, _side, _armed)


func strike_start() -> float:
	return data.duration * WINDUP


func strike_time() -> float:
	return data.duration * (STRIKE - WINDUP)


## Направление в долях дуги: 0 её начало, 1 конец.
func direction(share: float) -> Vector3:
	var angle := deg_to_rad(lerpf(data.from_degrees, data.to_degrees, share))
	return _at_angle(angle * WRIST_SHARE if _armed else angle)


## Насколько удар владеет рукой: 0 в начале и конце, 1 посередине.
func weight(progress: float) -> float:
	return smoothstep(0.0, WINDUP * 0.9, progress) * (1.0 - smoothstep(RECOVER, 1.0, progress))


func hand(progress: float, reach: float) -> Transform3D:
	var position: Vector3
	var up := Vector3.UP
	if data.kind == SwingData.Kind.THRUST:
		var push := _strike_share(progress)
		position = Vector3(
			_side * lerpf(0.3, 0.06, push),
			lerpf(-0.24, -0.15, push),
			lerpf(-0.2, -0.26 - reach, push)
		)
	else:
		position = pivot + direction(_strike_share(progress)) * reach
		# Ладонь смотрит туда, куда бьёт.
		up = -_motion(_strike_share(progress))
	return Transform3D(Basis.looking_at(position - shoulder(_side), up), position)


static func shoulder(on_side: float) -> Vector3:
	return Vector3(on_side * 0.34, -0.55, 0.3)


## Поворот клинка: Y вдоль лезвия, X по ходу удара.
func blade(progress: float) -> Basis:
	if data.kind == SwingData.Kind.THRUST:
		var tip := Vector3(-0.05 * _side, 0.12, -1.0).normalized()
		return _blade_basis(tip, Vector3.RIGHT)
	var share := _strike_share(progress)
	return _blade_basis(blade_direction(share), _motion(share))


## Куда смотрит остриё в этой доле дуги.
func blade_direction(share: float) -> Vector3:
	var angle := deg_to_rad(lerpf(data.from_degrees, data.to_degrees, share))
	var turn := signf(data.to_degrees - data.from_degrees)
	var tip_angle := angle + turn * lerpf(-LAG, LEAD, smoothstep(0.0, 1.0, share))
	return (_at_angle(tip_angle) + normal * RAISED).normalized()


func _blade_basis(tip: Vector3, motion: Vector3) -> Basis:
	var flat := motion.cross(tip).normalized()
	return Basis(tip.cross(flat), tip, flat)


func _strike_share(progress: float) -> float:
	var share := clampf((progress - WINDUP) / (STRIKE - WINDUP), 0.0, 1.0)
	return ease_strike(share)


## Удар срывается с места и тормозит в конце.
static func ease_strike(share: float) -> float:
	return 1.0 - pow(1.0 - share, 2.4)


func _at_angle(angle: float) -> Vector3:
	return _across * sin(angle) + Vector3.FORWARD * cos(angle)


func _motion(share: float) -> Vector3:
	var angle := deg_to_rad(lerpf(data.from_degrees, data.to_degrees, share))
	var turn := signf(data.to_degrees - data.from_degrees)
	return (_across * cos(angle) - Vector3.FORWARD * sin(angle)) * turn
