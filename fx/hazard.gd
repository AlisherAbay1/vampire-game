class_name Hazard
extends Node3D
## Опасное место на земле: круг предупреждает, затем туда бьёт атака.

## Что вырывается из круга вместе с ударом.
enum Look { BURST, LIGHTNING, SPIKES, CORN, POPCORN, BEER }

var radius := 2.0
var delay := 0.8
var color := Color.WHITE
var look := Look.BURST
## Чем бьёт. Без него круг только предупреждает.
var hit: Hit
## Бьёт монстров, а не вампира и его слуг.
var against_monsters := false

var _time := 0.0
var _fill: MeshInstance3D


func place(parent: Node, at: Vector3) -> void:
	parent.add_child(self)
	global_position = Surface.below(get_world_3d(), at) + Vector3.UP * 0.08


func _ready() -> void:
	var ring := MeshInstance3D.new()
	var torus := TorusMesh.new()
	torus.inner_radius = radius * 0.93
	torus.outer_radius = radius
	ring.mesh = torus
	ring.scale.y = 0.3
	ring.material_override = FxMaterials.glow(color, 3.0)
	add_child(ring)
	_fill = MeshInstance3D.new()
	var disk := CylinderMesh.new()
	disk.top_radius = radius
	disk.bottom_radius = radius
	disk.height = 0.02
	_fill.mesh = disk
	_fill.material_override = FxMaterials.glow(Color(color, 0.3), 0.8)
	_fill.scale = Vector3(0.05, 1, 0.05)
	add_child(_fill)


func _physics_process(delta: float) -> void:
	_time += delta
	var share := clampf(_time / delay, 0.05, 1.0)
	_fill.scale = Vector3(share, 1, share)
	if _time >= delay:
		_strike()
		queue_free()


func _strike() -> void:
	_erupt()
	if hit == null:
		return
	Fx.burst(get_parent(), global_position + Vector3.UP * 0.5, color, radius)
	EventBus.impact.emit(global_position, clampf(radius * 0.14, 0.25, 0.8))
	hit.source = global_position
	for victim in Targeting.victims(get_tree(), against_monsters):
		var to := victim.global_position - global_position
		if absf(to.y) < 2.5 and Vector2(to.x, to.z).length() <= radius + 0.3 + victim.girth():
			victim.take_hit(hit)


func _erupt() -> void:
	match look:
		Look.LIGHTNING:
			var sky := global_position + Vector3.UP * 26.0
			Lightning.strike(get_parent(), sky, global_position, color, 0.16, 0.35)
		Look.SPIKES:
			SpellFx.spikes(get_parent(), global_position, color, radius)
		Look.CORN:
			CornFx.stalks(get_parent(), global_position, radius)
		Look.POPCORN:
			CornFx.popcorn(get_parent(), global_position, radius)
		Look.BEER:
			BeerFx.splash(get_parent(), global_position + Vector3.UP * 0.5, radius)
