## v10b C1: 화면이 쓰는 Trip.speed_mult(진짜 속도 배수), Trip.phase(싣는 중 / 달림 / 섬 / 돌발)
## 손으로 센 숫자: 시내 +10 = 40건·싣기 20초·달리기 32초·정차 0.5초, 장거리 +10 = 8곳·싣기 20초·달리기 400초·정차 1초 (test_v9c와 같음)
extends "res://tests/test_base.gd"

const Ability = preload("res://scripts/core/ability.gd")
const Balance = preload("res://scripts/core/balance.gd")
const GameState = preload("res://scripts/core/game_state.gd")
const Quest = preload("res://scripts/core/quest.gd")
const Trip = preload("res://scripts/core/trip.gd")
const TruckState = preload("res://scripts/core/truck_state.gd")

var b: Balance = Balance.from_dict(hand_calc(real_balance_dict()))   # v11 C39 손 계산에 엔진 구간 적재(+N건)가 안 섞이게 (구간은 test_tier.gd)
## 돌발 상황이 늘 걸림 (펑크 60초 + 졸음 40초)
var b1: Balance = _with(func(d):
	d["routes"]["long"]["incidents"] = { "flat": { "chance": 1.0, "seconds": 60 }, "drowsy": { "chance": 1.0, "seconds": 40 } })


func _with(change: Callable) -> Balance:
	var d := hand_calc(real_balance_dict())
	change.call(d)
	var bal: Balance = Balance.from_dict(d)
	assert(bal.is_ok(), ", ".join(bal.errors))
	return bal


func _game(star: int, agency := false, mode := "auto") -> GameState:
	var s := GameState.new_game()
	s.truck(0).star = star
	if mode == "long":
		s.long_left = 1e9   # v11 C15 장거리 = 의뢰 중인 내 트럭 (LongJob.tick을 안 불러서 안 끝남)
	s.quest_index = Quest.count(b)
	s.weekly_done = true
	if agency:
		s.company_stage = GameState.AGENCY
	return s


func _lines(s: GameState, part: String, grade: int, lines: Array) -> void:
	var p := s.truck(0).part(part)
	p["grade"] = grade
	p["lines"] = lines


## UI_PLAN 3.4 표 5줄 (+0 = 1배 포함). 표와 다르면 고치지 말고 보고 (지시서)
func test_speed_mult_table() -> void:
	var want := { 0: 1.0, 15: 2.0, 20: 3.0, 30: 7.75 }
	for star: int in want:
		check_near(Trip.speed_mult(b, _game(star), 0), want[star], 1e-9, "+%d → %s배" % [star, want[star]])
	var s := _game(30)
	_lines(s, "cargo_box", 4, ["speed", "speed", "speed"])   # 이동 속도 큐브 최대 20% × 3
	var m60 := Trip.speed_mult(b, s, 0)
	check_near(m60, 12.4, 1e-9, "+30 + 이동 속도 60% → 12.4배")
	s.truck(0).boost_lap = true
	check_near(Trip.speed_mult(b, s, 0), 24.8, 1e-9, "그 상태 + 오버부스트 바퀴 → 24.8배")
	note("배수: +15 %.2f / +20 %.2f / +30 %.2f / +30·60%% %.2f / 오버부스트 %.2f" % [
		Trip.speed_mult(b, _game(15), 0), Trip.speed_mult(b, _game(20), 0), Trip.speed_mult(b, _game(30), 0),
		m60, Trip.speed_mult(b, s, 0)])


## 노선이 달라도 배수는 이동 속도만 (v11 C13 장거리 속도 지움), 풀부스트면 오버부스트 바퀴 3배, 능력치는 속도에 안 닿음
func test_speed_mult_route_and_ability() -> void:
	var s := _game(10, true, "long")
	_lines(s, "turbo", 4, ["speed", "fare_all", "fare_all"])   # 이동 속도 20%
	check_near(Trip.speed_mult(b, s, 0), 1.5 * 1.2, 1e-9, "시내 바퀴: +10 = 1.5배 × 1.2")
	s.truck(0).lap_route = "long"
	check_near(Trip.speed_mult(b, s, 0), 1.5 * 1.2, 1e-9, "장거리 바퀴도 같음")
	_lines(s, "ecu", 4, ["full_boost"])
	s.truck(0).boost_lap = true
	check_near(Trip.speed_mult(b, s, 0), 1.5 * 1.2 * (b.overboost_mult + b.setting_options["full_boost"]["values"][4]), 1e-9, "풀부스트 오버부스트 바퀴")
	var a := _game(30)
	for id in Ability.ids(b):
		a.abilities[id] = Ability.max_points(b, id)
	check_near(Trip.speed_mult(b, a, 0), 7.75, 1e-9, "능력치를 다 찍어도 배수 그대로")


## phase: lap_stop_progress와 같은 시간 식
func test_phase_city() -> void:
	var s := _game(10, true, "city")
	check_eq(Trip.phase(b, s, 0), "load", "새 게임 (아직 출발 전) = 싣는 중")
	Trip.advance(s, b, 0, 0.000001, RandomNumberGenerator.new())
	var t := s.truck(0)
	var leg := 32.0 / 41.0
	var at := {
		10.0: "load",
		20.0 + leg * 0.5: "drive",
		20.0 + leg + 0.25: "stop",
		20.0 + leg + 0.5 + leg * 0.5: "drive",
		20.0 + 32.0 + 20.0 - 0.001: "drive",   # 복귀 길 (돌발 없음)
	}
	for clock: float in at:
		t.lap_clock = clock
		check_eq(Trip.phase(b, s, 0), at[clock], "%.3f초" % clock)
	t.lap_clock = 20.0 + leg + 0.25
	check_eq(Trip.lap_stop_progress(b, s, 0), 1.0, "선 동안 progress = 집 번호")
	# v11 C51 연속 배송 지움: lap_chain이 있어도 계산은 안 봄 (집 2에도 섬)
	t.lap_chain = PackedByteArray()
	t.lap_chain.resize(40)
	t.lap_chain[1] = 1
	t.lap_clock = 20.0 + leg + 0.5 + leg + 0.25
	check_eq(Trip.phase(b, s, 0), "stop", "집 2에서 섬 (옛 lap_chain은 안 봄)")


func test_phase_incident() -> void:
	var s := _game(10, true, "long")
	Trip.advance(s, b1, 0, 0.000001, RandomNumberGenerator.new())
	var t := s.truck(0)
	check_eq([Trip.route_id(s, 0), t.lap_delay], ["long", 100.0], "장거리 바퀴, 돌발 100초")
	var back := 20.0 + 400.0 * 8.0 / 9.0 + 8.0   # 마지막 곳 정차 끝
	var half := 400.0 / 9.0 / 2.0
	t.lap_clock = back - 0.5
	check_eq(Trip.phase(b1, s, 0), "stop", "마지막 창고 앞")
	for clock: float in [back + half - 1.0, back + half + 100.0 + 1.0]:
		t.lap_clock = clock
		check_eq(Trip.phase(b1, s, 0), "drive", "돌발 앞뒤로는 달림 (%.1f초)" % clock)
	for clock: float in [back + half + 0.001, back + half + 50.0, back + half + 99.999]:
		t.lap_clock = clock
		check_eq(Trip.phase(b1, s, 0), "incident", "돌발로 서 있음 (%.1f초)" % clock)
		check_near(Trip.lap_stop_progress(b1, s, 0), 8.5, 1e-6, "그동안 progress는 복귀 길 한가운데")
