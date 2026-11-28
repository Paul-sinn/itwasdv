## 장거리 의뢰 (v11 C15, 지시서 "장거리 = 가끔 오는 의뢰"): 장거리는 늘 고르는 노선이 아니라 가끔 오는 전화.
## v11 C17: 전화마다 의뢰가 랜덤 (long_job.jobs에서 무게로 하나: 지역 id·켜 둔 시간·배수). 받으면 그 의뢰의 시간·배수 (state.long_job·long_mult)
## 내 트럭 엔진 routes.long.unlock_star 이상부터 (v11 C34b 시골도. 전에는 대리점부터), 켜 둔 시간 long_job.every_hours [최소, 최대] 사이 고르게 한 번 전화 →
## ring_minutes 안에 [받기] / [거절] (안 받으면 사라짐, 벌 없음). 급송이 울리거나 남아 있는 동안은 다음 전화 시계가 안 감.
## 받으면 내 트럭이 다음 바퀴부터 장거리 (Trip._next_lap_route), 켜 둔 long_job.hours 동안. 그동안 내 트럭 배송은 주 노선 시간당 수익(×1)을
## 바로 받고 (Trip: 장거리 바퀴 단가를 주 노선 시간당에 맞춤), 배수 몫(번 돈 × (income_mult − 1))은 state.long_bonus에 쌓였다가 끝나면 받음.
## 실패(fail: 게임을 직접 끔 "quit" / 장을 넘김 "leave" = 도시 진출·v11 C34b 창업)면 쌓인 배수 몫만 못 받음. 끝나거나 실패하면 다음 전화 시간을 새로 뽑음.
## 화면 없이 돌아가는 계산 코드 (scripts/core 규칙). 굴리기(전화 간격)는 이 파일에만.
## 꺼 둔 동안(Trip.apply_offline)에는 tick을 안 불러서 시계가 안 감 (의뢰 시간도 안 흐름. 꺼 둔 수익은 주 노선으로)
extends RefCounted

const Balance = preload("res://scripts/core/balance.gd")
const Enhance = preload("res://scripts/core/enhance.gd")
const GameState = preload("res://scripts/core/game_state.gd")
const Trip = preload("res://scripts/core/trip.gd")


## 의뢰가 올 수 있는 상태 (내 트럭 엔진 ≥ routes.long.unlock_star = Trip.can_long 트럭 0. v11 C34b 시골 +10부터)
static func unlocked(b: Balance, state: GameState) -> bool:
	return Trip.can_long(b, state, 0)


## 켜 둔 dt초만큼 진행. 알림 목록: { "type": "long_call" } 전화 옴, { "type": "long_call_missed" } 안 받고 끝,
## { "type": "long_done", "bonus": int (배수 몫 번 돈), "pay": int (세금 뗀 내 돈), "id": 의뢰 id } 끝남 (그 돈은 이미 더함). v11 C17 long_call에 "id"
## 같은 알림을 state에도 넣음 (화면은 take_events로 받음. 돌려준 목록은 시뮬·테스트용). dt가 길어도 그사이 일을 차례로 처리
static func tick(state: GameState, b: Balance, dt: float, rng: RandomNumberGenerator) -> Array:
	var out := []
	if not unlocked(b, state):
		state.long_ring = 0.0
		return out
	if state.long_next < 0.0:
		state.long_next = _interval(b, rng)
	var left := dt
	while left > 0.0:
		if state.long_left > 0.0:
			var used := minf(left, state.long_left)
			state.long_left -= used
			left -= used
			if state.long_left <= 0.0:
				out.append(_finish(state, b, rng))
		elif state.long_ring > 0.0:
			var used := minf(left, state.long_ring)
			state.long_ring -= used
			left -= used
			if state.long_ring <= 0.0:
				state.long_ring = 0.0
				state.long_offer = ""
				state.long_next = _interval(b, rng)
				out.append({ "type": "long_call_missed" })
		elif state.rush_ring > 0.0 or state.rush_left > 0:
			break   # 급송이 울리거나 남아 있는 동안은 다음 전화 시계가 안 감
		else:
			var used := minf(left, state.long_next)
			state.long_next -= used
			left -= used
			if state.long_next <= 0.0:
				state.long_ring = b.long_ring_seconds
				state.long_offer = _pick(b, rng)["id"]
				out.append({ "type": "long_call", "id": state.long_offer })
	for e: Dictionary in out:
		state.add_event(e)
	return out


## 전화가 울리는 중인가
static func ringing(state: GameState) -> bool:
	return state.long_ring > 0.0


## 전화가 울리는 남은 초 (안 울리면 0)
static func ring_left(state: GameState, b: Balance) -> float:
	return state.long_ring


## 받기: 울리는 중이면 지금 울리는 의뢰를 시작 (내 트럭 다음 바퀴부터 장거리, 그 의뢰의 켜 둔 시간·배수, v11 C17) → true. 아니면 false
static func accept(state: GameState, b: Balance) -> bool:
	if not ringing(state):
		return false
	var j := _job(b, state.long_offer)
	state.long_ring = 0.0
	state.long_offer = ""
	state.long_left = j["hours"] * 3600.0
	state.long_job = j["id"]
	state.long_mult = j["mult"]
	state.long_bonus = 0
	return true


## 거절: 전화를 끊고 다음 전화까지 시간을 새로 뽑음 (다음 tick에서). 안 울리면 아무것도 안 함
static func decline(state: GameState) -> void:
	if ringing(state):
		state.long_ring = 0.0
		state.long_offer = ""
		state.long_next = -1.0


## v11 C17 울리는 전화의 의뢰 { "id", "hours", "mult", "est_bonus" } (est_bonus = 지금 시간당으로 끝까지 가면 받을 배수 몫 어림, 번 돈).
## 안 울리면 { }. 껍데기 (C17 껍데기 커밋): 규칙은 C17 ①에서
static func offer(state: GameState, b: Balance) -> Dictionary:
	if not ringing(state):
		return {}
	var j := _job(b, state.long_offer)
	return { "id": j["id"], "hours": j["hours"], "mult": j["mult"],
			"est_bonus": roundi(Trip.hourly_income(b, state, 0) * j["hours"] * (j["mult"] - 1.0)) }


## v11 C17 진행 중인 의뢰 id (long_job.jobs의 id = 옆 화면 맵). 진행 중이 아니면 "". 껍데기
static func job_id(state: GameState) -> String:
	return state.long_job if active(state) else ""


## 의뢰 진행 중인가
static func active(state: GameState) -> bool:
	return state.long_left > 0.0


## 의뢰가 끝나기까지 남은 켜 둔 초 (진행 중이 아니면 0)
static func left_seconds(state: GameState, b: Balance) -> float:
	return state.long_left


## 지금까지 쌓인 배수 몫 (주 노선 수익보다 더 받을 돈, 번 돈 기준 원. 끝나면 세금을 떼고 받음)
static func bonus_so_far(state: GameState) -> int:
	return state.long_bonus


## 실패 처리 (reason "quit" = 게임을 끔 / "leave" = 장을 넘김). 진행 중이 아니면 { }.
## 실패면 쌓인 배수 몫을 버리고(그때까지 받은 ×1 몫은 그대로) 알림 { "type": "long_failed", "reason": reason, "lost": 못 받은 배수 몫 }을
## state에 넣고 그 알림을 돌려줌. 다음 전화 시간은 다음 tick에서 새로 뽑음. 화면은 이것을 부른 뒤 저장 → 끔 / Company.advance
static func fail(state: GameState, b: Balance, reason: String) -> Dictionary:
	if not active(state):
		return {}
	var e := { "type": "long_failed", "reason": reason, "lost": state.long_bonus, "id": state.long_job }
	state.long_left = 0.0
	state.long_job = ""
	state.long_bonus = 0
	state.long_next = -1.0
	state.add_event(e)
	return e


## 의뢰 중이라 장 넘기기(도시 진출 등)가 막혔나 (Company.advance·v11 C34b Company.found가 막음. 화면은 "의뢰가 실패합니다" → fail("leave") → advance·found)
static func blocks_advance(state: GameState) -> bool:
	return active(state)


## 의뢰 끝: 쌓인 배수 몫을 내 트럭 번 돈으로 받음 (세금만 뗌, Trip과 같은 _split·_earn), 끝낸 수 +1, 다음 전화 시간을 새로 뽑음
static func _finish(state: GameState, b: Balance, rng: RandomNumberGenerator) -> Dictionary:
	var bonus := state.long_bonus
	var parts := Trip._split(b, state, 0, bonus)
	Trip._earn(state, bonus, parts)
	var id := state.long_job
	state.long_left = 0.0
	state.long_job = ""
	state.long_bonus = 0
	state.long_jobs += 1
	state.long_next = _interval(b, rng)
	return { "type": "long_done", "bonus": bonus, "pay": parts[2], "id": id }


## 의뢰 목록에서 무게로 하나 (v11 C17)
static func _pick(b: Balance, rng: RandomNumberGenerator) -> Dictionary:
	var total := 0.0
	for j: Dictionary in b.long_jobs:
		total += j["weight"]
	var r := Enhance.random01(rng) * total
	for j: Dictionary in b.long_jobs:
		r -= j["weight"]
		if r < 0.0:
			return j
	return b.long_jobs.back()


## id의 의뢰 (모르는 id면 목록 첫 것: 옛 저장·json이 바뀐 경우)
static func _job(b: Balance, id: String) -> Dictionary:
	for j: Dictionary in b.long_jobs:
		if j["id"] == id:
			return j
	return b.long_jobs[0]


## 다음 전화까지 켜 둔 초 = every_hours [최소, 최대] 사이 고르게
static func _interval(b: Balance, rng: RandomNumberGenerator) -> float:
	return (b.long_every_min_hours + Enhance.random01(rng) * (b.long_every_max_hours - b.long_every_min_hours)) * 3600.0
