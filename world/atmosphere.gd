class_name Atmosphere
extends Node3D
## Небо, туман, лунный свет и погода выбранного места.

@export var player: Node3D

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


## Меньше точек в трёхмерной картинке, больше кадров. Надписи остаются чёткими.
func _apply_sharpness() -> void:
	var sharpness: float = Profile.settings.sharpness
	var viewport := get_viewport()
	viewport.scaling_3d_mode = (
		Viewport.SCALING_3D_MODE_FSR if sharpness < 1.0 else Viewport.SCALING_3D_MODE_BILINEAR
	)
	viewport.scaling_3d_scale = sharpness
