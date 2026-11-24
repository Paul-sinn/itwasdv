## v11 U25 확인용 가짜 LongJob (게임·진짜 폴더는 안 씀: 프로젝트 복사본의 scripts/core/long_job.gd 자리에 넣고 check_long_job.gd -- --fake-long).
## C15 껍데기는 빈 구현이라 화면 흐름(전화 → 받기 → 끄기 경고 → 실패·완료)을 미리 돌려 보려고 지시서 규칙을 단순하게 흉내 냄:
## 전화 간격 = every_hours 최소 고정, 보너스 = 켜 둔 1초에 1원, 상태는 저장 안 함 (static). 노선(Trip.route_id)은 모름.
## shortcut: 가짜라 저장 파일·노선은 안 봄, C15 ① 진짜 규칙이 오면 가짜 없이 check_long_job으로 판정
extends RefCounted

const Balance = preload("res://scripts/core/balance.gd")
const GameState = preload("res://scripts/core/game_state.gd")
const Company = preload("res://scripts/core/company.gd")

static var _wait := 0.0   ## 다음 전화까지 지난 켜 둔 초
static var _ring := 0.0   ## 남은 벨 초
static var _left := 0.0   ## 남은 의뢰 초
static var _bonus := 0


static func unlocked(b: Balance, state: GameState) -> bool:
	return Company.stage(state) >= GameState.AGENCY and state.truck(0).star >= int(b.routes["long"]["unlock_star"])


static func tick(state: GameState, b: Balance, dt: float, rng: RandomNumberGenerator) -> Array:
	if not unlocked(b, state) or dt <= 0.0:
		return []
	if _left > 0.0:
		_left -= dt
		_bonus += int(dt)
		if _left > 0.0:
			return []
		_left = 0.0
		_wait = 0.0
		var bonus := _bonus
		_bonus = 0
		return [{ "type": "long_done", "bonus": bonus }]
	if _ring > 0.0:
		_ring -= dt
		if _ring > 0.0:
			return []
		_ring = 0.0
		_wait = 0.0
		return [{ "type": "long_call_missed" }]
	_wait += dt
	if _wait < b.long_every_min_hours * 3600.0:
		return []
	_ring = b.long_ring_seconds
	return [{ "type": "long_call" }]


static func ringing(state: GameState) -> bool:
	return _ring > 0.0


static func ring_left(state: GameState, b: Balance) -> float:
	return _ring


static func accept(state: GameState, b: Balance) -> bool:
	if _ring <= 0.0:
		return false
	_ring = 0.0
	_left = b.long_hours * 3600.0
	_bonus = 0
	return true


static func decline(state: GameState) -> void:
	_ring = 0.0
	_wait = 0.0


static func active(state: GameState) -> bool:
	return _left > 0.0


static func left_seconds(state: GameState, b: Balance) -> float:
	return _left


static func bonus_so_far(state: GameState) -> int:
	return _bonus


static func fail(state: GameState, b: Balance, reason: String) -> Dictionary:
	if _left <= 0.0:
		return {}
	var e := { "type": "long_failed", "reason": reason, "lost": _bonus }
	_left = 0.0
	_bonus = 0
	_wait = 0.0
	state.add_event(e)
	return e


static func blocks_advance(state: GameState) -> bool:
	return _left > 0.0
