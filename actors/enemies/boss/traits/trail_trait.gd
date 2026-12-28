class_name TrailTrait
extends BossTrait
## Жгучий след: земля горит там, где босс прошёл. Гоняться за ним по кругу не выйдет.

const DAMAGE := 9.0
const STEP := 3.2
const RADIUS := 1.9
const DURATION := 6.0

var _last := Vector3.INF


func title() -> String:
	return "Жгучий след"


func _physics_process(_delta: float) -> void:
	var here := boss.global_position
	if _last == Vector3.INF:
		_last = here
	if here.distance_to(_last) < STEP or not is_awake():
		return
	_burn(_last)
	_last = here


func _burn(at: Vector3) -> void:
	var zone := Zone.new()
	zone.radius = RADIUS
	zone.duration = DURATION
	# Приглушённо: пламя не должно закрывать самого босса.
	zone.color = boss.data.color.darkened(0.6)
	zone.accent = boss.data.color.darkened(0.3)
	zone.matter = Matter.Kind.FIRE
	zone.look = Zone.Look.LAVA
	var hit := blow(DAMAGE)
	zone.on_tick = func(center: Vector3) -> void:
		for victim in Targeting.victims(zone.get_tree(), false):
			var gap := victim.global_position - center
			if Vector2(gap.x, gap.z).length() <= RADIUS + victim.girth() and absf(gap.y) < 1.5:
				hit.source = center
				victim.take_hit(hit)
	zone.place(boss.get_parent(), at)
