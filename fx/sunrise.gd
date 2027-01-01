class_name Sunrise
extends Node3D
## Маленькое солнце, которое всходит над улицей. Пока оно не вспыхнуло, на земле видно,
## какие преграды дают тень, а к тому, кто стоит на свету, тянется луч.

const GROUP := &"sunrises"
const SIZE := 7.0
## Насколько высоко стоит солнце. Чем ниже, тем длиннее тени.
const ELEVATION := 28.0
## Солнце висит так далеко от жертвы и светит сквозь столько же пустоты.
const DISTANCE := 42.0
## С такой глубины солнце поднимается и за такую долю срока успевает взойти.
const DEPTH := 20.0
const RISE_SHARE := 0.55
## Столько солнце висит после вспышки и столько ждёт её, если удар задержали.
const FADE_TIME := 0.5
const PATIENCE := 3.0
## По стольку градусов солнце ищет просвет между домами.
const TURN_STEP := 25.0
const TURNS := 7
const SHADE := Color(0.1, 0.05, 0.3, 0.62)
const SHADE_LIFT := 0.07
const SHADE_REACH := 30.0
## Тень годится, пока закрывает вампира до груди: на столько она короче настоящей.
const CHEST := 1.2
const RAY_WIDTH := 0.05

var color := Color(1.0, 0.75, 0.3)
## Через столько секунд солнце вспыхнет.
var warning := 3.0
## На кого светит.
var victim: Actor
## В какой стороне неба стоит солнце. Оно так далеко, что светит всем с одной стороны,
## куда бы жертва ни бежала.
var way := Vector3.UP
## Солнце видит жертву прямо сейчас: вспыхни оно, и она сгорит.
var is_on_victim := false

var _time := 0.0
var _fade_left := INF
var _shades: Array[MeshInstance3D] = []
var _ray: MeshInstance3D
var _ray_paint: StandardMaterial3D


func _ready() -> void:
	add_to_group(GROUP)
	var fire := FxMaterials.two_color(FxMaterials.FIREBALL, color, Color.WHITE, 2.4)
	var ball := Fx.part(self, FxMaterials.ball(), fire)
	ball.scale = Vector3.ONE * SIZE
	var light := OmniLight3D.new()
	light.light_color = color
	light.omni_range = 60.0
	light.light_energy = 5.0
	add_child(light)
	_ray_paint = FxMaterials.glow(Color(color, 0.5), 2.0)
	_ray = Fx.part(self, FxMaterials.box(), _ray_paint)
	_ray.top_level = true
	_cast_shades()


func _physics_process(delta: float) -> void:
	_time += delta
	_fade_left -= delta
	if _fade_left <= 0.0 or _time > warning + PATIENCE or not is_instance_valid(victim):
		_vanish()
		return
	var risen := ease(clampf(_time / (warning * RISE_SHARE), 0.0, 1.0), 0.4)
	global_position = victim.global_position + way * DISTANCE + Vector3.DOWN * DEPTH * (1.0 - risen)
	_point_at_victim()


## Солнце вспыхнуло и гаснет.
func fade() -> void:
	remove_from_group(GROUP)
	_fade_left = FADE_TIME


## Солнце, которое ещё не вспыхнуло, или null.
static func current(tree: SceneTree) -> Sunrise:
	return tree.get_first_node_in_group(GROUP)


## Сторона неба, откуда место видно. Начинает с turn и отходит от неё всё дальше: за домом
## солнце не увидел бы никто, и прятаться было бы не от чего.
static func open_way(world: World3D, place: Vector3, turn: float) -> Vector3:
	var low := Vector3.BACK.rotated(Vector3.RIGHT, -deg_to_rad(ELEVATION))
	var eyes := place + Vector3.UP * CHEST
	for i in TURNS * 2:
		var side := ceilf(i * 0.5) * (1.0 if i % 2 == 0 else -1.0)
		var way := low.rotated(Vector3.UP, turn + deg_to_rad(side * TURN_STEP))
		if Targeting.is_clear(world, eyes, eyes + way * DISTANCE):
			return way
	return low.rotated(Vector3.UP, turn)


## Видит ли взошедшее солнце эту жертву.
static func sees(world: World3D, sunward: Vector3, target: Actor) -> bool:
	return Targeting.is_clear(world, target.center(), target.center() + sunward * DISTANCE)


func _point_at_victim() -> void:
	is_on_victim = sees(get_world_3d(), way, victim)
	_ray.visible = is_on_victim and is_inf(_fade_left)
	if not _ray.visible:
		return
	# Луч упирается в землю перед вампиром, а не в глаза.
	var goal := victim.global_position + Vector3.UP * 0.1
	var to := goal - global_position
	_ray.global_transform = Transform3D(
		Basis.looking_at(to) * Basis.from_scale(Vector3(RAY_WIDTH, RAY_WIDTH, to.length())),
		global_position + to * 0.5
	)
	_ray_paint.albedo_color.a = lerpf(0.2, 0.9, clampf(_time / warning, 0.0, 1.0))


## Тёмная дорожка за каждой временной стеной: здесь солнце не достанет.
func _cast_shades() -> void:
	for node in get_parent().get_children():
		var wall := node as Structure
		if wall and wall.global_position.distance_to(global_position) < SHADE_REACH:
			_cast_shade(wall)


func _cast_shade(wall: Structure) -> void:
	# Стена ещё растёт, поэтому земля под ней ищется заново.
	var foot := Vector3(wall.global_position.x, 0.0, wall.global_position.z)
	var dir := Vector3(-way.x, 0.0, -way.z)
	var length := (wall.size.y - CHEST) * dir.length() / way.y
	dir = dir.normalized()
	var across := absf(wall.global_basis.x.normalized().dot(dir.cross(Vector3.UP)))
	var width := wall.size.x * across + wall.size.z * (1.0 - across)
	var shade := Fx.part(get_parent(), FxMaterials.plane(), _shade_paint())
	shade.global_transform = Transform3D(
		Basis.looking_at(dir) * Basis.from_scale(Vector3(width, 2.0, length) * 0.5),
		foot + dir * (length * 0.5 + wall.size.z * 0.5) + Vector3.UP * SHADE_LIFT
	)
	_shades.append(shade)


static func _shade_paint() -> StandardMaterial3D:
	var paint := StandardMaterial3D.new()
	paint.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	paint.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	paint.albedo_color = SHADE
	return paint


func _vanish() -> void:
	for shade in _shades:
		shade.queue_free()
	_shades.clear()
	queue_free()
