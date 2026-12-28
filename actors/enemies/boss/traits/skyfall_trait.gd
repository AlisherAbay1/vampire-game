class_name SkyfallTrait
extends BossTrait
## Кара небес: когда у босса остаётся половина здоровья, с неба без конца бьёт туда,
## куда бежит вампир. Останавливаться нельзя, но и бежать по прямой тоже.

const SHARE := 0.5
const GAP := 1.5
const DAMAGE := 15.0
const RADIUS := 2.2
const DELAY := 1.0
## На сколько секунд вперёд целится.
const LEAD := 0.8

var _wait := GAP


func title() -> String:
	return "Кара небес"


func _physics_process(delta: float) -> void:
	_wait -= delta
	if _wait > 0.0 or boss.health.share() > SHARE or not is_awake():
		return
	_wait = GAP
	var prey := boss.target
	var circle := Hazard.new()
	circle.radius = RADIUS
	circle.delay = DELAY
	circle.color = boss.data.color
	circle.look = Hazard.Look.LIGHTNING
	circle.hit = blow(DAMAGE)
	var ahead := Vector3(prey.velocity.x, 0, prey.velocity.z) * LEAD
	circle.place(boss.get_parent(), prey.global_position + ahead)
