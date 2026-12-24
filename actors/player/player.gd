class_name Player
extends CharacterBody3D
## Главный герой. Сам только читает ввод и решает, какому компоненту работать.

## angle: откуда ударили, 0 это спереди, по часовой стрелке.
signal damaged(angle: float)
signal died

@onready var health: HealthComponent = $Health
@onready var buffs: BuffComponent = $Buffs
@onready var motor: PlayerMotor = $Motor
@onready var melee: MeleeAttacker = $Melee
@onready var absorber: Absorber = $Absorber
@onready var abilities: AbilityInventory = $Abilities
@onready var caster: AbilityCaster = $Caster
@onready var head: PlayerHead = $Head


func _ready() -> void:
	health.depleted.connect(died.emit)
	melee.swung.connect(head.arms.swing)
	melee.weapon_changed.connect(head.arms.hold)
	caster.casted.connect(head.arms.cast.unbind(1))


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
	motor.fall(delta)
	if is_dead():
		motor.stop()
	elif absorber.is_absorbing():
		motor.stop()
		absorber.update(delta)
	elif motor.is_dashing():
		motor.process_dash(delta)
	else:
		_process_actions(delta)
	move_and_slide()
	_update_view(delta)


func is_dead() -> bool:
	return health.current <= 0.0


func look_forward() -> Vector3:
	return -global_basis.z


func move_input() -> Vector2:
	return Input.get_vector(&"move_left", &"move_right", &"move_forward", &"move_back")


func take_hit(hit: Hit) -> void:
	# Во время поглощения и рывка вампир неуязвим.
	if is_dead() or absorber.is_absorbing() or motor.is_dashing():
		return
	head.shake(0.3 + hit.amount * 0.012)
	for status in hit.statuses:
		if status.kind == StatusEffect.Kind.SLOW:
			buffs.apply(&"slowed", status.duration, 1.0 - status.strength)
	var angle := 0.0
	if hit.source != Vector3.INF:
		var to := global_basis.inverse() * (hit.source - global_position)
		angle = atan2(to.x, -to.z)
	damaged.emit(angle)
	health.damage(hit.amount)


func _process_actions(delta: float) -> void:
	motor.walk(
		move_input(),
		Input.is_action_pressed(&"sprint"),
		Input.is_action_just_pressed(&"jump"),
		buffs.speed_scale(),
		delta
	)
	if Input.is_action_pressed(&"attack"):
		melee.attack()
	if Input.is_action_just_pressed(&"use_power"):
		caster.cast_selected()
	if Input.is_action_just_pressed(&"absorb"):
		absorber.start()


func _update_view(delta: float) -> void:
	var speed := Vector2(velocity.x, velocity.z).length()
	var steady := not is_on_floor() or motor.is_dashing()
	head.update(speed, motor.is_dashing(), is_dead(), delta)
	head.arms.visible = not is_dead()
	head.arms.reaching = absorber.is_absorbing()
	head.arms.animate(0.0 if steady else speed, delta)
