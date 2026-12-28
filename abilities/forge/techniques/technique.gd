class_name Technique
extends Working
## Завершающий приём выкованного оружия. Оружие вырывается из руки, вырастает и бьёт само:
## в мире видно именно его, а не посторонний снаряд. В руке оно скоро соберётся заново.

const ARC_SWEEP := 1.9

## Цвета половин в том же порядке, что и на оружии в руке.
var _tints: Array[Color] = []


## Само оружие в мире, в тех же цветах, что и в руке.
func take(model: PackedScene, parent: Node = self) -> Node3D:
	_tints = [color(), accent()]
	if not context.is_remote():
		context.caster.head.arms.toss()
		var halves := context.caster.melee.weapon.halves
		if not halves.is_empty():
			_tints = [halves[0].color, halves[1].color]
	return WeaponLook.loose(parent, model, _tints[0], _tints[1])


## Кто из пойманных ещё жив: они гибнут и исчезают прямо посреди приёма.
static func alive(victims: Array[Enemy]) -> Array[Enemy]:
	return victims.filter(
		func(enemy: Variant) -> bool: return is_instance_valid(enemy) and enemy.is_alive()
	)


## Ставит оружие в точку: tip это куда смотрит остриё, face это куда смотрит плоская сторона.
func aim(body: Node3D, at: Vector3, tip: Vector3, face: Vector3, size: float) -> void:
	var side := tip.cross(face).normalized()
	var turn := Basis(side, tip.normalized(), side.cross(tip).normalized())
	body.global_transform = Transform3D(turn * Basis.from_scale(Vector3.ONE * size), at)


## Оружие опирается на точку и падает вперёд: 0 стоит, PI/2 лежит. Лезвие идёт первым.
func topple(body: Node3D, at: Vector3, way: Vector3, angle: float, size: float) -> void:
	aim(body, at, Vector3.UP * cos(angle) + way * sin(angle), way.cross(Vector3.UP), size)


## Оружие, которое крутится вокруг оси Y, как лопасть. За концами тянутся полумесяцы
## обеих природ. Конец клинка лежит на расстоянии 1, размер задаёт масштаб.
func rotor(model: PackedScene, length: float) -> Node3D:
	var hub := Node3D.new()
	add_child(hub)
	var blade := take(model, hub)
	blade.basis = Basis(Vector3.RIGHT, PI * 0.5) * Basis.from_scale(Vector3.ONE / length)
	for i in 2:
		var mat := FxMaterials.two_color(FxMaterials.ARC, _tints[i], _tints[1 - i], 1.9)
		mat.set_shader_parameter(&"head", 1.05)
		var arc := Fx.part(hub, FxShapes.arc(ARC_SWEEP, 0.62), mat)
		# Полумесяц кончается там, где сейчас остриё.
		arc.rotation.y = ARC_SWEEP * 0.5 + PI * (i + 1)
	return hub
