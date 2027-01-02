class_name DistrictData
extends Resource
## Район места: где горит его печать, каким испытанием её ломают и что за это дают.

enum Kind { HOLD, NESTS, HUNT, CHASE, RESCUE, FEAST }

## Как испытание называется, пока игрок решает, куда идти.
const TRIALS: Dictionary[Kind, String] = {
	Kind.HOLD: "удержать круг",
	Kind.NESTS: "погасить маяки",
	Kind.HUNT: "убить наместника",
	Kind.CHASE: "поймать огни",
	Kind.RESCUE: "спасти сородича",
	Kind.FEAST: "напоить печать",
}

@export var title := ""
## Перекрёсток с печатью: какая улица с запада и какая с севера, 1 первая.
@export var crossing := Vector2i.ONE
@export var trial := Kind.HOLD
@export var boon: BoonData


func trial_title() -> String:
	return TRIALS[trial]
