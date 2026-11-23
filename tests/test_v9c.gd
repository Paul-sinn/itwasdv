## v9c C1: 노선 옵션 4개 (장거리 운임·주택가 운임·연속 배송·휴게소 패스), 장거리 돌발 상황, 노선 자동 고르기, 저장 형식 15, 라이벌 트럭 수
## 손으로 센 숫자: 대리점 +10 (출력 150). 시내 = 40건·싣기 20초·달리기 32초·정차 0.5초 = 72초, 장거리 = 40건 8곳·싣기 20초·달리기 400초·정차 1초 = 428초
extends "res://tests/test_base.gd"

const Balance = preload("res://scripts/core/balance.gd")
const Company = preload("res://scripts/core/company.gd")
const GameState = preload("res://scripts/core/game_state.gd")
const Quest = preload("res://scripts/core/quest.gd")
const Save = preload("res://scripts/core/save.gd")
const Setting = preload("res://scripts/core/setting.gd")
const Trip = preload("res://scripts/core/trip.gd")
const TruckState = preload("res://scripts/core/truck_state.gd")

var b: Balance = Balance.load_file()
## 돌발 상황 없음 (손 계산 기준)
var b0: Balance = _with(func(d): d["routes"]["long"]["incidents"] = {})
## 손 계산 숫자 (C1 시작값, json이 시뮬로 바뀌어도 그대로): 돌발 상황 펑크 15%·60초 / 졸음 15%·40초 (평균 15초),
## 운임 4~26%, 휴게소 패스 10~50%
var bh: Balance = _with(func(d):
	d["routes"]["long"]["incidents"] = { "flat": { "chance": 0.15, "seconds": 60 }, "drowsy": { "chance": 0.15, "seconds": 40 } }
	for id in ["long_fare", "city_fare"]:
		d["setting"]["options"][id]["values"] = [0.04, 0.065, 0.105, 0.17, 0.26]
	d["setting"]["options"]["rest_pass"]["values"] = [0.1, 0.15, 0.25, 0.35, 0.5])
## 돌발 상황이 늘 걸림 (펑크 60초 + 졸음 40초)
var b1: Balance = _with(func(d):
	d["routes"]["long"]["incidents"] = { "flat": { "chance": 1.0, "seconds": 60 }, "drowsy": { "chance": 1.0, "seconds": 40 } })
## 장거리 단가 ×20 (자동이 장거리를 고르게)
var b20: Balance = _with(func(d): d["routes"]["long"]["price_mult"] = 20.0)


func _with(change: Callable) -> Balance:
	var d := real_balance_dict()
	change.call(d)
	var bal: Balance = Balance.from_dict(d)
	assert(bal.is_ok(), ", ".join(bal.errors))
	return bal


func _rng(seed_value: int) -> RandomNumberGenerator:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	return rng


## 트럭들 (단계 목록), 대리점이면 agency, 노선 스위치 mode, 퀘스트·주간 목표 끝 (보상이 안 섞이게)
func _game(stars: Array, agency := true, mode := "auto") -> GameState:
	var s := GameState.new_game()
	s.trucks.clear()
	for star in stars:
		var t := TruckState.new()
		t.star = star
		t.route = mode
		s.trucks.append(t)
	s.quest_index = Quest.count(b)
	s.weekly_done = true
	if agency:
		s.company_stage = GameState.AGENCY
	return s


func _lines(s: GameState, i: int, part: String, grade: int, lines: Array) -> void:
	var p := s.truck(i).part(part)
	p["grade"] = grade
	p["lines"] = lines


## json: 옵션 4개 수치·꼬리표·붙는 부품, 휴게소 패스 상한, 돌발 상황, 라이벌 트럭 수. 틀린 숫자는 막힘
func test_json() -> void:
	check(b.is_ok(), "진짜 balance.json에 문제가 있음: %s" % ", ".join(b.errors))
	var want := {
		"long_fare": ["long", GameState.AGENCY], "city_fare": ["city", GameState.AGENCY], "chain": ["city", 0], "rest_pass": ["long", 0],
	}
	for id in want:
		check_eq([Setting.option_route(b, id), b.setting_options[id]["after"]], want[id], "%s 꼬리표·열리는 단계" % id)
		check(b.setting_options[id]["values"][4] > b.setting_options[id]["values"][0], "%s 수치가 등급마다 오름" % id)
	check_eq([Setting.option_route(b, "speed"), Setting.option_route(b, "junk_ride")], ["", ""], "다른 옵션은 꼬리표 없음")
	for part in Setting.part_ids(b):
		var ops: PackedStringArray = b.setting_parts[part]["options"]
		check(ops.has("long_fare") and ops.has("city_fare"), "%s 에 운임 두 개" % part)
		check_eq(ops.has("chain"), part == "side_step", "연속 배송은 사이드 스텝만 (%s)" % part)
		check_eq(ops.has("rest_pass"), part == "tire", "휴게소 패스는 타이어·휠만 (%s)" % part)
	check_eq(b.rest_pass_cap, 0.6, "휴게소 패스 줄 합 최대 60%")
	check_eq(b.routes["long"]["incidents"].keys(), ["flat", "drowsy"], "돌발 상황 순서")
	check(b.routes["city"]["incidents"].is_empty() and b.routes["town"]["incidents"].is_empty(), "돌발 상황은 장거리만")
	check_eq(Company.rival_trucks(b), [1, 1, 1, 2, 2, 3, 4, 4], "라이벌 트럭 수 (낮은 순위부터. state 없으면 2장 주택가 + 모자란 칸은 3장 값: v11 C9 옛 화면 호환)")
	check_eq(Company.rival_trucks(b).size(), b.chapters[2]["rivals"].size(), "가장 긴 장 라이벌 수와 같음 (옛 화면이 3장에서 안 깨지게)")
	for c in [
		[func(d): d["setting"]["options"]["chain"]["route"] = "moon", "setting.options.chain.route = moon"],
		[func(d): d["setting"]["options"]["city_fare"]["after"] = "boss", "setting.options.city_fare.after = boss"],
		[func(d): d["setting"]["rest_pass_cap"] = 1.5, "setting.rest_pass_cap = 1.5"],
		[func(d): d["setting"].erase("rest_pass_cap"), "setting.rest_pass_cap 이 없음"],
		[func(d): d["routes"]["long"]["incidents"]["flat"]["chance"] = 2, "routes.long.incidents.flat.chance = 2"],
		[func(d): d["routes"]["long"]["incidents"]["drowsy"]["seconds"] = -1, "routes.long.incidents.drowsy.seconds = -1"],
		[func(d): d["routes"]["long"]["incidents"] = [1], "routes.long.incidents 가 { } 묶음이 아님"],
		[func(d): d["company"]["chapters"][1]["rival_trucks"] = [1, 2], "company.chapters[1].rival_trucks 길이"],
		[func(d): d["company"]["chapters"][1]["rival_trucks"][0] = 0, "company.chapters[1].rival_trucks[0] = 0"],
		[func(d): d["company"]["chapters"][1].erase("rival_trucks"), "company.chapters[1].rival_trucks"],
	]:
		var d := real_balance_dict()
		c[0].call(d)
		var bad: Balance = Balance.from_dict(d)
		check(not bad.is_ok() and ", ".join(bad.errors).contains(c[1]), "%s 를 못 잡음: %s" % [c[1], bad.errors])


## 운임 (손 계산 숫자 bh): 그 노선 바퀴에서만 단가 × (1 + 줄 합). 동네(개인 기사)에서는 둘 다 0. 팁도 그 단가 기준
func test_fare_only_on_its_route() -> void:
	var s := _game([10], true, "city")
	_lines(s, 0, "cargo_box", 4, ["city_fare", "long_fare", "city_fare"])   # 주택가 52%, 장거리 26%
	var u_city := roundi(2500 * 1.2 * 1.52)
	check_eq(Trip.parcel_pay(bh, s, 0), u_city - roundi(u_city * 0.2) - roundi(u_city * 0.05), "시내: 주택가 운임 52%만")
	check_eq(Trip.tip_pay(bh, s, 0), u_city, "시내 팁 = 운임 붙은 단가")
	s.truck(0).lap_route = "long"
	var u_long := roundi(2500 * bh.routes["long"]["price_mult"] * 1.26)
	check_eq(Trip.parcel_pay(bh, s, 0), u_long - roundi(u_long * 0.2) - roundi(u_long * 0.05), "장거리: 장거리 운임 26%만")
	var solo := _game([10], false)
	_lines(solo, 0, "cargo_box", 4, ["city_fare", "long_fare", "city_fare"])   # 손으로 붙여도 (옛 저장 등)
	check_eq(Trip.parcel_pay(bh, solo, 0), 2500 - 500 - 125, "동네: 운임 없음")
	var plain := _game([10], true, "city")
	s.truck(0).lap_route = ""
	check_near(Trip.route_income(bh, s, 0, "city") / Trip.route_income(bh, plain, 0, "city"), u_city / 3000.0, 1e-3, "시내 시간당이 운임만큼")


## 운임 두 개는 창업 전에는 굴려도 안 뜸 (뽑기표에서 빠짐). 이미 붙은 줄은 그대로. s 없이 물으면 다 넣음
func test_fare_after_agency() -> void:
	var solo := _game([10], false)
	var agency := _game([10], true)
	for part in ["cargo_box", "ecu"]:
		for grade in 5:
			var c_solo := Setting.option_chances(b, part, grade, solo)
			var c_ag := Setting.option_chances(b, part, grade, agency)
			check(not c_solo.has("long_fare") and not c_solo.has("city_fare"), "개인 기사 %s 등급 %d 에 운임이 뜸" % [part, grade])
			check(c_ag.has("long_fare") and c_ag.has("city_fare"), "대리점 %s 등급 %d 에 운임이 안 뜸" % [part, grade])
			check_near(c_solo.values().reduce(func(a, x): return a + x, 0.0), 1.0, 1e-9, "개인 기사 확률 합 1")
			check_near(c_ag.values().reduce(func(a, x): return a + x, 0.0), 1.0, 1e-9, "대리점 확률 합 1")
			check_eq(Setting.option_chances(b, part, grade), c_ag, "s 없이 = 다 넣음 (대리점과 같음)")
	solo.money = 1 << 40
	var rng := _rng(9)
	var fares := 0
	for k in 400:
		Setting.try_roll(solo, b, 0, "cargo_box", rng)
		fares += solo.truck(0).part("cargo_box")["pending"]["lines"].filter(func(op): return Setting.line_option(op).ends_with("_fare")).size()
		Setting.choose(solo, 0, "cargo_box", true)
	check_eq(fares, 0, "개인 기사 400번 돌려 운임 줄")
	agency.money = 1 << 40
	for k in 400:
		Setting.try_roll(agency, b, 0, "cargo_box", rng)
		fares += agency.truck(0).part("cargo_box")["pending"]["lines"].filter(func(op): return Setting.line_option(op).ends_with("_fare")).size()
		Setting.choose(agency, 0, "cargo_box", true)
	check(fares > 0, "대리점 400번 돌려도 운임 줄이 안 뜸")
	_lines(solo, 0, "cargo_box", 2, ["city_fare"])
	solo.company_stage = GameState.SOLO
	check_eq(solo.truck(0).part("cargo_box")["lines"], ["city_fare"], "이미 붙은 줄은 그대로")


## 연속 배송: 시내 바퀴에서 선 곳마다 확률로 옆집까지. 건수 그대로, 건너뛴 집은 안 서고 앞 집과 같은 때 배송 ("chain": true)
func test_chain_lap() -> void:
	var s := _game([10], true, "city")
	_lines(s, 0, "side_step", 4, ["chain", "chain", "chain"])   # 60%
	var rng := _rng(5)
	Trip.advance(s, b, 0, 0.000001, rng)   # 바퀴 출발
	var t := s.truck(0)
	var c := t.lap_chain.count(1)
	check_eq([t.lap_cargo, t.lap_chain.size()], [40, 40], "40건, 40집 자리")
	check(c > 5 and c <= 20, "60%%면 건너뛴 집이 꽤 됨 (%d)" % c)
	check_eq(t.lap_chain[0], 0, "첫 집은 늘 섬")
	for h in range(1, 40):
		check(not (t.lap_chain[h] == 1 and t.lap_chain[h - 1] == 1), "한 번 서서 최대 2건 (집 %d)" % (h + 1))
	check_near(Trip.lap_seconds(b, s, 0), 20.0 + 32.0 + (40 - c) * 0.5, 1e-9, "한 바퀴 = 실제로 선 곳만 정차")
	check_eq(Trip.stops(b, s, 0), 40, "stops = 집 자리 수 (건너뛴 집 포함)")
	# 건너뛴 첫 집 k: 앞 집 k−1 정차가 끝나는 때 같이 배송
	var k := t.lap_chain.find(1) + 1
	var done := 20.0 + 32.0 * (k - 1) / 41.0 + (k - 1 - t.lap_chain.slice(0, k - 1).count(1)) * 0.5
	Trip.advance(s, b, 0, done - 1e-6 - t.lap_clock, rng)
	check_eq(t.lap_delivered, k - 2, "앞 집 끝나기 직전: 집 %d까지" % (k - 2))
	var ev := Trip.advance(s, b, 0, 2e-6, rng).filter(func(e): return e["type"] == "parcel")
	check_eq(ev.map(func(e): return [e["house"], e.get("chain", false)]), [[k - 2, false], [k - 1, true]], "앞 집 + 옆집(chain) 같은 때")
	check_near(Trip.lap_stop_progress(b, s, 0), k - 1, 1e-5, "트럭은 앞 집(%d) 정차를 막 끝냄" % (k - 1))
	Trip.advance(s, b, 0, 32.0 / 41.0 + 0.25 - 1e-6, rng)   # 옆집 자리까지 + 0.25초 더 (옆집엔 안 섬)
	check_near(Trip.lap_stop_progress(b, s, 0), k + 0.25 / (32.0 / 41.0), 1e-6, "건너뛴 집 앞에서 안 서고 지나감")
	var all := Trip.advance(s, b, 0, Trip.lap_seconds(b, s, 0) - 1e-6 - t.lap_clock, rng).filter(func(e): return e["type"] == "parcel")
	check_eq(t.lap_delivered, 40, "바퀴 끝 직전에 40건 다")
	check_eq(all.filter(func(e): return e.get("chain", false)).size() + ev.size() - 1, c, "chain 이벤트 수 = 건너뛴 집 수")
	Trip.advance(s, b, 0, 2e-6, rng)
	check_eq(t.lap_delivered, 0, "바퀴 끝 → 새 바퀴")


## 연속 배송은 시내만 (동네·장거리 0, 난수도 안 씀). 평균 서는 곳·시간당 수입 = 굴린 결과의 평균
func test_chain_average() -> void:
	var s := _game([10], true, "city")
	_lines(s, 0, "side_step", 4, ["chain", "chain"])   # 40%
	_lines(s, 0, "cargo_box", 0, ["cargo"])   # 3.5% → 41.4건 (소수점)
	check_near(Trip.cargo(b, s, 0), 41.4, 1e-9, "41.4건")
	var t := s.truck(0)
	var rng := _rng(11)
	var sum := 0.0
	var n := 20000
	for k in n:
		Trip._start_lap(s, b, 0, rng, [])
		sum += ceili(t.lap_cargo) - t.lap_chain.count(1)
	var want := Trip._avg_stops(b, s, 0)
	check_near(sum / n / want, 1.0, 0.005, "평균 서는 곳 %.3f vs 굴린 평균 %.3f" % [want, sum / n])
	note("연속 배송 40%%, 41.4건: 평균 서는 곳 %.2f (굴림 %.2f)" % [want, sum / n])
	# 10시간 켜 두기 = 시간당 배송 수
	var g := _game([10], true, "city")
	_lines(g, 0, "side_step", 4, ["chain", "chain"])
	_lines(g, 0, "cargo_box", 0, ["cargo"])
	var parcels := 0
	for k in 600:
		parcels += Trip.advance(g, b, 0, 60.0, rng).filter(func(e): return e["type"] == "parcel").size()
	var per_hour := Trip.cargo(b, g, 0) * 3600.0 / Trip.avg_lap_seconds(b, g, 0)
	check_near(parcels / 10.0 / per_hour, 1.0, 0.015, "10시간 배송 %d건 vs 평균 %.1f건/시간" % [parcels, per_hour])
	# 동네·장거리는 0
	var solo := _game([10], false)
	_lines(solo, 0, "side_step", 4, ["chain", "chain", "chain"])
	Trip.advance(solo, b, 0, 1.0, rng)
	check(solo.truck(0).lap_chain.is_empty(), "동네에서 연속 배송이 걸림")
	var lg := _game([10], true, "long")
	_lines(lg, 0, "side_step", 4, ["chain", "chain", "chain"])
	Trip.advance(lg, b0, 0, 1.0, rng)
	check(lg.truck(0).lap_chain.is_empty() and Trip.route_id(lg, 0) == "long", "장거리에서 연속 배송이 걸림")
	check_near(Trip.avg_lap_seconds(b0, lg, 0), 428.0, 1e-9, "장거리 평균에도 안 들어감")


## 돌발 상황: 장거리 바퀴 출발 때 이벤트, 그 초만큼 바퀴가 길어짐 (복귀 길 한가운데에서 섬), 돈은 그대로
func test_incident_lap() -> void:
	var s := _game([10], true, "long")
	var rng := _rng(3)
	var first := Trip.advance(s, b1, 0, 0.000001, rng).filter(func(e): return e["type"] == "incident")
	check_eq(first, [{ "type": "incident", "kind": "flat", "seconds": 60.0 }, { "type": "incident", "kind": "drowsy", "seconds": 40.0 }],
			"출발 때 펑크·졸음 이벤트")
	var t := s.truck(0)
	check_eq(t.lap_delay, 100.0, "늦어지는 초 합")
	check_near(Trip.lap_seconds(b1, s, 0), 428.0 + 100.0, 1e-9, "428 + 100초")
	var back := 20.0 + 400.0 * 8.0 / 9.0 + 8.0   # 마지막 곳 정차 끝 = 복귀 시작
	var half := 400.0 / 9.0 / 2.0
	t.lap_clock = back + half - 1.0
	check(Trip.lap_stop_progress(b1, s, 0) < 8.5, "한가운데 전: 달리는 중")
	for at in [back + half + 0.001, back + half + 50.0, back + half + 99.999]:
		t.lap_clock = at
		check_near(Trip.lap_stop_progress(b1, s, 0), 8.5, 1e-6, "돌발 상황 동안 복귀 길 한가운데 (%.1f초)" % at)
	t.lap_clock = back + half + 100.0 + half * 0.5
	check_near(Trip.lap_stop_progress(b1, s, 0), 8.75, 1e-6, "다시 달림")
	t.lap_clock = 0.000001
	var ev := Trip.advance(s, b1, 0, 528.0 - 0.001, rng)
	var parcels := ev.filter(func(e): return e["type"] == "parcel")
	check_eq(parcels.size(), 40, "40건 다 배송 (돌발 상황은 바퀴 끝 쪽)")
	check_eq(parcels.map(func(e): return e["gross"]).reduce(func(a, x): return a + x, 0), 40 * Trip.parcel_pay(b1, s, 0), "돈 안 깎임")
	check_eq(t.lap_delivered, 40, "아직 같은 바퀴 (528초 전)")
	var next := Trip.advance(s, b1, 0, 0.002, rng)
	check_eq([t.lap_delivered, next.filter(func(e): return e["type"] == "incident").size()], [0, 2], "528초에 새 바퀴, 또 걸림")
	var city := _game([10], true, "city")
	check(Trip.advance(city, b1, 0, 100.0, rng).all(func(e): return e["type"] != "incident"), "시내에는 돌발 상황 없음")
	check_eq(city.truck(0).lap_delay, 0.0, "시내 늦어짐 0")


## 손 계산 숫자 bh. 확률 × (1 − 휴게소 패스), 상한 60%. 10만 번 굴려 1%p 안쪽. 평균(시간당·꺼둔 동안) = 확률 × 초
func test_incident_chance_and_average() -> void:
	var s := _game([10], true, "long")
	_lines(s, 0, "tire", 2, ["rest_pass"])   # 25% → 15% × 0.75
	var rng := _rng(21)
	var got := { "flat": 0, "drowsy": 0 }
	var n := 100000
	for k in n:
		var ev := []
		Trip._start_lap(s, bh, 0, rng, ev)
		for e in ev:
			got[e["kind"]] += 1
	check_near(got["flat"] / float(n), 0.15 * 0.75, 0.01, "펑크 11.25%")
	check_near(got["drowsy"] / float(n), 0.15 * 0.75, 0.01, "졸음 11.25%")
	note("휴게소 패스 25%%: 펑크 %.2f%% 졸음 %.2f%% (10만 바퀴)" % [got["flat"] * 100.0 / n, got["drowsy"] * 100.0 / n])
	check_near(Trip._avg_delay(bh, s, 0), (0.15 * 60 + 0.15 * 40) * 0.75, 1e-9, "평균 늦어짐 11.25초")
	_lines(s, 0, "tire", 4, ["rest_pass", "rest_pass", "rest_pass"])   # 150% → 상한 60%
	check_near(Trip._avg_delay(bh, s, 0), 15.0 * 0.4, 1e-9, "상한 60%: 15초 × 0.4 = 6초")
	var plain := _game([10], true, "long")
	var none := _game([10], true, "long")
	plain.truck(0).lap_route = "long"
	none.truck(0).lap_route = "long"
	check_near(Trip.avg_lap_seconds(bh, plain, 0), Trip.avg_lap_seconds(b0, none, 0) + 15.0, 1e-9, "평균 한 바퀴 = 428 + 15초")
	check_near(Trip.route_income(bh, plain, 0, "long") / Trip.route_income(b0, none, 0, "long"), 428.0 / 443.0, 1e-9, "시간당 = 428/443")
	check_near(Trip.route_income(bh, plain, 0, "city"), Trip.route_income(b0, none, 0, "city"), 1e-6, "시내 시간당 그대로")
	var away := Trip.apply_offline(plain, bh, 3 * 3600.0)   # 창고 4시간 안, 야간팀 50%
	check_eq(plain.today_sales, floori(Trip.route_income(bh, plain, 0, "long") * 3.0 * 0.5), "꺼둔 동안 = 평균 늦어짐을 넣은 시간당")
	check_eq(away["parcels"], floori(40 * 3600.0 / 443.0 * 3.0 * 0.5), "꺼둔 동안 배송 = 443초 바퀴")


## 자동: 바퀴 출발 때 더 버는 노선 (잠겼으면 시내). 수동은 그대로. 개인 기사는 스위치 없음
func test_auto_route() -> void:
	var rng := _rng(2)
	var s := _game([10, 9])
	check_eq([Trip.route_mode(s, 0), Trip.best_route(b, s, 0)], ["auto", "city"], "+10 세팅 없음: 시내가 더 범")
	check_eq([Trip.best_route(b20, s, 0), Trip.best_route(b20, s, 1)], ["long", "city"], "장거리 ×20: +10은 장거리, +9는 잠겨서 시내")
	Trip.advance(s, b20, 0, 0.001, rng)
	Trip.advance(s, b20, 1, 0.001, rng)
	check_eq([Trip.route_id(s, 0), Trip.route(s, 0), Trip.route_id(s, 1), Trip.route(s, 1)], ["long", "long", "city", "city"], "자동: 출발 때 고름")
	var g := _game([10])
	Trip.advance(g, b, 0, 0.001, rng)
	check_eq([Trip.route_id(g, 0), Trip.route(g, 0)], ["city", "city"], "진짜 json +10: 시내")
	# 수동
	check(Trip.set_route(b20, s, 0, "city"), "시내로")
	check_eq([Trip.route_mode(s, 0), Trip.route(s, 0), Trip.route_id(s, 0)], ["city", "city", "long"], "다음 바퀴부터 시내 (이번은 장거리)")
	s.truck(0).lap_clock = 10000.0
	Trip.advance(s, b20, 0, 0.001, rng)
	check_eq(Trip.route_id(s, 0), "city", "수동 시내: 장거리가 더 벌어도 시내")
	check(Trip.set_route(b, s, 0, "long") and Trip.route(s, 0) == "long", "수동 장거리")
	s.truck(0).lap_clock = 10000.0
	Trip.advance(s, b, 0, 0.001, rng)
	check_eq(Trip.route_id(s, 0), "long", "수동 장거리: 시내가 더 벌어도 장거리")
	check(Trip.set_route(b, s, 0, "auto") and Trip.route_mode(s, 0) == "auto", "다시 자동")
	check(not Trip.set_route(b, s, 1, "long") and Trip.set_route(b, s, 1, "auto") and Trip.set_route(b, s, 1, "city"), "+9: 장거리만 못 고름")
	check(not Trip.set_route(b, s, 0, "town") and not Trip.set_route(b, s, 0, ""), "모르는 id")
	var solo := _game([12], false)
	check(not Trip.set_route(b, solo, 0, "auto") and not Trip.set_route(b, solo, 0, "city"), "개인 기사는 스위치 없음")
	check_eq([Trip.route_mode(solo, 0), Trip.best_route(b20, solo, 0)], ["auto", "city"], "개인 기사: 자동, 추천 시내")
	Trip.advance(solo, b20, 0, 0.001, rng)
	check_eq(Trip.route_id(solo, 0), "town", "개인 기사 = 동네")
	# 꺼둔 동안: 자동이면 지금 더 버는 쪽
	var off := _game([10])
	Trip.apply_offline(off, b20, 3 * 3600.0)
	check_eq(off.today_sales, floori(Trip.route_income(b20, off, 0, "long") * 3.0 * 0.5), "꺼둔 동안 자동 = 장거리 숫자로")
	check_eq(off.truck(0).lap_route, "", "꺼둔 동안은 이번 바퀴를 안 바꿈")


## 자동이 노선 옵션·돌발 상황 평균까지 넣어 고름: 같은 +22 트럭이 옵션에 따라 다른 노선
func test_auto_uses_options() -> void:
	var s := _game([22])
	_lines(s, 0, "side_step", 4, ["unload_speed", "chain", "city_fare"])
	var l := _game([22])
	_lines(l, 0, "turbo", 4, ["long_speed", "long_speed", "long_fare"])
	_lines(l, 0, "tire", 4, ["rest_pass", "long_fare", "long_fare"])
	check_eq([Trip.best_route(b, s, 0), Trip.best_route(b, l, 0)], ["city", "long"], "주택가 빌드 → 시내, 장거리 빌드 → 장거리")
	for g: GameState in [s, l]:
		var want := "long" if Trip.route_income(b, g, 0, "long") > Trip.route_income(b, g, 0, "city") else "city"
		check_eq(Trip.best_route(b, g, 0), want, "best_route = route_income 비교")


## 저장 형식 15: 스위치 왕복, 형식 14까지는 "auto", 모르는 값은 "auto", 못 가는 트럭의 "long"은 "auto". 바퀴 굴린 것은 저장 안 함
func test_save15() -> void:
	var s := _game([12, 12, 9])
	s.truck(0).route = "long"
	s.truck(0).lap_route = "long"
	s.truck(1).route = "city"
	s.truck(0).lap_delay = 60.0
	s.truck(0).lap_chain = PackedByteArray([0, 1])
	var d: Dictionary = JSON.parse_string(JSON.stringify(Save.to_dict(s, 1794000000)))
	check_eq(d["version"], float(Save.FORMAT_VERSION), "지금 저장 형식")
	check(not d["trucks"][0].has("lap_chain") and not d["trucks"][0].has("lap_delay"), "바퀴 굴린 것은 저장 안 함")
	var r := Save.from_dict(d, b)
	check_eq(r["status"], Save.Status.OK, "읽힘 (%s)" % r["error"])
	var got: GameState = r["state"]
	check_eq(got.trucks.map(func(t): return [t.route, t.lap_route]), [["long", "long"], ["city", ""], ["auto", ""]], "스위치 왕복")
	check_eq([got.truck(0).lap_delay, got.truck(0).lap_chain.size()], [0.0, 0], "불러오면 그 바퀴는 돌발·연속 없이")
	var d14 := d.duplicate(true)
	d14["version"] = 14
	d14["trucks"][1]["route"] = ""
	var g14: GameState = Save.from_dict(d14, b)["state"]
	check_eq(g14.trucks.map(func(t): return [t.route, t.lap_route]), [["auto", "long"], ["auto", ""], ["auto", ""]], "형식 14: 스위치는 전부 자동")
	var dx := d.duplicate(true)
	dx["trucks"][1]["route"] = "moon"
	dx["trucks"][2]["route"] = "long"   # +9 (손으로 고침)
	var gx: GameState = Save.from_dict(dx, b)["state"]
	check_eq([gx.truck(1).route, gx.truck(2).route], ["auto", "auto"], "모르는 값·못 가는 트럭의 장거리 → 자동")
	var db := d.duplicate(true)
	db["trucks"][0]["route"] = 3
	check_eq(Save.from_dict(db, b)["status"], Save.Status.BROKEN, "route = 3 을 못 걸러냄")
