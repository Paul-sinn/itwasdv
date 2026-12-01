## trip.gd: 출력·한 바퀴·배송 돈·시간당 수입, 트럭 진행(advance), 스페어 드랍, 꺼둔 동안, 세팅 효과(v4)
extends "res://tests/test_base.gd"

const Balance = preload("res://scripts/core/balance.gd")
const Enhance = preload("res://scripts/core/enhance.gd")
const GameState = preload("res://scripts/core/game_state.gd")
const TruckState = preload("res://scripts/core/truck_state.gd")
const Quest = preload("res://scripts/core/quest.gd")
const Setting = preload("res://scripts/core/setting.gd")
const Trip = preload("res://scripts/core/trip.gd")

const STARS := [0, 10, 18, 30]
const TIP_AVG := 50.0   ## v5b 팁 평균 (배송 1건마다) = 기본 팁 확률 2% × 팁 2500 (단가 × 1.0). 능력치 없을 때

## 진짜 숫자에서 두 가지만 고정: 세팅 옵션 수치를 v6-bal 값(적재량 5~30%, 기름값 절감 10~60%)으로 (이 파일 세팅 테스트는 그 수치로
## 손으로 계산한 식을 봄. v7-bal에서 json 수치가 바뀜), 주간 목표 보상 돈 0 (오래 돌린 돈과 시간당 수입을 비교할 때 하루치 보상이 안 섞이게)
var b: Balance = _pinned_balance()
## v3 숫자(단가 100, 적재량 5, 정차 2초, 스페어 드랍 0.0002): 집마다 시각이 딱 떨어져서, 시각·배송 수를 손으로 계산한 테스트에 씀
var bv3: Balance = _v3_balance()
## v6b 대형·VIP를 끈 진짜 숫자 (1시간 돈이 시간당 수입과 한 바퀴치 안인지 보는 테스트용: VIP 한 건이 한 바퀴치만큼 흔들어서)
var bn: Balance = _no_special_balance()


func _pinned_balance() -> Balance:
	var d := _pinned_dict()
	var bal: Balance = Balance.from_dict(d)
	assert(bal.is_ok(), ", ".join(bal.errors))
	return bal


func _pinned_dict() -> Dictionary:
	var d := hand_calc(no_box(real_balance_dict()))   # v11 C18 상자 돈이 안 섞이게, v11 C39 구간 적재도
	d["setting"]["options"]["cargo"]["values"] = [0.05, 0.08, 0.12, 0.2, 0.3]
	d["setting"]["options"]["fuel_cut"]["values"] = [0.1, 0.2, 0.3, 0.45, 0.6]
	d["weekly"]["reward_hours"] = 0
	d["depot"]["night_rates"] = [0.5, 0.6, 0.7, 0.8]   # 꺼둔 동안 손 계산 (× 0.5)이 v11 C14 json(0.2~0.5)과 상관없게
	return d


func _no_special_balance() -> Balance:
	var d := _pinned_dict()
	d["special"]["large"]["share"] = 0.0
	d["special"]["vip"]["share"] = 0.0
	return Balance.from_dict(d)


## v6b 배송 1건 평균 배수 (보통 1 / 대형 3 / VIP 5, 몫 10% / 5%. VIP 먼저 → 아니면 대형): +18부터 1.39, +15~+17 1.2
func _special_mult(star: int) -> float:
	var vip := 0.05 if star >= 18 else 0.0
	var large := 0.10 if star >= 15 else 0.0
	return vip * 5.0 + (1.0 - vip) * large * 3.0 + (1.0 - vip) * (1.0 - large) * 1.0


func _v3_balance() -> Balance:
	var d := _pinned_dict()
	d["trip"]["unit_price"] = 100
	d["trip"]["base_cargo"] = 5
	d["trip"]["stop_seconds"] = 2
	d["engine"]["spare_drop_chance"] = 0.0002
	d["trip"]["tip_base_chance"] = 0.0   # v5b 팁: v3 숫자 테스트는 돈을 손으로 셈 → 팁 없이
	return Balance.from_dict(d)


## 트럭 하나만 있는 상태 (Trip 함수가 (b, s, i)를 받게 된 v5b부터. 능력치 없음 = 트럭만의 계산)
func _st(t: TruckState) -> GameState:
	var s := GameState.new()
	s.trucks.append(t)
	return s


## 지시서 계산식을 손으로 옮긴 값 (trip.gd를 거치지 않음). v4 숫자: 단가 2500, 적재량 20, 정차 0.5초. v6-bal: 기름값 20%
func _expected(star: int) -> Dictionary:
	var gain := [5, 5, 5, 5, 5, 5, 5, 5, 5, 5, 10, 10, 10, 10, 10, 20, 20, 20, 20, 20, 35, 35, 35, 35, 35, 60, 60, 60, 60, 60]
	var power := 100
	for s in star:
		power += gain[s]
	var lap := 10.0 + 12000.0 / power + 20 * 0.5
	var pay := 2500 - 500 - 125
	# v3 숫자 단가 100: 100 − 20 − 5 + 팁 평균 2% × 100
	var v3_hourly := 5 * (75 + 2.0) * 3600.0 / (10.0 + 12000.0 / power + 5 * 2.0)
	var mult := _special_mult(star)   # v6b 대형·VIP 평균 (1건 돈·팁이 단가 배수만큼)
	return { "power": power, "lap": lap, "pay": pay, "lap_income": 20 * pay, "hourly": 20 * (pay + TIP_AVG) * mult * 3600.0 / lap,
			"v3_hourly": v3_hourly * mult }


## 퀘스트는 다 끝낸 상태로 (v5): 여기서는 배송 돈만 본다. 퀘스트 보상은 test_quest.gd
func _game(star: int) -> GameState:
	var s := GameState.new_game()
	s.truck(0).star = star
	s.quest_index = Quest.count(b)
	return s


func _rng(seed_value: int) -> RandomNumberGenerator:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	return rng


## v4 C1 ⑫ (v3 C1 ①): +0/+10/+18/+30의 출력·한 바퀴 초·시간당 수입이 식과 같음, v3의 100배 (C2 시뮬 --table과 맞춰 볼 값)
func test_lap_numbers_match_formula() -> void:
	var t0 := _game(0).truck(0)
	check_eq(Trip.parcel_pay(b, _st(t0), 0), 1875, "배송 1건 돈 = 2500 − 500 − 125")
	check_eq(typeof(Trip.parcel_pay(b, _st(t0), 0)), TYPE_INT, "배송 1건 돈이 정수가 아님")
	for star in STARS:
		var e := _expected(star)
		var t := _game(star).truck(0)
		check_eq(Trip.power(b, star), e["power"], "+%d 출력" % star)
		check_eq(Trip.speed(b, t), float(e["power"]), "+%d 속도" % star)
		check_eq(Trip.cargo(b, _st(t), 0), 20, "+%d 적재량" % star)
		check_near(Trip.lap_seconds(b, _st(t), 0), e["lap"], 1e-9, "+%d 한 바퀴 초" % star)
		check_near(Trip.avg_lap_seconds(b, _st(t), 0), e["lap"], 1e-9, "+%d 평균 한 바퀴 초 (오버부스트 없음)" % star)
		check_eq(Trip.lap_income(b, _st(t), 0), e["lap_income"], "+%d 한 바퀴 수입" % star)
		check_near(Trip.hourly_income(b, _st(t), 0), e["hourly"], 1e-6, "+%d 시간당 수입" % star)
		check_near(Trip.hourly_income(b, _st(t), 0), e["v3_hourly"] * 100.0, 1e-6, "+%d 시간당 수입 = v3의 100배" % star)
		note("+%d: 출력 %d, 한 바퀴 %.4f초, 한 바퀴 수입 %d원, 시간당 %.4f원"
				% [star, Trip.power(b, star), Trip.lap_seconds(b, _st(t), 0), Trip.lap_income(b, _st(t), 0), Trip.hourly_income(b, _st(t), 0)])
	# 지시서 "한 바퀴 140초도 그대로"
	check_near(Trip.lap_seconds(b, _st(t0), 0), 140.0, 1e-9, "+0 한 바퀴 140초")
	check_eq(Trip.power(b, 30), 775, "+30 출력 = 100 + 675")


## v11 C44 엔진 출력이 한 바퀴 전체에 (진짜 json trip.power_on_unload = 1): 싣기·정차 초 × (100 ÷ 출력), 달리기는 예전처럼 ÷ 출력 →
## 동네 한 바퀴 = 140초 × 100 ÷ 출력. 상하차 줄임은 그 위에, 오버부스트는 달리기만, 미리 보기는 그 단계 출력, 0이면 옛 규칙 (b), json 검사
func test_power_on_unload() -> void:
	check_eq(Balance.load_file().power_on_unload, 1.0, "진짜 json = 1 (반비례)")
	var d := _pinned_dict()
	d["trip"]["power_on_unload"] = 1
	var bp: Balance = Balance.from_dict(d)
	for star in STARS:
		var s := _game(star)
		var k := 100.0 / Trip.power(bp, star)
		check_near(Trip.lap_seconds(bp, s, 0), 140.0 * k, 1e-9, "+%d 한 바퀴 = (싣기 10 + 정차 20 × 0.5 + 달리기 12000칸) × 100/출력" % star)
		check_near(Trip.hourly_income(bp, s, 0), Trip.hourly_income(b, s, 0) * Trip.lap_seconds(b, s, 0) / (140.0 * k), 1e-6, "+%d 시간당 = 옛 규칙 × 옛 바퀴 ÷ 새 바퀴" % star)
	var s := _game(10)
	check_near(Trip.lap_seconds(b, s, 0), 100.0, 1e-9, "0이면 옛 규칙: +10 = 싣기 10 + 80 + 정차 10")
	s.abilities["unload"] = 30
	check_near(Trip.lap_seconds(bp, s, 0), 20.0 * 0.7 * 100.0 / 150.0 + 80.0, 1e-9, "+10 상하차 30%: 싣기·정차 × 0.7 × 100/150 + 달리기 80")
	set_boost(s.truck(0), true)
	check_near(Trip.lap_seconds(bp, s, 0), 20.0 * 0.7 * 100.0 / 150.0 + 80.0 / Trip.boost_mult(bp, s.truck(0)), 1e-9, "오버부스트는 달리기만")
	set_boost(s.truck(0), false)
	check_near(Trip.hourly_income_at(bp, s, 0, 11), Trip.hourly_income(bp, _with_unload(_game(11), 30), 0), 1e-9, "미리 보기 +11 = 진짜 +11 (싣기·정차도 +11 출력으로)")
	check_eq(s.truck(0).star, 10, "미리 보기가 단계를 안 바꿈")
	var bad := _pinned_dict()
	bad["trip"]["power_on_unload"] = -1
	check(" ".join(Balance.from_dict(bad).errors).contains("power_on_unload"), "음수 막음")
	var none := _pinned_dict()
	none["trip"].erase("power_on_unload")
	var bnone: Balance = Balance.from_dict(none)
	check_eq([bnone.is_ok(), bnone.power_on_unload], [true, 0.0], "칸이 없으면 0 = 옛 규칙")


## v11 C46 한 바퀴 3배 (진짜 json: 시골·주택가·도시 길·집 수 × 3): C46 전 짧은 바퀴 json (short_lap) 과 비교해
## 한 바퀴 초·실은 건수는 딱 3배, 시간당 (번 돈·내 돈)·꺼 둔 동안 돈은 1원 안 (세 노선 × 단계 × 능력치·업그레이드, 보조 트럭도)
func test_lap_x3_same_hourly() -> void:
	var bl: Balance = Balance.from_dict(no_box(real_balance_dict()))
	var bs: Balance = Balance.from_dict(short_lap(no_box(real_balance_dict())))
	for stage in [0, GameState.AGENCY, 2]:
		for star in [0, 10, 20, 25]:
			for extra in [false, true]:
				var s := _c46_game(stage, star, extra)
				for i in 2:
					var what := "%s +%d %s트럭 %d" % [Trip.route_id(s, i, bl), star, "능력치·업그레이드 " if extra else "", i]
					check_near(Trip.avg_lap_seconds(bl, s, i), 3.0 * Trip.avg_lap_seconds(bs, s, i), 1e-9, what + ": 한 바퀴 3배")
					check_near(Trip.cargo(bl, s, i), 3.0 * Trip.cargo(bs, s, i), 1e-9, what + ": 실은 건수 3배")
					check_near(Trip.hourly_income(bl, s, i), Trip.hourly_income(bs, s, i), 1.0, what + ": 시간당 번 돈 1원 안")
					check_near(Trip.hourly_net(bl, s, i), Trip.hourly_net(bs, s, i), 1.0, what + ": 시간당 내 돈 1원 안")
				var off_l := Trip.apply_offline(_c46_game(stage, star, extra), bl, 8 * 3600.0)
				var off_s := Trip.apply_offline(_c46_game(stage, star, extra), bs, 8 * 3600.0)
				check(absi(off_l["money"] - off_s["money"]) <= 1, "%d장 +%d: 꺼 둔 동안 돈 1원 안 (%d / %d)" % [stage, star, off_l["money"], off_s["money"]])
	note("+0 시골 한 바퀴 %.0f초 (전 %.0f), 시간당 %.0f원 (전 %.0f)" % [Trip.avg_lap_seconds(bl, _game(0), 0), Trip.avg_lap_seconds(bs, _game(0), 0),
			Trip.hourly_income(bl, _game(0), 0), Trip.hourly_income(bs, _game(0), 0)])


## C46 비교용: 장 stage, 내 트럭·보조 트럭 둘 다 단계 star, extra면 능력치 상하차 30·협상 10 + 물류센터 업그레이드
func _c46_game(stage: int, star: int, extra: bool) -> GameState:
	var s := _game(star)
	s.company_stage = stage
	s.trucks.append(TruckState.new())
	s.truck(1).star = star
	if extra:
		s.abilities = { "unload": 30, "nego": 10 }
		s.depot_upgrades = { "zone": 2, "sort": 2, "box": 3 }
	return s


func _with_unload(s: GameState, points: int) -> GameState:
	s.abilities["unload"] = points
	return s


## 단계만 바꿔 본 시간당 수입 ("성공하면 시간당")
func test_hourly_income_at() -> void:
	var t := _game(10).truck(0)
	check_near(Trip.hourly_income_at(b, _st(t), 0, 11), Trip.hourly_income(b, _game(11), 0), 1e-9, "+10 트럭의 +11 시간당")
	check_eq(t.star, 10, "hourly_income_at이 트럭 단계를 바꿈")
	for star in range(1, b.max_star + 1):
		check(Trip.hourly_income_at(b, _st(t), 0, star) > Trip.hourly_income_at(b, _st(t), 0, star - 1), "+%d 시간당이 +%d보다 안 큼" % [star, star - 1])


## 지시서 C1 ②: advance로 3600초 돌린 돈이 시간당 수입과 한 바퀴 수입 1번치 안쪽
func test_hour_of_advance_matches_hourly() -> void:
	for star in STARS:   # 대형·VIP 끈 숫자로 (v6b: 대형·VIP 몫 평균은 test_v6b ③에서 50시간으로)
		var s := _game(star)
		var t := s.truck(0)
		var events := Trip.advance(s, bn, 0, 3600.0, _rng(1))
		var hourly := Trip.hourly_income(bn, _st(t), 0)
		var gap := absf(net_money(s) - hourly)
		check(gap <= Trip.lap_income(bn, _st(t), 0), "+%d: 1시간 돈 %d, 시간당 %.1f, 차이 %.1f > 한 바퀴 %d"
				% [star, net_money(s), hourly, gap, Trip.lap_income(bn, _st(t), 0)])
		var paid := 0
		for ev in events:
			if ev["type"] == "parcel" or ev["type"] == "tip":
				paid += old_pay(ev)
		check_eq(paid, net_money(s), "+%d: 이벤트 돈 합(배송 + 팁) = 늘어난 돈 (v11 C4: 기름값 뺀 예전 식)" % star)
		note("+%d: advance 1시간 %d원 / 시간당 %.1f원 (차이 %.1f, 허용 %d)" % [star, net_money(s), hourly, gap, Trip.lap_income(bn, _st(t), 0)])


## 지시서 C1 ③: 0.1초씩 나눠 돌려도 한 번에 돌린 것과 돈·배송 수가 같음
func test_small_steps_equal_one_step() -> void:
	for star in STARS:
		var one := _game(star)
		var one_events := Trip.advance(one, b, 0, 3600.0, _rng(7))
		var many := _game(star)
		var rng := _rng(7)
		var many_events := []
		for k in 36000:
			many_events.append_array(Trip.advance(many, b, 0, 0.1, rng))
		check_eq(net_money(many), net_money(one), "+%d: 0.1초씩 돈 (v11 C4: 기름값 뺀 예전 식. 바퀴 끝이 1시간 끝과 겹치면 주유가 갈려서)" % star)
		check_eq(_count(many_events, "parcel"), _count(one_events, "parcel"), "+%d: 0.1초씩 배송 수" % star)
		check_eq(many.spares, one.spares, "+%d: 0.1초씩 스페어" % star)
		note("+%d: 1시간 한 번에 %d원·배송 %d건 / 0.1초씩 %d원·배송 %d건"
				% [star, one.money, _count(one_events, "parcel"), many.money, _count(many_events, "parcel")])


## 한 바퀴 안의 배송 시각: i번째 집 = 싣기 + (도로 ÷ 속도) × i ÷ (N+1) + i × 정차, 집 번호 0~N-1 (v3 숫자)
func test_house_times_in_one_lap() -> void:
	var s := _game(0)   # 속도 100: 도로 120초. 집 i = 10 + 20i + 2i
	s.parcels_total = 1   # v11 C62 새 판 첫 바퀴가 아님 (배송한 적 있는 저장: 싣기부터 손 계산)
	var rng := _rng(3)
	var want := [32.0, 54.0, 76.0, 98.0, 120.0]
	# 0.5초 단위로 움직여서 시각이 2진수로 정확히 떨어지게 함
	for i in 5:
		var before := Trip.advance(s, bv3, 0, want[i] - 0.5 - s.truck(0).lap_clock, rng)
		check_eq(_count(before, "parcel"), 0, "%d번째 집: 시각 전에 배송됨" % (i + 1))
		var at := Trip.advance(s, bv3, 0, 0.5, rng)
		check_eq(_count(at, "parcel"), 1, "%d번째 집: %s초에 배송 안 됨" % [i + 1, want[i]])
		if not at.is_empty():
			check_eq(at[0]["house"], i, "%d번째 집 번호" % (i + 1))
			check_eq(old_pay(at[0]), 75, "%d번째 집 돈 (기름값 뺀 예전 식)" % (i + 1))
	# 마지막 집 뒤 남은 길 20초 → 140초에 새 바퀴
	Trip.advance(s, bv3, 0, 139.5 - s.truck(0).lap_clock, rng)
	check_eq(s.truck(0).lap_delivered, 5, "140초 전: 아직 이번 바퀴")
	Trip.advance(s, bv3, 0, 1.0, rng)
	check_eq(s.truck(0).lap_delivered, 0, "140초: 새 바퀴")
	check_eq(s.truck(0).lap_clock, 0.5, "새 바퀴 시각 (140.5 − 140)")
	check_eq(net_money(s), 5 * 75, "한 바퀴 돈 (돈 − 쌓인 기름값)")
	check_eq(Trip.advance(s, bv3, 0, 0.0, rng), [], "0초 진행 → 이벤트 없음")
	check_eq(Trip.advance(s, bv3, 0, -5.0, rng), [], "음수 진행 → 이벤트 없음")
	check_eq(s.truck(0).lap_clock, 0.5, "0·음수 진행에 시각이 바뀜")


## 지시서 C1 ④: 스페어 드랍 seed 고정 10만 건, 확률 0.05로 바꾼 balance로 1%p 안쪽
func test_spare_drop_rate() -> void:
	var d := hand_calc(real_balance_dict())
	d["engine"]["spare_drop_chance"] = 0.05
	var b5: Balance = Balance.from_dict(d)
	check(b5.is_ok(), "확률 0.05 balance가 막힘")
	var s := _game(30)
	var t := s.truck(0)
	var events := []
	var rng := _rng(4242)
	for lap in 5000:   # 한 바퀴씩 진행 = 20건씩 → 10만 건
		events.append_array(Trip.advance(s, b5, 0, Trip.lap_seconds(b5, _st(t), 0), rng))
	var parcels := _count(events, "parcel")
	var spares := _count(events, "spare")
	check_eq(parcels, 100000, "배송 수")
	var rate := spares / float(parcels)
	check_near(rate, 0.05, 0.01, "스페어 드랍률 (배송 %d건 중 %d개)" % [parcels, spares])
	check_eq(s.spares, spares, "스페어 이벤트 수 = 늘어난 스페어")
	note("스페어 드랍: 배송 %d건 중 %d개 = %.3f%% (목표 5%%, 허용 1%%p)" % [parcels, spares, rate * 100.0])
	# 스페어 이벤트는 배송 바로 뒤에만 나옴
	for k in events.size():
		if events[k]["type"] == "spare":
			check(k > 0 and events[k - 1]["type"] == "parcel", "스페어 이벤트 앞이 배송이 아님 (%d번째)" % k)
			break


## 바퀴 중간에 강화돼서 빨라지면 남은 집은 새 속도로 (지난 집은 바로 배송)
func test_star_change_mid_lap() -> void:
	var s := _game(0)
	var rng := _rng(1)
	Trip.advance(s, bv3, 0, 60.0, rng)   # +0: 32, 54초 두 집
	check_eq(s.truck(0).lap_delivered, 2, "60초에 두 집")
	s.truck(0).star = 10   # 출력 150 → 도로 80초: 집 i = 10 + 13.33i + 2i → 3번째 집 56초는 이미 지남, 4번째 71.3초
	var ev := Trip.advance(s, bv3, 0, 0.5, rng)
	check_eq(_count(ev, "parcel"), 1, "빨라진 뒤 지난 3번째 집이 바로 배송")
	check_eq(s.truck(0).lap_delivered, 3, "4번째 집은 아직")
	check_eq(_count(Trip.advance(s, bv3, 0, 11.0, rng), "parcel"), 1, "71.5초에 4번째 집")


## 트럭 i만 진행
func test_advance_moves_only_truck_i() -> void:
	var s := _game(0)
	s.trucks.append(TruckState.new())
	Trip.advance(s, bv3, 1, 100.0, _rng(1))
	check_eq(s.truck(0).lap_clock, 0.0, "트럭 0이 움직임")
	check_eq(s.truck(1).lap_delivered, 4, "트럭 1: 100초에 네 집")


## 지시서 C1 ⑦: 꺼둔 동안. 3분 미만(음수 포함)은 무시, 상한(창고 Lv1 4시간) 넘으면 상한까지, 스페어 소수 나머지가 이어짐
func test_offline() -> void:
	var hour := 3600.0
	for away in [0.0, -3 * hour]:
		var s := _game(10)
		var r := Trip.apply_offline(s, bv3, away)
		check_eq(r, { "money": 0, "staff": 0, "tax": 0, "parcels": 0, "spares": 0, "hours": 0.0, "xp": 0, "full": false, "ignored": true,
				"contract": 0, "debt_paid": 0 },
				"%s초 꺼둠 → 무시" % away)
		check_eq([s.money, s.spares, s.spare_drop_carry, s.parcels_total], [0, 0, 0.0, 0], "%s초 꺼둠: 상태가 바뀜" % away)

	# (v3 숫자) +0, 3시간: 시간당 375 × 3600 ÷ 140 = 9642.86 → × 3 × 0.5 = 14464.29 → 14464
	#            배송 5 × 3600 ÷ 140 × 3 × 0.5 = 192.86 → 192
	var s3 := _game(0)
	var r3 := Trip.apply_offline(s3, bv3, 3 * hour)
	check_eq(r3["hours"], 3.0, "3시간 꺼둠 → 3시간")
	check_eq(r3["money"], 14464, "3시간 꺼둠 돈")
	check_eq(r3["parcels"], 192, "3시간 꺼둠 배송")
	check_eq(typeof(r3["money"]), TYPE_INT, "꺼둔 동안 돈이 정수가 아님")
	check_eq(s3.money, 14464, "상태에 돈이 더해짐")
	check_eq(s3.parcels_total, 192, "꺼둔 동안 배송이 parcels_total에 더해짐")
	check_eq([r3["xp"], r3["full"], r3["ignored"]], [0, false, false], "3시간: 경험치 0, 창고 안 참, 무시 아님")

	# 20시간 → 상한 (창고 Lv1 4시간)
	var s20 := _game(0)
	var r20 := Trip.apply_offline(s20, bv3, 20 * hour)
	check_eq(r20["hours"], 4.0, "20시간 꺼둠 → 상한 4시간")
	check_eq(r20["money"], floori(5 * 75 * 3600.0 / 140.0 * 4.0 * 0.5), "20시간 꺼둠 돈 = 4시간치의 절반")
	check_eq(r20["money"], Trip.apply_offline(_game(0), bv3, 4 * hour)["money"], "20시간 = 4시간")
	check(r20["full"], "20시간인데 창고가 안 참")

	# 트럭마다 floor해서 더함 (v7a: 트럭 1은 보조 트럭이라 직원 몫을 뗌)
	var s2 := _game(0)
	s2.trucks.append(TruckState.new())
	s2.truck(1).star = 10
	var r2 := Trip.apply_offline(s2, bv3, 3 * hour)
	var g1 := floori(Trip.hourly_income(bv3, s2, 1) * 3.0 * 0.5)
	var want := floori(Trip.hourly_income(bv3, s2, 0) * 3.0 * 0.5) + g1 - roundi(g1 * bv3.staff_share)
	check_eq(r2["money"], want, "트럭 2대 돈 = 트럭마다 더함 (트럭 1은 직원 몫 뗌)")


## 꺼둔 동안 스페어: 배송 × 확률을 소수 나머지에 쌓고 정수만큼 +
func test_offline_spare_carry() -> void:
	# (v3 숫자) 확률 0.0002: +0 8시간(창고 Lv3) 배송 514건 → 0.1028씩. 10번이면 1.028 → 스페어 1, 나머지 0.028
	var s := _game(0)
	s.warehouse_level = 3
	var got := 0
	for k in 10:
		var r := Trip.apply_offline(s, bv3, 20 * 3600.0)
		check_eq(r["parcels"], 514, "%d번째 배송 수" % (k + 1))
		got += r["spares"]
		if k < 9:
			check_eq(s.spares, 0, "%d번째: 1이 안 됐는데 스페어 +" % (k + 1))
	check_eq(got, 1, "10번 꺼둔 동안 스페어 합")
	check_eq(s.spares, 1, "10번 뒤 스페어")
	check_near(s.spare_drop_carry, 0.028, 1e-9, "10번 뒤 소수 나머지")

	# 확률 0.01: 514 × 0.01 = 5.14 → 5개, 나머지 0.14 → 다음에 10.28 → 5개, 나머지 0.28
	var d := _pinned_dict()
	d["trip"]["unit_price"] = 100
	d["trip"]["base_cargo"] = 5
	d["trip"]["stop_seconds"] = 2
	d["engine"]["spare_drop_chance"] = 0.01
	var b1: Balance = Balance.from_dict(d)
	var s1 := _game(0)
	s1.warehouse_level = 3
	check_eq(Trip.apply_offline(s1, b1, 20 * 3600.0)["spares"], 5, "첫 번째 스페어")
	check_near(s1.spare_drop_carry, 0.14, 1e-9, "첫 번째 나머지")
	check_eq(Trip.apply_offline(s1, b1, 20 * 3600.0)["spares"], 5, "두 번째 스페어")
	check_near(s1.spare_drop_carry, 0.28, 1e-9, "두 번째 나머지 (이어짐)")
	check_eq(s1.spares, 10, "스페어 합")


## 부품에 등급·줄을 바로 넣는다 (세팅 효과 확인용). 효과 없는 칸은 engine_guard (v11 C13 잡옵에 짝 효과가 생겨서. 엔진 보호는 돈·속도에 안 닿음)
func _put(t: TruckState, part: String, grade: int, lines: Array) -> void:
	var p := t.part(part)
	p["grade"] = grade
	p["lines"] = lines


## v4 C1 ⑨: 이동 속도 줄 → 속도·한 바퀴 초 (부품 둘의 줄을 다 더함)
func test_setting_speed() -> void:
	var t := _game(10).truck(0)   # 출력 150
	_put(t, "cargo_box", 2, ["speed", "engine_guard", "cargo"])   # 스포츠 이동 속도 8%
	check_near(Trip.speed(b, t), 150.0 * 1.08, 1e-9, "속도 = 150 × 1.08")
	_put(t, "ecu", 1, ["speed", "speed"])                           # + 스트리트 5% × 2
	check_near(Trip.speed(b, t), 150.0 * (1.0 + 0.08 + 0.05 + 0.05), 1e-9, "속도 = 150 × 1.18 (두 부품 합)")
	check_near(Trip.cargo(b, _st(t), 0), 22.4, 1e-9, "적재량 스포츠 12% → 평균 22.4건")
	check_near(Trip.avg_lap_seconds(b, _st(t), 0), 10.0 + 12000.0 / (150.0 * 1.18) + 22.4 * 0.5, 1e-9, "평균 한 바퀴 초 (정차 22.4집)")
	check_near(Trip.lap_seconds(b, _st(t), 0), 10.0 + 12000.0 / (150.0 * 1.18) + Trip.lap_cargo(b, _st(t), 0) * 0.5, 1e-9, "지금 바퀴 초 (실은 건수만큼 정차)")
	check_near(Trip.hourly_income_at(b, _st(t), 0, 11), 22.4 * (1875 + TIP_AVG) * 3600.0 / (10.0 + 12000.0 / (160.0 * 1.18) + 22.4 * 0.5),
			1e-6, "성공하면 시간당도 세팅 반영")


## v4 C1 ⑨ (v6-bal): 평균 적재량 = 20 × (1 + 합), 소수점 그대로
func test_setting_cargo() -> void:
	var t := _game(0).truck(0)
	_put(t, "cargo_box", 0, ["cargo"])
	check_eq(Trip.cargo(b, _st(t), 0), 21.0, "적재량 5% 한 줄 → 21")
	check_eq(Trip.lap_income(b, _st(t), 0), 21 * 1875, "한 바퀴 수입 = 21건")
	_put(t, "cargo_box", 1, ["cargo", "engine_guard"])
	check_near(Trip.cargo(b, _st(t), 0), 21.6, 1e-12, "8% 한 줄 → 21.6 (소수점 그대로)")
	check_eq(typeof(Trip.cargo(b, _st(t), 0)), TYPE_FLOAT, "평균 적재량은 소수")
	_put(t, "cargo_box", 3, ["cargo", "cargo"])
	check_eq(Trip.cargo(b, _st(t), 0), 28.0, "20% 두 줄 → 28 (27.999… 가 아님)")
	_put(t, "cargo_box", 4, ["cargo", "cargo", "cargo"])
	check_eq(Trip.cargo(b, _st(t), 0), 38.0, "30% 세 줄 → 38")
	check_near(Trip.lap_seconds(b, _st(t), 0), 10.0 + 120.0 + 38 * 0.5, 1e-9, "정차가 38집")


## v6-bal B1 ④: 적재량 21.6이면 바퀴마다 21 아니면 22, 많이 굴리면 평균 21.6 ± 0.1. 정차·배송 수·돈도 그 바퀴 건수만큼
func test_cargo_fraction_rolls() -> void:
	var s := _game(0)
	var t := s.truck(0)
	_put(t, "cargo_box", 1, ["cargo", "engine_guard"])   # 8% → 21.6
	var rng := _rng(21)
	Trip.advance(s, b, 0, 0.001, rng)   # 첫 바퀴 건수를 굴림
	var laps := 10000
	var sum := 0
	var counts := {}
	var bad := 0
	for k in laps:
		var n := t.lap_cargo
		counts[n] = counts.get(n, 0) + 1
		sum += n
		var lap := Trip.lap_seconds(b, _st(t), 0)
		var money0 := net_money(s)
		var ev := Trip.advance(s, b, 0, lap, rng)
		if (n != 21 and n != 22) or absf(lap - (130.0 + n * 0.5)) > 1e-9 or _count(ev, "parcel") != n \
				or net_money(s) - money0 != n * 1875 + _sum(ev, "tip"):
			bad += 1
	check_eq(counts.keys().size(), 2, "나온 건수 종류 %s" % [counts.keys()])
	check_eq(bad, 0, "21·22가 아니거나, 바퀴 초·배송 수·돈이 실은 건수와 다른 바퀴")
	var mean := sum / float(laps)
	check_near(mean, 21.6, 0.1, "%d바퀴 평균 건수" % laps)
	check_near(counts.get(22, 0) / float(laps), 0.6, 0.02, "22건 바퀴 비율")
	note("적재량 21.6: %d바퀴 평균 %.4f건 (21건 %d번, 22건 %d번)" % [laps, mean, counts.get(21, 0), counts.get(22, 0)])


## v6-bal B1 ⑤: 정수 적재량(20, 21, 28)은 바퀴마다 늘 그 값
func test_cargo_whole_is_exact() -> void:
	for c in [[0, [], 20], [0, ["cargo"], 21], [3, ["cargo", "cargo"], 28]]:
		var s := _game(0)
		var t := s.truck(0)
		if not c[1].is_empty():
			_put(t, "cargo_box", c[0], c[1])
		var rng := _rng(5)
		Trip.advance(s, b, 0, 0.001, rng)
		var wrong := 0
		for k in 500:
			if t.lap_cargo != c[2]:
				wrong += 1
			Trip.advance(s, b, 0, Trip.lap_seconds(b, _st(t), 0), rng)
		check_eq(wrong, 0, "적재량 %d: 다른 건수가 나온 바퀴 (500바퀴 중)" % c[2])


## v6-bal B1 ⑥: 시간당 수입·꺼둔 동안은 소수점 평균(21.6)을 씀. advance를 오래 돌린 돈도 그 근처
func test_average_uses_fraction() -> void:
	var s := _game(10)   # 출력 150 → 도로 80초
	var t := s.truck(0)
	_put(t, "cargo_box", 1, ["cargo", "engine_guard"])   # 21.6
	var avg_lap := 10.0 + 80.0 + 21.6 * 0.5
	check_near(Trip.avg_lap_seconds(b, _st(t), 0), avg_lap, 1e-9, "평균 한 바퀴 = 싣기 + 도로 + 21.6집 정차")
	check_near(Trip.hourly_income(b, _st(t), 0), 21.6 * (1875 + TIP_AVG) * 3600.0 / avg_lap, 1e-6, "시간당 = 21.6 × (1875 + 팁 평균 50) × 3600 ÷ 평균 한 바퀴")
	var r := Trip.apply_offline(s, b, 3 * 3600.0)
	check_eq(r["money"], floori(21.6 * (1875 + TIP_AVG) * 3600.0 / avg_lap * 3.0 * 0.5), "꺼둔 3시간 돈 = 소수점 평균")
	check_eq(r["parcels"], floori(21.6 * 3600.0 / avg_lap * 3.0 * 0.5), "꺼둔 3시간 배송 = 소수점 평균")
	var s2 := _game(10)
	_put(s2.truck(0), "cargo_box", 1, ["cargo", "engine_guard"])
	Trip.advance(s2, b, 0, 50 * 3600.0, _rng(8))
	var hourly := Trip.hourly_income(b, s2, 0)
	var gap := absf(s2.money / 50.0 - hourly) / hourly
	check(gap <= 0.01, "advance 50시간의 시간당 %.1f / 평균 %.1f (차이 %.2f%%)" % [s2.money / 50.0, hourly, gap * 100.0])
	note("적재량 21.6 +10: 시간당 %.1f원, advance 50시간의 시간당 %.1f원 (차이 %.2f%%)" % [hourly, s2.money / 50.0, gap * 100.0])


## v4 C1 ⑨ (v6-bal 수치): 기름값 절감 → 배송 1건 돈 (기름값 = 2500 × 20% = 500)
func test_setting_fuel_cut() -> void:
	var t := _game(0).truck(0)
	check_eq(Trip.parcel_pay(b, _st(t), 0), 2500 - 500 - 125, "절감 없음: 기름값 500")
	_put(t, "cargo_box", 0, ["fuel_cut"])                     # 순정 10%
	check_eq(Trip.parcel_pay(b, _st(t), 0), 2500 - 450 - 125, "기름값 10% 절감: 500 → 450")
	_put(t, "cargo_box", 1, ["fuel_cut", "fuel_cut"])         # 스트리트 20% × 2 = 40%
	check_eq(Trip.parcel_pay(b, _st(t), 0), 2500 - 300 - 125, "기름값 40% 절감: 500 → 300")
	_put(t, "cargo_box", 3, ["fuel_cut"])                     # 레이싱 45%
	_put(t, "ecu", 0, ["fuel_cut"])                           # + 순정 10% = 55%
	check_eq(Trip.parcel_pay(b, _st(t), 0), 2500 - 225 - 125, "55% (상한 안쪽): 500 × 0.45 = 225")


## v6-bal B1 ⑦: 기름값 절감 프로토타입 1줄(60%) = 상한, 2줄(120%)이어도 60%
func test_fuel_cut_prototype_is_cap() -> void:
	var t := _game(0).truck(0)
	_put(t, "cargo_box", 4, ["fuel_cut", "engine_guard", "engine_guard"])   # 프로토타입 60% 한 줄
	check_near(Setting.total(b, t, "fuel_cut"), 0.6, 1e-12, "1줄 = 60%")
	check_near(Setting.total(b, t, "fuel_cut"), b.fuel_cut_cap, 1e-12, "1줄 = 상한 fuel_cut_cap")
	var one := Trip.parcel_pay(b, _st(t), 0)
	check_eq(one, 2500 - 200 - 125, "1줄: 500 × 0.4 = 200")
	_put(t, "cargo_box", 4, ["fuel_cut", "fuel_cut", "engine_guard"])
	check_near(Setting.total(b, t, "fuel_cut"), 1.2, 1e-12, "2줄 합 (상한 전) 120%")
	check_eq(Trip.parcel_pay(b, _st(t), 0), one, "2줄이어도 60% (1줄과 같은 돈)")
	_put(t, "ecu", 4, ["fuel_cut", "fuel_cut", "fuel_cut"])
	check_eq(Trip.parcel_pay(b, _st(t), 0), one, "5줄(300%)이어도 60%")
	note("기름값 절감 프로토타입: 1줄 %d원, 2줄 이상 %d원 (절감 없음 %d원)" % [one, Trip.parcel_pay(b, _st(t), 0), 2500 - 500 - 125])


## v7-bal: 기름값 절감·정비비 감소 상한은 각자 60% (합쳐서 자르지 않음). 정비비 = 2500 × 5% = 125
func test_fuel_maint_caps_separate() -> void:
	var t := _game(0).truck(0)
	_put(t, "cargo_box", 4, ["fuel_cut", "fuel_cut", "engine_guard"])   # 120% → 60%
	check_eq(Trip.parcel_pay(b, _st(t), 0), 2500 - 200 - 125, "기름값만 120% → 60%: 500 × 0.4 = 200")
	_put(t, "tire", 4, ["maint_cut", "maint_cut", "engine_guard"])      # 정비비 감소 합 120% → 60%
	check_near(Setting.total(b, t, "maint_cut"), b.setting_options["maint_cut"]["values"][4] * 2.0, 1e-12, "정비비 감소 합 (상한 전)")
	check_eq(Trip.parcel_pay(b, _st(t), 0), 2500 - 200 - 50, "둘 다 60%: 기름값 200, 정비비 125 × 0.4 = 50 (합쳐서 자르면 기름값 350·정비비 88)")
	_put(t, "cargo_box", 2, ["fuel_cut", "engine_guard"])                # 기름값 30% (상한 안쪽)
	check_eq(Trip.parcel_pay(b, _st(t), 0), 2500 - 350 - 50, "기름값 30% + 정비비 60%: 350 + 50 (합 90%여도 각자)")
	check_eq([b.fuel_cut_cap, b.maint_cut_cap], [0.6, 0.6], "상한 각자 60%")


## v4 C1 ⑨: 엔진 보호 3줄(프로토타입 10% × 3 = 30%) → 퍼짐 × 0.7, 줄어든 만큼 실패 (+20 퍼짐 4%, v6-bal)
func test_setting_engine_guard() -> void:
	var t := _game(20).truck(0)
	check_eq(Enhance.chances_for(b, _st(t), 0), Enhance.chances(b, 20), "세팅 없으면 chances와 같음")
	_put(t, "ecu", 4, ["engine_guard", "engine_guard", "engine_guard"])
	var c := Enhance.chances_for(b, _st(t), 0)
	check_near(c["destroy"], 0.04 * 0.7, 1e-12, "+20 퍼짐 4% × 0.7")
	check_near(c["success"], 0.18, 1e-12, "성공은 그대로 (+20 18%, v11 C5)")
	check_near(c["fail"], 1.0 - 0.18 - 0.04 * 0.7, 1e-12, "줄어든 만큼 실패")
	note("+20 엔진 보호 30%%: 성공 %.4f / 실패 %.4f / 퍼짐 %.4f" % [c["success"], c["fail"], c["destroy"]])
	# 상한 0.3: 수치를 키운 balance에서 합이 0.6이어도 × 0.7
	var d := hand_calc(real_balance_dict())
	d["setting"]["options"]["engine_guard"]["values"] = [0, 0, 0.04, 0.06, 0.2]
	var b2: Balance = Balance.from_dict(d)
	check(b2.is_ok(), "엔진 보호 0.2 balance가 막힘: %s" % ", ".join(b2.errors))
	check_near(Enhance.chances_for(b2, _st(t), 0)["destroy"], 0.04 * 0.7, 1e-12, "합 60%여도 상한 30%")
	# try_enhance도 이 확률로 굴림: 보호 100%면 1000번 눌러도 안 퍼짐
	var d3 := hand_calc(real_balance_dict())
	d3["setting"]["engine_guard_cap"] = 1.0
	d3["setting"]["options"]["engine_guard"]["values"] = [0, 0, 0.04, 0.06, 0.34]
	var b3: Balance = Balance.from_dict(d3)
	var s := _game(20)
	_put(s.truck(0), "ecu", 4, ["engine_guard", "engine_guard", "engine_guard"])
	s.money = 10 ** 15
	s.spares = 1
	var rng := _rng(5)
	for k in 1000:
		s.truck(0).star = 20
		Enhance.try_enhance(s, b3, 0, rng)
	check_eq(s.truck(0).destroy_count, 0, "보호 100%인데 퍼짐")
	check(s.truck(0).success_count > 0, "1000번에 성공이 없음")


## v11 C49 오버부스트 구간마다 (손 계산 json: 시골 3구간, +0 달리기 120초 = 구간마다 40초, 배수 2, 싣기 10초, 20집 × 0.5초).
## [걸림, 안 걸림, 걸림] = 20 + 40 + 20초. 구간 경계 = 길 1/3·2/3 = 7번째·14번째 집 자리 (경계 집은 다음 구간)
func test_overboost_legs() -> void:
	check_eq([b.routes["town"]["boost_legs"], b.routes["city"]["boost_legs"], b.routes["downtown"]["boost_legs"], b.routes["long"]["boost_legs"]],
			[3, 1, 1, 1], "구간 수: 시골 3, 주택가·도시 1, 장거리 칸 없음 = 1")
	var s := _game(0)
	var t := s.truck(0)
	t.lap_cargo = 20
	t.boost_legs = PackedByteArray([1, 0, 1])
	check_near(Trip.lap_seconds(b, s, 0), 10.0 + 20.0 + 40.0 + 20.0 + 10.0, 1e-9, "한 바퀴 = 싣기 10 + 20 + 40 + 20 + 정차 10 = 100초")
	check_eq([Trip.leg_count(b, s, 0), Trip.leg_start(b, s, 0, 0), Trip.leg_start(b, s, 0, 1), Trip.leg_start(b, s, 0, 2)], [3, 0.0, 7.0, 14.0],
			"구간 자리 (서는 곳 단위 0~21) = 0·7·14")
	check_eq([0, 1, 2, 3].map(func(j): return Trip.leg_boosted(s, 0, j)), [true, false, true, false], "구간 결과 (없는 구간은 안 걸림)")
	var rng := _rng(5)
	var ev := Trip.advance(s, b, 0, 32.9, rng)
	check_eq([_count(ev, "parcel"), Trip.boost_leg(b, s, 0), t.boost_lap, Trip.speed_mult(b, s, 0)], [6, 0, true, 2.0],
			"32.9초: 6집 (집 h = 10 + 20 × 3h/21 + 0.5h), 7번째 집 (33초 도착) 가는 중 = 첫 구간 걸림 ×2")
	ev = Trip.advance(s, b, 0, 33.5 - 0.01 - t.lap_clock, rng)
	check_eq([_count(ev, "parcel"), Trip.boost_leg(b, s, 0), t.boost_lap, Trip.speed_mult(b, s, 0), _count(ev, "boost_leg")], [0, 1, false, 1.0, 0],
			"33.49초: 7번째 집 앞 (길 1/3 = 경계 집은 다음 구간) → 둘째 구간 (안 걸림, 알림 없음, ×1)")
	ev = Trip.advance(s, b, 0, 0.02, rng)
	check_eq(_count(ev, "parcel"), 1, "7번째 집 배송 = 10 + 20 + 3.5 = 33.5초")
	ev = Trip.advance(s, b, 0, 76.5 - 0.01 - t.lap_clock, rng)
	check_eq([t.lap_delivered, Trip.boost_leg(b, s, 0), _count(ev, "boost_leg")], [13, 1, 0], "76.49초: 13집 (13번째 = 10 + 20 + 40 × 18/21 + 6.5), 아직 둘째 구간")
	ev = Trip.advance(s, b, 0, 0.02, rng)
	check_eq([ev.filter(func(e): return e["type"] == "boost_leg"), Trip.boost_leg(b, s, 0), t.boost_lap, Trip.phase(b, s, 0)],
			[[{ "type": "boost_leg", "leg": 2 }], 2, true, "stop"], "76.51초: 14번째 집 앞 (달리기 60초) = 셋째 구간 → 알림 boost_leg 2, 불꽃")
	Trip.advance(s, b, 0, 100.0 - 0.01 - t.lap_clock, rng)
	check_eq([t.lap_delivered, t.boost_lap], [20, true], "99.99초: 20집 다, 아직 셋째 구간")
	ev = Trip.advance(s, b, 0, 0.02, rng)
	check_eq([t.lap_delivered, t.boost_legs, t.boost_lap, _count(ev, "boost")], [0, PackedByteArray(), false, 0], "100초: 새 바퀴 (오버부스트 줄 없음 → 굴림 없음)")
	# 평균은 구간 수와 상관없음 (구간마다 같은 확률): 시골 3구간 = 1구간 json
	var d := _pinned_dict()
	d["routes"]["town"]["boost_legs"] = 1
	var b1: Balance = Balance.from_dict(d)
	var sp := _game(10)
	_put(sp.truck(0), "ecu", 4, ["overboost", "overboost", "overboost"])
	check_eq([Trip.avg_lap_seconds(b1, sp, 0), Trip.hourly_income(b1, sp, 0)], [Trip.avg_lap_seconds(b, sp, 0), Trip.hourly_income(b, sp, 0)], "평균 한 바퀴·시간당 = 1구간과 같음")
	var bad := _pinned_dict()
	bad["routes"]["town"]["boost_legs"] = 0
	check(" ".join(Balance.from_dict(bad).errors).contains("boost_legs"), "구간 0 막음")


## v4 C1 ⑨ / v6-bal B1 ③: 걸린 바퀴는 달리는 초가 절반(운전 속도 2배), 싣기·정차는 같음. 평균 한 바퀴 초가 식과 같음
func test_setting_overboost_lap() -> void:
	for star in [0, 10, 30]:
		var t := _game(star).truck(0)
		_put(t, "ecu", 4, ["overboost", "overboost", "overboost"])   # 24% × 3 = 72%
		var drive := 12000.0 / Trip.power(b, star)
		var plain_lap := 10.0 + drive + 20 * 0.5
		var boost_lap := 10.0 + drive / 2.0 + 20 * 0.5
		check_near(Trip.lap_seconds(b, _st(t), 0), plain_lap, 1e-9, "+%d 안 걸린 바퀴" % star)
		set_boost(t, true)
		check_near(Trip.lap_seconds(b, _st(t), 0), boost_lap, 1e-9, "+%d 걸린 바퀴" % star)
		check_near(plain_lap - Trip.lap_seconds(b, _st(t), 0), drive / 2.0, 1e-9, "+%d 줄어든 초 = 달리는 초의 절반 (싣기 10초·정차 10초는 그대로)" % star)
		var avg := plain_lap * 0.28 + boost_lap * 0.72
		check_near(Trip.avg_lap_seconds(b, _st(t), 0), avg, 1e-9, "+%d 평균 한 바퀴 (걸린 바퀴인지와 상관없음)" % star)
		check_near(Trip.hourly_income(b, _st(t), 0), 20 * (1875 + TIP_AVG) * _special_mult(star) * 3600.0 / avg, 1e-6,
				"+%d 시간당 = 평균 한 바퀴로 (대형·VIP 평균 포함)" % star)
		note("+%d 오버부스트 72%%: 안 걸린 바퀴 %.4f초, 걸린 바퀴 %.4f초 (달리기 %.4f → %.4f초), 평균 %.4f초"
				% [star, plain_lap, Trip.lap_seconds(b, _st(t), 0), drive, drive / 2.0, avg])
	# advance도 같은 시각: +0 걸린 바퀴(달리기 120 → 60초)는 집 i = 10 + 60i ÷ 21 + 0.5i, 80초에 새 바퀴
	var s0 := _game(0)
	var t0 := s0.truck(0)
	set_boost(t0, true)
	t0.lap_cargo = 20
	var rng0 := _rng(2)
	var ev := Trip.advance(s0, b, 0, 10.0 + 60.0 / 21.0 + 0.5 - 0.01, rng0)
	check_eq(_count(ev, "parcel"), 0, "걸린 바퀴 1번째 집 시각 전")
	ev = Trip.advance(s0, b, 0, 0.02, rng0)
	check_eq(_count(ev, "parcel"), 1, "걸린 바퀴 1번째 집 = 10 + 60 ÷ 21 + 0.5초")
	Trip.advance(s0, b, 0, 80.0 - 0.01 - t0.lap_clock, rng0)
	check_eq([t0.lap_delivered, t0.boost_lap], [20, true], "80초 직전: 20집 다 배송, 아직 걸린 바퀴")
	Trip.advance(s0, b, 0, 0.02, rng0)
	check_eq([t0.lap_delivered, t0.boost_lap], [0, false], "80초: 새 바퀴 (오버부스트 줄 없음 → 안 걸림)")
	# 꺼둔 동안도 평균
	var s := _game(0)
	_put(s.truck(0), "ecu", 4, ["overboost", "overboost", "overboost"])
	var r := Trip.apply_offline(s, b, 3 * 3600.0)
	check_eq(r["money"], floori(Trip.hourly_income(b, s, 0) * 3.0 * 0.5), "꺼둔 동안 돈 = 평균 시간당")
	check_eq(r["parcels"], floori(20 * 3600.0 / Trip.avg_lap_seconds(b, s, 0) * 3.0 * 0.5), "꺼둔 동안 배송 = 평균 한 바퀴")


## v4 C1 ⑩ (v6-bal): 오버부스트 72%로 advance 50시간의 시간당 돈이 hourly_income(평균)과 2% 안쪽, 걸린 바퀴 비율 ≈ 72%
## (걸린 바퀴가 +0에서 60초나 짧아 1시간은 흔들림이 큼: 상대 오차 ≈ 0.28 ÷ √바퀴 수 → 50시간이면 약 0.6%)
func test_overboost_advance_hour() -> void:
	for star in STARS:
		var s := _game(star)
		var t := s.truck(0)
		_put(t, "ecu", 4, ["overboost", "overboost", "overboost"])
		var events := Trip.advance(s, b, 0, 50 * 3600.0, _rng(11))
		var hourly := Trip.hourly_income(b, _st(t), 0)
		var gap := absf(s.money / 50.0 - hourly) / hourly
		check(gap <= 0.02, "+%d: 50시간의 시간당 %.1f, 평균 시간당 %.1f, 차이 %.2f%%" % [star, s.money / 50.0, hourly, gap * 100.0])
		note("+%d 오버부스트 72%%: advance 50시간의 시간당 %.1f원 / 평균 시간당 %.1f원 (차이 %.2f%%, 걸린 바퀴 %d번)"
				% [star, s.money / 50.0, hourly, gap * 100.0, _count(events, "boost")])
	# 길게 돌려 걸린 바퀴 비율
	var s2 := _game(30)
	_put(s2.truck(0), "ecu", 4, ["overboost", "overboost", "overboost"])
	var rng := _rng(12)
	var boosts := 0
	for k in 20000:
		boosts += _count(Trip.advance(s2, b, 0, Trip.lap_seconds(b, s2, 0), rng), "boost")
	check_near(boosts / 20000.0, 0.72, 0.01, "걸린 바퀴 비율 (20000바퀴 중 %d)" % boosts)
	# 걸린 바퀴는 boost_lap이 켜지고, 이벤트는 새 바퀴 출발 때(그 진행의 마지막)
	var s3 := _game(0)
	_put(s3.truck(0), "ecu", 4, ["overboost", "overboost", "overboost"])
	var rng3 := _rng(13)
	var found := false
	for k in 200:
		var ev := Trip.advance(s3, b, 0, Trip.lap_seconds(b, s3, 0), rng3)
		if _count(ev, "boost") > 0:
			found = true
			check(s3.truck(0).boost_lap, "boost 이벤트인데 boost_lap이 꺼짐")
			check_eq(ev.back()["type"], "boost", "boost 이벤트가 새 바퀴 출발(마지막)이 아님")
			break
	check(found, "200바퀴 동안 오버부스트가 한 번도 안 걸림")
	# 오버부스트가 없으면 걸리지 않음
	check_eq(_count(Trip.advance(_game(0), b, 0, 3600.0, _rng(1)), "boost"), 0, "오버부스트 없는데 걸림")


func _sum(events: Array, type: String) -> int:
	var n := 0
	for ev in events:
		if ev["type"] == type:
			n += old_pay(ev)
	return n


func _count(events: Array, type: String) -> int:
	var n := 0
	for ev in events:
		if ev["type"] == type:
			n += 1
	return n


## v11 C62 새 판 첫 바퀴 (내 트럭, 아직 배송 0건) 는 짐이 실린 채로 바로 출발: 싣기 구간을 건너뛰어 첫 집이 싣기 초만큼 빨리.
## 둘째 바퀴부터·배송한 적 있는 저장·보조 트럭은 지금처럼 싣기부터 (한 저장에 한 번)
func test_new_game_first_lap_loaded() -> void:
	var b0 := Balance.load_file()
	var fresh := GameState.new_game()
	var load_s := Trip._load(b0, fresh, 0)
	check_eq(load_s, 30.0, "+0 시골 싣기 30초 (load_seconds 10 × 시골 stops_mult 3, v11 C46 뒤)")
	var rng := _rng(62)
	var ev := Trip.advance(fresh, b0, 0, 1.0, rng)
	check_eq([fresh.truck(0).lap_clock, ev.filter(func(e): return e["type"] == "parcel").size()], [load_s + 1.0, 0], "새 판: 첫 tick에 싣기 끝 (시계 = 싣기 + 1초)")
	var lap := Trip.lap_seconds(b0, fresh, 0)
	var old := GameState.new_game()
	old.parcels_total = 1
	Trip.advance(old, b0, 0, 1.0, _rng(62))
	check_eq(old.truck(0).lap_clock, 1.0, "배송한 적 있는 저장: 싣기부터")
	# 첫 바퀴를 끝까지: 둘째 바퀴는 싣기부터 (시계가 0 근처에서 다시 시작)
	Trip.advance(fresh, b0, 0, lap - load_s - 1.0 + 0.5, rng)
	check(fresh.parcels_total > 0 and fresh.truck(0).lap_clock < load_s, "둘째 바퀴: 싣기부터 (시계 %.2f)" % fresh.truck(0).lap_clock)
	var helper := GameState.new_game()
	helper.trucks.append(TruckState.new())
	Trip.advance(helper, b0, 1, 1.0, _rng(62))
	check_eq(helper.truck(1).lap_clock, 1.0, "보조 트럭은 그대로 싣기부터")
