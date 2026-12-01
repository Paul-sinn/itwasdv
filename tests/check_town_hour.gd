## v3 U2 완료 기준 ① 자동 확인 (v10a 창 틀): 운전 장면을 게임 시간 1시간 돌렸을 때
## ① 번 돈이 Trip.hourly_income과 한 바퀴치(Trip.lap_income) 안쪽인가 (+0/+10/+20/+30, 작은 창 ↔ 큰 화면을 진짜 클릭으로 오가도)
##    "+돈" 기록(payouts_shown) 수 = 계산 쪽 배송 이벤트 수, "+돈" 기록(payout_log) 합 = 번 돈 − 팁 = 배송 1건 돈 × 건수
## v4: 오버부스트(ECU 프로토타입 3줄)가 걸린 바퀴마다 "오버부스트!" 글자, 1시간 돈이 평균 시간당 수입과 맞나
## v6-bal U1 ②: 오버부스트가 걸린 바퀴 내내 트럭 뒤 불꽃 (10초가 아니라), 다음 안 걸린 바퀴에서 꺼짐
##   (v11 C49·U93: 바퀴 → 구간 (boost_lap = 지금 구간). 주사위가 구르는 동안과 떨어진 바로 다음 한 프레임은 꺼짐으로 안 셈)
## v6b: +15부터는 대형·VIP 배송이 섞여 배송 1건 돈이 1875 / 5625 / 9375원으로 갈림 → 1시간 돈이 한 바퀴치 안에 들어올 수 없음.
##      그래서 +15 이상 경우는 대형·VIP 몫을 0으로 바꾼 balance로 돌린다 (보통 배송만). 대형·VIP 평균은 계산 쪽 50시간 테스트가 봄
## v11 C18: 택배 보관함이 배송마다 같은 rng로 상자를 굴려 오버부스트·팁 굴림 순서가 바뀜 → 보관함을 끈 json
##      (계산 테스트와 같은 test_base.no_box(real_balance_dict()), user:// 시험 파일)을 main.balance_path로 처음부터 읽힘. 허용 폭은 그대로
## 진짜 게임 화면(main.tscn)을 작은 창 크기로 띄우고, F2와 같은 60배속 측정을 켠 뒤 1시간치를 돌린다.
##
## 실행 (--fixed-fps 60 + 60배속 = 한 프레임에 게임 1초 → 몇 초 만에 끝남):
##   <GODOT_CONSOLE> --headless --path <프로젝트> --fixed-fps 60 -s tests/check_town_hour.gd
extends SceneTree

const ErrorWatch = preload("res://tests/error_watch.gd")   ## 실행 중 스크립트 오류가 나면 실패로 끝냄

const MAIN_SCENE := "res://scenes/main.tscn"
const Master = preload("res://scripts/core/master.gd")
const Save = preload("res://scripts/core/save.gd")
const Trip = preload("res://scripts/core/trip.gd")
const Feel = preload("res://scripts/ui/feel.gd")
const Walk = preload("res://tests/ui_walk.gd")
const TEST_SAVE := "user://test_town_hour.json"
const TEST_BALANCE := "user://test_town_hour_balance.json"   ## 보관함을 끈 json (위 v11 C18)
const TestBase = preload("res://tests/test_base.gd")
const ScreenMode = preload("res://scripts/ui/screen_mode.gd")
const TEST_SETTINGS := "user://test_town_hour_settings.cfg"   ## 진짜 설정 파일 말고 (읽기만 하지만 따로)
## switch = 몇 프레임마다 작은 ↔ 큰 화면을 오가나 (0 = 안 오감, 진짜 클릭: 작은 창 짧게 누름 / [작게]),
## overboost = ECU 프로토타입에 오버부스트 3줄 (바퀴마다 굴려서 돈이 흔들림 → 허용 laps 바퀴치)
const CASES := [
	{ "star": 0, "switch": 0 },
	{ "star": 10, "switch": 0 },
	{ "star": 20, "switch": 0 },
	{ "star": 30, "switch": 0 },
	{ "star": 20, "switch": 97 },
	{ "star": 10, "switch": 0, "overboost": true, "laps": 2 },
]

const MAX_FRAMES := 200000      # 무슨 일이 있어도 이 프레임 수가 지나면 실패로 끝냄 (멈춤 방지)

var _main: Node
var _case := 0
var _all_ok := true
var _frames := 0
var _case_frames := 0
var _switches := 0            ## 진짜로 화면이 바뀐 번 수
var _start_counts := {}
var _plain_only := false      ## 이 경우는 대형·VIP 몫을 0으로 바꿔 돌림 (+15 이상)
## v6-bal U1 ② (오버부스트 경우만): 걸린 바퀴 / 안 걸린 바퀴 동안 불꽃
var _boost_frames := 0        ## 걸린 바퀴 동안 프레임 수
var _boost_dark := 0          ## 그중 불꽃이 없던 프레임 수
var _boost_run := 0.0         ## 지금 걸린 바퀴가 이어진 게임 초
var _boost_run_max := 0.0     ## 가장 길게 이어진 걸린 바퀴 (게임 초)
var _plain_frames := 0        ## 안 걸린 바퀴 동안 프레임 수
var _plain_lit := 0           ## 그중 불꽃이 있던 프레임 수
var _boost_ends := 0          ## 걸린 바퀴 → 안 걸린 바퀴로 바뀐 번 수
var _was_boost := false
var _hid_before := false        ## v11 U93 지난 프레임 첫머리에 주사위가 구르고 있었나 (main이 불꽃을 정할 때 본 값)
var _boost_late := 0          ## 주사위가 막 떨어져 불꽃이 다음 프레임에 켜진 프레임 수 (꺼짐으로 안 셈)


func _initialize() -> void:
	OS.add_logger(ErrorWatch.new(self))
	process_frame.connect(_on_frame)
	var t = TestBase.new()
	FileAccess.open(TEST_BALANCE, FileAccess.WRITE).store_string(JSON.stringify(t.no_box(t.real_balance_dict())))
	# 트리가 돌기 시작한 뒤에 띄워야 main의 _ready가 바로 불린다
	_start.call_deferred()


func _start() -> void:
	# 화면 없이(--headless) 띄우면 창이 64x64 → 작은 창 크기로 맞춘다
	root.size = Feel.SMALL_CANVAS
	(ScreenMode as Object).set("settings_path", TEST_SETTINGS)   # screen_mode.gd에 settings_path가 없으면 아무 일 없음
	_main = load(MAIN_SCENE).instantiate()
	Save.delete_file(TEST_SAVE)
	_main.save_path = TEST_SAVE   # 진짜 저장 파일은 건드리지 않음
	_main.balance_path = TEST_BALANCE   # 보관함을 끈 json (위 v11 C18)
	root.add_child(_main)
	if _main.state == null:
		print("[실패] main을 띄웠는데 상태가 없음 (balance.json 문제?)")
		quit(1)
		return
	# 화면 없는 실행에서는 창 크기가 안 바뀌므로 창 담당 대신 바꿔 준다
	_main.screen.mode_changed.connect(func(mode):
		root.size = Feel.SMALL_CANVAS * _main.screen.small_scale if mode == ScreenMode.Mode.SMALL else Vector2i(1600, 900))
	var c: Dictionary = CASES[_case]
	_main.state.truck(0).star = c["star"]
	_plain_only = false
	for k in _main.balance.special:
		if c["star"] >= _main.balance.special[k]["unlock_star"]:
			_plain_only = true
	if _plain_only:   # 대형·VIP 몫 0 → 보통 배송만 (위 v6b 설명)
		for k in _main.balance.special:
			_main.balance.special[k]["share"] = 0.0
	# 순위 보상(v11 C35 json 0.57): +10이면 1시간 동안 시골 순위가 올라 보너스 돈이 들어옴 → 배송 수입만 재게 끔
	_main.balance.rank_reward_hours = 0.0
	_main.balance.rank_reward_top_hours = 0.0
	# 장거리 의뢰(v11 C34b 시골 +10부터): 벨 간격 굴리기가 같은 rng를 써서 아래 씨앗의 굴림 순서가 바뀜 (급송 전화와 같은 까닭) → 이 확인에서는 안 열리게
	_main.balance.routes["long"]["unlock_star"] = _main.balance.max_star + 1
	# 주간 방문(v9): +10 이상이면 첫 Master.tick이 명장을 열고 끝의 Visitor.tick이 이번 주 손님을 굴려 rng를 씀 → seed 전에 미리 (굴림 순서를 v6b 전과 같게)
	Master.tick(_main.state, _main.balance, _main.now_local(), _main.rng)
	_main.rng.seed = 20261113 + _case
	# 급송 전화(v6b)는 이 확인과 상관없음 (받는 사람이 없음). 켜 두면 벨 간격 굴리기가 같은 rng를 써서
	# 오버부스트·팁 굴림 순서가 seed마다 달라짐 → 꺼서 이 확인의 굴림을 v6b 전과 같게
	_main.state.rush_enabled = false
	if c.get("overboost", false):
		var ecu: Dictionary = _main.state.truck(0).part("ecu")
		ecu["grade"] = 4
		ecu["lines"] = ["overboost", "overboost", "overboost"]
	_switches = 0
	_case_frames = 0
	_boost_frames = 0
	_boost_dark = 0
	_boost_run = 0.0
	_boost_run_max = 0.0
	_plain_frames = 0
	_plain_lit = 0
	_boost_ends = 0
	_was_boost = false
	_hid_before = false
	_boost_late = 0
	var town = _main.town
	_start_counts = { "shown": town.payouts_shown, "log": town.payout_log.size(), "boosts": town.boosts_shown, "parcels": _main.parcels_total, "boost_events": _main.boosts_found,
			"tips": _main.tips_total, "tip_events": _main.tips_found, "tips_shown": town.tips_shown.size() }
	_main._toggle_fast_time()   # F2 누른 것과 같음: 60배속 + 측정 시작


func _on_frame() -> void:
	_frames += 1
	if _frames > MAX_FRAMES:
		print("[실패] %d프레임 안에 끝나지 않음" % MAX_FRAMES)
		quit(1)
		return
	if _main == null:
		return
	_case_frames += 1
	var truck = _main.town.truck
	# 오버부스트: 계산 쪽 바퀴(boost_lap)가 걸린 동안 불꽃이 늘 있고, 안 걸린 바퀴에서는 없나 (main이 지난 프레임에 맞춰 둔 값)
	if CASES[_case].get("overboost", false):
		var on: bool = _main.state.truck(0).boost_lap
		var lit: bool = truck.flaming()
		var hides: bool = _main.town.dice_hides(0)
		if on:
			_boost_frames += 1
			# v11 U93 주사위가 구르는 동안은 결과를 안 보임. main은 town이 주사위를 떨어뜨리기 전에 불꽃을 정해서,
			# 떨어진 바로 다음 프레임 하나는 아직 꺼져 있음 (지난 프레임에 구르던 중 = 그때 정한 값) → 꺼짐으로 안 셈
			if not lit and not hides and _hid_before:
				_boost_late += 1
			elif not lit and not hides:
				_boost_dark += 1
			_boost_run += Engine.time_scale / 60.0   # --fixed-fps 60: 한 프레임 = 1/60초 × 배속
			_boost_run_max = maxf(_boost_run_max, _boost_run)
		else:
			_plain_frames += 1
			_plain_lit += 1 if lit else 0
			_boost_ends += 1 if _was_boost else 0
			_boost_run = 0.0
		_was_boost = on
		_hid_before = hides
	var every: int = CASES[_case]["switch"]
	if every > 0 and _case_frames % every == 0:
		var was_full: bool = _main.is_full()
		if was_full:
			Walk.click(self, _main.small_button.get_global_rect().get_center())
		else:
			Walk.tap_small(self, _main)
		_switches += 1 if _main.is_full() != was_full else 0
	if _main._measure_seconds < 3600.0:
		return

	var b = _main.balance
	var t = _main.state.truck(0)
	var town = _main.town
	var what := "+%d%s%s" % [t.star, " (화면 %d번 오감)" % _switches if _switches > 0 else "", " (대형·VIP 몫 0)" if _plain_only else ""]
	var hourly := Trip.hourly_income(b, _main.state, 0)
	var seconds: float = _main._measure_seconds
	var earned: int = _main._measure_earned
	var expected := hourly * seconds / 3600.0
	var lap: int = Trip.lap_income(b, _main.state, 0) * CASES[_case].get("laps", 1)
	_report(absf(_main._measure_hourly - hourly) < 1e-9, "%s: 측정에 쓴 시간당 수입 = Trip.hourly_income %.1f" % [what, hourly])
	_report(absf(earned - expected) <= lap,
			"%s: ① 게임 %.0f초 동안 번 돈 %d / Trip.hourly_income으로 계산한 값 %.1f → 차이 %.1f (%d 안쪽)" % [
			what, seconds, earned, expected, absf(earned - expected), lap])
	var shown: int = town.payouts_shown - _start_counts["shown"]
	var events: int = _main.parcels_total - _start_counts["parcels"]
	var pay := Trip.parcel_pay(b, _main.state, 0)
	# v10a: "+돈" 기록 한 줄 = [트럭 번호, 금액]. 측정을 켠 뒤 줄만 (트럭은 내 트럭 하나)
	var logged: int = 0
	var other_truck := 0
	var fuel_in := 0   # v11 C4: '+돈' = 기름값을 안 뺀 금액 → 예전 식 내 돈 = 금액 − 그 건 기름값 (다음 주유 때 냄)
	for row in town.payout_log.slice(_start_counts["log"]):
		logged += row[1] - row[2]
		fuel_in += row[2]
		other_truck += 0 if row[0] == 0 else 1
	# v5b: 번 돈에는 팁이 섞임 (기본 팁 확률) → 팁 돈을 빼고 나눔. "팁!" 글자 수 = 팁 이벤트 수
	var tips: int = _main.tips_total - _start_counts["tips"]
	var tip_events: int = _main.tips_found - _start_counts["tip_events"]
	var tips_shown: int = town.tips_shown.size() - _start_counts["tips_shown"]
	_report(shown == events and events > 0 and logged == earned - tips and logged == pay * events and other_truck == 0 and tips_shown == tip_events and fuel_in > 0,
			"%s: ① '+돈' %d번 = 배송 이벤트 %d번, '+돈' 기록 합 − 그 안의 기름값 %d원 = %d원 = 측정 뒤 번 돈 − 팁 %d원 = 보통 배송 1건 %d원 × %d건, '팁!' 글자 %d개 = 팁 이벤트 %d번" % [
			what, shown, events, fuel_in, logged, tips, pay, events, tips_shown, tip_events])
	if CASES[_case]["switch"] > 0:
		_report(_switches > 0 and _switches == _case_frames / CASES[_case]["switch"],
				"%s: 진짜 클릭으로 작은 창 ↔ 큰 화면이 %d번 바뀜 (누른 번 %d)" % [what, _switches, _case_frames / CASES[_case]["switch"]])
	if CASES[_case].get("overboost", false):
		var boosts: int = town.boosts_shown - _start_counts["boosts"]
		var boost_events: int = _main.boosts_found - _start_counts["boost_events"]
		_report(boosts == boost_events and boosts > 0, "%s 오버부스트 (ECU 프로토타입 3줄): '오버부스트!' 글자 %d개 = 이벤트 %d번" % [what, boosts, boost_events])
		_report(_boost_frames > 0 and _boost_dark == 0 and _boost_run_max > 10.0 and _plain_frames > 0 and _plain_lit == 0 and _boost_ends > 0,
				"%s: v6-bal U1 ② 오버부스트 걸린 구간 내내 불꽃 (%d프레임 중 꺼짐 %d (주사위가 막 떨어진 프레임 %d은 뺌), 가장 길게 이어진 불꽃 게임 %.0f초 > 10초), 안 걸린 바퀴에서는 꺼짐 (%d프레임 중 켜짐 %d, 걸린 바퀴 → 안 걸린 바퀴 %d번)" % [
				what, _boost_frames, _boost_dark, _boost_late, _boost_run_max, _plain_frames, _plain_lit, _boost_ends])

	_main._toggle_fast_time()   # 배속 끄기
	root.remove_child(_main)    # 바로 빼야 이번 프레임에 옛 트럭이 또 움직이지 않음
	_main.queue_free()
	_main = null
	_case += 1
	if _case < CASES.size():
		_start.call_deferred()
	else:
		Save.delete_file(TEST_SAVE)
		DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_BALANCE))
		print("전부 통과" if _all_ok else "실패 있음")
		quit(0 if _all_ok else 1)


func _report(ok: bool, text: String) -> void:
	_all_ok = _all_ok and ok
	print("%s %s" % ["[통과]" if ok else "[실패]", text])
