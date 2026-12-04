## 퀘스트 ("다음 할 일"): balance.json quests 목록을 순서대로 하나씩. 조건이 차면 자동으로 끝나고 보상(경험치 + 돈).
## 화면 없이 돌아가는 계산 코드. (scripts/core 규칙) 굴리기 없음. 이름·설명은 번역 파일(QUEST_<ID 대문자>), 여기는 id만.
## 조건 = 종류(kind)별 "지금 값 ≥ target". 이미 넘긴 퀘스트는 차례가 오면 check 한 번에 하나씩 끝난다 (알림이 하나씩 뜨게)
extends RefCounted

const Balance = preload("res://scripts/core/balance.gd")
const Company = preload("res://scripts/core/company.gd")   # v11 C9 "rank" (quest ↔ trip ↔ company 고리)
const Driver = preload("res://scripts/core/driver.gd")
const Gear = preload("res://scripts/core/gear.gd")   # v11 C65 확정 지급 (quest ↔ gear 고리)
const GameState = preload("res://scripts/core/game_state.gd")
const Stats = preload("res://scripts/core/stats.gd")
const TruckState = preload("res://scripts/core/truck_state.gd")


static func count(b: Balance) -> int:
	return b.quests.size()


## 퀘스트 id의 순서 번호 (0부터), 없으면 −1
static func index_of(b: Balance, id: String) -> int:
	for k in b.quests.size():
		if b.quests[k]["id"] == id:
			return k
	return -1


## 지금 차례 퀘스트의 묶음 { id, kind, target, part, xp, money }. 다 끝났으면 {}
static func current(b: Balance, state: GameState) -> Dictionary:
	if state.quest_index >= count(b):
		return {}
	return b.quests[state.quest_index]


## [지금 값, target]. 다 끝났으면 [0, 0]. 지금 값은 target을 넘을 수 있다 (자르지 않음)
static func progress(b: Balance, state: GameState) -> Array:
	var q := current(b, state)
	if q.is_empty():
		return [0, 0]
	return [value_of(state, q, b), q["target"]]


## 지금 차례 퀘스트가 찼으면 보상(돈 + 경험치)을 주고 다음으로 (한 번에 하나). 끝냈으면 true
## 끝에 지금 차례 id를 state.quest_id에 적음 (저장이 순서 대신 id로 차례를 찾게: save.gd)
static func check(state: GameState, b: Balance) -> bool:
	var q := current(b, state)
	var done: bool = not q.is_empty() and value_of(state, q, b) >= q["target"]
	if done:
		_complete(state, b, q)
	note_id(state, b)
	return done


## v11 C63 "세팅 N번 돌리기" 할 일 종류 (돌린 횟수를 셈)
const ROLL_KINDS := ["setting_rolls", "rolls"]


## v11 C63 세팅 돌리기에서 등급이 오름 (Setting.try_roll 이 부름): 지금 할 일이 "세팅 N번 돌리기" (ROLL_KINDS) 면 횟수가 모자라도 바로 완료
## (보상·알림은 check 와 같음). 등급업은 목표보다 좋은 결과이고, 등급이 오르면 돌리는 값이 뛰어서 (스트리트 8만 → 스포츠 160만) 남은 횟수가 막히므로.
## 완료했으면 true. 업적 (같은 kind) 은 그대로 횟수로 셈
static func on_grade_up(state: GameState, b: Balance) -> bool:
	var q := current(b, state)
	if q.is_empty() or not ROLL_KINDS.has(q["kind"]):
		return false
	_complete(state, b, q)
	note_id(state, b)
	return true


## 지금 차례 할 일 q 완료: 다음 차례로, 보상 돈 + 경험치, 알림 quest_done
static func _complete(state: GameState, b: Balance, q: Dictionary) -> void:
	state.quest_index += 1
	state.money += q["money"]
	state.add_event({ "type": "quest_done", "id": q["id"], "xp": q["xp"], "money": q["money"] })
	if q["id"] == b.fusion_gift.get("quest", ""):   # v11 C65 스트리트 적재함 3개 확정 지급 → 드랍 시계 시작
		Gear.give_gift(b, state)
	Driver.add_xp(state, b, q["xp"])


## v11 C20 튜토리얼 진행 { "done", "total" }: 튜토리얼 = 앞에서부터 업적 tutorial_done의 할 일까지 (json achievements[].quest,
## 그 할 일 완료 = rookie 랩핑). done = 끝낸 수 (끝났으면 done == total). 그런 업적이 없으면 { 0, 0 }
static func tutorial_progress(state: GameState, b: Balance) -> Dictionary:
	var total := 0
	for a: Dictionary in b.achievements:
		if a["id"] == "tutorial_done":
			total = index_of(b, a["quest"]) + 1
	return { "done": mini(state.quest_index, total), "total": total }


## v11 C19 화면이 지도 창을 열 때 한 번 (할 일 map_open)
static func note_map_open(state: GameState) -> void:
	state.map_opened = true


## v11 C20 화면이 작은 창으로 켜 둔 동안 seconds만큼 알림 (할 일 small_minutes. 음수는 무시)
static func note_small(state: GameState, seconds: float) -> void:
	state.small_seconds += maxf(seconds, 0.0)


## state.quest_id = 지금 차례 퀘스트 id ("" = 다 끝남), quest_id_at = 지금 번호
static func note_id(state: GameState, b: Balance) -> void:
	state.quest_id = current(b, state).get("id", "")
	state.quest_id_at = state.quest_index


## 퀘스트 종류별 지금 값 (업적도 같은 kind는 이것으로: achievement.gd). "rank"는 b가 있어야 함 (없으면 0)
static func value_of(state: GameState, q: Dictionary, b: Balance = null) -> int:
	match q["kind"]:
		"parcels":
			return state.parcels_total
		"star":
			var top := 0
			for t: TruckState in state.trucks:
				top = maxi(top, t.star)
			return top
		"setting_rolls", "rolls":   # rolls = v11 C20 이름 (같은 값)
			return state.setting_rolls
		"setting_grade":   # 지금 쓰는 등급 (고르기 전 새 상태는 안 셈)
			var top := 0
			for t: TruckState in state.trucks:
				for p in t.settings.values():
					top = maxi(top, p["grade"])
			return top
		"part_rolled":
			return 1 if state.parts_rolled.has(q["part"]) else 0
		"spares_bought":
			return state.spares_bought
		"warehouse":
			return state.warehouse_level
		"night":
			return state.night_level
		"level":
			return state.driver_level
		"agency":   # 창업했나
			return 1 if state.company_stage >= GameState.AGENCY else 0
		"helpers":   # 보조 트럭 수
			return state.trucks.size() - 1
		"long_jobs":   # 끝낸 장거리 의뢰 수 (v11 C15. v7b "장거리로 출발한 바퀴 수"는 뺌)
			return state.long_jobs
		"contracts":   # 맺은 기업 계약 수 (v7b)
			return state.contracts.size()
		"abilities":   # 지금 찍은 능력치 포인트 합 (v9)
			return state.abilities.values().reduce(func(a, x): return a + x, 0)
		"upgrades", "upgrades_bought":   # 물류센터 업그레이드 레벨 합 (v9) = 산 수 (v11 C20 이름)
			return state.depot_upgrades.values().reduce(func(a, x): return a + x, 0)
		"junk_book":   # 잡옵 도감에 채운 칸 수 (v9. 세팅 결과에 처음 뜬 잡옵 = 1)
			return Stats.junk_book_count(state)
		"chapter":   # 지금 장 (v11 C9: 도시 진출 = 3)
			return state.company_stage + 1
		"map_open":   # 지도를 열어 봤나 (v11 C19)
			return 1 if state.map_opened else 0
		"boxes_opened":   # 연 상자 수 (v11 C20)
			return state.boxes_opened
		"tickets_used":   # 돌리기 무료권으로 돌린 수 (v11 C24)
			return state.tickets_used
		"fusions":   # 부품 합성한 수 (v11 C65)
			return state.fusions
		"minigames":   # 끝낸 미니게임 수 (v11 C20)
			return state.minigames
		"small_minutes":   # 작은 창으로 켜 둔 분 (v11 C20, Quest.note_small)
			return floori(state.small_seconds / 60.0)
		"rank":   # 장 part(id)에서 앞지른 라이벌 수 (v11 C9). 지나간 장·1위를 한 적 있는 장은 전부, 아직 안 온 장은 0
			return _beaten(b, state, q["part"])
	return 0   # balance.gd가 모르는 kind를 막으므로 여기 안 옴


## 장 id에서 앞지른 라이벌 수 = 라이벌 수 + 1 − 지금 순위 (지금 그 장일 때). 지나간 장이거나 그 장 1위를 한 적 있으면 라이벌 수, 아직 안 온 장·모르는 id면 0
static func _beaten(b: Balance, state: GameState, id: String) -> int:
	if b == null:
		return 0
	for k in b.chapters.size():
		if b.chapters[k]["id"] != id:
			continue
		var n: int = b.chapters[k]["rivals"].size()
		if state.company_stage > k or state.chapter_firsts.has(k + 1):
			return n
		return n + 1 - Company.rank(b, state) if state.company_stage == k else 0
	return 0
