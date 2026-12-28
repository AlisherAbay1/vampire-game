class_name MusicDirector
extends Node
## Выбирает музыку: тема места, а пока жив босс, тема боя.

const BOSS := &"boss"


func _ready() -> void:
	_play_location()
	EventBus.boss_appeared.connect(_play_boss.unbind(1))
	EventBus.boss_defeated.connect(_play_location.unbind(1))


func _play_boss() -> void:
	Sound.play_music(BOSS)


func _play_location() -> void:
	Sound.play_music(Router.location.music)
