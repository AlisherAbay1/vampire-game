class_name VolcanoWork
extends Working
## Жерло: под прицелом вырастает гора и сама закидывает врагов тем, из чего сделана.

const PAUSE := 0.28
const FLIGHT := 0.8
const HEIGHT := 2.4

var _cone: Node3D
var _pause := 0.5
var _count := 0


func _begin() -> void:
	global_position = ground(context.landing_point(spec.reach))
	_cone = Node3D.new()
	add_child(_cone)
	var stone := FxMaterials.stone(color().lerp(Color(0.2, 0.17, 0.16), 0.75))
	var slope := Fx.part(_cone, _slope_mesh(), stone)
	slope.position.y = HEIGHT * 0.5
	var glow := FxMaterials.glow(accent(), 1.6)
	for i in 7:
		var angle := TAU * i / 7.0
		var out := Vector3(cos(angle), 0, sin(angle))
		var crag := Fx.part(_cone, FxMaterials.spike(), stone)
		crag.position = out * 1.5 + Vector3.UP * 0.5
		crag.rotation = Vector3(-out.z, 0, out.x) * -0.5
		crag.scale = Vector3(0.9, randf_range(1.2, 2.2), 0.9)
		# Из жерла по склону течёт то, чем оно плюётся.
		var stream := Fx.part(_cone, FxMaterials.box(), glow)
		stream.position = out.rotated(Vector3.UP, 0.4) * 1.18 + Vector3.UP * HEIGHT * 0.55
		stream.rotation = Vector3(0, -angle - 0.4, 0)
		stream.rotate_object_local(Vector3.BACK, 0.42)
		stream.scale = Vector3(0.05, HEIGHT * randf_range(0.6, 1.0), 0.14)
	var mouth := orb(0.55)
	mouth.position.y = HEIGHT
	_cone.add_child(mouth)
	lamp(mouth, 12.0)
	_cone.scale = Vector3(1, 0.02, 1)
	_cone.create_tween().tween_property(_cone, "scale:y", 1.0, 0.35).set_trans(Tween.TRANS_BACK)
	Fx.dust(world(), global_position, 3.0, color())
	EventBus.impact.emit(global_position, 0.6)
	hit_area(global_position, 2.6, 1.0, 14.0)


static func _slope_mesh() -> Mesh:
	return FxMaterials.cached(
		[&"volcano"],
		func() -> Mesh:
			var slope := CylinderMesh.new()
			slope.top_radius = 0.65
			slope.bottom_radius = 1.75
			slope.height = HEIGHT
			slope.radial_segments = 11
			slope.rings = 2
			return slope
	)


func _work(delta: float) -> void:
	_pause -= delta
	# Последняя бомба должна успеть упасть.
	if _pause > 0.0 or spec.duration - age < FLIGHT:
		return
	_pause = PAUSE
	_count += 1
	var near := foes(global_position, spec.reach * 0.6)
	var out := Vector3.FORWARD.rotated(Vector3.UP, randf() * TAU) * randf_range(3.0, 7.0)
	var at := ground(global_position + out)
	if not near.is_empty():
		at = near[_count % near.size()].global_position
	_lob(at)


## Бомба летит дугой и всегда ложится туда, куда брошена.
func _lob(at: Vector3) -> void:
	var index := _count
	var bomb := Node3D.new()
	bomb.add_child(token(0.4, index))
	world().add_child(bomb)
	var from := global_position + Vector3.UP * HEIGHT
	bomb.global_position = from
	world().add_child(Ribbon.create(bomb, color_of(index), 0.12))
	spark(from, 0.8, index)
	var arc := func(share: float) -> void:
		bomb.global_position = from.lerp(at, share) + Vector3.UP * sin(share * PI) * 5.0
	var flight := bomb.create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	flight.tween_method(arc, 0.0, 1.0, FLIGHT)
	flight.tween_callback(_land.bind(at, index))
	flight.tween_callback(bomb.queue_free)


func _land(at: Vector3, index: int) -> void:
	spark(at + Vector3.UP * 0.4, spec.size, index)
	EventBus.impact.emit(at, 0.25)
	hit_area(at, spec.size, 1.0, 7.0)


func _finish() -> void:
	burst(global_position + Vector3.UP, 4.0)
	Fx.dust(world(), global_position, 3.0, color())
