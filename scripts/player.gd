class_name Player
extends CharacterBody3D
## Главный герой от первого лица: движение, когти, поглощение и силы.

signal health_changed(value: float, maximum: float)
signal powers_changed
signal power_gained(id: StringName, level: int)
signal max_health_gained(amount: float)
## angle: откуда ударили, 0 это спереди, по часовой стрелке.
signal damaged(angle: float)
signal died

@export var walk_speed := 6.0
@export var sprint_speed := 10.0
@export var jump_velocity := 7.5
@export var gravity := 20.0
@export var mouse_sensitivity := 0.0025

@export var max_health := 100.0
@export var claw_damage := 20.0
@export var claw_range := 2.8
@export var claw_cooldown := 0.35
@export var claw_heal := 2.0
@export var sword_range := 4.2
@export var sword_cooldown := 0.42
@export var absorb_range := 4.0
@export var absorb_time := 0.8
@export var absorb_heal := 25.0

const DASH_SPEED := 34.0
const DASH_TIME := 0.24
const SLAM_RADIUS := 7.0
const FIRE_RADIUS := 3.2
const FROST_REACH := 12.0
const FROST_ANGLE := 0.55
const LIGHTNING_REACH := 28.0
const LIGHTNING_JUMP := 9.0
const BLOOD_RADIUS := 9.0
const BLOOD_TICKS := 6
const ENEMY_LAYER := 4
const EYES := 1.68

var health := 100.0
## Полученные силы: id -> уровень.
var powers := {}
var selected: StringName = &""
var cooldowns := {}
var is_dead := false
## Сколько секунд ещё горит меч.
var sword_time := 0.0

var _claw_timer := 0.0
var _absorbing: Enemy = null
var _absorb_timer := 0.0
var _dash_timer := 0.0
var _dash_dir := Vector3.ZERO
var _dash_hits := {}
var _blood_ticks := 0
var _blood_timer := 0.0
var _slow := 0.0
var _shake := 0.0

@onready var camera: Camera3D = $Camera
@onready var arms: FirstPersonArms = $Camera/Arms


func _ready() -> void:
	health = max_health


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED and not is_dead:
		rotation.y -= event.relative.x * mouse_sensitivity
		camera.rotation.x = clampf(camera.rotation.x - event.relative.y * mouse_sensitivity, -1.5, 1.5)
		arms.look(event.relative)
	for i in Powers.ORDER.size():
		if event.is_action_pressed("power_%d" % (i + 1)):
			select_power(Powers.ORDER[i])
	if event.is_action_pressed("power_next"):
		_cycle_power(1)
	elif event.is_action_pressed("power_previous"):
		_cycle_power(-1)


func _physics_process(delta: float) -> void:
	_claw_timer = maxf(_claw_timer - delta, 0.0)
	_slow = maxf(_slow - delta, 0.0)
	_process_sword(delta)
	for id in cooldowns:
		if id != Powers.SWORD or sword_time <= 0.0:
			cooldowns[id] = maxf(cooldowns[id] - delta, 0.0)
	if not is_on_floor():
		velocity.y -= gravity * delta

	if is_dead:
		velocity.x = 0.0
		velocity.z = 0.0
	elif _absorbing:
		_process_absorb(delta)
	elif _dash_timer > 0.0:
		_process_dash(delta)
	else:
		_process_move(delta)
		if Input.is_action_pressed("attack"):
			claw()
		if Input.is_action_just_pressed("use_power"):
			use_selected_power()
		if Input.is_action_just_pressed("absorb"):
			start_absorb()
	_process_blood(delta)
	move_and_slide()
	_process_camera(delta)


func _process_move(delta: float) -> void:
	var dir := _input_direction()
	var speed := sprint_speed if Input.is_action_pressed("sprint") else walk_speed
	if _slow > 0.0:
		speed *= 0.5
	var control := 60.0 if is_on_floor() else 25.0
	velocity.x = move_toward(velocity.x, dir.x * speed, control * delta)
	velocity.z = move_toward(velocity.z, dir.z * speed, control * delta)
	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = jump_velocity


func _process_camera(delta: float) -> void:
	var speed := Vector2(velocity.x, velocity.z).length()
	arms.reaching = _absorbing != null
	arms.sword = sword_time > 0.0
	arms.visible = not is_dead
	arms.animate(speed if is_on_floor() and _dash_timer <= 0.0 else 0.0, delta)
	_shake = move_toward(_shake, 0.0, delta * 1.8)
	camera.h_offset = randf_range(-0.12, 0.12) * _shake * _shake
	camera.v_offset = randf_range(-0.12, 0.12) * _shake * _shake
	var fov := 78.0 + (22.0 if _dash_timer > 0.0 else clampf((speed - walk_speed) * 1.5, 0.0, 6.0))
	camera.fov = lerpf(camera.fov, fov, minf(delta * 12.0, 1.0))
	# Поверженный вампир падает на землю.
	camera.position.y = move_toward(camera.position.y, 0.35 if is_dead else EYES, delta * 2.5)
	camera.rotation.z = move_toward(camera.rotation.z, 0.7 if is_dead else 0.0, delta * 1.5)


func shake(amount: float) -> void:
	_shake = minf(_shake + amount, 1.0)


# --- Когти и меч ---

func claw() -> void:
	if _claw_timer > 0.0 or is_dead:
		return
	var with_sword := sword_time > 0.0
	_claw_timer = sword_cooldown if with_sword else claw_cooldown
	arms.swing()
	var reach := sword_range if with_sword else claw_range
	var arc := 0.1 if with_sword else 0.4
	var damage := claw_damage
	if with_sword:
		damage = Powers.damage(Powers.SWORD, powers[Powers.SWORD])
	var forward := look_forward()
	for enemy in _enemies():
		var to := enemy.global_position - global_position
		if to.y > 3.0 or to.y < -enemy.stats.body.x - 1.0:
			continue
		to.y = 0.0
		var distance := to.length() - enemy.radius()
		# Врага вплотную задеваем всегда, остальных только перед собой.
		if distance > reach or (distance > 0.6 and to.normalized().dot(forward) < arc):
			continue
		enemy.take_damage(damage, to.normalized() * (7.0 if with_sword else 4.0))
		heal(claw_heal)
		shake(0.15)
		if with_sword:
			enemy.ignite(damage * 0.2, 3.0)


func _process_sword(delta: float) -> void:
	if sword_time <= 0.0:
		return
	sword_time -= delta
	if sword_time <= 0.0:
		sword_time = 0.0
		cooldowns[Powers.SWORD] = Powers.DATA[Powers.SWORD].cooldown


# --- Поглощение ---

## Ближайший ослабленный враг, которого можно поглотить.
func find_absorb_target() -> Enemy:
	var best: Enemy = null
	var best_distance := absorb_range
	for enemy in _enemies():
		var distance := enemy.global_position.distance_to(global_position) - enemy.radius()
		if enemy.can_be_absorbed() and distance <= best_distance:
			best = enemy
			best_distance = distance
	return best


func start_absorb() -> void:
	var target := find_absorb_target()
	if target == null or _absorbing or is_dead:
		return
	_absorbing = target
	_absorb_timer = absorb_time
	target.start_being_absorbed()
	Fx.drain(get_parent(), target.center(), self, target.power_color(), absorb_time)


func _process_absorb(delta: float) -> void:
	velocity.x = 0.0
	velocity.z = 0.0
	if not is_instance_valid(_absorbing):
		_absorbing = null
		return
	# Взгляд сам поворачивается к жертве.
	var to := _absorbing.global_position - global_position
	rotation.y = lerp_angle(rotation.y, atan2(-to.x, -to.z), delta * 6.0)
	_absorb_timer -= delta
	if _absorb_timer > 0.0:
		return
	var id := _absorbing.power
	var bonus: float = _absorbing.stats.get("max_health", 0.0)
	_absorbing.finish_absorbed()
	_absorbing = null
	if bonus > 0.0:
		max_health += bonus
		max_health_gained.emit(bonus)
	heal(absorb_heal)
	if id != &"":
		gain_power(id)


func gain_power(id: StringName) -> void:
	powers[id] = mini(powers.get(id, 0) + 1, Powers.MAX_LEVEL)
	if not cooldowns.has(id):
		cooldowns[id] = 0.0
	if selected == &"":
		selected = id
	power_gained.emit(id, powers[id])
	powers_changed.emit()


# --- Силы ---

func select_power(id: StringName) -> void:
	if powers.has(id):
		selected = id
		powers_changed.emit()


func _cycle_power(step: int) -> void:
	var owned := Powers.ORDER.filter(func(id: StringName) -> bool: return powers.has(id))
	if not owned.is_empty():
		select_power(owned[posmod(owned.find(selected) + step, owned.size())])


func use_selected_power() -> void:
	if selected == &"" or cooldowns[selected] > 0.0 or is_dead:
		return
	if selected == Powers.SWORD and sword_time > 0.0:
		return
	if selected != Powers.SWORD:
		cooldowns[selected] = Powers.DATA[selected].cooldown
		arms.cast()
	_use_power(selected, Powers.damage(selected, powers[selected]))


func _use_power(id: StringName, damage: float) -> void:
	var forward := look_forward()
	var color: Color = Powers.DATA[id].color
	match id:
		Powers.FIRE:
			var from := camera.global_position + camera.global_basis * Vector3(-0.25, -0.2, -0.7)
			Projectile.launch(get_parent(), from, _aim_point() - from, 26.0, damage, FIRE_RADIUS, true)
		Powers.DASH:
			var dir := _input_direction()
			_dash_dir = dir.normalized() if dir.length() > 0.1 else forward
			_dash_timer = DASH_TIME
			_dash_hits.clear()
			collision_mask &= ~ENEMY_LAYER
		Powers.SLAM:
			shake(0.6)
			Fx.shockwave(get_parent(), global_position, color, SLAM_RADIUS)
			for enemy in _enemies():
				var to := enemy.global_position - global_position
				if to.length() - enemy.radius() <= SLAM_RADIUS:
					enemy.take_damage(damage, to.normalized() * 14.0 + Vector3.UP * 4.0)
		Powers.SWORD:
			sword_time = Powers.DATA[id].duration
			Fx.burst(get_parent(), global_position + forward + Vector3.UP, color, 1.2)
		Powers.FROST:
			_frost(forward, damage)
		Powers.LIGHTNING:
			_lightning(damage)
		Powers.BLOOD:
			_blood_ticks = BLOOD_TICKS
			_blood_timer = 0.0


func _frost(forward: Vector3, damage: float) -> void:
	Fx.ice_wave(get_parent(), global_position, forward, FROST_REACH, FROST_ANGLE)
	var seconds: float = 3.0 + 0.1 * powers[Powers.FROST]
	for enemy in _enemies():
		var to := enemy.global_position - global_position
		to.y = 0.0
		if to.length() - enemy.radius() > FROST_REACH:
			continue
		if to.length() < 1.5 or to.normalized().dot(forward) > cos(FROST_ANGLE + 0.1):
			enemy.freeze(seconds)
			enemy.take_damage(damage)


## Бьёт врага у прицела и перескакивает на соседей.
func _lightning(damage: float) -> void:
	var color: Color = Powers.DATA[Powers.LIGHTNING].color
	var from := camera.global_position + camera.global_basis * Vector3(-0.25, -0.2, -0.7)
	var aim := -camera.global_basis.z
	var current: Enemy = null
	var best := 0.86
	for enemy in _enemies():
		var to := enemy.center() - camera.global_position
		if to.length() < LIGHTNING_REACH and to.normalized().dot(aim) > best and _clear_line(camera.global_position, enemy.center()):
			best = to.normalized().dot(aim)
			current = enemy
	if current == null:
		Fx.bolt(get_parent(), from, _aim_point(), color)
		return
	var struck := {}
	var jumps: int = 4 + powers[Powers.LIGHTNING] / 4
	while current != null and struck.size() < jumps:
		struck[current] = true
		Fx.bolt(get_parent(), from, current.center(), color)
		from = current.center()
		current.take_damage(damage)
		current = null
		var nearest := LIGHTNING_JUMP
		for enemy in _enemies():
			var distance := enemy.center().distance_to(from)
			if not struck.has(enemy) and distance < nearest:
				nearest = distance
				current = enemy


func _process_blood(delta: float) -> void:
	if _blood_ticks <= 0 or is_dead:
		return
	_blood_timer -= delta
	if _blood_timer > 0.0:
		return
	_blood_timer = 0.5
	_blood_ticks -= 1
	var color: Color = Powers.DATA[Powers.BLOOD].color
	var damage := Powers.damage(Powers.BLOOD, powers[Powers.BLOOD])
	Fx.shockwave(get_parent(), global_position, color, BLOOD_RADIUS)
	for enemy in _enemies():
		var to := enemy.global_position - global_position
		if to.length() - enemy.radius() <= BLOOD_RADIUS:
			Fx.bolt(get_parent(), enemy.center(), global_position + Vector3.UP, color, 0.04, 0.4)
			enemy.take_damage(damage, -to.normalized() * 5.0)
			heal(3.0)


func _process_dash(delta: float) -> void:
	_dash_timer -= delta
	velocity = _dash_dir * DASH_SPEED
	for enemy in _enemies():
		if not _dash_hits.has(enemy) and enemy.global_position.distance_to(global_position) < 1.5 + enemy.radius():
			_dash_hits[enemy] = true
			enemy.take_damage(Powers.damage(Powers.DASH, powers[Powers.DASH]), _dash_dir * 5.0)
			# Сквозь крупную тварь не проскочить.
			if enemy.radius() >= Enemy.BIG_RADIUS:
				_dash_timer = 0.0
	if _dash_timer <= 0.0:
		velocity = _dash_dir * walk_speed
		collision_mask |= ENEMY_LAYER


# --- Здоровье ---

func heal(amount: float) -> void:
	health = minf(health + amount, max_health)
	health_changed.emit(health, max_health)


func slow_down(seconds: float) -> void:
	_slow = maxf(_slow, seconds)


func take_damage(amount: float, from := Vector3.INF) -> void:
	# Во время поглощения и рывка вампир неуязвим.
	if is_dead or _absorbing or _dash_timer > 0.0:
		return
	health = maxf(health - amount, 0.0)
	shake(0.3 + amount * 0.012)
	var angle := 0.0
	if from != Vector3.INF:
		var to := global_basis.inverse() * (from - global_position)
		angle = atan2(to.x, -to.z)
	damaged.emit(angle)
	health_changed.emit(health, max_health)
	if health <= 0.0:
		is_dead = true
		sword_time = 0.0
		died.emit()


# --- Вспомогательное ---

func look_forward() -> Vector3:
	return -global_basis.z


func _input_direction() -> Vector3:
	var input := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	return Vector3(input.x, 0, input.y).rotated(Vector3.UP, rotation.y)


func _enemies() -> Array[Enemy]:
	var list: Array[Enemy] = []
	for node in get_tree().get_nodes_in_group("enemies"):
		list.append(node as Enemy)
	return list


func _clear_line(from: Vector3, to: Vector3) -> bool:
	var query := PhysicsRayQueryParameters3D.create(from, to, 1)
	return get_world_3d().direct_space_state.intersect_ray(query).is_empty()


## Точка в мире под прицелом.
func _aim_point() -> Vector3:
	var from := camera.global_position
	var to := from - camera.global_basis.z * 80.0
	var query := PhysicsRayQueryParameters3D.create(from, to, 1 | ENEMY_LAYER)
	var hit := get_world_3d().direct_space_state.intersect_ray(query)
	return to if hit.is_empty() else hit.position
