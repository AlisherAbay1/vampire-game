class_name WorldHarm
## Урон от самого места: гейзера, поезда, щупальца. Врага любой силы он ранит на долю здоровья,
## поэтому заманить к нему толпу выгодно и в начале забега, и в конце.

const BOSS_SHARE := 0.07


## share: какую долю здоровья теряет враг. Босс теряет от неё малую часть.
static func strike(actor: Actor, share: float, damage: float, push: Vector3, from: Vector3) -> void:
	var harm := damage
	if actor is Enemy:
		harm = (actor as Enemy).health.maximum * share * (BOSS_SHARE if actor is Boss else 1.0)
	if harm > 0.0:
		actor.take_hit(Hit.new(harm, push, from))


## Всех в круге на земле.
static func burst(
	tree: SceneTree, at: Vector3, radius: float, share: float, damage: float, push: Vector3
) -> void:
	for actor in everyone(tree):
		var to := actor.global_position - at
		if absf(to.y) < 3.0 and Vector2(to.x, to.z).length() < radius + actor.girth():
			strike(actor, share, damage, push, at)


## Вампир, его слуги и вся толпа: место никого не щадит.
static func everyone(tree: SceneTree) -> Array[Actor]:
	var actors := Targeting.victims(tree, false)
	actors.append_array(Targeting.all(tree))
	return actors
