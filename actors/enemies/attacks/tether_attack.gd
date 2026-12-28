class_name TetherAttack
extends EnemyAttack
## Кровавая нить: пока жертва близко и на виду, враг тянет из неё жизнь и лечится.
## Нить рвётся, если отбежать, спрятаться за стену или оглушить врага.

@export var duration := 4.0
@export var tick := 0.4
## Дальше этого нить рвётся.
@export var leash := 14.0
## Сколько своего здоровья враг возвращает с каждым глотком.
@export var healing := 0.015
@export var width := 0.14


func sound() -> StringName:
	return &"absorb"


func strike(enemy: Enemy) -> void:
	var victim := enemy.target
	var thread := Beam.new()
	thread.duration = duration
	thread.width = width
	thread.tick = tick
	thread.color = enemy.data.color
	thread.accent = enemy.data.color.lightened(0.5)
	thread.matter = enemy.data.matter()
	thread.source = func(_time: float) -> PackedVector3Array:
		if not holds(enemy, victim):
			return []
		return [enemy.center(), victim.center() + Vector3.DOWN * 0.35]
	thread.on_tick = func(_from: Vector3, _to: Vector3) -> void:
		if holds(enemy, victim):
			victim.take_hit(hit(enemy))
			enemy.health.heal(enemy.health.maximum * healing)
	enemy.add_child(thread)


func holds(enemy: Enemy, victim: Variant) -> bool:
	if not is_instance_valid(victim) or victim != enemy.target or victim.is_dead():
		return false
	if not enemy.is_vulnerable() or enemy.can_be_absorbed() or enemy.status.is_immobilized():
		return false
	return enemy.senses.target_distance() <= leash and enemy.senses.sees_target()
