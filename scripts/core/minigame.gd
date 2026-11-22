## 미니게임 3개 (v11 C7): 짐 싣기 퍼즐, 지름길 찾기, 중고 부품 복권. 안 해도 손해 없음, 하면 보너스.
## 화면 없이 돌아가는 계산 코드. (scripts/core 규칙) 퍼즐 판·복권 굴리기는 이 파일에만. 화면은 이 함수들만 부른다.
## 껍데기: 이름·모양만. 구현은 C7 다음 커밋.
extends RefCounted

const Balance = preload("res://scripts/core/balance.gd")
const GameState = preload("res://scripts/core/game_state.gd")


## 짐 싣기 퍼즐을 지금 할 수 있나 (켜 둔 시간 기준 쿨타임)
static func load_ready(_state: GameState, _b: Balance) -> bool:
	return false


## 짐 싣기 쿨타임 남은 초 (0 = 지금 가능)
static func load_wait(_state: GameState, _b: Balance) -> float:
	return 0.0


## { "w": int, "h": int, "pieces": [ [Vector2i…] … ] } 조각 칸은 조각 왼쪽 위 기준. 다 놓으면 딱 차는 판
static func load_puzzle(_b: Balance, _seed: int) -> Dictionary:
	return { "w": 0, "h": 0, "pieces": [] }


## placed = 조각 번호 → 놓은 자리(Vector2i, 왼쪽 위 칸). 채운 칸 ÷ 전체 칸 (0~1)
static func load_score(_puzzle: Dictionary, _placed: Dictionary) -> float:
	return 0.0


## 쿨타임 시작 + 다음 laps 바퀴 적재량 +bonus
static func apply_load(_state: GameState, _b: Balance, _score: float) -> Dictionary:
	return { "laps": 0, "bonus": 0.0 }


## { "start": Vector2i, "points": [Vector2i…] }
static func route_puzzle(_b: Balance, _seed: int) -> Dictionary:
	return { "start": Vector2i.ZERO, "points": [] }


## order(집 번호 순서)대로 돈 길이 (가로+세로, 출발점으로 안 돌아옴)
static func route_len(_puzzle: Dictionary, _order: Array) -> int:
	return 0


## 가장 짧은 길이
static func route_best(_puzzle: Dictionary) -> int:
	return 0


## 급송을 받은 뒤 아직 지름길 찾기를 안 했나
static func route_ready(_state: GameState) -> bool:
	return false


## 그 급송 보상에 곱할 배수 (1.0 이상)
static func apply_route(_state: GameState, _b: Balance, _puzzle: Dictionary, _order: Array) -> float:
	return 1.0


## 중고 부품상이 온 날, 그 방문에 아직 안 긁었나
static func scratch_ready(_state: GameState, _b: Balance) -> bool:
	return false


## 복권 3장의 상 [ { "kind", "amount" } ×3 ]
static func scratch_cards(_state: GameState, _b: Balance, _rng: RandomNumberGenerator) -> Array:
	return []


## 고른 상을 줌 { "kind", "amount" }. 못 주면 {}
static func apply_scratch(_state: GameState, _b: Balance, _cards: Array, _pick: int) -> Dictionary:
	return {}
