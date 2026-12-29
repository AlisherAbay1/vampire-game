class_name Atmosphere
extends Node3D
## Небо, туман, лунный свет и погода выбранного места.

## Насколько можно огрубить картинку, если видеокарта не успевает: доля точек по стороне
## и как далеко видны тени, метров.
const PICTURES: Array[Vector2] = [
	Vector2(1.0, 60), Vector2(0.87, 50), Vector2(0.77, 40), Vector2(0.67, 30), Vector2(0.59, 22)
]
const COARSEST := 4

@export var player: Node3D

var _coarseness := 0

@onready var _environment: WorldEnvironment = $Environment
@onready var _light: DirectionalLight3D = $Light
@onready var _weather: Weather = $Weather


func _ready() -> void:
	var location := Router.location
	_environment.environment = location.environment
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
