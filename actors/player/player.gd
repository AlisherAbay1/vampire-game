class_name Player
extends Actor
## Главный герой. Сам только читает ввод и решает, какому компоненту работать.

## angle: откуда ударили, 0 это спереди, по часовой стрелке.
signal damaged(angle: float)
signal died

## Опыт, который поглощённая жертва даёт каждой способности в ячейках.
const ABSORBED_EXPERIENCE := 0.5

## Сколько игровых секунд прожил в этом забеге. Считать их по номеру шага физики нельзя:
## в замедлении шагов в секунде больше.
var lived := 0.0

@onready var health: HealthComponent = $Health
@onready var status: StatusComponent = $Status
@onready var buffs: BuffComponent = $Buffs
@onready var stats: PlayerStats = $Stats
@onready var thirst: BloodThirst = $Thirst
@onready var motor: PlayerMotor = $Motor
@onready var body: PlayerBody = $Body
@onready var fortitude: Fortitude = $Fortitude
@onready var evasion: Evasion = $Evasion
@onready var channels: PowerChannels = $Channels
@onready var melee: MeleeAttacker = $Melee
@onready var absorber: Absorber = $Absorber
@onready var necromancer: Necromancer = $Necromancer
@onready var abilities: AbilityInventory = $Abilities
@onready var caster: AbilityCaster = $Caster
@onready var second_life: SecondLife = $SecondLife
@onready var last_drop: LastDrop = $LastDrop
@onready var head: PlayerHead = $Head


func _ready() -> void:
	health.setup(health.maximum + Profile.bonus(UpgradeData.Effect.HEALTH))
	health.depleted.connect(_on_depleted)
	# Не в самом сигнале: лечение посреди раны сбило бы её счёт.
	health.changed.connect(last_drop.check.unbind(2), CONNECT_DEFERRED)
	status.ticked.connect(_on_status_tick)
	melee.swung.connect(head.arms.swing)
	melee.swung.connect(_on_swung)
	melee.landed.connect(_on_blow_landed)
	melee.weapon_changed.connect(head.arms.hold)
	melee.finished.connect(channels.release)
	melee.weapon_changed.connect(channels.forget_weapon)
	motor.landed.connect(body.land)
	absorber.started.connect(motor.let_go)
	body.changed.connect(melee.refresh_claws)
	body.changed.connect(func() -> void: head.arms.reshape(body))
	caster.casted.connect(head.arms.cast)
	motor.jumped.connect(stats.train.bind(PlayerStats.Kind.AGILITY, 1.0))
	motor.landed.connect(_on_landed)
	EventBus.enemy_defeated.connect(_on_enemy_defeated)
	Profile.blessed.connect(_on_blessed)
	_remember_past_lives()
	motor.start()
	thirst.start()


func _unhandled_input(event: InputEvent) -> void:
	if is_dead():
		return
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		head.look(event.relative)
	for slot in AbilityInventory.SLOTS:
		if event.is_action_pressed(&"power_%d" % (slot + 1)):
			abilities.select(slot)
	if event.is_action_pressed(&"power_next"):
		abilities.cycle(1)
	elif event.is_action_pressed(&"power_previous"):
		abilities.cycle(-1)


func _physics_process(delta: float) -> void:
	lived += delta
	head.begin_step()
	if is_dead():
		motor.stop()
		motor.fall(delta)
	elif absorber.is_absorbing():
		motor.stop()
		motor.fall(delta)
		absorber.update(delta)
	else:
		if Input.is_action_just_pressed(&"evade"):
			evasion.start()
		motor.physics_update(delta)
		if motor.leaves_hands_free():
			_process_actions()
	move_and_slide()


## Взгляд и руки рисуются в каждом кадре, а не в каждом шаге физики.
func _process(delta: float) -> void:
	_update_view(delta)


func is_dead() -> bool:
	return health.current <= 0.0


func center() -> Vector3:
	return global_position + Vector3.UP * 1.2


func visual_lag() -> Vector3:
	return head.lag()


## Во время поглощения, рывка и сразу после воскрешения вампира не достать.
func is_invulnerable() -> bool:
	return (
		is_dead()
		or absorber.is_absorbing()
		or motor.is_dashing()
		or second_life.is_sheltered()
		or last_drop.is_sheltered()
	)


func look_forward() -> Vector3:
	return -global_basis.z


func move_input() -> Vector2:
	return Input.get_vector(&"move_left", &"move_right", &"move_forward", &"move_back")


func take_hit(hit: Hit) -> void:
	if is_invulnerable():
		evasion.dodge(hit)
		return
	if fortitude.shrugs_off(hit) or body.dodges():
		return
	if hit.push != Vector3.ZERO:
		velocity = hit.push
	head.shake(0.3 + hit.amount * 0.012)
	for effect in hit.statuses:
		status.apply(effect, hit.amount)
	var angle := 0.0
	if hit.source != Vector3.INF:
		var to := global_basis.inverse() * (hit.source - global_position)
		angle = atan2(to.x, -to.z)
	damaged.emit(angle)
	# Закаляет сама рана, а не замах: иначе один огромный удар сделал бы вампира неубиваемым.
	var wound := fortitude.soften(hit.amount * body.hurt, hit)
	stats.train(PlayerStats.Kind.VITALITY, wound * 0.25)
	health.damage(wound)
	EventBus.player_wounded.emit(hit)


## Чем вампир начинает забег благодаря купленному.
func _remember_past_lives() -> void:
	abilities.head_start = int(Profile.bonus(UpgradeData.Effect.HEAD_START))
	var heart := int(Profile.bonus(UpgradeData.Effect.BOSS_HEART))
	if heart > 0:
		abilities.learn_random(1, true, heart)
	abilities.learn_random(int(Profile.bonus(UpgradeData.Effect.START_ABILITIES)))


func _process_actions() -> void:
	if Input.is_action_pressed(&"attack"):
		melee.attack()
	if Input.is_action_just_pressed(&"use_power"):
		caster.cast_selected()
	if Input.is_action_just_pressed(&"absorb"):
		absorber.start()
	if Input.is_action_just_pressed(&"raise_dead"):
		necromancer.raise_nearest()


func _update_view(delta: float) -> void:
	var speed := Vector2(velocity.x, velocity.z).length()
	var steady := not (is_on_floor() or motor.is_in(&"WallRun")) or motor.is_dashing()
	head.height = body.height
	head.update(speed, motor.is_dashing() or motor.is_bat(), is_dead(), delta)
	head.arms.visible = not (is_dead() or motor.is_bat())
	head.arms.reaching = absorber.is_absorbing()
	head.arms.bracing = -signf(head.lean)
	var local := global_basis.inverse() * velocity
	head.arms.animate(local, not steady, delta)


## Голова чуть поворачивается вслед за ударом.
func _on_swung(_weapon: WeaponData, swing: SwingData) -> void:
	head.punch(signf(swing.to_degrees - swing.from_degrees) * (0.01 + swing.weight * 0.03))


func _on_blow_landed(swing: SwingData) -> void:
	head.shake(0.12 + swing.weight * 0.35)
	head.arms.hold_frame(0.03 + swing.weight * 0.08)


func _on_landed(fall_speed: float) -> void:
	head.dip(fall_speed)


func _on_enemy_defeated(enemy: Enemy, absorbed: bool) -> void:
	thirst.feed(enemy.data.blood * (2.0 if absorbed else 0.6))
	abilities.train_equipped(ABSORBED_EXPERIENCE if absorbed else 0.1)


## Дары, которые мало помнить: здоровье и жизни нужны вампиру сразу.
func _on_blessed(effect: UpgradeData.Effect, amount: float) -> void:
	if effect == UpgradeData.Effect.HEALTH:
		health.raise_maximum(amount)
	elif effect == UpgradeData.Effect.REVIVES:
		second_life.left += int(amount)


## Горение, яд и кровотечение ранят, пока вампира можно достать. Крепкое тело, запас ран
## и панцирь берегут от них так же, как от ударов.
func _on_status_tick(damage: float, _color: Color) -> void:
	if not is_invulnerable():
		health.damage(fortitude.soften(damage * body.hurt))


## Вторая жизнь срабатывает вместо смерти: о гибели тогда никто не узнаёт.
func _on_depleted() -> void:
	if not second_life.spend():
		died.emit()
