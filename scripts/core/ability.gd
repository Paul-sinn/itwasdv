## 기사 능력치 (v5b): 상하차 속도·친절·협상·노하우·정비 지식에 포인트를 찍고 초기화한다.
## 화면 없이 돌아가는 계산 코드. (scripts/core 규칙) 굴리기 없음.
## 포인트 = 기사의 ability_points (받은 합, 찍어도 안 줄어듦). 찍은 것은 기사의 abilities { id: 포인트 }.
## v11 C56 기사 i (Driver.of): 0 = 내 기사 (GameState 칸, i를 안 주면 이것), 1~ = 그 보조 트럭 기사 (TruckState 칸).
##   보조 트럭 기사는 도시를 연 뒤 (company_stage >= CITY) 에만 찍음 (unlocked). 포인트는 그 전에도 쌓임.
## 효과를 쓰는 곳은 trip.gd (트럭 i에는 그 트럭 기사 값): 상하차 → 정차 시간, 협상 → 단가, 친절 → 팁 확률,
## 노하우 → 꺼둔 동안 경험치, 정비 지식 → 스페어 드랍 확률. 기업 계약 협상 (contract.gd) 은 내 기사. 능력치 이름은 번역 파일에 (여기서는 id만).
extends RefCounted

const Balance = preload("res://scripts/core/balance.gd")
const Driver = preload("res://scripts/core/driver.gd")
const GameState = preload("res://scripts/core/game_state.gd")


## 능력치 id들 (json 순서. ["unload", "kind", "nego", "knowhow", "mech"])
static func ids(b: Balance) -> Array[String]:
	return b.ability_ids.duplicate()


## 기사 i가 그 능력치에 찍은 포인트 (안 찍었으면 0)
static func points(state: GameState, id: String, i: int = 0) -> int:
	return int(Driver.of(state, i).abilities.get(id, 0))


static func max_points(b: Balance, id: String) -> int:
	return b.abilities[id]["max_points"]


## 기사 i의 지금 효과 = 포인트 × per_point (예: 협상 7 → 0.07). 모르는 id면 0
static func value(b: Balance, state: GameState, id: String, i: int = 0) -> float:
	if not b.abilities.has(id):
		return 0.0
	return points(state, id, i) * b.abilities[id]["per_point"]


## 기사 i의 남은 포인트 = 받은 포인트 − 찍은 합
static func points_left(state: GameState, i: int = 0) -> int:
	var w = Driver.of(state, i)
	var used := 0
	for id in w.abilities:
		used += int(w.abilities[id])
	return w.ability_points - used


## v11 C56 기사 i의 능력치를 지금 찍을 수 있는 때인가: 내 기사는 늘, 보조 트럭 기사는 도시를 연 뒤 (화면 "도시에 진출하면 열려요")
static func unlocked(state: GameState, i: int = 0) -> bool:
	return i == 0 or state.company_stage >= GameState.CITY


## 1포인트 더 찍을 수 있나: 열림, 아는 능력치, 최대 아님, 남은 포인트 있음
static func can_add(b: Balance, state: GameState, id: String, i: int = 0) -> bool:
	return unlocked(state, i) and b.abilities.has(id) and points(state, id, i) < max_points(b, id) and points_left(state, i) > 0


## 1포인트 찍음. 못 찍으면 아무것도 안 하고 false
static func add(b: Balance, state: GameState, id: String, i: int = 0) -> bool:
	if not can_add(b, state, id, i):
		return false
	Driver.of(state, i).abilities[id] = points(state, id, i) + 1
	return true


## 기사 i 전부 0 (포인트는 그대로라 전부 돌려받음). 무료, 횟수 제한 없음
static func reset(state: GameState, i: int = 0) -> void:
	Driver.of(state, i).abilities.clear()
