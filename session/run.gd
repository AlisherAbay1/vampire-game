class_name Run
extends Node3D
## Забег целиком: город, вампир, твари, счёт и отдача. Здесь части узнают друг о друге,
## поэтому никому не приходится искать соседей по имени или группе.

@onready var city: City = $City
@onready var player: Player = $Player
@onready var spawner: EnemySpawner = $Spawner
@onready var director: HuntDirector = $Director
@onready var session: GameSession = $Session
@onready var conquest: Conquest = $Conquest


func _ready() -> void:
	player.necromancer.spawner = spawner


## Забег понарошку, для репетиции эффектов: без счёта, отдачи, паузы и смерти.
func rehearse() -> void:
	# Игрок мог отвернуться от окна ещё до начала, тогда забег уже стоит.
	get_tree().paused = false
	session.discard()
	director.active = false
	conquest.active = false
	$Steadiness.queue_free()
	$Feedback.queue_free()
	$Pause.queue_free()
	player.set_process_unhandled_input(false)
	player.health.setup(INF)
