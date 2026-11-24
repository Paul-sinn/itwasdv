## 장거리 의뢰 (v11 C15, 지시서 "장거리 = 가끔 오는 의뢰"): 장거리는 늘 고르는 노선이 아니라 가끔 오는 전화.
## 대리점 + 내 트럭 엔진 routes.long.unlock_star 이상부터, 켜 둔 시간 long_job.every_hours [최소, 최대] 사이 고르게 한 번 전화 →
## ring_minutes 안에 [받기] / [거절] (안 받으면 사라짐, 벌 없음). 받으면 내 트럭이 다음 바퀴부터 장거리, 켜 둔 long_job.hours 동안
## 시간당 수익 = 그 장 주 노선 × income_mult. 게임을 직접 끄면 실패 (배수 몫만 못 받음). 굴리기(전화 간격)는 이 파일에만.
## 화면 없이 돌아가는 계산 코드 (scripts/core 규칙). 꺼 둔 동안(Trip.apply_offline)에는 tick을 안 불러서 시계가 안 감.
## 껍데기 (C15 껍데기 커밋): 함수 이름·뜻만. 규칙은 C15 ①에서
extends RefCounted

const Balance = preload("res://scripts/core/balance.gd")
const GameState = preload("res://scripts/core/game_state.gd")


## 의뢰가 올 수 있는 상태 (대리점 + 내 트럭 엔진 ≥ routes.long.unlock_star)
static func unlocked(b: Balance, state: GameState) -> bool:
	return false


## 켜 둔 dt초만큼 진행. 알림 목록: { "type": "long_call" } 전화 옴, { "type": "long_call_missed" } 안 받고 끝,
## { "type": "long_done", "bonus": int } 끝남 (배수 몫 합)
static func tick(state: GameState, b: Balance, dt: float, rng: RandomNumberGenerator) -> Array:
	return []


## 전화가 울리는 중인가
static func ringing(state: GameState) -> bool:
	return false


## 전화가 울리는 남은 초 (안 울리면 0)
static func ring_left(state: GameState, b: Balance) -> float:
	return 0.0


## 받기: 울리는 중이면 의뢰 시작 (내 트럭 다음 바퀴부터 장거리) → true. 아니면 false
static func accept(state: GameState, b: Balance) -> bool:
	return false


## 거절: 전화를 끊고 다음 전화까지 시간을 새로 뽑음
static func decline(state: GameState) -> void:
	pass


## 의뢰 진행 중인가
static func active(state: GameState) -> bool:
	return false


## 의뢰가 끝나기까지 남은 켜 둔 초 (진행 중이 아니면 0)
static func left_seconds(state: GameState, b: Balance) -> float:
	return 0.0


## 지금까지 쌓인 배수 몫 (주 노선 수익보다 더 받은 돈, 원)
static func bonus_so_far(state: GameState) -> int:
	return 0


## 실패 처리 (reason "quit" = 게임을 끔 / "leave" = 장을 넘김). 진행 중이 아니면 { }.
## 실패면 알림 { "type": "long_failed", "reason": reason, "lost": 못 받은 배수 몫 }을 state에 넣고 그 알림을 돌려줌
static func fail(state: GameState, b: Balance, reason: String) -> Dictionary:
	return {}


## 의뢰 중이라 장 넘기기(도시 진출 등)가 막혔나
static func blocks_advance(state: GameState) -> bool:
	return false
