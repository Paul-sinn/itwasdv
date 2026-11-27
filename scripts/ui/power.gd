## v11 U45 배송력 = 그 트럭의 시간당 내 돈 (Trip.hourly_net 반올림. 새 계산 없음, 화면 글자용)
## U47 처음보다 ×N = 지금 배송력 ÷ 새 게임 내 트럭(+0, 아무것도 없음)의 배송력 (새 GameState로 한 번 구해 둠)
extends RefCounted

const GameState = preload("res://scripts/core/game_state.gd")
const Trip = preload("res://scripts/core/trip.gd")

static var _base_for = null   ## 처음 배송력을 구한 Balance (json을 다시 읽으면 다시 구함)
static var _base := 0


static func of(b, s: GameState, i: int) -> int:
	return roundi(Trip.hourly_net(b, s, i))


static func base(b) -> int:
	if _base_for != b:
		_base_for = b
		_base = of(b, GameState.new_game(), 0)
	return _base


## "37.2" (소수 한 자리), 100배부터 정수 "137"
static func times_num(b, s: GameState, i: int) -> String:
	var r := float(of(b, s, i)) / maxf(1.0, float(base(b)))
	return "%d" % roundi(r) if r >= 100.0 else "%.1f" % r
