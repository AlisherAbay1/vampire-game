class_name Projectile
extends Node3D
## Огненный шар. Летит прямо и взрывается от первого попадания.

const WORLD_LAYER := 1
const PLAYER_LAYER := 2
const ENEMY_LAYER := 4

var velocity := Vector3.ZERO
var damage := 10.0
var radius := 0.0
var from_player := false
var _life := 4.0


static func launch(parent: Node, from: Vector3, dir: Vector3, speed: float, dmg: float, blast: float, by_player: bool) -> Projectile:
	var p := Projectile.new()
	p.velocity = dir.normalized() * speed
	p.damage = dmg
	p.radius = blast
	p.from_player = by_player
	parent.add_child(p)
	p.global_position = from
	return p


func _ready() -> void:
	var color: Color = Powers.DATA[Powers.FIRE].color
	var ball := MeshInstance3D.new()
	var mesh := SphereMesh.new()
	mesh.radius = 0.28 if from_player else 0.2
	mesh.height = mesh.radius * 2.0
	ball.mesh = mesh
	ball.material_override = Fx.glow_material(color, 5.0)
	add_child(ball)
	var light := OmniLight3D.new()
	light.light_color = color
	light.light_energy = 2.0
	light.omni_range = 6.0
	add_child(light)


func _physics_process(delta: float) -> void:
	_life -= delta
	if _life <= 0.0:
		queue_free()
		return
	var next := global_position + velocity * delta
	var mask := WORLD_LAYER | (ENEMY_LAYER if from_player else PLAYER_LAYER)
	var query := PhysicsRayQueryParameters3D.create(global_position, next, mask)
	query.hit_from_inside = true
	var hit := get_world_3d().direct_space_state.intersect_ray(query)
	if hit.is_empty():
		global_position = next
		return
	_explode(global_position if hit.normal == Vector3.ZERO else hit.position, hit.collider)


func _explode(pos: Vector3, collider: Object) -> void:
	Fx.burst(get_parent(), pos, Powers.DATA[Powers.FIRE].color, maxf(radius, 0.9))
	if from_player:
		for enemy: Enemy in get_tree().get_nodes_in_group("enemies"):
			var center := enemy.global_position + Vector3.UP
			if enemy == collider or center.distance_to(pos) <= radius:
				enemy.take_damage(damage, (center - pos).normalized() * 6.0)
	elif collider is Player:
		collider.take_damage(damage)
	queue_free()
