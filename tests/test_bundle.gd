## v11 C51 묶음 배송·연쇄 묶음 (C48 안 나): 집마다 확률로 그 집 배송 돈 × bundle_mult, 터진 다음 집은 1 − (1 − 묶음)(1 − 연쇄)로 또.
## 돈만 2배 (정차·시간·건수·경험치 그대로), 평균 = 묶음인 집 몫, 옛 저장 chain·chain_again → bundle·bundle_chain
extends "res://tests/test_base.gd"

const Balance = preload("res://scripts/core/balance.gd")
const GameState = preload("res://scripts/core/game_state.gd")
const Quest = preload("res://scripts/core/quest.gd")
const Save = preload("res://scripts/core/save.gd")
const Setting = preload("res://scripts/core/setting.gd")
const Trip = preload("res://scripts/core/trip.gd")
const TruckState = preload("res://scripts/core/truck_state.gd")

var b: Balance = Balance.from_dict(hand_calc(real_balance_dict()))
var b_all: Balance = _with(func(d): d["setting"]["options"]["bundle"]["values"] = [1.0, 1.0, 1.0, 1.0, 1.0])   # 묶음 배송 1줄 = 100%
var b_long: Balance = _with(func(d):
	d["setting"]["options"]["bundle"]["values"] = [1.0, 1.0, 1.0, 1.0, 1.0]
	d["routes"]["long"]["incidents"] = {})


func _with(change: Callable) -> Balance:
	var d := hand_calc(real_balance_dict())
	change.call(d)
	var bal: Balance = Balance.from_dict(d)
	assert(bal.is_ok(), ", ".join(bal.errors))
	return bal


func _rng(seed_value: int) -> RandomNumberGenerator:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	return rng


## 트럭 1대 단계 star, 대리점(주택가), 퀘스트·주간 끝. long = 장거리 의뢰 중 (LongJob.tick을 안 불러서 안 끝남)
func _game(star := 10, long := false) -> GameState:
	var s := GameState.new_game()
	s.truck(0).star = star
	s.company_stage = GameState.AGENCY
	s.quest_index = Quest.count(b)
	s.weekly_done = true
	if long:
		s.long_left = 1e9
	return s


## 사이드 스텝 등급 grade 줄: 묶음 배송 n줄 (+ 연쇄 묶음 1줄)
func _bundle(s: GameState, grade: int, n: int, special := false) -> void:
	var lines := []
	for k in n:
		lines.append({ "option": "bundle", "grade": grade })
	if special:
		lines.append({ "option": "bundle_chain", "grade": grade })
	var p := s.truck(0).part("side_step")
	p["grade"] = grade
	p["lines"] = lines


func test_json() -> void:
	var real: Balance = Balance.load_file()
	check(real.is_ok(), "진짜 balance.json에 문제가 있음: %s" % ", ".join(real.errors))
	check(not real.setting_options.has("chain") and not real.setting_options.has("chain_again"), "옛 연속 배송·연쇄 배송이 남아 있음")
	check_eq([real.setting_options["bundle"]["kind"], real.setting_options["bundle"]["weight"], real.setting_options["bundle"]["values"]],
			["own", 10.0, PackedFloat64Array([0.01, 0.015, 0.025, 0.035, 0.05])], "묶음 배송 (C48 안 나)")
	check_eq([real.setting_options["bundle_chain"]["kind"], real.setting_options["bundle_chain"]["weight"], real.setting_options["bundle_chain"]["values"]],
			["special", 2.0, PackedFloat64Array([0, 0, 0, 0.6, 0.75])], "연쇄 묶음 (레이싱 0.6 · 프로토타입 0.75)")
	check_eq(Setting.option_route(real, "bundle"), "", "모든 노선 (꼬리표 없음)")
	check_eq(real.bundle_mult, 2.0, "묶음 = 배송 돈 2배")
	check(real.setting_builds.any(func(bd): return bd["id"] == "bundle" and bd["lines"] == { "bundle_chain": 1.0, "bundle": 2.0 }), "빌드 bundle = 연쇄 묶음 1 + 묶음 배송 2")
	for part in Setting.part_ids(real):
		var ops: PackedStringArray = real.setting_parts[part]["options"]
		check_eq([ops.has("bundle"), ops.has("bundle_chain")], [part == "side_step", part == "side_step"], "%s: 묶음은 사이드 스텝만" % part)
	for c in [[0.5, "setting.bundle_mult"], [null, "setting.bundle_mult"]]:
		var d := real_balance_dict()
		if c[0] == null:
			d["setting"].erase("bundle_mult")
		else:
			d["setting"]["bundle_mult"] = c[0]
		var bad: Balance = Balance.from_dict(d)
		check(not bad.is_ok() and Array(bad.errors).any(func(e): return e.contains(c[1])), "bundle_mult %s 가 안 막힘" % [c[0]])


## 확률 약속: bundle_chance (앞 집이 묶음 아님), bundle_again_chance (앞 집이 묶음), bundle_share (길게 본 묶음인 집 몫)
func test_chances() -> void:
	var s := _game()
	check_eq([Trip.bundle_chance(b, s, 0), Trip.bundle_again_chance(b, s, 0), Trip.bundle_share(b, s, 0)], [0.0, 0.0, 0.0], "줄 없음: 0")
	_bundle(s, 4, 0, true)
	check_eq([Trip.bundle_chance(b, s, 0), Trip.bundle_again_chance(b, s, 0), Trip.bundle_share(b, s, 0)], [0.0, 0.0, 0.0], "연쇄 묶음만: 아무 일도 안 함")
	_bundle(s, 4, 1)
	check_near(Trip.bundle_again_chance(b, s, 0), 0.05, 1e-12, "연쇄 없으면 다음 집도 같은 확률")
	check_near(Trip.bundle_share(b, s, 0), 0.05, 1e-12, "연쇄 없으면 몫 = 확률")
	for c in [[3, 0.07, 0.628, 0.158371], [4, 0.1, 0.775, 0.307692]]:   # C48 레이싱 +15.8% · 프로토타입 +30.8%
		_bundle(s, c[0], 2, true)
		check_near(Trip.bundle_chance(b, s, 0), c[1], 1e-12, "등급 %d: 묶음 2줄" % c[0])
		check_near(Trip.bundle_again_chance(b, s, 0), c[2], 1e-12, "등급 %d: 1 − (1 − q)(1 − c)" % c[0])
		check_near(Trip.bundle_share(b, s, 0), c[3], 1e-6, "등급 %d: 묶음인 집 몫" % c[0])


## 굴림: 묶음인 집 몫·이어짐 평균 집 수 (1 ÷ (1 − 다시 확률)) = 식. 묶음 집 배송·팁 = × 2 배수, 이어진 수는 1씩 오름 (바퀴를 넘어도)
func test_rolls() -> void:
	var s := _game()
	_bundle(s, 4, 2, true)
	var rng := _rng(3)
	var houses := 0
	var bundled := 0
	var runs := 0
	var last := 0
	var bad_money := 0
	var bad_step := 0
	var mult := 1.0
	for k in 1800:
		for e: Dictionary in Trip.advance(s, b, 0, 60.0, rng):
			if e["type"] == "parcel":
				var n: int = e.get("bundle", 0)
				houses += 1
				bundled += 1 if n > 0 else 0
				runs += 1 if n == 1 else 0
				bad_step += 0 if n == 0 or n == last + 1 else 1
				last = n
				mult = Trip._kind_mult(b, e["kind"]) * (b.bundle_mult if n > 0 else 1.0)
				bad_money += 0 if e["gross"] == Trip._pay(b, s, 0, mult) else 1
			elif e["type"] == "tip":
				bad_money += 0 if e["gross"] == Trip._tip(b, s, 0, mult) else 1
	var share := Trip.bundle_share(b, s, 0)
	var run_len := 1.0 / (1.0 - Trip.bundle_again_chance(b, s, 0))
	check(houses >= 50000, "집 %d곳" % houses)
	check_near(float(bundled) / houses, share, 0.015, "묶음인 집 몫 %.4f vs 식 %.4f" % [float(bundled) / houses, share])
	check_near(float(bundled) / runs, run_len, 0.25, "터지면 평균 %.2f집 vs 식 %.2f" % [float(bundled) / runs, run_len])
	check_eq(bad_step, 0, "이어진 수가 1씩 오름")
	check_eq(bad_money, 0, "묶음 집 배송·팁 돈 = 2배 배수")
	note("프로토타입 묶음 2줄 + 연쇄: 집 %d곳 중 묶음 %.2f%% (식 %.2f%%), 터지면 평균 %.2f집 (식 %.2f)"
			% [houses, 100.0 * bundled / houses, 100.0 * share, float(bundled) / runs, run_len])


## 돈만 2배: 100% 묶음이어도 바퀴 시간·배송 수·경험치·주간 배송은 줄 없는 것과 같음. 묶음 n은 바퀴를 넘어 이어짐
func test_only_money() -> void:
	var plain := _game()
	var all := _game()
	_bundle(all, 0, 1)
	check_eq(Trip.bundle_share(b_all, all, 0), 1.0, "100% 묶음")
	var ra := _rng(9)
	var rb := _rng(9)
	var gross := [0, 0]
	var parcels := 0
	var top := 0
	for k in 120:
		for e: Dictionary in Trip.advance(plain, b_all, 0, 30.0, ra):
			if e["type"] == "parcel":
				gross[0] += e["gross"]
		for e: Dictionary in Trip.advance(all, b_all, 0, 30.0, rb):
			if e["type"] == "parcel":
				gross[1] += e["gross"]
				parcels += 1
				top = e["bundle"]
	var tp := plain.truck(0)
	var ta := all.truck(0)
	check_eq([ta.lap_delivered, ta.lap_cargo, all.parcels_total, all.driver_xp, all.weekly_parcels],
			[tp.lap_delivered, tp.lap_cargo, plain.parcels_total, plain.driver_xp, plain.weekly_parcels], "건수·경험치·주간 배송 그대로")
	check_near(ta.lap_clock, tp.lap_clock, 1e-9, "바퀴 시계 그대로")
	check_eq([Trip.avg_lap_seconds(b_all, all, 0), Trip.lap_seconds(b_all, all, 0)], [Trip.avg_lap_seconds(b_all, plain, 0), Trip.lap_seconds(b_all, plain, 0)], "한 바퀴 초 그대로")
	check(parcels > Trip.cargo(b_all, all, 0) * 2, "여러 바퀴 (%d건)" % parcels)
	check_eq(top, parcels, "묶음 n이 바퀴를 넘어 이어짐 (마지막 n = 배송 수)")
	check_near(float(gross[1]) / gross[0], 2.0, 0.001, "번 돈 2배 (%d vs %d)" % [gross[1], gross[0]])


## 장거리 (한 곳에 상자 여럿): 그 집 상자 전부 같은 n, 쌓이는 돈(banked)도 2배 배수
func test_long_house() -> void:
	var s := _game(10, true)
	_bundle(s, 0, 1)
	var rng := _rng(4)
	var per: int = b_long.routes["long"]["boxes_per_stop"]
	var evs: Array = Trip.advance(s, b_long, 0, 3600.0, rng).filter(func(e): return e["type"] == "parcel")
	check(Trip.route_id(s, 0, b_long) == "long" and evs.size() > per * 3, "장거리 배송 %d건" % evs.size())
	var bad := 0
	for k in evs.size():
		bad += 0 if evs[k]["bundle"] == floori(k / float(per)) + 1 else 1
		var g := Trip._pay(b_long, s, 0, Trip._kind_mult(b_long, evs[k]["kind"]) * b_long.bundle_mult)
		bad += 0 if evs[k]["gross"] == g and evs[k]["banked"] == roundi(g * s.long_mult) else 1
	check_eq(bad, 0, "집마다 n 하나 (상자 %d개 같음), 돈·쌓인 돈 2배" % per)


## 평균: 시간당 = 줄 없음 × (1 + 몫) (반올림 찌꺼기만), 30시간 굴린 번 돈과 맞음
func test_hourly() -> void:
	var none := _game()
	var s := _game()
	_bundle(s, 4, 2, true)
	var share := Trip.bundle_share(b, s, 0)
	check_near(Trip.hourly_income(b, s, 0) / Trip.hourly_income(b, none, 0), 1.0 + share, 0.002, "시간당 × (1 + %.4f)" % share)
	var rng := _rng(21)
	var sum := 0
	for k in 1800:
		for e: Dictionary in Trip.advance(s, b, 0, 60.0, rng):
			if e["type"] == "parcel" or e["type"] == "tip":
				sum += e["gross"]
	check_near(sum / 30.0 / Trip.hourly_income(b, s, 0), 1.0, 0.03, "30시간 번 돈 %.0f/시간 vs 평균 %.0f" % [sum / 30.0, Trip.hourly_income(b, s, 0)])


## 확률 0이면 난수를 안 씀: 연쇄 묶음만 있는 트럭 = 줄 없는 트럭 (같은 씨앗이면 이벤트·난수 상태 같음)
func test_no_rng_without_bundle() -> void:
	var none := _game()
	var only := _game()
	_bundle(only, 4, 0, true)
	var ra := _rng(5)
	var rb := _rng(5)
	var ea := Trip.advance(none, b, 0, 7200.0, ra)
	var eb := Trip.advance(only, b, 0, 7200.0, rb)
	check_eq(eb, ea, "이벤트 같음")
	check_eq(rb.state, ra.state, "난수 상태 같음")
	check_eq(only.truck(0).bundle_run, 0, "묶음 없음")


## 저장 형식 35: 옛 줄 chain·chain_again (형식 34까지·디버그 시작 저장) → bundle·bundle_chain (줄 등급 그대로). bundle_run은 저장 안 함
func test_save_rename() -> void:
	var s := _game()
	var p := s.truck(0).part("side_step")
	p["grade"] = 4
	p["lines"] = [{ "option": "bundle", "grade": 3 }, { "option": "speed", "grade": 4 }, { "option": "bundle_chain", "grade": 4 }]
	s.truck(0).bundle_run = 3
	var d: Dictionary = JSON.parse_string(JSON.stringify(Save.to_dict(s, 1794000000)))
	check_eq(d["version"], float(Save.FORMAT_VERSION), "지금 저장 형식 (C51 은 35부터)")
	check(not d["trucks"][0].has("bundle_run"), "bundle_run은 저장 안 함")
	var got: GameState = Save.from_dict(d, b)["state"]
	check_eq(got.truck(0).part("side_step")["lines"], p["lines"], "새 형식 그대로")
	check_eq(got.truck(0).bundle_run, 0, "불러오면 0")
	var old := d.duplicate(true)
	old["version"] = 34
	old["trucks"][0]["settings"]["side_step"]["lines"] = [{ "option": "chain", "grade": 3 }, { "option": "speed", "grade": 4 }, { "option": "chain_again", "grade": 4 }]
	old["trucks"][0]["settings"]["side_step"]["pending"] = { "grade": 4, "lines": [{ "option": "chain", "grade": 4 }, { "option": "chain", "grade": 3 }, { "option": "fuel_cut", "grade": 4 }] }
	var r := Save.from_dict(old, b)
	check_eq(r["status"], Save.Status.OK, "옛 저장 읽힘 (%s)" % r["error"])
	var ss: Dictionary = r["state"].truck(0).part("side_step")
	check_eq(ss["lines"], p["lines"], "옛 연속·연쇄 배송 줄 → 묶음 배송·연쇄 묶음 (같은 줄 등급)")
	check_eq(ss["pending"]["lines"], [{ "option": "bundle", "grade": 4 }, { "option": "bundle", "grade": 3 }, { "option": "fuel_cut", "grade": 4 }], "고르는 중 줄도")
