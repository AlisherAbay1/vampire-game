class_name Atmosphere
extends Node3D
## Небо, туман, лунный свет и погода выбранного места.

## Насколько можно огрубить картинку, если видеокарта не успевает: доля точек по стороне
## и как далеко видны тени, метров.
const PICTURES: Array[Vector2] = [
	Vector2(1.0, 60), Vector2(0.87, 50), Vector2(0.77, 40), Vector2(0.67, 30), Vector2(0.59, 22)
]
const COARSEST := 4
## Что в небе красится вместе с туманом и светом, и насколько темнее самого цвета: зенит
## остаётся почти ночным, а горизонт горит.
const SKY_COLORS: Dictionary[StringName, float] = {
	&"top_color": 0.22, &"horizon_color": 0.75, &"moon_color": 1.0
}
const FOG_DEPTH := 0.55
const AMBIENT_DEPTH := 0.9

@export var player: Node3D

var _coarseness := 0
## Небо этого забега и то, каким оно было в начале: город дня и ночи не меняет, а владыка меняет.
var _sky: ShaderMaterial
var _plain: Dictionary[StringName, Color] = {}
var _tint := Color.BLACK
var _tint_share := 0.0
var _tinting: Tween

@onready var _environment: WorldEnvironment = $Environment
@onready var _light: DirectionalLight3D = $Light
@onready var _weather: Weather = $Weather


func _ready() -> void:
	var location := Router.location
	# Своя копия: оттенок этой ночи не должен остаться в следующей.
	_environment.environment = location.environment.duplicate(true)
	_sky = _environment.environment.sky.sky_material
	_remember_plain()
	_light.light_color = location.light_color
	_light.light_energy = location.light_energy
	Profile.changed.connect(_apply_sharpness)
	_apply_sharpness()
	_weather.start(location.weather, player)
	if location.weather == Weather.Kind.RAIN:
		add_child(Storm.create(player))


## 0 значит полная красота, COARSEST самая грубая картинка.
func coarsen(steps: int) -> void:
	if steps != _coarseness:
		_coarseness = steps
		_light.directional_shadow_max_distance = PICTURES[steps].y
		_apply_sharpness()


## Плавно окрашивает небо, туман и свет. share: 0 обычная ночь места, 1 всё этого цвета.
func tint(color: Color, share: float, seconds := 5.0) -> void:
	if _tinting:
		_tinting.kill()
	var from := color if _tint_share == 0.0 else _tint
	var from_share := _tint_share
	_tinting = create_tween()
	_tinting.tween_method(
		func(way: float) -> void: _mix(from.lerp(color, way), lerpf(from_share, share, way)),
		0.0,
		1.0,
		seconds
	)


func _remember_plain() -> void:
	var air := _environment.environment
	_plain = {&"fog": air.fog_light_color, &"ambient": air.ambient_light_color}
	_plain[&"light"] = Router.location.light_color
	for part: StringName in SKY_COLORS:
		var color: Variant = _sky.get_shader_parameter(part)
		if color == null:
			color = RenderingServer.shader_get_parameter_default(_sky.shader.get_rid(), part)
		_plain[part] = color if color is Color else Color.BLACK


func _mix(color: Color, share: float) -> void:
	_tint = color
	_tint_share = share
	var air := _environment.environment
	air.fog_light_color = _plain[&"fog"].lerp(color * FOG_DEPTH, share)
	air.ambient_light_color = _plain[&"ambient"].lerp(color * AMBIENT_DEPTH, share)
	_light.light_color = _plain[&"light"].lerp(color, share)
	for part: StringName in SKY_COLORS:
		_sky.set_shader_parameter(part, _plain[part].lerp(color * SKY_COLORS[part], share))


## Во сколько раз больше работы видеокарте, если вернуть одну ступень красоты.
static func gain(steps: int) -> float:
	return pow(PICTURES[maxi(steps - 1, 0)].x / PICTURES[steps].x, 2.0)


## Меньше точек в трёхмерной картинке, больше кадров. Надписи остаются чёткими.
func _apply_sharpness() -> void:
	var sharpness: float = Profile.settings.sharpness * PICTURES[_coarseness].x
	var viewport := get_viewport()
	viewport.scaling_3d_mode = (
		Viewport.SCALING_3D_MODE_FSR if sharpness < 1.0 else Viewport.SCALING_3D_MODE_BILINEAR
	)
	viewport.scaling_3d_scale = sharpness
