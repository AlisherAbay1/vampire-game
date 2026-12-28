class_name TimeLoopWork
extends Working
## Петля Часовщика: несколько секунд время вокруг запоминает себя, а потом отматывается назад.
## Враги возвращаются туда, где стояли, а раны за это время ложатся на них ещё раз. Вампир
## возвращает здоровье и все перезарядки. Если вампир почти погиб, петля смыкается раньше.

const TICK := 0.2
const DIAL := 5.5
## Доля урона, которая повторяется, когда время идёт назад.
const ECHO := 0.8
const REWIND := 0.5
const CLOSE_CALL := 0.3
const CLOCK := preload("res://fx/shaders/clock.gdshader")


class Memory:
	var enemy: Enemy
	var place := Vector3.ZERO
	var health := 0.0


var _dial: ShaderMaterial
var _memories: Dictionary[int, Memory] = {}
var _tick := 0.0
var _best_health := 0.0
var _is_rewinding := false


func _begin() -> void:
	bearer = context.anchor()
	global_position = context.position()
	_dial = FxMaterials.two_color(CLOCK, color(), accent(), 1.4)
	var face := Fx.part(self, FxMaterials.plane(), _dial)
	face.position.y = 0.13
	face.rotation.y = context.caster.rotation.y
	face.scale = Vector3.ONE * minf(DIAL, spec.reach)
	var wave := FxMaterials.energy(color(), 0.9, 0.0)
	Blast.swell(world(), global_position, FxMaterials.ball(), wave, spec.reach * 1.6, 0.8)
	Fx.shockwave(world(), global_position, color(), spec.reach * 0.8, accent())
	_best_health = context.caster.health.current
	_remember()


func _work(delta: float) -> void:
	var left := spec.duration - age
	_dial.set_shader_parameter(&"fade", minf(age * 5.0, 1.0))
	_dial.set_shader_parameter(&"hands", minf(age, left * 4.0) / spec.duration)
	_tick -= delta
	if _tick <= 0.0:
		_tick = TICK
		_remember()
	var health := context.caster.health
	_best_health = maxf(_best_health, health.current)
	if health.share() < CLOSE_CALL and health.current < _best_health * 0.5:
		age = maxf(age, spec.duration - REWIND)
	if left <= REWIND and not _is_rewinding:
		_is_rewinding = true
		var mist := FxMaterials.two_color(FxMaterials.SWIRL, color(), accent(), 1.0)
		mist.set_shader_parameter(&"core", 0.0)
		Blast.swell(world(), global_position, FxMaterials.ball(), mist, spec.reach * 1.4, REWIND)


## Каждого, кто вошёл в петлю, время запоминает таким, каким он вошёл.
func _remember() -> void:
	for enemy in foes(global_position, spec.reach):
		var id := enemy.get_instance_id()
		if id in _memories:
			continue
		var memory := Memory.new()
		memory.enemy = enemy
		memory.place = enemy.global_position
		memory.health = enemy.health.current
		_memories[id] = memory
		if _memories.size() <= spec.amount:
			spark(enemy.center(), 0.6, _memories.size())


func _finish() -> void:
	Fx.shockwave(world(), global_position, color(), spec.reach, accent())
	EventBus.impact.emit(global_position, 0.9)
	var shown := 0
	for memory: Memory in _memories.values():
		if is_instance_valid(memory.enemy) and not memory.enemy.is_dead():
			_rewind(memory, shown < spec.amount, shown)
			shown += 1
	if not context.is_remote():
		_restore_vampire()


func _rewind(memory: Memory, is_shown: bool, index: int) -> void:
	var enemy := memory.enemy
	var loss := maxf(memory.health - enemy.health.current, 0.0)
	if is_shown:
		SpellFx.streak(
			world(), enemy.center(), memory.place + Vector3.UP, color_of(index), 0.1, 0.5
		)
	if enemy is not Boss:
		enemy.global_position = memory.place
	if is_shown:
		spark(enemy.center(), 0.8, index)
	hit(enemy)
	if loss > 0.0 and is_instance_valid(enemy):
		enemy.take_hit(Hit.new(loss * ECHO, Vector3.ZERO, enemy.center()))


func _restore_vampire() -> void:
	var caster := context.caster
	if caster.is_dead():
		return
	caster.health.heal(_best_health - caster.health.current)
	for ability: AbilityInstance in caster.abilities.owned.values():
		if not _is_loop(ability.data):
			ability.refresh()


## Петля не перезаряжает другую петлю, иначе время стояло бы вечно.
func _is_loop(ability: AbilityData) -> bool:
	return context.ability.all_parts().any(
		func(part: StringName) -> bool: return part in ability.all_parts()
	)
