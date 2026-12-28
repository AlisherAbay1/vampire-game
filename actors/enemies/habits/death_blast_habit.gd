class_name DeathBlastHabit
extends Habit
## Пороховая бочка: убитый взрывается и ранит всех вокруг, своих тоже.
## Поглощённый не взрывается.

const DAMAGE := 34.0
## Своим достаётся больше: у монстров больше здоровья.
const DAMAGE_TO_MONSTERS := 260.0
const RADIUS := 4.6
const FUSE := 0.9


func title() -> String:
	return "Взрывается"


func on_defeat(absorbed: bool) -> void:
	if absorbed:
		return
	_light(DAMAGE, false)
	_light(DAMAGE_TO_MONSTERS, true)


func _light(damage: float, against_monsters: bool) -> void:
	var circle := Hazard.new()
	circle.radius = RADIUS
	circle.delay = FUSE
	circle.color = body.data.color
	circle.hit = Hit.new(damage, Vector3.UP * 4.0)
	circle.against_monsters = against_monsters
	circle.place(body.get_parent(), body.global_position)
