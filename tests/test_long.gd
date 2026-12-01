## v7b C1 → v11 C15: 장거리 노선 바퀴 (routes.long 시간 숫자), 잠금 (대리점 + 그 트럭 +10), 터보, 꺼둔 동안, 저장.
## v11 C15: 장거리는 의뢰 중(state.long_left > 0)인 내 트럭만, 다음 바퀴부터. 노선 스위치는 계산에 안 닿음 (test_v9c test_auto_route).
##   장거리 바퀴 단가·경험치 = 주 노선 × (주 노선 시간당 배송 수 ÷ 장거리 시간당 배송 수) → 시간당 = 주 노선 (Trip._long_scale).
##   전화·받기·배수 몫·실패는 test_long_job.gd
## v9b: 장거리 바퀴 = 건수는 시내와 같은 40건, 한 곳에 상자 5개 → 8곳, 한 곳 정차 2배. 서는 곳·상자 기준 집계는 test_v9b.gd.
## 손으로 센 숫자 (+10 대리점, 출력 150): 시내 = 40건·싣기 20초·달리기 32초·정차 0.5초 = 72초, 장거리 = 40건 8곳·싣기 20·달리기 400·정차 1초 = 428초
extends "res://tests/test_base.gd"

const Ability = preload("res://scripts/core/ability.gd")
const Balance = preload("res://scripts/core/balance.gd")
const Driver = preload("res://scripts/core/driver.gd")
const GameState = preload("res://scripts/core/game_state.gd")
const LongJob = preload("res://scripts/core/long_job.gd")
const Quest = preload("res://scripts/core/quest.gd")
const Save = preload("res://scripts/core/save.gd")
const Setting = preload("res://scripts/core/setting.gd")
const TruckState = preload("res://scripts/core/truck_state.gd")
const Trip = preload("res://scripts/core/trip.gd")

var real: Balance = Balance.load_file()
## 돌발 상황 없음 (손으로 셈. 돌발은 test_v9c.gd)
var b: Balance = _plain(false)
## + 대형·VIP 끔 (배송 1건 돈이 늘 같아서 손으로 셈)
var bn: Balance = _plain(true)


func _plain(no_special: bool) -> Balance:
	var d := hand_calc(real_balance_dict())   # v11 C39 구간 적재가 안 섞이게
	d["routes"]["long"]["incidents"] = {}
	if no_special:
		d["special"]["large"]["share"] = 0.0
		d["special"]["vip"]["share"] = 0.0
	var bal: Balance = Balance.from_dict(d)
	assert(bal.is_ok(), ", ".join(bal.errors))
	return bal


## 트럭들 (단계 목록), 대리점이면 agency, 퀘스트·주간 목표 끝 (보상 돈·경험치가 안 섞이게)
func _game(stars: Array, agency: bool) -> GameState:
	var s := GameState.new_game()
	s.trucks.clear()
	for star in stars:
		var t := TruckState.new()
		t.star = star
		s.trucks.append(t)
	s.quest_index = Quest.count(b)
	s.weekly_done = true
	if agency:
		s.company_stage = GameState.AGENCY
	return s


func _rng(seed_value: int) -> RandomNumberGenerator:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	return rng


## json: 장거리 시간 숫자, 터보 부품·옵션 (v11 C13: 장거리 속도 지움 → 전체 운임), 틀린 숫자는 막힘.
## v11 C15: 장거리 경험치 칸(xp_per_parcel)·price_mult는 json에서 지움 (돈·경험치는 주 노선 기준, Trip._long_scale)
func test_json_long() -> void:
	check(real.is_ok(), "진짜 balance.json에 문제가 있음: %s" % ", ".join(real.errors))
	var lr: Dictionary = real.routes["long"].duplicate()
	check(not lr.has("price_mult") or lr["price_mult"] == 1.0, "장거리 price_mult 칸 없음 (읽으면 1)")
	lr.erase("price_mult")
	lr.erase("incidents")   # v9c 돌발 상황: test_v9c.gd
	check_eq(lr, { "road_mult": 5.0, "stops_mult": 2.0, "boxes_per_stop": 5, "stop_time_mult": 2.0, "unlock_star": 10, "boost_legs": 1 },
			"장거리 (v9b): 도로 ×5, 건수 ×2 (시내와 같음), 한 곳 상자 5개, 정차 2배, +10 (v11 C15: 경험치 칸 없음), 오버부스트 구간 칸 없음 = 1 (v11 C49)")
	check_eq([Setting.unlock_stage(b, "turbo"), Setting.unlock_star(b, "turbo")], [GameState.AGENCY, 10], "터보 = 대리점 + +10")
	check_eq(b.setting_parts["turbo"]["options"], PackedStringArray(["speed", "fuel_cut", "fare_all", "city_fare", "downtown_fare", "junk_ride",
			"junk_scent", "junk_cupholder", "junk_radio", "junk_gloss", "nitro_fare"]), "터보 옵션 (v11 C13: 전체 운임·도시 운임·니트로)")
	check(not b.setting_options.has("long_speed") and not b.setting_options.has("long_fare") and not b.setting_options.has("rest_pass"),
			"장거리 옵션 3개는 지움 (v11 C13)")
	check(Setting.option_chances(b, "turbo", 0).has("fare_all"), "순정 터보에서 전체 운임이 안 뜸")
	for c in [
		[func(d): d["routes"].erase("long"), "routes.long 가 없거나"],
		[func(d): d["routes"]["long"]["xp_per_parcel"] = 1.5, "routes.long.xp_per_parcel = 1.5"],
		[func(d): d["routes"]["long"]["unlock_star"] = 31, "routes.long.unlock_star = 31"],
		[func(d): d["setting"]["options"]["fare_all"]["values"] = [0.05, 0.08, 0.12, 0.2], "setting.options.fare_all.values 길이"],
	]:
		var d := real_balance_dict()
		c[0].call(d)
		var bad: Balance = Balance.from_dict(d)
		check(not bad.is_ok() and ", ".join(bad.errors).contains(c[1]), "%s 를 못 잡음: %s" % [c[1], bad.errors])


## 잠금: 그 트럭 +10 (v11 C34b 시골도. 장거리 의뢰는 내 트럭 = LongJob.unlocked). 터보는 그대로 대리점 + +10. 옛 스위치는 노선에 안 닿음
func test_lock() -> void:
	var solo := _game([10], false)
	check(Trip.can_long(b, solo, 0) and LongJob.unlocked(b, solo), "v11 C34b 개인 기사(시골) +10이면 의뢰가 열림")
	check(not Setting.unlocked(b, solo, 0, "turbo"), "개인 기사 +10인데 터보가 열림 (터보는 대리점부터 그대로)")
	var solo9 := _game([9], false)
	check(not Trip.can_long(b, solo9, 0) and not LongJob.unlocked(b, solo9), "시골 +9인데 의뢰가 열림")
	var s := _game([10, 9], true)
	check_eq([Trip.can_long(b, s, 0), Trip.can_long(b, s, 1), LongJob.unlocked(b, s)], [true, false, true], "대리점: +10 트럭만 장거리, 의뢰 열림")
	check_eq([Setting.unlocked(b, s, 0, "turbo"), Setting.unlocked(b, s, 1, "turbo")], [true, false], "대리점: +10 트럭만 터보")
	var h := _game([9, 12], true)
	check(not LongJob.unlocked(b, h), "보조 트럭만 +10이면 의뢰가 안 열림 (내 트럭 기준)")
	check_eq(next_route(s, 0), "city", "의뢰가 없으면 다음 바퀴 시내 (v11 C15)")
	s.long_left = 3600.0
	check_eq([next_route(s, 0), next_route(s, 1)], ["long", "city"], "의뢰 중: 내 트럭만 다음 바퀴 장거리")


## 의뢰를 받으면 다음 바퀴부터: 이번 바퀴(시내 40집)는 실은 대로 끝내고, 다음 바퀴가 장거리 40건(8곳). 같은 진행 호출 안에서 바퀴가 바뀌어도 돈이 노선을 따름.
## 의뢰가 끝나도 이번 장거리 바퀴는 끝까지
func test_job_next_lap() -> void:
	var s := _game([10], true)
	s.parcels_total = 1   # v11 C62 새 판 첫 바퀴가 아님 (배송한 적 있는 저장: 싣기부터 손 계산)
	var rng := _rng(1)
	Trip.advance(s, bn, 0, 30.0, rng)   # 시내 첫 바퀴 중간 (싣기 20초 + 10초)
	s.long_left = 1e9   # 의뢰 받음 (LongJob.accept: test_long_job.gd)
	check_eq([Trip.route_id(s, 0), next_route(s, 0), Trip.lap_cargo(bn, s, 0)], ["city", "long", 40], "받은 바퀴: 아직 시내 40집")
	var left := Trip.lap_seconds_left(bn, s, 0)
	check_near(left, 72.0 - 30.0, 1e-9, "+10 시내 한 바퀴 72초 중 남은 42초")
	var city_pay := Trip.parcel_pay(bn, s, 0)
	var houses := { "city": [], "long": [] }
	var pays := { "city": {}, "long": {} }
	for e in Trip.advance(s, bn, 0, left + 300.0, rng):   # 시내 바퀴 끝 + 장거리 바퀴 300초 (한 호출)
		if e["type"] == "parcel":
			var r := "city" if houses["long"].is_empty() and (houses["city"].is_empty() or e["house"] > houses["city"].back()) else "long"
			houses[r].append(e["house"])
			pays[r][e["gross"]] = true
	check_eq([Trip.route_id(s, 0), s.truck(0).lap_route, Trip.lap_cargo(bn, s, 0), Trip.stops(bn, s, 0), s.long_laps], ["long", "long", 40, 8, 1],
			"다음 바퀴: 장거리 40건 8곳, 장거리 1바퀴")
	check_eq(pays["city"].keys(), [city_pay], "시내 바퀴 배송 돈 2250")
	check_eq(pays["long"].keys(), [Trip.parcel_pay(bn, s, 0)], "장거리 바퀴 배송 돈 = 장거리 단가")
	check_eq(Trip.parcel_pay(bn, s, 0), 17833 - 3567 - 892, "장거리 단가 = 시내 3000 × 428/72 = 17833 → 1건 13374")
	check_eq(houses["city"].back(), 39, "시내 바퀴는 40집까지")
	# 장거리 300초: 곳 k 끝 = 싣기 20 + 400 × k/9 + k × 정차 1.0 → 6곳 (k=6: 20 + 266.7 + 6 = 292.7, k=7: 338.1), 곳마다 상자 5개
	var want := []
	for k in 6:
		want.append_array([k, k, k, k, k])
	check_eq(houses["long"], want, "장거리 바퀴 300초에 6곳 × 5건 (곳 사이가 김)")
	s.long_left = 0.0   # 의뢰 끝 (LongJob.tick)
	check_eq([Trip.route_id(s, 0), next_route(s, 0)], ["long", "city"], "끝난 바퀴: 아직 장거리, 다음은 시내")
	Trip.advance(s, bn, 0, Trip.lap_seconds_left(bn, s, 0) + 1.0, rng)
	check_eq([Trip.route_id(s, 0), Trip.lap_cargo(bn, s, 0), s.long_laps], ["city", 40, 1], "다음 바퀴: 시내 40집")


## 장거리 한 바퀴: 시간 428초 (routes.long), 돈·경험치는 시내 × 428/72 → 시간당 번 돈·내 돈·경험치 = 시내 (내 트럭만)
func test_long_lap_numbers() -> void:
	var s := _game([10], true)
	s.long_left = 1e9
	s.truck(0).lap_route = "long"
	var city := _game([10], true)
	check_eq(Trip.route_id(s, 0), "long", "route_id")
	check_near(Trip.lap_seconds(b, s, 0), 20.0 + 400.0 + 8.0, 1e-9, "+10 장거리 한 바퀴 428초")
	check_near(Trip.avg_lap_seconds(b, s, 0), 428.0, 1e-9, "평균 한 바퀴")
	check_eq([Trip.cargo(b, s, 0), Trip.lap_cargo(b, s, 0), Trip.stops(b, s, 0)], [40.0, 40, 8], "40건, 8곳")
	check_near(Trip._long_scale(b, s, 0), 428.0 / 72.0, 1e-9, "배수 = 시내 시간당 배송 수 ÷ 장거리 = 428 ÷ 72")
	check_eq([Trip.parcel_pay(b, s, 0), Trip.tip_pay(b, s, 0), Trip.lap_income(b, s, 0)], [13374, 17833, 534960], "1건 13374, 팁 17833, 한 바퀴 53.5만")
	check_near(Trip.lap_income(b, s, 0) / (Trip.lap_income(b, city, 0) * 428.0 / 72.0), 1.0, 1e-3, "한 바퀴 번 돈 = 시내 바퀴 × 428/72 (반올림만)")
	check_near(Trip.hourly_income(b, s, 0), Trip.hourly_income(b, city, 0), 1e-6, "시간당 번 돈 = 시내 (40 × 2310 × 3600 ÷ 72 = 462만)")
	check_near(Trip.hourly_net(b, s, 0), Trip.hourly_net(b, city, 0), 1e-6, "시간당 내 돈 = 시내")
	check_near(route_income(b, s, 0, "long"), route_income(b, s, 0, "city"), 1e-6, "route_income 장거리 = 시내")
	# 경험치: 만렙이면 평판으로 그대로 → 한 바퀴 40건 × round(15 × 428/72) = 89
	var xp := roundi(b.city_xp_per_parcel * 428.0 / 72.0)
	check_eq(Trip._xp_per_parcel(b, s, 0), xp, "장거리 1건 경험치 = 시내 × 428/72")
	s.driver_level = Driver.max_level(b)
	var rep0 := s.reputation
	var n0 := 0
	for e in Trip.advance(s, bn, 0, 428.0 - 0.001, _rng(2)):   # 바퀴 끝 직전 (8곳 40건 다 배송)
		n0 += 1 if e["type"] == "parcel" else 0
	check_eq([n0, s.reputation - rep0], [40, 40 * xp], "내 트럭 장거리 40건 → 경험치 40 × %d" % xp)
	note("+10 장거리 한 바퀴 428초, 배수 %.3f, 시간당 번 돈 %d (시내 %d)" % [Trip._long_scale(b, s, 0), floori(Trip.hourly_income(b, s, 0)),
			floori(Trip.hourly_income(b, city, 0))])


## 1시간 켜 둔 장거리 의뢰: 배송 수가 장거리 평균과 맞고, 번 돈 ≈ 시내 시간당 (한 바퀴 안쪽), 쌓인 돈 = 번 돈 × 2 (v11 C50)
func test_long_hour() -> void:
	var s := _game([20], true)
	s.long_left = 1e9
	s.long_mult = 2.0   # v11 C17: 의뢰마다 배수 (여기서는 ×2)
	var rng := _rng(3)
	var parcels := 0
	var gross := 0
	for k in 3600 * 10:
		for e in Trip.advance(s, bn, 0, 0.1, rng):
			if e["type"] == "parcel":
				parcels += 1
			if e["type"] == "parcel" or e["type"] == "tip":
				gross += e["gross"]
	var per_hour := 40.0 * 3600.0 / Trip.avg_lap_seconds(bn, s, 0)
	check(absf(parcels - per_hour) <= 40.0, "1시간 배송 %d건 ≈ 평균 %.1f건 (한 바퀴 안쪽)" % [parcels, per_hour])
	check_eq(parcels % 5, 0, "한 곳에 5건씩 (40건 바퀴라 끝수 없음)")
	check_eq(s.long_laps, ceili(parcels / 40.0), "장거리로 출발한 바퀴 수")
	var hourly := Trip.hourly_income(bn, s, 0)
	check(absf(gross / hourly - 1.0) < 0.03, "1시간 번 돈 %d ≈ 시내 시간당 %d" % [gross, floori(hourly)])
	check_eq(s.long_bonus, gross * 2, "쌓인 돈 = 번 돈 × 의뢰 배수 2 (v11 C50: 평소 몫 + 덤, 성공하면 한 번에)")
	note("+20 장거리 1시간: %d건 (평균 %.1f), 번 돈 %d (시내 시간당 %d), %d바퀴" % [parcels, per_hour, gross, floori(hourly), s.long_laps])


## v11 C13: 터보 전용 전체 운임 = 어느 노선이든 단가 × (1 + 값) (팁도 그 단가), 속도는 그대로. 장거리도 이동 속도만 (장거리 속도 지움).
## v11 C15 장거리 단가 = 운임 붙은 시내 단가 × 428/72
func test_turbo_fare_all() -> void:
	var s := _game([10], true)
	var turbo := s.truck(0).part("turbo")
	turbo["grade"] = 4
	turbo["lines"] = ["fare_all"]
	var f: float = b.setting_options["fare_all"]["values"][4]
	var plain := _game([10], true)
	check_near(Trip.lap_seconds(b, s, 0), Trip.lap_seconds(b, plain, 0), 1e-9, "시내: 속도 그대로")
	check_eq(Trip.tip_pay(b, s, 0), roundi(3000 * (1.0 + f)), "시내 단가 3000 × (1 + 전체 운임)")
	s.truck(0).lap_route = "long"
	plain.truck(0).lap_route = "long"
	check_near(Trip.lap_seconds(b, s, 0), Trip.lap_seconds(b, plain, 0), 1e-9, "장거리: 속도 그대로")
	check_eq(Trip.tip_pay(b, s, 0), roundi(roundi(3000 * (1.0 + f)) * 428.0 / 72.0), "장거리 단가 = 운임 붙은 시내 단가 × 428/72")
	turbo["lines"] = ["speed", "speed"]
	s.truck(0).part("ecu")["lines"] = ["speed"]   # 순정 3%
	check_near(Trip.lap_seconds(b, s, 0), Trip.lap_seconds(b, plain, 0) - 60000.0 / 150.0 + 60000.0 / (150.0 * 1.43), 1e-6, "장거리: 이동 속도만 (20 + 20 + 3%)")


## 이번 바퀴 남은 초 ("장거리 배송 중 · 남은 시간"). route_income은 상태를 안 바꿈
func test_hourly_on_and_left() -> void:
	var s := _game([10], true)
	var city := Trip.hourly_income(b, s, 0)
	check_near(route_income(b, s, 0, "city"), city, 1e-6, "시내 바퀴에서 시내 = hourly_income")
	check_eq([s.truck(0).lap_route, Trip.route_id(s, 0)], ["", "city"], "물어봐도 이번 바퀴 그대로")
	s.truck(0).lap_route = "long"
	check_near(route_income(b, s, 0, "city"), city, 1e-6, "장거리 바퀴에서 물어본 시내")
	check_eq(s.truck(0).lap_route, "long", "장거리 바퀴 그대로")
	s.truck(0).lap_clock = 100.0
	check_near(Trip.lap_seconds_left(b, s, 0), 328.0, 1e-9, "428초 중 100초 → 남은 328초")
	s.truck(0).lap_clock = 500.0
	check_eq(Trip.lap_seconds_left(b, s, 0), 0.0, "넘으면 0")


## 꺼둔 동안: 트럭마다 주 노선 숫자로 (v11 C15: 의뢰 중이고 이번 바퀴가 장거리여도). 이번 바퀴 노선은 그대로.
## v11 C59 3시간은 유예 1시간을 넘어서 의뢰는 실패 (그 뒤 꺼 둔 수입은 지금처럼 모든 트럭. 1시간 안 이어 감은 test_long_job test_resume_grace)
func test_offline() -> void:
	var s := _game([10, 10], true)
	s.ability_points = 20
	for k in 20:
		Ability.add(b, s, "knowhow")   # 노하우 50% → 꺼둔 동안 경험치
	s.long_left = 3600.0
	s.truck(0).lap_route = "long"
	var want0 := route_income(b, s, 0, "city")
	var want1 := Trip.hourly_income(b, s, 1)
	var r := Trip.apply_offline(s, b, 3 * 3600.0)   # 창고 4시간 안
	var night := b.night_rates[0]   # 야간팀 Lv1
	check_eq(s.today_sales, floori(want0 * 3.0 * night) + floori(want1 * 3.0 * night), "번 돈 = 시내 시간당 × 3 × 야간팀 (두 트럭)")
	var n := floori(40 * 3600.0 / 72.0 * 3.0 * night)
	check_eq(r["parcels"], 2 * n, "배송 = 시내 %d × 2" % n)
	check_eq(r["xp"], floori(n * b.city_xp_per_parcel * 0.5), "경험치 = 내 트럭 배송 × 시내 15 × 노하우 50%")
	check_eq([s.truck(0).lap_route, s.long_left, s.long_bonus, s.long_laps], ["long", 0.0, 0, 0], "이번 바퀴 그대로, 의뢰는 실패 (v11 C59 1시간 넘음), 배수 몫 없음")


## 장거리 열림 알림: 내 트럭이 처음 +10 → 한 번만 (v11 C34b 시골에서도. v11 C15: 보조 트럭 +10은 안 엶)
func test_long_unlocked_event() -> void:
	var s := _game([9, 5], true)
	var rng := _rng(4)
	Trip.advance(s, b, 1, 1.0, rng)   # +5 보조 트럭 진행: 아직
	Trip.advance(s, b, 0, 1.0, rng)   # 내 트럭 +9: 아직
	check(not s.long_unlocked and not s.take_events().any(func(e): return e["type"] == "long_unlocked"), "+9에서 열림")
	var rural := _game([10], false)
	Trip.advance(rural, b, 0, 1.0, rng)
	check(rural.long_unlocked and rural.take_events().filter(func(e): return e["type"] == "long_unlocked").size() == 1, "v11 C34b 시골 +10: 열림 알림 한 번")
	s.truck(0).star = 10
	Trip.advance(s, b, 0, 1.0, rng)
	var ev := s.take_events().filter(func(e): return e["type"] == "long_unlocked")
	check_eq([ev.size(), s.long_unlocked], [1, true], "알림 한 번")
	Trip.advance(s, b, 0, 1.0, rng)
	check(not s.take_events().any(func(e): return e["type"] == "long_unlocked"), "알림이 또 뜸")
	var h := _game([5, 12], true)   # 보조 트럭만 +10
	Trip.advance(h, b, 1, 1.0, rng)
	Trip.advance(h, b, 0, 1.0, rng)
	check(not h.long_unlocked, "보조 트럭 +12만으로 열림")


## 저장 (형식 22): 이번 바퀴 장거리는 내 트럭이 갈 수 있을 때만 (보조 트럭·못 가는 트럭은 기본), 장거리 칸 왕복, 형식 11은 기본, 틀린 모양은 깨진 저장
func test_save() -> void:
	var s := _game([12, 10, 9], true)
	s.truck(0).lap_route = "long"
	s.truck(1).lap_route = "long"   # 보조 트럭 (옛 스위치 저장)
	s.long_laps = 5
	s.long_unlocked = true
	var d: Dictionary = JSON.parse_string(JSON.stringify(Save.to_dict(s, 1794000000)))
	check_eq(d["version"], float(Save.FORMAT_VERSION), "지금 저장 형식")
	var r := Save.from_dict(d, b)
	check_eq(r["status"], Save.Status.OK, "읽힘 (%s)" % r["error"])
	var got: GameState = r["state"]
	check_eq(got.trucks.map(func(t): return t.lap_route), ["long", "", ""], "내 트럭 장거리 바퀴만")
	check_eq([got.long_laps, got.long_unlocked, Trip.route_id(got, 0)], [5, true, "long"], "장거리 칸")
	var d11 := d.duplicate(true)
	d11["version"] = 11
	for key in ["long_laps", "long_unlocked"]:
		d11.erase(key)
	for td in d11["trucks"]:
		td.erase("lap_route")
	var g11: GameState = Save.from_dict(d11, b)["state"]
	check_eq([g11.trucks.map(func(t): return t.lap_route), g11.long_laps, g11.long_unlocked], [["", "", ""], 0, false],
			"형식 11: 기본")
	var dx := d.duplicate(true)
	dx["trucks"][0]["star"] = 9   # 손으로 고침: 내 트럭이 못 감
	dx["long_laps"] = -3
	var gx: GameState = Save.from_dict(dx, b)["state"]
	check_eq([gx.truck(0).lap_route, gx.long_laps], ["", 0], "+9 내 트럭 장거리 바퀴 → 기본, 음수 → 0")
	var ds := d.duplicate(true)
	ds["company_stage"] = 0   # v11 C34b 개인 기사(시골)여도 내 트럭 +10이면 장거리 바퀴 그대로
	var gs: GameState = Save.from_dict(ds, b)["state"]
	check_eq([gs.truck(0).lap_route, Trip.route_id(gs, 0, b)], ["long", "long"], "개인 기사 +10: 장거리 바퀴 그대로 (v11 C34b)")
	for bad in [["route", 1], ["lap_route", null]]:
		var db := d.duplicate(true)
		db["trucks"][0][bad[0]] = bad[1]
		check_eq(Save.from_dict(db, b)["status"], Save.Status.BROKEN, "trucks[0].%s = %s 를 못 걸러냄" % bad)
	for bad in [["long_laps", "x"], ["long_unlocked", 1]]:
		var db := d.duplicate(true)
		db[bad[0]] = bad[1]
		check_eq(Save.from_dict(db, b)["status"], Save.Status.BROKEN, "%s = %s 를 못 걸러냄" % bad)
