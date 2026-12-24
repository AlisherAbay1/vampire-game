class_name PlayerState
extends State
## Состояние передвижения: доступны игрок и общие настройки в motor.

@onready var player: Player = owner
@onready var motor: PlayerMotor = get_parent()
