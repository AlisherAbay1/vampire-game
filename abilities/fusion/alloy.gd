class_name Alloy
## Имена сплавов: чем становится пара стихий. По ним зовут слияния второго и следующих рангов.

const E := AbilityData.Element

const NAMES: Dictionary[Vector2i, String] = {
	Vector2i(E.FIRE, E.WATER): "пара",
	Vector2i(E.FIRE, E.LIGHTNING): "плазмы",
	Vector2i(E.FIRE, E.EARTH): "лавы",
	Vector2i(E.FIRE, E.WIND): "огненного вихря",
	Vector2i(E.FIRE, E.BLOOD): "кипящей крови",
	Vector2i(E.FIRE, E.SHADOW): "чёрного пожара",
	Vector2i(E.FIRE, E.STEEL): "раскалённой стали",
	Vector2i(E.FIRE, E.SPIRIT): "священного огня",
	Vector2i(E.FIRE, E.DEATH): "погребального костра",
	Vector2i(E.WATER, E.LIGHTNING): "шторма",
	Vector2i(E.WATER, E.EARTH): "трясины",
	Vector2i(E.WATER, E.WIND): "бурана",
	Vector2i(E.WATER, E.BLOOD): "багрового льда",
	Vector2i(E.WATER, E.SHADOW): "чёрной воды",
	Vector2i(E.WATER, E.STEEL): "ледяных клинков",
	Vector2i(E.WATER, E.SPIRIT): "живой воды",
	Vector2i(E.WATER, E.DEATH): "гнилой топи",
	Vector2i(E.LIGHTNING, E.EARTH): "громовых скал",
	Vector2i(E.LIGHTNING, E.WIND): "грозового фронта",
	Vector2i(E.LIGHTNING, E.BLOOD): "живого тока",
	Vector2i(E.LIGHTNING, E.SHADOW): "тёмной молнии",
	Vector2i(E.LIGHTNING, E.STEEL): "громоотвода",
	Vector2i(E.LIGHTNING, E.SPIRIT): "небесного суда",
	Vector2i(E.LIGHTNING, E.DEATH): "мёртвого тока",
	Vector2i(E.EARTH, E.WIND): "песчаной бури",
	Vector2i(E.EARTH, E.BLOOD): "кровавых шипов",
	Vector2i(E.EARTH, E.SHADOW): "разлома",
	Vector2i(E.EARTH, E.STEEL): "железного песка",
	Vector2i(E.EARTH, E.SPIRIT): "каменных стражей",
	Vector2i(E.EARTH, E.DEATH): "разверстых могил",
	Vector2i(E.WIND, E.BLOOD): "кровавого вихря",
	Vector2i(E.WIND, E.SHADOW): "шёпота ночи",
	Vector2i(E.WIND, E.STEEL): "режущего ветра",
	Vector2i(E.WIND, E.SPIRIT): "вознесения",
	Vector2i(E.WIND, E.DEATH): "чумного ветра",
	Vector2i(E.BLOOD, E.SHADOW): "ночной охоты",
	Vector2i(E.BLOOD, E.STEEL): "кровопускания",
	Vector2i(E.BLOOD, E.SPIRIT): "дурмана",
	Vector2i(E.BLOOD, E.DEATH): "мертвецкого пира",
	Vector2i(E.SHADOW, E.STEEL): "клинков тени",
	Vector2i(E.SHADOW, E.SPIRIT): "затмения",
	Vector2i(E.SHADOW, E.DEATH): "врат смерти",
	Vector2i(E.STEEL, E.SPIRIT): "клинков света",
	Vector2i(E.STEEL, E.DEATH): "костяных клинков",
	Vector2i(E.SPIRIT, E.DEATH): "суда душ",
}


## Две силы одной стихии остаются собой, а разные получают общее имя.
static func essence(first: AbilityData, second: AbilityData) -> String:
	if first.element == second.element:
		return second.essence
	return NAMES[Vector2i(mini(first.element, second.element), maxi(first.element, second.element))]
