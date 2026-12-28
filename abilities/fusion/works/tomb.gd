class_name TombWork
extends Working
## Гробница: вокруг прицела встают плиты, сходятся и давят всех, кто внутри.

const HEIGHT := 3.6
const RISE := 0.3

var _slabs: Array[Node3D] = []


func _begin() -> void:
	global_position = ground(context.landing_point(spec.reach))
	for i in spec.amount:
		var slab := Node3D.new()
		add_child(slab)
		_dress(slab, i)
		_slabs.append(slab)
	Fx.runes(
		world(), global_position + Vector3.UP * 0.1, color(), accent(), spec.size, spec.duration
	)
	Fx.dust(world(), global_position, spec.size, color())
	EventBus.impact.emit(global_position, 0.4)


func _dress(slab: Node3D, index: int) -> void:
	var width := TAU * spec.size / spec.amount
	# Плита, которая встала у самых глаз, тает: вампир видит, что внутри.
	var paint: Material = FxMaterials.clear_of_eyes(
		FxMaterials.stone(color_of(index).lerp(Color(0.3, 0.27, 0.25), 0.75))
	)
	if matter_of(index) == Matter.Kind.ICE or matter_of(index) == Matter.Kind.WATER:
		paint = FxMaterials.ice(color_of(index))
	var plate := Fx.part(slab, FxMaterials.box(), paint)
	plate.scale = Vector3(width * 0.95, HEIGHT, 0.45)
	plate.position.y = HEIGHT * 0.5
	# Руны на внутренней стороне светятся второй природой.
	for i in 3:
		var glow := FxMaterials.clear_of_eyes(FxMaterials.glow(color_of(index + 1), 1.6))
		var rune := Fx.part(slab, FxMaterials.box(), glow)
		rune.scale = Vector3(width * randf_range(0.15, 0.4), 0.08, 0.05)
		rune.position = Vector3(randf_range(-0.2, 0.2) * width, 0.9 + i * 0.8, 0.25)


func _work(_delta: float) -> void:
	var risen := minf(age / RISE, 1.0)
	var closing := smoothstep(0.35, 1.0, age / spec.duration)
	var radius := lerpf(spec.size, spec.size * 0.22, closing * closing)
	for i in _slabs.size():
		var out := Vector3(sin(TAU * i / _slabs.size()), 0, cos(TAU * i / _slabs.size()))
		_slabs[i].position = out * radius + Vector3.DOWN * HEIGHT * (1.0 - risen)
		_slabs[i].rotation = Vector3(closing * 0.5, atan2(-out.x, -out.z), 0)
	for enemy in foes(global_position, spec.size + 0.4):
		var to := enemy.global_position - global_position
		to.y = 0.0
		if to.length() > radius - 0.8 and enemy.gap_to(global_position) < spec.size:
			# Плита толкает внутрь и бьёт.
			enemy.mover.push(-to.normalized() * 8.0)
			graze(enemy, 0.5, -to.normalized() * 8.0, 0.4)


func _finish() -> void:
	burst(global_position + Vector3.UP, spec.size)
	Fx.shockwave(world(), global_position, accent(), spec.size * 1.4, color())
	Fx.dust(world(), global_position, spec.size, color())
	EventBus.impact.emit(global_position, 0.9)
	hit_area(global_position, spec.size, 3.0, 14.0)
