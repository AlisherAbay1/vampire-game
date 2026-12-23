class_name Player
extends CharacterBody3D
## Главный герой: движение, камера, когти, поглощение и применение сил.

signal health_changed(value: float, maximum: float)
signal powers_changed
signal power_gained(id: StringName, level: int)
signal damaged
signal died

@export var walk_speed := 6.0
@export var sprint_speed := 10.0
@export var jump_velocity := 7.5
@export var gravity := 20.0
@export var mouse_sensitivity := 0.0025

@export var max_health := 100.0
@export var claw_damage := 20.0
@export var claw_range := 2.9
@export var claw_cooldown := 0.35
@export var claw_heal := 2.0
@export var absorb_range := 3.8
@export var absorb_time := 0.8
@export var absorb_heal := 25.0

const DASH_SPEED := 34.0
const DASH_TIME := 0.24
const SLAM_RADIUS := 7.0
const FIRE_RADIUS := 3.2
const ENEMY_LAYER := 4

var health := 100.0
## Полученные силы: id -> уровень.
var powers := {}
var selected: StringName = &""
var cooldowns := {}
var is_dead := false

var _claw_timer := 0.0
var _absorbing: Enemy = null
var _absorb_timer := 0.0
var _dash_timer := 0.0
var _dash_dir := Vector3.ZERO
var _dash_hits := {}

@onready var model: Humanoid = $Model
@onready var pivot: Node3D = $CameraPivot
@onready var arm: SpringArm3D = $CameraPivot/SpringArm
@onready var camera: Camera3D = $CameraPivot/SpringArm/Camera


func _ready() -> void:
	health = max_health
	model.build(Color(0.09, 0.08, 0.12), Color(0.86, 0.82, 0.86), Color(1.0, 0.05, 0.1), 1.0, true)
	arm.add_excluded_object(get_rid())


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		pivot.rotation.y -= event.relative.x * mouse_sensitivity
		arm.rotation.x = clampf(arm.rotation.x - event.relative.y * mouse_sensitivity, -1.2, 0.5)
	for i in Powers.ORDER.size():
		if event.is_action_pressed("power_%d" % (i + 1)):
			select_power(Powers.ORDER[i])


func _physics_process(delta: float) -> void:
	_claw_timer = maxf(_claw_timer - delta, 0.0)
	for id in cooldowns:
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

	move_and_slide()
	model.animate(Vector2(velocity.x, velocity.z).length() if is_on_floor() else 2.0, delta)


func _process_move(delta: float) -> void:
	var input := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	var dir := Vector3(input.x, 0, input.y).rotated(Vector3.UP, pivot.rotation.y)
	var speed := sprint_speed if Input.is_action_pressed("sprint") else walk_speed
	var control := 60.0 if is_on_floor() else 25.0
	velocity.x = move_toward(velocity.x, dir.x * speed, control * delta)
	velocity.z = move_toward(velocity.z, dir.z * speed, control * delta)
	if dir.length() > 0.1:
		_face(dir, delta * 12.0)
	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = jump_velocity


# --- Когти ---

func claw() -> void:
	if _claw_timer > 0.0 or is_dead:
		return
	_claw_timer = claw_cooldown
	model.attack()
	var forward := _camera_forward()
	_face(forward, 1.0)
	for enemy: Enemy in get_tree().get_nodes_in_group("enemies"):
		var to := enemy.global_position - global_position
		if absf(to.y) > 2.0:
			continue
		to.y = 0.0
		# Врага вплотную задеваем всегда, остальных только перед собой.
		if to.length() > claw_range or (to.length() > 1.2 and to.normalized().dot(forward) < 0.35):
			continue
		enemy.take_damage(claw_damage, to.normalized() * 4.0)
		heal(claw_heal)


# --- Поглощение ---

## Ближайший ослабленный враг, которого можно поглотить.
func find_absorb_target() -> Enemy:
	var best: Enemy = null
	var best_distance := absorb_range
	for enemy: Enemy in get_tree().get_nodes_in_group("enemies"):
		var distance := enemy.global_position.distance_to(global_position)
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
	Fx.drain(get_parent(), target.global_position + Vector3.UP, self, target.power_color(), absorb_time)


func _process_absorb(delta: float) -> void:
	velocity.x = 0.0
	velocity.z = 0.0
	if not is_instance_valid(_absorbing):
		_absorbing = null
		return
	var to := _absorbing.global_position - global_position
	to.y = 0.0
	if to.length() > 0.1:
		_face(to.normalized(), delta * 15.0)
	_absorb_timer -= delta
	if _absorb_timer > 0.0:
		return
	var id := _absorbing.power
	_absorbing.finish_absorbed()
	_absorbing = null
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


func use_selected_power() -> void:
	if selected == &"" or cooldowns[selected] > 0.0 or is_dead:
		return
	cooldowns[selected] = Powers.DATA[selected].cooldown
	_use_power(selected, Powers.damage(selected, powers[selected]))


func _use_power(id: StringName, damage: float) -> void:
	var forward := _camera_forward()
	_face(forward, 1.0)
	match id:
		Powers.FIRE:
			model.attack()
			var from := global_position + Vector3.UP * 1.4 + forward * 0.6
			Projectile.launch(get_parent(), from, _aim_point() - from, 26.0, damage, FIRE_RADIUS, true)
		Powers.DASH:
			var input := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
			var dir := Vector3(input.x, 0, input.y).rotated(Vector3.UP, pivot.rotation.y)
			_dash_dir = dir.normalized() if dir.length() > 0.1 else forward
			_dash_timer = DASH_TIME
			_dash_hits.clear()
			collision_mask &= ~ENEMY_LAYER
		Powers.SLAM:
			model.attack()
			Fx.shockwave(get_parent(), global_position, Powers.DATA[id].color, SLAM_RADIUS)
			for enemy: Enemy in get_tree().get_nodes_in_group("enemies"):
				var to := enemy.global_position - global_position
				if to.length() <= SLAM_RADIUS:
					enemy.take_damage(damage, to.normalized() * 14.0 + Vector3.UP * 4.0)


func _process_dash(delta: float) -> void:
	_dash_timer -= delta
	velocity = _dash_dir * DASH_SPEED
	_face(_dash_dir, 1.0)
	Fx.burst(get_parent(), global_position + Vector3.UP, Powers.DATA[Powers.DASH].color, 0.7, 0.25)
	for enemy: Enemy in get_tree().get_nodes_in_group("enemies"):
		if not _dash_hits.has(enemy) and enemy.global_position.distance_to(global_position) < 1.9:
			_dash_hits[enemy] = true
			enemy.take_damage(Powers.damage(Powers.DASH, powers[Powers.DASH]), _dash_dir * 5.0)
	if _dash_timer <= 0.0:
		velocity = _dash_dir * walk_speed
		collision_mask |= ENEMY_LAYER


# --- Здоровье ---

func heal(amount: float) -> void:
	health = minf(health + amount, max_health)
	health_changed.emit(health, max_health)


func take_damage(amount: float) -> void:
	# Во время поглощения и рывка вампир неуязвим.
	if is_dead or _absorbing or _dash_timer > 0.0:
		return
	health = maxf(health - amount, 0.0)
	model.flash()
	damaged.emit()
	health_changed.emit(health, max_health)
	if health <= 0.0:
		is_dead = true
		model.kneeling = true
		died.emit()


# --- Вспомогательное ---

func _camera_forward() -> Vector3:
	return Vector3.FORWARD.rotated(Vector3.UP, pivot.rotation.y)


## Точка в мире под прицелом.
func _aim_point() -> Vector3:
	var from := camera.global_position
	var dir := -camera.global_basis.z
	# Пропускаем всё, что между камерой и героем.
	from += dir * (arm.get_hit_length() + 0.5)
	var to := from + dir * 80.0
	var query := PhysicsRayQueryParameters3D.create(from, to, 1 | ENEMY_LAYER)
	var hit := get_world_3d().direct_space_state.intersect_ray(query)
	return to if hit.is_empty() else hit.position


func _face(dir: Vector3, weight: float) -> void:
	model.rotation.y = lerp_angle(model.rotation.y, atan2(-dir.x, -dir.z), clampf(weight, 0.0, 1.0))
