## 택배 보관함 (v11 C18, 지시서 "택배 보관함"): 배달하다가 상자가 들어와 보관함에 쌓이고, 열면 돈·큐브 무료권·스페어·잡동사니·랩핑·명장 호출권.
## 상자 3종 (갈색 반송 / 파란 테이프 희귀 / 황금) + 분실물 (돌려주기 / 가지기). 오는 빈도는 json box.kinds.*.per_hour = 배송 1시간에 오는 평균 수
## (켜 둔 1시간 = 1, 꺼 둔 1시간 = 야간 배송팀 비율, 창고 시간까지). 새 게임 첫 갈색은 정해진 내용 (box.first). 숫자는 전부 [초안].
## 화면 없이 돌아가는 계산 코드 (scripts/core 규칙). 상자 굴리기(오기·내용)는 이 파일에만. 세팅 돌리기는 무료권을 먼저 씀 (Setting.try_roll).
## 껍데기 (C18 껍데기 커밋): 함수 이름·뜻만. 규칙은 C18 ①에서
extends RefCounted

const Balance = preload("res://scripts/core/balance.gd")
const GameState = preload("res://scripts/core/game_state.gd")

const KINDS := ["brown", "blue", "gold"]


## 종류별 쌓인 상자 수 { "brown": int, "blue": int, "gold": int }
static func count(state: GameState) -> Dictionary:
	return { "brown": 0, "blue": 0, "gold": 0 }


## 트럭 i 배송 1건마다 (Trip이 부름): 확률로 상자·분실물이 들어옴. 알림 { "type": "box", "kind" } / { "type": "lost_found", "id" } (state)
static func tick_parcel(state: GameState, b: Balance, i: int, rng: RandomNumberGenerator) -> void:
	pass


## 꺼 둔 seconds초 동안 들어온 상자·분실물 (야간 배송팀 비율 × 창고 시간까지). 화면이 Trip.apply_offline 뒤에 부름.
## 돌려줌 { "brown": n, "blue": n, "gold": n, "lost": 0/1 }
static func apply_offline(state: GameState, b: Balance, seconds: float, rng: RandomNumberGenerator) -> Dictionary:
	return {}


## kind 상자 하나 열기 (가장 오래된 것). 내용을 상태에 넣고 { "kind", "items": [ { "type": "money"|"ticket"|"spare"|"junk"|"wrap"|"master_call",
## "amount": int, "id": String } ] }. 그 종류가 없으면 { }
static func open(state: GameState, b: Balance, kind: String, rng: RandomNumberGenerator) -> Dictionary:
	return {}


## 쌓인 상자를 다 열기 (들어온 순서). open 결과 목록
static func open_all(state: GameState, b: Balance, rng: RandomNumberGenerator) -> Array:
	return []


## 자동 열기 설정 (켜면 들어오는 대로 열림)
static func auto_open(state: GameState) -> bool:
	return false


static func set_auto_open(state: GameState, on: bool) -> void:
	pass


## 주운 분실물이 기다리는 중인가 ([돌려주기] / [가지기])
static func lost_pending(state: GameState) -> bool:
	return false


## 분실물 돌려주기: 돈 (시간당 × return_minutes) + 경험치. { "money", "xp" }. 없으면 { }
static func lost_return(state: GameState, b: Balance) -> Dictionary:
	return {}


## 분실물 가지기: 도감에. { "id", "new": bool }. 없으면 { }
static func lost_keep(state: GameState, b: Balance) -> Dictionary:
	return {}


## 큐브 무료권 수 (세팅 돌리기 1번 = 1장, 등급과 상관없이)
static func tickets(state: GameState) -> int:
	return 0
