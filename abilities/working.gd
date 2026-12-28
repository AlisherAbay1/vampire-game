class_name Working
extends Node3D
## Творение: сила, которая живёт в мире своей жизнью и со своей повадкой. Им становится слияние
## двух заклинаний (abilities/fusion/works) и сила, отнятая у босса (abilities/trophies).
## Наследник описывает одно такое поведение, числа берёт из spec.

## Чаще этого одно творение не бьёт одного и того же врага.
const REST := 0.3

## Природа, у которой есть твёрдое тело, а не просто сияние.
const SOLID: Dictionary[Matter.Kind, Projectile.Shape] = {
	Matter.Kind.EARTH: Projectile.Shape.ROCK,
	Matter.Kind.STEEL: Projectile.Shape.SHURIKEN,
	Matter.Kind.DEATH: Projectile.Shape.SKULL,
	Matter.Kind.ICE: Projectile.Shape.ICICLE,
	Matter.Kind.CORN: Projectile.Shape.COB,
}

var context: CastContext
var spec: WorkDelivery
var age := 0.0

## За кем ходит творение. Без него оно живёт само по себе.
var bearer: Node3D

## Враг -> когда его снова можно ударить.
var _rests: Dictionary[int, float] = {}
## Где погибли враги с прошлой проверки. Копится, только если творению это важно (mourn).
var _graves: PackedVector3Array = []


func _ready() -> void:
	_begin()


## Место впереди вампира: то, что висит над самой головой, от первого лица не видно.
func ahead(distance: float) -> Vector3:
	return (
		context.position() + (Vector3.ZERO if context.is_remote() else context.forward() * distance)
	)


## Спутник вампира плывёт вместе с его взглядом, а не раз в шаг физики.
func _process(_delta: float) -> void:
	var actor := bearer as Actor if is_instance_valid(bearer) else null
	if actor:
		global_position = actor.global_position + actor.visual_lag()


func _physics_process(delta: float) -> void:
	age += delta
	if is_instance_valid(bearer):
		global_position = bearer.global_position
	if age >= spec.duration:
		_finish()
		queue_free()
		return
	_work(delta)


## Рождение: внешность и место.
func _begin() -> void:
	pass


func _work(_delta: float) -> void:
	pass


## Последний миг: обычно взрыв.
func _finish() -> void:
	pass


# --- Природа: первая сила даёт тело, вторая отсветы ---


func world() -> Node:
	return context.world()


func color() -> Color:
	return context.color()


func accent() -> Color:
	return context.accent()


func matter() -> Matter.Kind:
	return Matter.of(context.paint)


func second_matter() -> Matter.Kind:
	return context.paint.second_matter()


## Части чередуются: чётные из первой силы, нечётные из второй.
func matter_of(index: int) -> Matter.Kind:
	return matter() if index % 2 == 0 else second_matter()


func color_of(index: int) -> Color:
	return color() if index % 2 == 0 else accent()


## Взрыв, в котором видны обе природы.
func burst(at: Vector3, radius: float) -> void:
	Blast.play(world(), at, matter(), color(), accent(), radius)
	Blast.play(world(), at, second_matter(), accent(), color(), radius * 0.7)


## Малая вспышка одной из двух природ.
func spark(at: Vector3, radius: float, index: int) -> void:
	Blast.play(world(), at, matter_of(index), color_of(index), color_of(index + 1), radius)


## Шар, по которому видно, из чего он.
func orb(size: float, index := 0) -> Node3D:
	return ProjectileLook.orb(matter_of(index), color_of(index), color_of(index + 1), size)


## Предмет одной из двух природ: клинок, глыба, череп, сосулька или сгусток силы.
func token(size: float, index := 0) -> Node3D:
	var kind := matter_of(index)
	if kind not in SOLID:
		return orb(size, index)
	var sample := Projectile.new()
	sample.shape = SOLID[kind]
	sample.size = size
	sample.matter = kind
	sample.color = color_of(index)
	sample.accent = color_of(index + 1)
	var body := ProjectileLook.body(sample)
	sample.free()
	return body


## Светящийся стержень: луч, нить или трещина. Концы ставит span.
func rod(index := 0, energy := 1.3) -> MeshInstance3D:
	var shell := FxMaterials.two_color(
		FxMaterials.BEAM, color_of(index), color_of(index + 1), energy
	)
	var made := Fx.part(self, FxMaterials.tube(), shell)
	made.top_level = true
	return made


func span(made: MeshInstance3D, from: Vector3, to: Vector3, width: float) -> void:
	var way := to - from
	var length := way.length()
	made.visible = length > 0.01
	if not made.visible:
		return
	var turn := Basis(Quaternion(Vector3.UP, way / length))
	var stretch := Basis.from_scale(Vector3(width, length, width))
	made.global_transform = Transform3D(turn * stretch, (from + to) * 0.5)
	(made.material_override as ShaderMaterial).set_shader_parameter(&"length_scale", length)


func lamp(at: Node3D, reach := 9.0) -> void:
	var light := OmniLight3D.new()
	light.light_color = color()
	light.light_energy = 1.6
	light.omni_range = reach
	at.add_child(light)


# --- Гибель врагов ---


## С этой минуты творение замечает, где погибают враги.
func mourn() -> void:
	EventBus.enemy_defeated.connect(_on_enemy_defeated)


## Места свежих смертей рядом с точкой. Каждая смерть достаётся творению один раз.
## Смерть внутри чужого удара ждёт следующего шага, иначе взрывы звали бы друг друга без конца.
func fresh_graves(at: Vector3, radius: float) -> PackedVector3Array:
	var near: PackedVector3Array = []
	for grave in _graves:
		if grave.distance_to(at) <= radius:
			near.append(grave)
	_graves.clear()
	return near


func _on_enemy_defeated(enemy: Enemy, _absorbed: bool) -> void:
	_graves.append(enemy.global_position)


# --- Удары ---


func hit(enemy: Enemy, share := 1.0, push := Vector3.ZERO) -> void:
	context.strike(enemy, share, push)


## Удар с передышкой: тот же враг не получит второй раньше чем через rest секунд.
func graze(enemy: Enemy, share := 1.0, push := Vector3.ZERO, rest := REST) -> bool:
	var id := enemy.get_instance_id()
	if _rests.get(id, -1.0) > age:
		return false
	_rests[id] = age + rest
	hit(enemy, share, push)
	return true


func hit_area(at: Vector3, radius: float, share := 1.0, push := 6.0) -> void:
	context.strike_area(at, radius, share, push)


## Все, кого касается отрезок.
func graze_line(from: Vector3, to: Vector3, width: float, share := 1.0, rest := REST) -> void:
	for enemy in Targeting.all(get_tree()):
		var closest := Geometry3D.get_closest_point_to_segment(enemy.center(), from, to)
		if enemy.gap_to(closest) <= width:
			graze(enemy, share, Vector3.ZERO, rest)


## Тянет всех вокруг к точке. Крупных почти не двигает.
func pull(at: Vector3, radius: float, force: float) -> void:
	for enemy in foes(at, radius):
		var to := at - enemy.global_position
		to.y = 0.0
		enemy.mover.push(to.limit_length(1.0) * force)


func foes(at: Vector3, radius: float) -> Array[Enemy]:
	return Targeting.in_radius(get_tree(), at, radius)


func quarry(at: Vector3, radius: float) -> Enemy:
	return Targeting.nearest(get_tree(), at, radius)


func ground(at: Vector3) -> Vector3:
	return Surface.below(get_world_3d(), at + Vector3.UP * 0.5)


## Упирается ли этот шаг в стену.
func is_walled(from: Vector3, to: Vector3) -> bool:
	return not Targeting.is_clear(get_world_3d(), from, to)
