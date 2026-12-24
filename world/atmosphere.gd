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
	_weather.start(location.weather, player)
