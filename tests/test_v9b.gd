## v9b C1: 장거리 새 규칙 (한 곳에 상자 5개·정차 2배·Trip.stops), 상자 기준 집계, 방문 뽑힐 무게, 명함 = 켜 둔 시간, 라이벌 오르락내리락
## 장거리 손 계산 숫자(한 바퀴 428초 등)는 test_long.gd, 주간 방문 나머지 규칙은 test_visitor.gd
extends "res://tests/test_base.gd"

const Achievement = preload("res://scripts/core/achievement.gd")
const Balance = preload("res://scripts/core/balance.gd")
const Company = preload("res://scripts/core/company.gd")
const GameState = preload("res://scripts/core/game_state.gd")
const Master = preload("res://scripts/core/master.gd")
const Quest = preload("res://scripts/core/quest.gd")
const Trip = preload("res://scripts/core/trip.gd")
const TruckState = preload("res://scripts/core/truck_state.gd")
const Visitor = preload("res://scripts/core/visitor.gd")

const DAY := 86400
const WEEK := 7 * DAY
const MON_1116 := 1794787200   ## 2026-11-16 월요일 0시 (현지)

var b: Balance = Balance.from_dict(hand_calc(real_balance_dict()))   # v11 C39 손 계산에 엔진 구간 적재(+N건)가 안 섞이게 (구간은 test_tier.gd)


func _rng(seed_value: int) -> RandomNumberGenerator:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	return rng


## real json을 고친 balance (검사 통과해야 함)
func _with(change: Callable) -> Balance:
	var d := hand_calc(real_balance_dict())
	change.call(d)
	var bal: Balance = Balance.from_dict(d)
	assert(bal.is_ok(), ", ".join(bal.errors))
	return bal


func _events(s: GameState, type: String) -> Array:
	return s.take_events().filter(func(e): return e["type"] == type)


## 대리점, 트럭마다 단계 (long이면 내 트럭이 장거리 의뢰 중 = v11 C15 long_left > 0, 이번 바퀴도 장거리), 퀘스트·주간 목표 끝 (보상이 안 섞이게)
func _agency(stars: Array, long := true) -> GameState:
	var s := GameState.new_game()
	s.trucks.clear()
	for star in stars:
		var t := TruckState.new()
		t.star = star
		s.trucks.append(t)
	s.company_stage = GameState.AGENCY
	s.quest_index = Quest.count(b)
	s.weekly_done = true
	if long:
		s.long_left = 1e9   # LongJob.tick을 안 불러서 안 끝남
		s.truck(0).lap_route = "long"
	return s


## json·검사: 장거리 한 곳 5개·정차 2배, 동네·시내 1개·1배, 무게, 명함 24시간 4%, 오르락내리락 1~2%. 틀린 숫자는 막힘
func test_json() -> void:
	check(b.is_ok(), "진짜 balance.json에 문제가 있음: %s" % ", ".join(b.errors))
	check_eq([b.routes["long"]["boxes_per_stop"], b.routes["long"]["stop_time_mult"], b.routes["long"]["stops_mult"]], [5, 2.0, 2.0],
			"장거리: 한 곳 상자 5개, 정차 2배, 건수 = 시내와 같음 (×2)")
	for id in ["town", "city"]:
		check_eq([b.routes[id]["boxes_per_stop"], b.routes[id]["stop_time_mult"]], [1, 1.0], "%s: 한 곳 1건, 정차 1배" % id)
	var d := hand_calc(real_balance_dict())
	d["routes"]["town"].erase("boxes_per_stop")
	d["routes"]["town"].erase("stop_time_mult")
	var old: Balance = Balance.from_dict(d)
	check(old.is_ok() and old.routes["town"]["boxes_per_stop"] == 1 and old.routes["town"]["stop_time_mult"] == 1.0, "json에 없으면 1·1.0으로 읽음")
	check_eq(b.visitor_weights, { "master": 3.0, "magician": 3.0, "insurer": 1.0, "dealer": 1.0 }, "무게 3·3·1·1")
	check_eq([b.visitor_card_per_day, Array(b.rival_wobble)], [0.04, [0.01, 0.02]], "명함 24시간 4%, 라이벌 ±1~2%")
	check(not real_balance_dict()["visitors"].has("card_drop"), "옛 card_drop은 json에서 지움")
	for c in [
		[func(x): x["routes"]["long"]["boxes_per_stop"] = 0, "routes.long.boxes_per_stop = 0"],
		[func(x): x["routes"]["long"]["boxes_per_stop"] = 2.5, "routes.long.boxes_per_stop = 2.5"],
		[func(x): x["routes"]["long"]["stop_time_mult"] = 0, "routes.long.stop_time_mult = 0"],
		[func(x): x["company"].erase("rival_wobble"), "company.rival_wobble 이 없음"],
		[func(x): x["company"]["rival_wobble"] = [0.02, 0.01], "최대가 최소 이상이어야 함"],
		[func(x): x["company"]["rival_wobble"] = [0.01], "company.rival_wobble 길이가 1개"],
		[func(x): x["company"]["rival_wobble"] = [0.01, 1.5], "company.rival_wobble[1] = 1.5"],
		[func(x): set_rivals(x, [100.0, 103.0]), "company.chapters[1].rivals[1] = 103"],   # 100 × 1.02 > 103 × 0.98: 순서가 바뀔 수 있음
	]:
		var dd := hand_calc(real_balance_dict())
		c[0].call(dd)
		var bad: Balance = Balance.from_dict(dd)
		check(not bad.is_ok() and ", ".join(bad.errors).contains(c[1]), "%s 를 못 잡음: %s" % [c[1], bad.errors])


## Trip.stops: 동네·시내는 실은 건수, 장거리는 ceil(건수 ÷ 5). 멈춰 있는 시간 합 = 시내의 40%. 화면 자리(lap_stop_progress)도 서는 곳 기준
func test_stops() -> void:
	var town := GameState.new_game()
	check_eq([Trip.stops(b, town, 0), Trip.lap_cargo(b, town, 0)], [20, 20], "동네: 서는 곳 = 실은 건수")
	var s := _agency([10, 10])
	check_eq([Trip.route_id(s, 1), Trip.stops(b, s, 1), Trip.lap_cargo(b, s, 1)], ["city", 40, 40], "시내: 서는 곳 = 실은 건수 40")
	check_eq([Trip.route_id(s, 0), Trip.lap_cargo(b, s, 0), Trip.stops(b, s, 0)], ["long", 40, 8], "장거리: 40건 → 8곳")
	var long_stop := Trip.stops(b, s, 0) * Trip._stop(b, s, 0)
	var city_stop := Trip.stops(b, s, 1) * Trip._stop(b, s, 1)
	check_near(long_stop / city_stop, 0.4, 1e-9, "멈춰 있는 시간 합 = 시내의 40% (8곳 × 1.0초 ÷ 40집 × 0.5초)")
	check_near(Trip.lap_seconds(b, s, 0), 20.0 + 400.0 + 8.0, 1e-9, "한 바퀴 = 싣기 20 + 달리기 400 + 8곳 × 1.0")
	s.truck(0).lap_cargo = 42
	check_eq(Trip.stops(b, s, 0), 9, "42건 → 9곳 (마지막 곳은 2건)")
	check_near(Trip.lap_seconds(b, s, 0), 20.0 + 400.0 + 9.0, 1e-9, "마지막 곳도 정차 한 곳 몫")
	s.truck(0).lap_clock = 20.0 + 400.0 + 9.0 - 0.5   # 마지막 곳 지나 복귀 중
	var p := Trip.lap_stop_progress(b, s, 0)
	check(p > 9.0 and p < 10.0, "복귀 구간 = 서는 곳 9 ~ 10 (%s)" % p)


## 한 바퀴 배송: 곳마다 상자 5개가 같은 순간에 (house = 곳 번호), 남은 2건은 마지막 곳. 바퀴 끝 = 싣기 + 달리기 + 9곳
func test_lap_events() -> void:
	var d := hand_calc(real_balance_dict())
	d["trip"]["base_cargo"] = 21   # 21 × 2 = 42건 → 9곳
	d["routes"]["long"]["incidents"] = {}   # v9c 돌발 상황 없이 (손으로 센 바퀴 시간)
	var b42: Balance = Balance.from_dict(d)
	var s := _agency([10])
	s.parcels_total = 1   # v11 C62 새 판 첫 바퀴가 아님 (배송한 적 있는 저장: 싣기부터 손 계산)
	var rng := _rng(1)
	var times := {}   # house → [배송 시각들]
	var clock := 0.0
	var step := 0.05
	var lap := 20.0 + 400.0 + 9.0
	while clock < lap - step:
		clock += step
		for e in Trip.advance(s, b42, 0, step, rng):
			if e["type"] == "parcel":
				times.get_or_add(e["house"], []).append(clock)
	check_eq(times.keys(), range(9), "곳 0~8")
	check_eq(times.values().map(func(t): return t.size()), [5, 5, 5, 5, 5, 5, 5, 5, 2], "곳마다 5건, 마지막 2건")
	check(times.values().all(func(t): return t.max() - t.min() < 1e-9), "한 곳 상자는 같은 진행 칸에서 한꺼번에")
	for k in 9:   # 곳 k+1 끝 = 20 + 400 × (k+1)/10 + (k+1) × 1.0
		var want := 20.0 + 400.0 * (k + 1) / 10.0 + (k + 1)
		check(times[k][0] >= want - 1e-6 and times[k][0] < want + step + 1e-6, "곳 %d 배송 시각 %.2f ≈ %.2f" % [k, times[k][0], want])
	check_eq([s.long_laps, s.truck(0).lap_delivered], [1, 42], "바퀴 끝 직전: 42건 다 배송, 1바퀴")
	Trip.advance(s, b42, 0, 1.0, rng)
	check_eq([s.long_laps, s.truck(0).lap_delivered], [2, 0], "바퀴 끝 → 다음 장거리 바퀴")


## 건수로 세는 것은 상자 기준: 한 바퀴 40건 → 배송 수·주간 목표·경험치(장거리 1건 경험치 × 40, v11 C15 = 시내 15 × 배수)·급송 50건 중 40건·스페어(드랍 확률 1이면 40개)·퀘스트
func test_box_counts() -> void:
	var bd := _with(func(x): x["engine"]["spare_drop_chance"] = 1.0)
	var s := _agency([10])
	s.weekly_done = false
	s.rush_left = 50
	s.driver_level = 50   # 만렙: 경험치가 평판으로 그대로
	var before := [s.parcels_total, s.weekly_parcels, s.reputation, s.spares]
	var n := 0
	var rush := 0
	for e in Trip.advance(s, bd, 0, 428.0 - 0.001, _rng(2)):
		if e["type"] == "parcel":
			n += 1
			rush += 1 if e["rush"] else 0
	check_eq([n, rush, s.rush_left], [40, 40, 10], "40건 배송, 급송 40건 쓰고 10건 남음")
	var xp := Trip._xp_per_parcel(bd, s, 0)
	check_eq([s.parcels_total - before[0], s.weekly_parcels - before[1], s.reputation - before[2], s.spares - before[3]], [40, 40, 40 * xp, 40],
			"배송 수 +40, 주간 +40, 경험치 %d × 40, 스페어 +40 (상자마다)" % xp)
	# 배송 수 퀘스트도 상자 기준 (parcels_total)
	var q := _agency([10])
	q.quest_index = 0
	q.parcels_total = 0
	Trip.advance(q, b, 0, 428.0 - 0.001, _rng(3))
	check_eq(q.parcels_total, 40, "퀘스트가 보는 배송 수 = 상자 40")
	# 꺼둔 동안은 주 노선 (v11 C15: 의뢰 중이어도 장거리 아님): 시내 40건 72초 바퀴
	var off := _agency([10])
	var r := Trip.apply_offline(off, b, 3 * 3600.0)
	check_eq(r["parcels"], floori(40 * 3600.0 / 72.0 * 3.0 * b.night_rates[0]), "꺼둔 3시간 (야간팀 Lv1) 배송 = 시내 바퀴")


## 평균 서는 곳: 소수 적재량(40.6건)이면 40건(8곳) 40% · 41건(9곳) 60% → 8.6곳. 1시간 켜 둔 배송이 평균과 맞음
func test_avg_stops() -> void:
	var bf := _with(func(x):
		x["routes"]["long"]["stops_mult"] = 2.03   # 20 × 2.03 = 40.6건
		x["routes"]["long"]["incidents"] = {})   # 돌발 상황(v9c)은 test_v9c.gd
	var s := _agency([20])
	check_near(Trip.cargo(bf, s, 0), 40.6, 1e-9, "평균 40.6건")
	check_near(Trip._avg_stops(bf, s, 0), 0.4 * 8 + 0.6 * 9, 1e-9, "평균 서는 곳 8.6")
	var drive := 60000.0 / 300.0
	check_near(Trip.avg_lap_seconds(bf, s, 0), 20.3 + drive + 8.6 * 1.0, 1e-9, "평균 한 바퀴 = 싣기 20.3 + 달리기 200 + 8.6곳")
	var town := GameState.new_game()
	check_near(Trip._avg_stops(b, town, 0), Trip.cargo(b, town, 0), 1e-12, "동네: 평균 서는 곳 = 평균 적재량")
	var rng := _rng(4)
	var parcels := 0
	for k in 3600 * 5:
		for e in Trip.advance(s, bf, 0, 0.2, rng):
			parcels += 1 if e["type"] == "parcel" else 0
	var per_hour := 40.6 * 3600.0 / Trip.avg_lap_seconds(bf, s, 0)
	check(absf(parcels - per_hour) <= 41.0, "1시간 %d건 ≈ 평균 %.1f건 (한 바퀴 안쪽)" % [parcels, per_hour])
	note("40.6건 장거리 +20: 1시간 %d건, 평균 %.1f건" % [parcels, per_hour])


## 무게 뽑기 (쿨타임 3~4주 + 쿨타임이 끝나면 명장·마술사 3, 보험사·부품상 1): 평균 몇 주에 한 번 (기대 5.4·3.2주, ±0.3주). 6000주
func test_visitor_weights() -> void:
	var s := GameState.new_game()
	s.truck(0).star = 10
	s.master_unlocked = true
	s.milestones_done = [10]
	s.quest_index = Quest.count(b)
	var rng := _rng(5)
	var got := {}
	for id in Visitor.IDS:
		got[id] = 0
	var weeks := 6000
	for w in weeks + 1:
		Master.tick(s, b, MON_1116 + w * WEEK + 60, rng)   # 전화를 안 받음 (no_call). 쿨타임은 방문과 같게 걸림
		if w > 0:   # 열린 주는 늘 명장
			got[Visitor.week_who(s)] += 1
		s.take_events()
	var every := {}
	for id in Visitor.IDS:
		every[id] = weeks / float(got[id])
	for id in ["master", "magician"]:
		check_near(every[id], 5.4, 0.3, "%s 평균 %.2f주에 한 번 (기대 약 5.4주)" % [id, every[id]])
	for id in ["insurer", "dealer"]:
		check_near(every[id], 3.2, 0.3, "%s 평균 %.2f주에 한 번 (기대 약 3.2주)" % [id, every[id]])
	note("6000주: %s → 평균 %s주에 한 번" % [got, every.values().map(func(x): return snappedf(x, 0.01))])


## 명함 = 켜 둔 시간: 놓친 주에 24시간 켜 두면 4% (1시간씩 24번도 같음), 꺼 둔 동안(apply_offline)·보조 트럭 진행은 안 굴림, 놓친 주가 아니면 난수 안 씀
func test_card_by_time() -> void:
	var s := _missed_master()
	var rng := _rng(6)
	var hits := 0
	for k in 100000:
		s.visit_cards = []
		Visitor.on_time(s, b, DAY, rng)
		hits += s.visit_cards.size()
	check_near(hits / 100000.0, 0.04, 0.003, "24시간 한 번에: 4%% (%.4f)" % (hits / 100000.0))
	var hits_h := 0
	for k in 20000:
		s.visit_cards = []
		for h in 24:
			Visitor.on_time(s, b, 3600.0, rng)
		hits_h += s.visit_cards.size()
	s.take_events()
	check_near(hits_h / 20000.0, 0.04, 0.006, "1시간씩 24번: 4%% (%.4f)" % (hits_h / 20000.0))
	check_near(1.0 - pow(1.0 - b.visitor_card_per_day, 1.0 / 24.0), 0.0017, 0.0001, "1시간마다 약 0.17%")
	# 꺼 둔 동안·보조 트럭은 안 굴림 (확률 1이어도), 내 트럭 켜 둔 진행은 굴림
	var b1 := _with(func(x): x["visitors"]["card_per_day"] = 1.0)
	var off := _missed_master()
	off.trucks.append(TruckState.new())
	off.company_stage = GameState.AGENCY
	Trip.apply_offline(off, b1, 10 * 3600.0)
	check_eq(Visitor.cards(off), [], "꺼 둔 10시간: 명함 없음")
	Trip.advance(off, b1, 1, 600.0, _rng(7))
	check_eq(Visitor.cards(off), [], "보조 트럭 진행: 명함 없음")
	Trip.advance(off, b1, 0, 1.0, _rng(7))
	check_eq(Visitor.cards(off), ["master"], "내 트럭 켜 둔 1초 (확률 1): 명함")
	# 놓친 주가 아니면 난수를 안 씀
	var fresh := GameState.new_game()
	var r := _rng(8)
	var st := r.state
	Visitor.on_time(fresh, b1, DAY, r)
	check_eq([Visitor.cards(fresh), r.state == st], [[], true], "놓친 주가 아님: 명함 없음, 난수 그대로")


## 이번 주 명장을 no_show로 놓친 상태 (월요일에 화요일을 고르고 수요일에 켬)
func _missed_master() -> GameState:
	var s := GameState.new_game()
	s.truck(0).star = 10
	s.master_unlocked = true
	s.milestones_done = [10]
	s.quest_index = Quest.count(b)
	Master.tick(s, b, MON_1116 + 60, _rng(30))
	Visitor.pick_day(s, 1, MON_1116 + 60)
	Master.tick(s, b, MON_1116 + 2 * DAY + 3600, _rng(30))
	s.take_events()
	check_eq(Visitor.missed(s), "master", "준비: 명장 no_show")
	return s


## 라이벌 오르락내리락: 자라는 3주는 안 흔들림, 다 자란 뒤 ±1~2% (부호 반반, 평균 = 다 자란 값), 같은 주 같은 값, 라이벌마다 다름, 순서 그대로.
## 시뮬(tools/tune_sim.py rival_wobble)과 같은 식: 파이썬으로 뽑은 값과 같아야 함
func test_rival_wobble() -> void:
	var s := GameState.new_game()
	s.money = 10 ** 15
	Master.tick(s, b, MON_1116 + 60, _rng(9))
	rural_first(s)   # v11 C34 창업 조건
	check(Company.found(b, s), "창업")
	var w0 := s.chapter_week
	for k in b.rival_growth_weeks:   # 자라는 동안: 흔들림 없음
		s.weekly_week = w0 + k
		var left := b.rival_growth_weeks - k
		var got := Company.rival_sales(b, s)
		var same := true
		for i in b.chapters[1]["rivals"].size():
			same = same and absf(got[i] - b.chapters[1]["rivals"][i] / pow(1.0 + b.rival_growth, left)) < 1e-6
		check(same, "창업 뒤 %d주: json ÷ (1 + 성장)^%d 그대로 (안 흔들림)" % [k, left])
	var sums := PackedFloat64Array()
	sums.resize(b.chapters[1]["rivals"].size())
	var plus := 0
	var bad_range := 0
	var bad_order := 0
	var all_same_weeks := 0
	var weeks := 5000
	for k in weeks:
		s.weekly_week = w0 + b.rival_growth_weeks + k
		var got := Company.rival_sales(b, s)
		var ratios := []
		for i in b.chapters[1]["rivals"].size():
			var x: float = got[i] / b.chapters[1]["rivals"][i] - 1.0
			ratios.append(x)
			sums[i] += got[i] / b.chapters[1]["rivals"][i]
			plus += 1 if x > 0.0 else 0
			if absf(x) < 0.01 - 1e-12 or absf(x) > 0.02 + 1e-12:
				bad_range += 1
			if i > 0 and got[i] <= got[i - 1]:
				bad_order += 1
		if ratios.all(func(x): return absf(x - ratios[0]) < 1e-12):
			all_same_weeks += 1
	check_eq([bad_range, bad_order, all_same_weeks], [0, 0, 0], "다 자란 뒤 5000주: 크기 1~2% 밖, 순서 바뀜, 라이벌이 다 같은 주")
	check_near(plus / float(weeks * b.chapters[1]["rivals"].size()), 0.5, 0.02, "오른 비율 약 반")
	for i in b.chapters[1]["rivals"].size():
		check_near(sums[i] / weeks, 1.0, 0.002, "라이벌 %d 평균 = 다 자란 값 (%.5f)" % [i, sums[i] / weeks])
	s.weekly_week = w0 + 10
	var a := Company.rival_sales(b, s)
	var other := GameState.new_game()
	other.company_stage = GameState.AGENCY
	other.chapter_week = w0 - 30
	other.weekly_week = w0 + 10
	check_eq(Company.rival_sales(b, other), a, "같은 주 = 같은 값 (다른 게임·저장 없이)")
	# 시뮬과 같은 식 (파이썬 tune_sim.rival_wobble(0.01, 0.02, 주, k)로 뽑은 값)
	for c in [[2920, 0, -0.011956294532865286], [2920, 9, 0.013269516211003066], [2921, 0, 0.01923463531769812], [-5, 3, 0.014845404578372835]]:
		check_near(Company._wobble(b, c[0], c[1]), c[2], 1e-12, "주 %d 라이벌 %d = 시뮬 값" % [c[0], c[1]])
	note("다 자란 뒤 5000주 평균 배수: %s" % [Array(sums).map(func(x): return snappedf(x / weeks, 0.0001))])


## 한 번 딴 시내 1위는 그 뒤 순위가 내려가도 안 사라짐 (알림 한 번, 업적 rank_first 그대로)
func test_rank_first_stays() -> void:
	var s := GameState.new_game()
	s.money = 10 ** 15
	Master.tick(s, b, MON_1116 + 60, _rng(10))
	rural_first(s)
	Company.found(b, s)
	var mine := Company.hourly_sales(b, s)
	var bt := _with(func(x):
		set_rivals(x, [mine * 0.5, mine])   # 1위 라이벌 = 나와 같음 → 내려간 주엔 1위, 오른 주엔 2위
		x["company"]["rival_growth_weeks"] = 0)
	var down := -1
	var up := -1
	for k in 50:
		var w := s.chapter_week + k
		if down < 0 and Company._wobble(bt, w, 1) < 0.0:
			down = w
		if up < 0 and down >= 0 and w > down and Company._wobble(bt, w, 1) > 0.0:
			up = w
	check(down >= 0 and up > down, "준비: 내려간 주 %d 뒤 오른 주 %d" % [down, up])
	s.weekly_week = down
	Company.check_first(s, bt)
	check_eq([Company.rank(bt, s), s.rank_first_done, _events(s, "rank_first").size()], [1, true, 1], "내려간 주: 1위, 알림 한 번")
	s.weekly_week = up
	Company.check_first(s, bt)
	check_eq([Company.rank(bt, s), s.rank_first_done, _events(s, "rank_first").size()], [2, true, 0], "오른 주: 2위가 돼도 1위 기록 그대로, 알림 없음")
	check_eq(Achievement._value(bt, s, { "kind": "rank_first" }), 1, "업적 rank_first 값 그대로 1")
