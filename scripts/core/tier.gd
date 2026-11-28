## v11 C38 엔진 구간 보너스 (다듬기 15). 트럭마다 엔진이 구간 단계(json engine.tiers[].star)에 처음 닿으면 그 구간의 덤이 붙는다.
## 단계가 내려가도 남는다 (닿은 최고 단계 TruckState.top_star 기준). 덤은 닿은 구간마다 더한다:
##   cargo = 한 바퀴 기본 적재 +N건 (Trip.cargo, 적재량 %·노선 배수 앞)    income = 그 트럭 배송 단가 × (1 + 합) (Trip._unit)
##   enhance_cut = 그 트럭 엔진 강화비 × (1 − 합) (Economy.enhance_cost)   overboost = 오버부스트 확률 + 합 (Trip.overboost_chance, 큐브 줄 합에 더함)
##   long_job = 글만 (장거리 의뢰는 지금 규칙 그대로, 화면 덤 글용)
## json engine.tiers가 없으면 구간 없음 = 덤 0 (숫자는 사용자 허락 뒤). 화면 없이 도는 계산 코드 (scripts/core 규칙)
extends RefCounted

const Balance = preload("res://scripts/core/balance.gd")
const GameState = preload("res://scripts/core/game_state.gd")
const TruckState = preload("res://scripts/core/truck_state.gd")


## 구간 목록 [{ "star": 단계, 덤 칸: 값 … }] (단계 오름차순, 사본). 비면 구간 없음
static func list(b: Balance) -> Array:
	return b.engine_tiers.duplicate(true)


## 구간 k(0~)의 덤 { 칸: 값 } ("star" 뺌). 화면 덤 글: cargo "적재 +N건", income "수익 +N%", enhance_cut "강화비 −N%",
## overboost "오버부스트 +N%", long_job "장거리 의뢰"
static func perks(b: Balance, k: int) -> Dictionary:
	var d: Dictionary = b.engine_tiers[k].duplicate()
	d.erase("star")
	return d


## 트럭 t가 닿은 최고 단계 (top_star와 지금 단계 중 큰 것: 옛 저장·치트로 단계만 바뀐 것도 셈)
static func top(t: TruckState) -> int:
	return maxi(t.top_star, t.star)


## 트럭 t가 닿은 구간 수 (0 = 아직 없음). 구간 k(0~)는 k < reached면 닿음
static func reached(b: Balance, t: TruckState) -> int:
	var n := 0
	for tier in b.engine_tiers:
		if top(t) >= tier["star"]:
			n += 1
	return n


## 지금 구간 = 닿은 가장 높은 구간의 단계 (없으면 0)
static func current_star(b: Balance, t: TruckState) -> int:
	var n := reached(b, t)
	return b.engine_tiers[n - 1]["star"] if n > 0 else 0


## 다음 구간 단계 (다 닿았거나 구간이 없으면 −1)
static func next_star(b: Balance, t: TruckState) -> int:
	var n := reached(b, t)
	return b.engine_tiers[n]["star"] if n < b.engine_tiers.size() else -1


## 다음 구간까지 남은 단계 = 다음 구간 − 지금 단계 (퍼져 내려간 트럭은 지금 단계부터. 없으면 −1). 정비소 "다음 구간 +15까지 3단계"
static func steps_left(b: Balance, t: TruckState) -> int:
	var nx := next_star(b, t)
	return nx - t.star if nx >= 0 else -1


## 트럭 t의 덤 칸 key 합 (닿은 구간마다 더함, 없으면 0)
static func value(b: Balance, t: TruckState, key: String) -> float:
	var sum := 0.0
	for tier in b.engine_tiers:
		if top(t) >= tier["star"]:
			sum += tier.get(key, 0.0)
	return sum


## 트럭 i 단계가 before에서 올라간 뒤 (Enhance.try_enhance 성공) 부름: 처음 닿은 구간마다 알림 { "type": "tier_reached", "truck": i, "star": 구간 단계 }
## (명장 2단계로 두 구간을 넘으면 둘 다), top_star를 올림. 처음 닿은 구간 단계들을 돌려줌
static func note(state: GameState, b: Balance, i: int, before: int) -> Array:
	var t := state.truck(i)
	var old := maxi(t.top_star, before)
	var got := []
	for tier in b.engine_tiers:
		if old < tier["star"] and t.star >= tier["star"]:
			got.append(tier["star"])
			state.add_event({ "type": "tier_reached", "truck": i, "star": tier["star"] })
	t.top_star = maxi(old, t.star)
	return got
