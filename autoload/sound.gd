extends Node
## Звук игры. Эффект играют по имени: Sound.play(&"hit_flesh", место).
## Варианты лежат в assets/audio/effects как имя_1.wav, имя_2.wav и так далее.

const EFFECTS_PATH := "res://assets/audio/effects/"
const MUSIC_PATH := "res://assets/audio/music/%s.ogg"
const VOICES := 28
const FLAT_VOICES := 10
## Один и тот же звук чаще этого не повторяется, иначе толпа оглушает.
const REPEAT_MS := 45
const HEARD_FROM := 60.0
const CROSSFADE := 1.6
const SILENCE := -60.0
const NOWHERE := Vector3.INF

## Пока идёт репетиция эффектов, играет только музыка.
var hushed := false

var _effects: Dictionary[StringName, Array] = {}
var _voices: Array[AudioStreamPlayer3D] = []
var _flat_voices: Array[AudioStreamPlayer] = []
var _last_played: Dictionary[StringName, int] = {}
var _music: AudioStreamPlayer
var _theme := &""


func _ready() -> void:
	process_mode = PROCESS_MODE_ALWAYS
	_load_effects()
	for i in VOICES:
		_voices.append(_build_voice())
	for i in FLAT_VOICES:
		_flat_voices.append(_build_flat_voice(&"Effects"))
	Profile.changed.connect(_apply_volume)
	_apply_volume()
	get_tree().node_added.connect(_on_node_added)


## Звуковой поток читает громкость голосов, а Godot удаляет старые значения через кадр и его не ждёт:
## если поток замрёт посреди чтения, игра вылетает. Захват замка раз в кадр дожидается чтения.
## Ошибка движка, в 4.4.1 она есть.
func _process(_delta: float) -> void:
	AudioServer.lock()
	AudioServer.unlock()


## Недоигранный звук держал бы файлы в памяти после выхода.
func _exit_tree() -> void:
	for voice in get_children():
		voice.stop()
		voice.stream = null


## Без места звук слышен одинаково отовсюду: свои удары, меню, сердце.
func play(effect: StringName, at := NOWHERE, pitch := 1.0, volume_db := 0.0) -> void:
	if hushed:
		return
	var variants: Array = _effects.get(effect, [])
	var now := Time.get_ticks_msec()
	if variants.is_empty() or now - _last_played.get(effect, -REPEAT_MS) < REPEAT_MS:
		return
	var pool: Array = _flat_voices if at == NOWHERE else _voices
	var free := pool.find_custom(func(voice: Node) -> bool: return not voice.playing)
	if free < 0:
		return
	_last_played[effect] = now
	var voice: Node = pool[free]
	voice.stream = variants.pick_random()
	voice.pitch_scale = pitch * randf_range(0.93, 1.07)
	voice.volume_db = volume_db
	if at != NOWHERE:
		voice.global_position = at
	voice.play()


func has_effect(effect: StringName) -> bool:
	return _effects.has(effect)


## Плавно меняет музыку. Та же тема не начинается заново.
func play_music(theme: StringName) -> void:
	if theme == _theme:
		return
	_theme = theme
	if _music:
		var old := _music
		var fade := create_tween()
		fade.tween_property(old, "volume_db", SILENCE, CROSSFADE)
		fade.tween_callback(old.queue_free)
	var stream: AudioStreamOggVorbis = load(MUSIC_PATH % theme)
	stream.loop = true
	_music = _build_flat_voice(&"Music")
	_music.stream = stream
	_music.volume_db = SILENCE
	_music.play()
	create_tween().tween_property(_music, "volume_db", 0.0, CROSSFADE * 0.5)


func _apply_volume() -> void:
	for pair: Array in [[&"Music", "music"], [&"Effects", "effects"]]:
		var bus := AudioServer.get_bus_index(pair[0])
		var share: float = Profile.settings[pair[1]]
		AudioServer.set_bus_volume_db(bus, linear_to_db(maxf(share, 0.0001)))
		AudioServer.set_bus_mute(bus, share <= 0.0)


## Любая кнопка щёлкает сама.
func _on_node_added(node: Node) -> void:
	if node is BaseButton:
		node.pressed.connect(play.bind(&"ui_click"))


func _load_effects() -> void:
	for file in ResourceLoader.list_directory(EFFECTS_PATH):
		var effect := StringName(file.get_basename().rsplit("_", true, 1)[0])
		if not _effects.has(effect):
			_effects[effect] = []
		_effects[effect].append(load(EFFECTS_PATH + file))


func _build_voice() -> AudioStreamPlayer3D:
	var voice := AudioStreamPlayer3D.new()
	voice.bus = &"Effects"
	voice.unit_size = 9.0
	voice.max_distance = HEARD_FROM
	voice.attenuation_filter_cutoff_hz = 7000.0
	add_child(voice)
	return voice


func _build_flat_voice(bus: StringName) -> AudioStreamPlayer:
	var voice := AudioStreamPlayer.new()
	voice.bus = bus
	add_child(voice)
	return voice
