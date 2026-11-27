## 업적 (v8a, v9에서 26개): json achievements, 한 번씩. 조건 = 종류(kind)별 "지금 값 ≥ target". 보상은 랩핑만 (wraps의 achievement: 3개).
## v9 quest_done: 그 업적의 "quest" 퀘스트를 끝냈으면 1 (튜토리얼 완료 tutorial_done → 랩핑 rookie. 어느 퀘스트인지는 json)
## 화면 없이 돌아가는 계산 코드. (scripts/core 규칙) 굴리기 없음. 이름·설명은 번역 파일, 여기는 id만.
## check는 화면이 프레임마다 부름 (이미 넘긴 업적은 다음 check에서 한꺼번에 달성: 옛 저장도 첫 프레임에)
extends RefCounted

const Balance = preload("res://scripts/core/balance.gd")
const GameState = preload("res://scripts/core/game_state.gd")
const Quest = preload("res://scripts/core/quest.gd")
const Setting = preload("res://scripts/core/setting.gd")
const Stats = preload("res://scripts/core/stats.gd")
const Wrap = preload("res://scripts/core/wrap.gd")


## 업적 목록 (json 순서) [{ "id", "kind", "target", "quest" }]
static func all(b) -> Array:
	return b.achievements


static func is_done(state: GameState, id: String) -> bool:
	return state.achievements_done.has(id)


## [지금 값, 목표]. 지금 값은 목표를 넘을 수 있다 (자르지 않음). 모르는 id면 [0, 0]
static func progress(b, state: GameState, id: String) -> Array:
	for a in b.achievements:
		if a["id"] == id:
			return [_value(b, state, a), a["target"]]
	return [0, 0]


## 새로 달성한 업적마다: achievements_done에 넣고, 보상 랩핑이 있으면 가진 랩핑에 (이미 있으면 그대로),
## 알림 { "type": "achievement", "id": id, "wrap": 랩핑 id 또는 "" }. 화면이 프레임마다
static func check(state: GameState, b) -> void:
	for a in b.achievements:
		if is_done(state, a["id"]) or _value(b, state, a) < a["target"]:
			continue
		state.achievements_done.append(a["id"])
		var wrap := Wrap.for_achievement(b, a["id"])
		if wrap != "" and not Wrap.owned(state, wrap):
			state.wraps.append(wrap)
		state.add_event({ "type": "achievement", "id": a["id"], "wrap": wrap })


## 업적 종류별 지금 값
static func _value(b, state: GameState, a: Dictionary) -> int:
	var kind: String = a["kind"]
	match kind:
		"best_star":
			return Stats.best_star(state)
		"destroys":
			return Stats.get_all(state)["destroys"]
		"insured_saves", "master_visits":
			return int(state.stats.get(kind, 0))
		"junk_triples":
			return state.junk_triples.size()
		"rank_first":
			return 1 if state.rank_first_done else 0
		"proto_set":   # v11 C26 한 트럭(보조 트럭도)의 부품이 전부 프로토타입 (최고 등급) → 보상 랩핑 wrap_prototype
			var top := Setting.max_grade(b)
			return 1 if state.trucks.any(func(t): return Setting.part_ids(b).all(func(p): return t.part(p)["grade"] >= top)) else 0
		"quest_done":   # 퀘스트 목록에서 그 퀘스트가 지금 차례보다 앞이면 끝낸 것
			var at := Quest.index_of(b, a["quest"])
			return 1 if at >= 0 and at < state.quest_index else 0
	return Quest.value_of(state, { "kind": kind })   # parcels·setting_grade·setting_rolls·level·agency·helpers·contracts·abilities·upgrades·junk_book
