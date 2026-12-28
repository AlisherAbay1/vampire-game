class_name SplitterWork
extends Working
## Раскол: ядро взлетает по дуге и при каждом ударе о землю делится на три.
## Осколки сами летят к тем, кто рядом.

const GRAVITY := 22.0
const CHILDREN := 3
const LAST := 2
## Доля удара у каждого поколения и размах его взрыва.
const SHARES: Array[float] = [1.0, 0.55, 0.35]


class Shard:
	var body: Node3D
	var velocity := Vector3.ZERO
	var generation := 0


var _shards: Array[Shard] = []


func _begin() -> void:
	var line := context.launch_line(0.8)
	_spawn(line[0], line[1] * 24.0 + Vector3.UP * 3.5, 0)


func _spawn(at: Vector3, velocity: Vector3, generation: int) -> void:
	var shard := Shard.new()
	shard.body = Node3D.new()
	shard.body.top_level = true
	add_child(shard.body)
	shard.body.global_position = at
	shard.body.add_child(token(0.5 * pow(0.7, generation), generation + _shards.size()))
	add_child(Ribbon.create(shard.body, color_of(generation), 0.22))
	shard.velocity = velocity
	shard.generation = generation
	_shards.append(shard)


func _work(delta: float) -> void:
	for shard: Shard in _shards.duplicate():
		shard.velocity.y -= GRAVITY * delta
		var from := shard.body.global_position
		var to := from + shard.velocity * delta
		var bumped := not foes(to, 0.4).is_empty() and shard.velocity.y < 6.0
		if bumped or is_walled(from, to) or to.y < ground(from).y + 0.15:
			_split(shard)
		else:
			shard.body.global_position = to
			shard.body.rotation += Vector3(5, 3, 0) * delta
	if _shards.is_empty():
		queue_free()


func _split(shard: Shard) -> void:
	var at := shard.body.global_position
	var share := SHARES[shard.generation]
	var radius := spec.size * (0.45 + share * 0.55)
	burst(at, radius)
	EventBus.impact.emit(at, 0.5 * share)
	hit_area(at, radius, share, 6.0)
	shard.body.queue_free()
	_shards.erase(shard)
	if shard.generation >= LAST:
		return
	var prey := foes(at, spec.reach * 0.5)
	for i in CHILDREN:
		var away := Vector3.FORWARD.rotated(Vector3.UP, TAU * (i + randf() * 0.4) / CHILDREN) * 5.0
		if i < prey.size():
			# За время полёта осколок успеет ровно до жертвы.
			away = (prey[i].global_position - at) * GRAVITY / 20.0
			away.y = 0.0
		_spawn(
			at + Vector3.UP * 0.4, away.limit_length(12.0) + Vector3.UP * 10.0, shard.generation + 1
		)
