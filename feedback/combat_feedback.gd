class_name CombatFeedback
extends Node
## Отдача боя: звуки, тряска камеры и замедление. Только слушает события,
## сама игра о ней не знает, и без этого узла всё работает так же.

const IMPACT_REACH := 26.0
const HURT_VOICE_CHANCE := 0.4
const DEEP_VOICE_RADIUS := 0.6
const TICKS := 60
## Раз в столько секунд слышно, что кто-то подкрался: чаще это стало бы шумом.
const GROWL_REST := 1.4
const CRITICAL_COLOR := Color(1.0, 0.85, 0.35)

@export var player: Player

var _slowdown: Tween
var _growl_rest := 0.0


func _ready() -> void:
	EventBus.enemy_hurt.connect(_on_enemy_hurt)
	EventBus.enemy_defeated.connect(_on_enemy_defeated)
	EventBus.enemy_struck.connect(_on_enemy_struck)
	EventBus.enemy_crept_up.connect(_on_enemy_crept_up)
	EventBus.enemy_frightened.connect(_on_enemy_frightened)
	EventBus.impact.connect(_on_impact)
	EventBus.boss_appeared.connect(_on_boss_roar)
	EventBus.boss_stage_changed.connect(_on_boss_stage)
	EventBus.boss_defeated.connect(_slow_down.bind(0.25, 1.1).unbind(1))
	EventBus.seal_broken.connect(_on_seal_broken.unbind(1))
	EventBus.land_taken.connect(_on_land_taken)
	player.damaged.connect(_on_player_damaged)
	player.died.connect(Sound.play.bind(&"player_death"))
	player.melee.swung.connect(_on_swung)
	player.melee.landed.connect(_on_landed)
	player.caster.casted.connect(_on_casted)
	player.absorber.started.connect(Sound.play.bind(&"absorb"))
	player.abilities.gained.connect(Sound.play.bind(&"new_power").unbind(1))
	player.abilities.fused.connect(Sound.play.bind(&"fuse"))
	player.abilities.matured.connect(Sound.play.bind(&"level_up").unbind(1))
	player.necromancer.raised.connect(_on_raised)
	player.stats.leveled.connect(Sound.play.bind(&"level_up").unbind(2))


func _process(delta: float) -> void:
	_growl_rest -= delta


func _exit_tree() -> void:
	_set_pace(1.0)


## Крупные рычат ниже.
static func voice_pitch(data: EnemyData) -> float:
	return clampf(2.0 / data.height, 0.55, 1.35)


func _on_enemy_hurt(enemy: Enemy, hit: Hit) -> void:
	if hit.is_critical:
		Slash.flurry(enemy.get_parent(), enemy.center(), CRITICAL_COLOR, 1.4, 2)
		Sound.play(&"hit_heavy", enemy.center(), 1.4)
	if randf() < HURT_VOICE_CHANCE:
		var voice := &"big_hurt" if enemy.data.radius >= DEEP_VOICE_RADIUS else &"enemy_hurt"
		Sound.play(voice, enemy.center(), voice_pitch(enemy.data))


func _on_enemy_defeated(enemy: Enemy, _absorbed: bool) -> void:
	Sound.play(&"enemy_death", enemy.center(), voice_pitch(enemy.data))


func _on_enemy_struck(enemy: Enemy, attack: EnemyAttack) -> void:
	Sound.play(attack.sound(), enemy.center(), voice_pitch(enemy.data))


## Рык за спиной: есть миг, чтобы обернуться или отскочить.
func _on_enemy_crept_up(enemy: Enemy) -> void:
	if _growl_rest <= 0.0:
		_growl_rest = GROWL_REST
		Sound.play(&"monster_growl", enemy.center(), voice_pitch(enemy.data))


## Струсивший визжит тоньше, чем раненый.
func _on_enemy_frightened(enemy: Enemy) -> void:
	Sound.play(&"enemy_hurt", enemy.center(), voice_pitch(enemy.data) * 1.5)


func _on_impact(point: Vector3, strength: float) -> void:
	Sound.play(&"explosion", point, 1.3 - minf(strength, 1.0) * 0.5, linear_to_db(strength + 0.3))
	_shake_from(point, strength)


func _on_raised(thrall: Enemy) -> void:
	Sound.play(&"monster_growl", thrall.center(), voice_pitch(thrall.data) * 0.8)


func _on_boss_roar(boss: Boss) -> void:
	Sound.play(&"boss_roar", Sound.NOWHERE, clampf(5.0 / boss.data.height, 0.75, 1.25))
	player.head.shake(0.9)


func _on_boss_stage(boss: Boss) -> void:
	Sound.play(&"boss_change")
	_slow_down(0.35, 0.6)
	# Срок идёт у самого босса: если он исчезнет, рычать будет некому.
	boss.create_tween().tween_callback(_on_boss_roar.bind(boss)).set_delay(1.6)


func _on_seal_broken() -> void:
	Sound.play(&"seal_broken")
	player.head.shake(0.8)
	_slow_down(0.35, 0.7)


func _on_land_taken() -> void:
	Sound.play(&"victory")


func _on_player_damaged(_angle: float) -> void:
	Sound.play(&"player_hurt")


func _on_swung(weapon: WeaponData, swing: SwingData) -> void:
	Sound.play(weapon.swing_sound, Sound.NOWHERE, 1.1 - swing.weight * 0.25)


func _on_landed(swing: SwingData) -> void:
	var weapon := player.melee.weapon
	Sound.play(&"hit_heavy" if swing.weight >= 0.65 else weapon.hit_sound)


func _on_casted(ability: AbilityInstance) -> void:
	Sound.play(ability.data.sound)


## Чем ближе взрыв, тем сильнее вздрагивает камера.
func _shake_from(point: Vector3, strength: float) -> void:
	var away := point.distance_to(player.global_position)
	player.head.shake(strength * clampf(1.0 - away / IMPACT_REACH, 0.0, 1.0) * 0.7)


## Время течёт медленнее, пока босс падает. seconds: по настоящим часам.
func _slow_down(share: float, seconds: float) -> void:
	# Прежнее замедление вернуло бы обычный ход посреди нового.
	if _slowdown:
		_slowdown.kill()
	_set_pace(share)
	_slowdown = create_tween().set_ignore_time_scale()
	_slowdown.tween_interval(seconds * 0.6)
	_slowdown.tween_method(_set_pace, share, 1.0, seconds * 0.4)


## Шагов физики на игровую секунду становится больше, поэтому и в замедлении
## мир движется плавно, а не пятнадцать раз в секунду.
func _set_pace(share: float) -> void:
	Engine.time_scale = share
	Engine.physics_ticks_per_second = roundi(TICKS / share)
