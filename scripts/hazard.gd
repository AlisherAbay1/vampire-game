class_name Hazard
extends Node3D
## Опасное место на земле: круг предупреждает, затем туда бьёт атака.
## От неё можно убежать.

var radius := 2.0
var delay := 0.8
var damage := 10.0
var color := Color.WHITE
var lightning := false

var _time := 0.0
var _fill: MeshInstance3D


static func warn(parent: Node, pos: Vector3, reach: float, wait: float, dmg: float, tint: Color, bolt := false) -> Hazard:
	var hazard := Hazard.new()
	hazard.radius = reach
	hazard.delay = wait
	hazard.damage = dmg
	hazard.color = tint
	hazard.lightning = bolt
	parent.add_child(hazard)
	hazard.global_position = Vector3(pos.x, 0.08, pos.z)
	return hazard


func _ready() -> void:
	var ring := MeshInstance3D.new()
	var torus := TorusMesh.new()
	torus.inner_radius = radius * 0.93
	torus.outer_radius = radius
	ring.mesh = torus
	ring.scale.y = 0.3
	ring.material_override = Fx.glow_material(color, 3.0)
	add_child(ring)
	_fill = MeshInstance3D.new()
	var disk := CylinderMesh.new()
	disk.top_radius = radius
	disk.bottom_radius = radius
	disk.height = 0.02
	_fill.mesh = disk
	_fill.material_override = Fx.glow_material(Color(color, 0.3), 0.8)
	_fill.scale = Vector3(0.05, 1, 0.05)
	add_child(_fill)


func _physics_process(delta: float) -> void:
	_time += delta
	var share := clampf(_time / delay, 0.05, 1.0)
	_fill.scale = Vector3(share, 1, share)
	if _time < delay:
		return
	if lightning:
		Fx.bolt(get_parent(), global_position + Vector3.UP * 26.0, global_position, color, 0.16, 0.35)
	if damage > 0.0:
		Fx.burst(get_parent(), global_position + Vector3.UP * 0.5, color, radius)
		var player: Player = get_tree().get_first_node_in_group("player")
		var to := player.global_position - global_position
		if to.y < 2.5 and Vector2(to.x, to.z).length() <= radius + 0.3:
			player.take_damage(damage, global_position)
	queue_free()
