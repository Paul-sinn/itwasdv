## 장거리 의뢰 (v11 C15, 지시서 "장거리 = 가끔 오는 의뢰"): 장거리는 늘 고르는 노선이 아니라 가끔 오는 전화.
## v11 C50 (사용자 2026-11-30 요구사항): 장거리는 주기적으로 오는 특별 보너스. 전화마다 맵은 셔플 백 (한 사이클에 맵마다 한 번, 받든 거절하든·놓치든
##   그 사이클에서 빠짐, 다 나오면 새 사이클, 앞 사이클 마지막 맵 ≠ 새 사이클 첫 맵. state.long_bag·long_last 저장), 운행 시간은 그 맵 hours 중 고르게
##   (state.long_offer_hours), 배수는 그 맵 mult. 받으면 state.long_job·long_hours·long_mult
## v11 C50 돈: 의뢰 동안 내 트럭 배송·팁 돈은 바로 안 들어오고 state.long_bonus에 번 돈 × 배수로 쌓임 (Trip). 운행 시간을 다 채우면 한 번에 받음
##   (세금만 뗌, 오늘 집계·통계도 그때). 포기 ("give_up")·장 넘기기 ("leave")는 실패 = 쌓인 돈 전부 못 받음. 보조 트럭·기업 계약은 평소대로.
##   v11 C59 꺼지면 (끔·튕김) 의뢰는 멈춤: 켰을 때 (Trip.apply_offline → resume) 꺼져 있던 시간이 resume_grace_seconds (1시간) 안이면 이어 가고,
##   넘으면 실패 ("quit"). 멈춘 동안 운행 시간·쌓인 돈 그대로, 내 트럭 꺼 둔 수입 없음
## 내 트럭 엔진 routes.long.unlock_star 이상부터 (v11 C34b 시골도. 전에는 대리점부터), 켜 둔 시간 long_job.every_hours [최소, 최대] 사이 고르게 한 번 전화 →
## [받기] / [거절]. v11 C61 받지 않은 의뢰는 시간 제한 없이 다음 전화가 올 때까지 남음 (그때 놓침 long_call_missed, 벌 없음. ring_minutes 는 처음 울리는
## 시간 = 화면 흔들림만). 의뢰가 남아 있어도 다음 전화 시계는 감. 급송이 울리거나 남아 있는 동안은 다음 전화 시계가 안 감.
## 받으면 내 트럭이 다음 바퀴부터 장거리 (Trip._next_lap_route), 켜 둔 운행 시간 동안 (장거리 바퀴 단가는 주 노선 시간당에 맞춤).
## 끝나거나 실패하면 다음 전화 시간을 새로 뽑음.
## 화면 없이 돌아가는 계산 코드 (scripts/core 규칙). 굴리기(전화 간격)는 이 파일에만.
## 꺼 둔 동안(Trip.apply_offline)에는 tick을 안 불러서 시계가 안 감 (의뢰 시간도 안 흐름. v11 C59 이어 가면 내 트럭 꺼 둔 수익 없음, 실패면 주 노선으로)
extends RefCounted

const Balance = preload("res://scripts/core/balance.gd")
const Enhance = preload("res://scripts/core/enhance.gd")
const GameState = preload("res://scripts/core/game_state.gd")
const Trip = preload("res://scripts/core/trip.gd")


## 의뢰가 올 수 있는 상태 (내 트럭 엔진 ≥ routes.long.unlock_star = Trip.can_long 트럭 0. v11 C34b 시골 +10부터)
static func unlocked(b: Balance, state: GameState) -> bool:
	return Trip.can_long(b, state, 0)


## 켜 둔 dt초만큼 진행. 알림 목록: { "type": "long_call" } 전화 옴, { "type": "long_call_missed" } 안 받은 의뢰가 다음 전화로 바뀜 (v11 C61),
## { "type": "long_done", "bonus": int (쌓인 돈 = 받은 총수입, 번 돈), "pay": int (세금 뗀 내 돈), "id": 의뢰 id } 끝남 (그 돈은 이미 더함). v11 C17 long_call에 "id"
## 같은 알림을 state에도 넣음 (화면은 take_events로 받음. 돌려준 목록은 시뮬·테스트용). dt가 길어도 그사이 일을 차례로 처리
static func tick(state: GameState, b: Balance, dt: float, rng: RandomNumberGenerator) -> Array:
	var out := []
	if not unlocked(b, state):
		state.long_ring = 0.0
		state.long_offer = ""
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
		elif state.rush_ring > 0.0 or state.rush_left > 0:
			break   # 급송이 울리거나 남아 있는 동안은 다음 전화 시계가 안 감
		else:
			var used := minf(left, state.long_next)
			state.long_next -= used
			state.long_ring = maxf(0.0, state.long_ring - used)   # 처음 울리는 시간 (끝나도 의뢰는 남음)
			left -= used
			if state.long_next <= 0.0:
				if ringing(state):   # v11 C61 안 받은 의뢰는 새 전화가 오면 놓침
					out.append({ "type": "long_call_missed" })
				state.long_next = _interval(b, rng)   # 의뢰가 남아 있는 동안에도 다음 전화 시계가 감
				state.long_ring = b.long_ring_seconds
				var j := _pick(b, state, rng)
				state.long_offer = j["id"]
				state.long_offer_hours = j["hours"][mini(floori(Enhance.random01(rng) * j["hours"].size()), j["hours"].size() - 1)]
				out.append({ "type": "long_call", "id": state.long_offer })
	for e: Dictionary in out:
		state.add_event(e)
	return out


## 받을 수 있는 의뢰가 남아 있나 (v11 C61: 울리기 시작한 뒤 다음 전화가 올 때까지. 이름은 그대로)
static func ringing(state: GameState) -> bool:
	return state.long_offer != ""


## 처음 울리는 남은 초 (ring_minutes 에서 줄어 0 = 흔들림 끝. v11 C61 0 이어도 의뢰는 남음 = ringing)
static func ring_left(state: GameState, b: Balance) -> float:
	return state.long_ring


## 받기: 의뢰가 남아 있으면 (뒤늦게여도) 그 의뢰를 시작 (내 트럭 다음 바퀴부터 장거리, 울린 운행 시간·그 맵 배수, v11 C50) → true. 아니면 false
static func accept(state: GameState, b: Balance) -> bool:
	if not ringing(state):
		return false
	var j := _job(b, state.long_offer)
	state.long_ring = 0.0
	state.long_offer = ""
	state.long_hours = maxi(state.long_offer_hours, 1)
	state.long_left = state.long_hours * 3600.0
	state.long_job = j["id"]
	state.long_mult = j["mult"]
	state.long_bonus = 0
	return true


## 거절: 남은 의뢰를 지우고 다음 전화까지 시간을 새로 뽑음 (다음 tick에서). 의뢰가 없으면 아무것도 안 함
static func decline(state: GameState) -> void:
	if ringing(state):
		state.long_ring = 0.0
		state.long_offer = ""
		state.long_next = -1.0


## 울리는 전화의 의뢰 { "id", "hours" (운행 시간), "mult", "est_total", "est_bonus" }. 안 울리면 { }.
## v11 C50 est_total = 지금 시간당 × 운행 시간 × 배수 (성공하면 받을 총수입 어림, 번 돈), est_bonus = 그중 덤 (× (배수 − 1))
static func offer(state: GameState, b: Balance) -> Dictionary:
	if not ringing(state):
		return {}
	var j := _job(b, state.long_offer)
	var base := Trip.hourly_income(b, state, 0) * state.long_offer_hours
	return { "id": j["id"], "hours": state.long_offer_hours, "mult": j["mult"],
			"est_total": roundi(base * j["mult"]), "est_bonus": roundi(base * (j["mult"] - 1.0)) }


## v11 C50 진행 중 의뢰를 끝까지 하면 받을 총수입 어림 (지금 시간당 × 운행 시간 × 배수, 번 돈). 진행 중이 아니면 0
static func est_total(state: GameState, b: Balance) -> int:
	return roundi(Trip.hourly_income(b, state, 0) * state.long_hours * state.long_mult) if active(state) else 0


## v11 C17 진행 중인 의뢰 id (long_job.jobs의 id = 옆 화면 맵). 진행 중이 아니면 "". 껍데기
static func job_id(state: GameState) -> String:
	return state.long_job if active(state) else ""


## 의뢰 진행 중인가
static func active(state: GameState) -> bool:
	return state.long_left > 0.0


## 의뢰가 끝나기까지 남은 켜 둔 초 (진행 중이 아니면 0)
static func left_seconds(state: GameState, b: Balance) -> float:
	return state.long_left


## 지금까지 쌓인 돈 (v11 C50: 의뢰 동안 내 트럭 번 돈 × 배수 = 평소 몫 + 덤, 원. 성공하면 세금을 떼고 한 번에 받음, 실패하면 전부 잃음). 화면 "쌓인 돈"
static func bonus_so_far(state: GameState) -> int:
	return state.long_bonus


## 실패 처리 (reason "quit" = 게임을 끔 / "leave" = 장을 넘김 / v11 C50 "give_up" = [포기]). 진행 중이 아니면 { }.
## 실패면 쌓인 돈 전부를 버리고 (v11 C50: 평소 몫도) 알림 { "type": "long_failed", "reason": reason, "lost": 못 받은 쌓인 돈, "id" }을
## state에 넣고 그 알림을 돌려줌. 다음 전화 시간은 다음 tick에서 새로 뽑음. 화면은 이것을 부른 뒤 저장 → 끔 / Company.advance
static func fail(state: GameState, b: Balance, reason: String) -> Dictionary:
	if not active(state):
		return {}
	var e := { "type": "long_failed", "reason": reason, "lost": state.long_bonus, "id": state.long_job }
	state.long_left = 0.0
	state.long_job = ""
	state.long_bonus = 0
	state.long_hours = 0
	state.long_next = -1.0
	state.add_event(e)
	return e


## v11 C59 켰을 때 (Trip.apply_offline 맨 앞에서): 진행 중 의뢰가 있는 저장 = 꺼지며 멈춘 의뢰. 꺼져 있던 초가 0 ~ resume_grace_seconds 이면
## 멈춘 자리에서 이어 감 (운행 시간·쌓인 돈 그대로, 알림 { "type": "long_resumed", "id", "away": 꺼져 있던 초 }) → true.
## 넘었거나 음수 (시계를 뒤로 돌림) 면 fail("quit") (쌓인 돈 0) → false. 의뢰가 없으면 아무것도 안 하고 false
static func resume(state: GameState, b: Balance, seconds_away: float) -> bool:
	if not active(state):
		return false
	if seconds_away < 0.0 or seconds_away > b.long_resume_grace_seconds:
		fail(state, b, "quit")
		return false
	state.add_event({ "type": "long_resumed", "id": state.long_job, "away": seconds_away })
	return true


## 의뢰 중이라 장 넘기기(도시 진출 등)가 막혔나 (Company.advance·v11 C34b Company.found가 막음. 화면은 "의뢰가 실패합니다" → fail("leave") → advance·found)
static func blocks_advance(state: GameState) -> bool:
	return active(state)


## 의뢰 끝: 쌓인 돈을 내 트럭 번 돈으로 한 번에 받음 (세금만 뗌, Trip과 같은 _split·_earn = 오늘 집계·통계도 지금), 끝낸 수 +1, 다음 전화 시간을 새로 뽑음
static func _finish(state: GameState, b: Balance, rng: RandomNumberGenerator) -> Dictionary:
	var bonus := state.long_bonus
	var parts := Trip._split(b, state, 0, bonus)
	Trip._earn(state, bonus, parts)
	var id := state.long_job
	state.long_left = 0.0
	state.long_job = ""
	state.long_bonus = 0
	state.long_hours = 0
	state.long_jobs += 1
	state.long_next = _interval(b, rng)
	return { "type": "long_done", "bonus": bonus, "pay": parts[2], "id": id }


## v11 C50 셔플 백에서 맵 하나: 비었으면 새 사이클 (전부). 새 사이클 첫 맵은 앞 사이클 마지막 맵이 아니게. 뽑은 맵은 백에서 빼고 long_last로.
## json에서 빠진 id는 백에서 버림
static func _pick(b: Balance, state: GameState, rng: RandomNumberGenerator) -> Dictionary:
	var ids: Array = b.long_jobs.map(func(j): return j["id"])
	state.long_bag = state.long_bag.filter(func(id): return ids.has(id))
	if state.long_bag.is_empty():
		state.long_bag = ids.duplicate()
	var pool: Array = state.long_bag
	if pool.size() == ids.size() and pool.size() > 1:
		pool = pool.filter(func(id): return id != state.long_last)
	var id: String = pool[mini(floori(Enhance.random01(rng) * pool.size()), pool.size() - 1)]
	state.long_bag.erase(id)
	state.long_last = id
	return _job(b, id)


## id의 의뢰 (모르는 id면 목록 첫 것: 옛 저장·json이 바뀐 경우)
static func _job(b: Balance, id: String) -> Dictionary:
	for j: Dictionary in b.long_jobs:
		if j["id"] == id:
			return j
	return b.long_jobs[0]


## 다음 전화까지 켜 둔 초 = every_hours [최소, 최대] 사이 고르게
static func _interval(b: Balance, rng: RandomNumberGenerator) -> float:
	return (b.long_every_min_hours + Enhance.random01(rng) * (b.long_every_max_hours - b.long_every_min_hours)) * 3600.0
