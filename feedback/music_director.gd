class_name MusicDirector
extends Node
## Выбирает музыку: тема места, а пока жив босс, тема боя.


func _ready() -> void:
	_play_location()
	EventBus.boss_appeared.connect(_play_boss)
	EventBus.boss_defeated.connect(_play_location.unbind(1))


func _play_boss(boss: Boss) -> void:
	Sound.play_music(boss.boss_data.music)


func _play_location() -> void:
	Sound.play_music(Router.location.music)
