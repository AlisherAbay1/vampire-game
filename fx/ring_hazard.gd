class_name RingHazard
extends Node3D
## Опасная полоса вокруг середины: земля между двумя кругами светится, потом вспыхивает.
## Внутри и снаружи полосы безопасно.

const SEGMENTS := 48
const HEIGHT := 2.6
const FLARE_TIME := 0.35
const PUFFS := 6

var inner := 3.0
var outer := 6.0
var delay := 1.0
var color := Color.WHITE
var hit: Hit
var against_monsters := false

var _time := 0.0
var _floor: MeshInstance3D
var _paint: StandardMaterial3D


func place(parent: Node, at: Vector3) -> void:
	parent.add_child(self)
	global_position = Surface.below(get_world_3d(), at) + Vector3.UP * 0.09


func _ready() -> void:
	_paint = FxMaterials.glow(Color(color, 0.1), 0.9)
	_paint.cull_mode = BaseMaterial3D.CULL_DISABLED
	_floor = Fx.part(self, _band(inner, outer), _paint)


func _physics_process(delta: float) -> void:
	_time += delta
	_paint.albedo_color.a = lerpf(0.1, 0.5, clampf(_time / delay, 0.0, 1.0))
	if _time >= delay:
		_strike()
		queue_free()


func _strike() -> void:
	_flare()
	hit.source = global_position
	for victim in Targeting.victims(get_tree(), against_monsters):
		var to := victim.global_position - global_position
		var away := Vector2(to.x, to.z).length()
		if absf(to.y) < 2.5 and away > inner - victim.girth() and away < outer + victim.girth():
			victim.take_hit(hit)


## Стена света вырастает из полосы и гаснет.
func _flare() -> void:
	var middle := (inner + outer) * 0.5
	var mat := FxMaterials.glow(Color(color, 0.55), 1.6)
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	var wall := Fx.prop(get_parent(), FxMaterials.tube(), mat, global_position)
	wall.scale = Vector3(middle, 0.1, middle)
	var tween := wall.create_tween().set_parallel()
	tween.tween_property(wall, "scale:y", HEIGHT, FLARE_TIME * 0.5).set_ease(Tween.EASE_OUT)
	tween.tween_property(wall, "position:y", HEIGHT * 0.5, FLARE_TIME * 0.5).as_relative()
	tween.tween_property(mat, "albedo_color:a", 0.0, FLARE_TIME)
	tween.chain().tween_callback(wall.queue_free)
	for i in PUFFS:
		var out := Vector3.FORWARD.rotated(Vector3.UP, TAU * (i + randf()) / PUFFS) * middle
		Puffs.spray(get_parent(), global_position + out, color, 8, 7.0)


## Плоская полоса между двумя кругами.
static func _band(from: float, to: float) -> Mesh:
	return FxMaterials.cached(
		[&"hazard_band", from, to],
		func() -> Mesh:
			var surface := SurfaceTool.new()
			surface.begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
			for i in SEGMENTS + 1:
				var out := Vector3.FORWARD.rotated(Vector3.UP, TAU * i / SEGMENTS)
				for away: float in [from, to]:
					surface.set_normal(Vector3.UP)
					surface.add_vertex(out * away)
			return surface.commit()
	)
