## enhance.gd + game_state.gd: 강화 굴리기, 퍼짐, 스페어 (사기·자동으로 쓰기)
extends "res://tests/test_base.gd"

const Balance = preload("res://scripts/core/balance.gd")
const Company = preload("res://scripts/core/company.gd")
const Stats = preload("res://scripts/core/stats.gd")
const Economy = preload("res://scripts/core/economy.gd")
const Enhance = preload("res://scripts/core/enhance.gd")
const GameState = preload("res://scripts/core/game_state.gd")
const TruckState = preload("res://scripts/core/truck_state.gd")
const Trip = preload("res://scripts/core/trip.gd")

const ROLLS_PER_STAR := 100000
const RATE_TOLERANCE := 0.01   # 1%p

var b: Balance = Balance.load_file()


func test_random01_is_0_to_under_1() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	var lo := 1.0
	var hi := 0.0
	for i in 1000000:
		var r := Enhance.random01(rng)
		lo = minf(lo, r)
		hi = maxf(hi, r)
	check(lo >= 0.0, "0보다 작은 값이 나옴: %s" % lo)
	check(hi < 1.0, "1 이상이 나옴: %s" % hi)
	note("100만 번 뽑은 범위: %.8f ~ %.8f" % [lo, hi])


## 화면에 보여줄 확률 세 개: 합이 1, 실패 = 1 - 성공 - 퍼짐
func test_chances_for_display() -> void:
	for star in b.max_star:
		var c := Enhance.chances(b, star)
		check_near(c["success"] + c["fail"] + c["destroy"], 1.0, 1e-9, "%d강 확률 합" % star)
		check_eq(c["success"], b.success[star], "%d강 성공" % star)
		check_eq(c["destroy"], b.destroy[star], "%d강 퍼짐" % star)
	var c18 := Enhance.chances(b, 18)
	check_near(c18["fail"], 0.80, 1e-9, "+18 실패(유지) = 1 − 18% − 2% (v11 C5)")


## 경계값: 18강 (성공 0.18, 퍼짐 0.02. v11 C5)
func test_decide_boundaries() -> void:
	var S := Enhance.Result.SUCCESS
	var D := Enhance.Result.DESTROY
	var F := Enhance.Result.FAIL
	check_eq(Enhance.decide(b, 18, 0.0), S, "r=0")
	check_eq(Enhance.decide(b, 18, 0.1799), S, "r=0.1799")
	check_eq(Enhance.decide(b, 18, 0.18), D, "r=0.18 (성공 확률과 같음 → 퍼짐 구간)")
	check_eq(Enhance.decide(b, 18, 0.1999), D, "r=0.1999")
	check_eq(Enhance.decide(b, 18, 0.2), F, "r=0.2 (성공+퍼짐과 같음 → 실패)")
	check_eq(Enhance.decide(b, 18, 0.9999999), F, "r=0.9999999")


## 강수별로 10만 번 굴려서 성공률·퍼짐률이 표와 1%p 안쪽
func test_rates_match_table() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 12345
	var worst := 0.0
	var worst_where := ""
	for star in b.max_star:
		var counts := [0, 0, 0]   # SUCCESS, FAIL, DESTROY
		for i in ROLLS_PER_STAR:
			counts[Enhance.roll(b, star, rng)] += 1
		var succ_rate: float = counts[Enhance.Result.SUCCESS] / float(ROLLS_PER_STAR)
		var dest_rate: float = counts[Enhance.Result.DESTROY] / float(ROLLS_PER_STAR)
		check_near(succ_rate, b.success[star], RATE_TOLERANCE, "%d강 성공률" % star)
		check_near(dest_rate, b.destroy[star], RATE_TOLERANCE, "%d강 퍼짐률" % star)
		if star <= 17:
			check_eq(counts[Enhance.Result.DESTROY], 0, "%d강에서 퍼짐 발생" % star)
		for diff in [absf(succ_rate - b.success[star]), absf(dest_rate - b.destroy[star])]:
			if diff > worst:
				worst = diff
				worst_where = "%d강" % star
	note("표와 가장 크게 차이 난 곳: %s, %.3f%%p (허용 1%%p)" % [worst_where, worst * 100.0])


## v6-bal B1 ②: +0~+29 어느 단계든 실패하면 단계 유지 (하락 없음). 진짜 강화 버튼(try_enhance)으로 실패가 나올 때까지 누름
func test_fail_keeps_star_at_every_step() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 2026
	var kept := 0
	for star in b.max_star:
		var s := _game(star, 10 ** 15)
		s.spares = 1000
		var t := s.truck(0)
		var result := Enhance.Result.SUCCESS
		for i in 1000:
			t.star = star
			result = Enhance.try_enhance(s, b, 0, rng)["result"]
			if result == Enhance.Result.FAIL:
				break
		check_eq(result, Enhance.Result.FAIL, "+%d: 1000번 안에 실패가 안 나옴" % star)
		check_eq(t.star, star, "+%d 실패 뒤 단계" % star)
		if result == Enhance.Result.FAIL and t.star == star:
			kept += 1
		check_eq(Enhance.decide(b, star, 0.9999999), Enhance.Result.FAIL, "+%d 맨 끝 난수 = 실패" % star)
	note("+0~+%d 중 %d개 단계에서 실패 뒤 단계 그대로" % [b.max_star - 1, kept])


## 17강 이하에서는 어떤 난수가 나와도 절대 안 퍼짐
func test_never_destroys_at_17_or_below() -> void:
	for star in range(0, 18):
		var destroyed := 0
		for i in 10001:
			if Enhance.decide(b, star, i / 10001.0) == Enhance.Result.DESTROY:
				destroyed += 1
		check_eq(destroyed, 0, "%d강에서 퍼지는 난수가 있음" % star)


## 지시서 C1 ⑤: 퍼지는 단계에서 스페어 0이면 NO_SPARE, 퍼지면 스페어 −1·단계 15·통계 +1
func test_destroy_uses_spare() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 99
	var s := _game(18, 10 ** 12)
	check(Enhance.needs_spare(b, 18), "+18은 스페어가 있어야 함")
	check_eq(Enhance.block_reason(s, b, 0), Enhance.Block.NO_SPARE, "+18 스페어 0: 막힌 이유")
	check_eq(Enhance.try_enhance(s, b, 0, rng)["result"], Enhance.Result.BLOCKED, "+18 스페어 0인데 강화가 됨")
	check_eq(s.money, 10 ** 12, "막혔는데 돈이 빠짐")

	# 스페어 2개 들고 +20에서 퍼질 때까지 누른다 (+20 퍼짐 4%)
	s.spares = 2
	var result := Enhance.Result.FAIL
	var tries := 0
	while result != Enhance.Result.DESTROY and tries < 1000:
		tries += 1
		s.truck(0).star = 20   # 성공해서 +21이 되면 다시 +20으로
		result = Enhance.try_enhance(s, b, 0, rng)["result"]
	check_eq(result, Enhance.Result.DESTROY, "1000번 안에 안 퍼짐")
	var t := s.truck(0)
	check_eq(t.star, 15, "퍼진 뒤 단계")
	check_eq(s.spares, 1, "퍼진 뒤 스페어 (2 → 1)")
	check_eq(t.destroy_count, 1, "퍼짐 횟수")
	note("스페어 2개, +20에서 %d번째에 퍼짐 → +%d, 스페어 %d" % [tries, t.star, s.spares])

	# +15는 안 퍼지는 단계 → 스페어 없어도 누름
	s.spares = 0
	check(not Enhance.needs_spare(b, 15), "+15에 스페어가 필요하다고 나옴")
	check_eq(Enhance.block_reason(s, b, 0), Enhance.Block.NONE, "퍼진 뒤 +15: 스페어 없이 강화 가능")


## 스페어는 언제든 고정가로 산다
func test_buy_spare() -> void:
	var s := _game(0, 0)
	var price := Economy.spare_price(b)
	s.money = price - 1
	check(not s.can_buy_spare(b), "1원 모자란데 살 수 있다고 나옴")
	check(not s.buy_spare(b), "돈이 모자란데 스페어를 삼")
	check_eq(s.spares, 0, "못 샀는데 스페어가 늚")
	s.money = price * 2 + 500
	check(s.buy_spare(b) and s.buy_spare(b), "돈이 있는데 스페어를 못 삼")
	check_eq(s.spares, 2, "2개 산 뒤 스페어")
	check_eq(s.money, 500, "2개 산 뒤 남은 돈")
	check(not s.buy_spare(b), "500원으로 스페어를 삼")


## 퍼질 수 있는 단계 = destroy > 0. 그 단계는 스페어 1개 이상 + 비용이 있어야 누름
func test_needs_spare_matches_destroy() -> void:
	for star in b.max_star:
		check_eq(Enhance.needs_spare(b, star), b.destroy[star] > 0.0, "+%d 스페어 필요 여부" % star)
		var s := _game(star, Economy.base_enhance_cost(b, star))
		s.spares = 1
		check_eq(Enhance.block_reason(s, b, 0), Enhance.Block.NONE, "+%d: 비용 딱 + 스페어 1개인데 막힘" % star)
		s.money -= 1
		check_eq(Enhance.block_reason(s, b, 0), Enhance.Block.NO_MONEY, "+%d: 1원 모자란데 강화 가능" % star)
	check(not Enhance.needs_spare(b, b.max_star), "+30(최고)에서 스페어 필요로 나옴")


## 강화 1번마다: 비용이 빠지고, 결과대로 단계가 바뀌고, 통계가 맞게 쌓임
func test_each_press_updates_state() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 2024
	var s := _game(0, 10 ** 15)
	var t := s.truck(0)
	for i in 2000:
		s.spares = 1
		if t.star >= b.max_star:
			t.star = 0
		var star0 := t.star
		var money0 := s.money
		var cost := Economy.base_enhance_cost(b, star0)
		var result: Enhance.Result = Enhance.try_enhance(s, b, 0, rng)["result"]
		check_eq(s.money, money0 - cost, "%d번째: 비용이 정확히 안 빠짐" % i)
		match result:
			Enhance.Result.SUCCESS:
				check_eq(t.star, star0 + 1, "%d번째 성공인데 단계" % i)
			Enhance.Result.FAIL:
				check_eq(t.star, star0, "%d번째 실패인데 단계가 바뀜" % i)
			Enhance.Result.DESTROY:
				check(star0 >= 18, "%d번째: +%d에서 퍼짐" % [i, star0])
				check_eq(t.star, 15, "%d번째 퍼짐인데 단계" % i)
				check_eq(s.spares, 0, "%d번째 퍼짐인데 스페어를 안 씀" % i)
			_:
				check(false, "%d번째: 강화가 막힘" % i)
	check_eq(t.success_count + t.fail_count + t.destroy_count, 2000, "누른 횟수")
	note("2000번: 성공 %d / 실패 %d / 퍼짐 %d" % [t.success_count, t.fail_count, t.destroy_count])


func test_blocked_when_no_money_or_max() -> void:
	var rng := RandomNumberGenerator.new()
	var cost := b.cost[0]   # +0 비용
	var s := _game(0, cost - 1)
	check_eq(Enhance.block_reason(s, b, 0), Enhance.Block.NO_MONEY, "1원 모자란데 강화 가능으로 나옴")
	check_eq(Enhance.try_enhance(s, b, 0, rng)["result"], Enhance.Result.BLOCKED, "돈이 모자란데 강화가 됨")
	check_eq(s.money, cost - 1, "막혔는데 돈이 빠짐")
	check_eq(s.truck(0).fail_count + s.truck(0).success_count, 0, "막혔는데 횟수가 셈")
	s.money = cost
	check_eq(Enhance.block_reason(s, b, 0), Enhance.Block.NONE, "+0 비용 딱 맞는데 강화 불가로 나옴")

	s.truck(0).star = b.max_star
	s.money = 10 ** 15
	s.spares = 5
	check_eq(Enhance.block_reason(s, b, 0), Enhance.Block.MAX_STAR, "+30인데 강화 가능으로 나옴")
	check_eq(Enhance.try_enhance(s, b, 0, rng)["result"], Enhance.Result.BLOCKED, "+30인데 강화가 됨")

	# 돈도 스페어도 없으면 스페어부터 알려 줌
	var s2 := _game(18, 0)
	check_eq(Enhance.block_reason(s2, b, 0), Enhance.Block.NO_SPARE, "+18 돈·스페어 둘 다 없음")


## 트럭 번호(i)대로 그 트럭만 강화됨
func test_enhance_picks_truck_i() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 5
	var s := _game(0, 10 ** 13)
	s.spares = 50   # +18 넘어가도 막히지 않게
	s.trucks.append(TruckState.new())
	s.truck(1).star = 3
	for k in 50:
		Enhance.try_enhance(s, b, 1, rng)["result"]
	var t1 := s.truck(1)
	check_eq(s.truck(0).star, 0, "트럭 0이 바뀜")
	check_eq(t1.success_count + t1.fail_count + t1.destroy_count, 50, "트럭 1 누른 횟수")


## 치트 F5 "강제로 퍼지게 하기": 스페어가 있으면 −1, 단계 내림, 통계는 안 셈
func test_force_destroy() -> void:
	var s := _game(5, 0)
	Enhance.force_destroy(s, b, 0)
	check_eq(s.truck(0).star, 5, "+5에서 퍼졌는데 단계가 올라감")
	check_eq(s.spares, 0, "스페어 0인데 음수가 됨")

	var s2 := _game(22, 0)
	s2.spares = 3
	Enhance.force_destroy(s2, b, 0)
	check_eq(s2.truck(0).star, 15, "+22 퍼진 뒤 단계")
	check_eq(s2.spares, 2, "스페어 3 → 2")
	check_eq(s2.truck(0).destroy_count, 0, "치트 퍼짐을 통계에 셈")


func _game(star: int, money: int) -> GameState:
	var s := GameState.new_game()
	s.truck(0).star = star
	s.money = money
	return s


## v11 C6 Enhance.preview: 속도 배수 지금 → 성공하면, 시간당 내 돈 증가 (손 계산: +0 동네 한 바퀴 = 싣기 10 + 12000 ÷ 출력 + 20건 × 0.5)
func test_preview() -> void:
	var s := _game(0, 0)
	var p := Enhance.preview(s, b, 0)
	var lap := func(power: float) -> float: return (10.0 + 20.0 * 0.5) * 100.0 / power + 12000.0 / power   # v11 C44 싣기·정차도 × 100/출력
	check_eq([p["mult_now"], p["mult_next"]], [1.0, 1.05], "+0 → ×1.00 / ×1.05 (출력 100 → 105)")
	check_near(p["income_gain"], lap.call(100.0) / lap.call(105.0) - 1.0, 1e-9, "+0 시간당 +%.2f%% (140초 → 133.33초, 한 바퀴 전체가 출력에 반비례)" % (p["income_gain"] * 100.0))
	check_eq(p["mult_now"], Trip.speed_mult(b, s, 0), "운전 화면 배수와 같은 값")
	for c in [[9, 1.45, 1.50], [10, 1.50, 1.60]]:   # +10부터 한 단계 +10 (power_gain 5 → 10)
		s.truck(0).star = c[0]
		var q := Enhance.preview(s, b, 0)
		check_near(q["mult_now"], c[1], 1e-12, "+%d 지금 배수" % c[0])
		check_near(q["mult_next"], c[2], 1e-12, "+%d 성공하면 배수" % c[0])
		check_near(q["income_gain"], Trip.hourly_net_at(b, s, 0, c[0] + 1) / Trip.hourly_net(b, s, 0) - 1.0, 1e-12, "+%d 시간당 증가" % c[0])
	s.truck(0).star = b.max_star
	var top := Enhance.preview(s, b, 0)
	check_eq([top["mult_next"], top["income_gain"]], [top["mult_now"], 0.0], "최고 단계: 다음 = 지금, 증가 0")
	check_near(top["mult_now"], 7.75, 1e-12, "+30 = 출력 775 ÷ 100")
	# 오버부스트가 걸린 바퀴여도 preview는 평소 값 (운전 화면은 × 2)
	s.truck(0).star = 10
	s.truck(0).boost_lap = true
	check_near(Trip.speed_mult(b, s, 0), Enhance.preview(s, b, 0)["mult_now"] * b.overboost_mult, 1e-12, "오버부스트 바퀴: 화면 배수 = preview × 2")
	check_eq(s.truck(0).star, 10, "preview가 상태를 안 바꿈")


## v11 C6: 보조 트럭은 그 트럭 단계로 (직원 몫·세금 뗀 시간당 내 돈 기준)
func test_preview_helper_truck() -> void:
	var s := _game(20, 0)
	s.company_stage = GameState.AGENCY
	var t := TruckState.new()
	t.star = 5
	s.trucks.append(t)
	var p := Enhance.preview(s, b, 1)
	check_near(p["mult_now"], 1.25, 1e-12, "2호차 +5 지금 ×1.25")
	check_near(p["mult_next"], 1.30, 1e-12, "2호차 +5 → +6 ×1.30")
	check_near(p["income_gain"], Trip.hourly_net_at(b, s, 1, 6) / Trip.hourly_net(b, s, 1) - 1.0, 1e-12, "2호차 시간당 증가 (내 돈 기준)")
	check(p["income_gain"] > 0.0 and p["mult_now"] != Enhance.preview(s, b, 0)["mult_now"], "내 트럭(+20)과 다른 값")
	note("2호차 +5: ×%.2f → ×%.2f, 시간당 +%.2f%% / 내 트럭 +20: %s" % [p["mult_now"], p["mult_next"], p["income_gain"] * 100.0, Enhance.preview(s, b, 0)])


## 단계 star 만 확률을 바꾼 balance
func _bal(changes: Dictionary) -> Balance:
	var d := real_balance_dict()
	for star in changes:
		d["engine"]["success"][star] = changes[star][0]
		d["engine"]["destroy"][star] = changes[star][1]
	var bal: Balance = Balance.from_dict(d)
	assert(bal.is_ok(), ", ".join(bal.errors))
	return bal


## v11 C61 첫 퍼짐 보호: 어느 트럭이든 처음으로 퍼질 수 있는 단계 (+18) 에 닿으면 스페어 1개 + 알림 first_spare (한 저장에 한 번)
func test_first_spare() -> void:
	check_eq(Enhance.first_risky_star(b), 18, "처음으로 퍼질 수 있는 단계 = +18 (destroy[17] 0, destroy[18] > 0)")
	var sure := _bal({ 17: [1.0, 0.0] })   # +17 늘 성공
	var s := _game(17, 10 ** 15)
	s.take_events()
	var r := Enhance.try_enhance(s, sure, 0, RandomNumberGenerator.new())
	check_eq([r["result"], r["from"], r["spare_gift"], s.truck(0).star, s.spares], [Enhance.Result.SUCCESS, 17, true, 18, 1], "+17 → +18: 스페어 1개")
	check_eq(s.take_events().filter(func(e): return e["type"] == "first_spare"), [{ "type": "first_spare", "truck": 0 }], "알림 first_spare")
	# 한 번만: 퍼져서 +15 → 다시 +18, 다른 트럭이 +18 이어도 없음
	s.truck(0).star = 17
	var r2 := Enhance.try_enhance(s, sure, 0, RandomNumberGenerator.new())
	check_eq([r2["spare_gift"], s.spares], [false, 1], "두 번째 +18: 없음")
	s.trucks.append(TruckState.new())
	s.truck(1).star = 17
	check_eq([Enhance.try_enhance(s, sure, 1, RandomNumberGenerator.new())["spare_gift"], s.spares], [false, 1], "다른 트럭 +18: 없음 (한 저장에 한 번)")
	# 보조 트럭이 먼저 +18 이면 그 트럭이 받음. 이미 +18 이상이던 저장 (best_star 18) 은 없음
	var h := _game(5, 10 ** 15)
	h.trucks.append(TruckState.new())
	h.truck(1).star = 17
	check_eq([Enhance.try_enhance(h, sure, 1, RandomNumberGenerator.new())["spare_gift"], h.spares], [true, 1], "보조 트럭이 처음 +18: 받음")
	var old := _game(17, 10 ** 15)
	old.stats["best_star"] = 20
	check_eq([Enhance.try_enhance(old, sure, 0, RandomNumberGenerator.new())["spare_gift"], old.spares], [false, 0], "전에 +20 까지 갔던 저장: 없음")
	# 실패·+16 → +17 은 없음
	var f := _game(16, 10 ** 15)
	Enhance.try_enhance(f, _bal({ 16: [1.0, 0.0] }), 0, RandomNumberGenerator.new())
	check_eq([f.truck(0).star, f.spares], [17, 0], "+17 은 퍼질 수 없는 단계: 없음")


## v11 C61 [+17까지 한 번에]: 퍼질 수 없는 단계에서 돈이 되는 동안 이어서, +18 에 닿으면 멈춤. 한 번씩 누른 것과 같은 결과 (같은 난수)
func test_bulk_safe() -> void:
	var s := _game(0, 10 ** 15)
	var one := _game(0, 10 ** 15)
	var r := Enhance.bulk_safe(s, b, 0, _rng(41))
	var rng := _rng(41)
	var n := 0
	while not Enhance.needs_spare(b, one.truck(0).star) and Enhance.block_reason(one, b, 0) == Enhance.Block.NONE:
		Enhance.try_enhance(one, b, 0, rng)
		n += 1
	check_eq([r["from"], r["to"], r["presses"], r["success"] + r["fail"]], [0, 18, n, n], "+0 → +18 에서 멈춤, 한 번씩 누른 수와 같음")
	check_eq([s.money, s.truck(0).star, s.driver_level, s.spares, s.truck(0).success_count, s.truck(0).fail_count],
			[one.money, one.truck(0).star, one.driver_level, one.spares, one.truck(0).success_count, one.truck(0).fail_count],
			"돈·단계·기사 레벨 (마일스톤)·스페어 (첫 퍼짐 보호)·통계 = 한 번씩 누른 것")
	check_eq([r["spent"], r["spare_gift"], r["success"], r["fail"]], [10 ** 15 - s.money, true, 18 - r["double"], r["presses"] - 18 + r["double"]], "쓴 돈·첫 스페어·성공 수")
	check(r["tiers"].size() > 0, "처음 닿은 구간 단계들 (%s)" % [r["tiers"]])
	check_eq(Enhance.bulk_safe(s, b, 0, _rng(42))["presses"], 0, "+18 (퍼질 수 있는 단계): 아무것도 안 함")
	# 돈이 모자라면 그 자리에서 멈춤
	var poor := _game(10, Economy.base_enhance_cost(b, 10) * 2 + 5)
	poor.truck(0).star = 10
	var rp := Enhance.bulk_safe(poor, b, 0, _rng(43))
	check(rp["presses"] >= 1 and Enhance.block_reason(poor, b, 0) != Enhance.Block.NONE, "돈이 모자라면 멈춤 (%d번)" % rp["presses"])
	check(rp["to"] < 18, "+18 전에 멈춤")


## v11 C61 퍼진 뒤 "다시 오르는 데 약 N시간" = 지금 단계 (떨어진 단계) 에서 퍼지기 전 단계까지 평균 돈 ÷ 시간당 내 돈 (Company.hourly_net)
func test_climb_back_hours() -> void:
	var s := _game(15, 0)
	var net := Company.hourly_net(b, s)
	check(net > 0.0, "시간당 내 돈")
	check_near(Economy.climb_back_hours(b, s, 0, 20), Economy.climb_back_cost(b, 20) / net, 1e-9, "+20 에서 퍼져 +15: 평균 (+15→+20) ÷ 시간당")
	s.truck(0).star = 17   # 고급 스페어로 +17
	check_near(Economy.climb_back_hours(b, s, 0, 20), Economy.climb_back_cost(b, 20, 17) / Company.hourly_net(b, s), 1e-9, "+17 에서부터 (시간당도 +17 트럭으로)")
	check(Economy.climb_back_cost(b, 20, 17) < Economy.climb_back_cost(b, 20), "+17 부터가 더 쌈")
	check_eq(Economy.climb_back_hours(b, s, 0, 17), 0.0, "이미 그 단계: 0")
	note("+20 퍼짐 → +15: 다시 오르는 데 %.1f시간 (평균 %s원 ÷ 시간당 %s원, 갓 시작한 트럭 1대)" % [Economy.climb_back_hours(b, _game(15, 0), 0, 20), Economy.climb_back_cost(b, 20), net])


func _rng(seed_value: int) -> RandomNumberGenerator:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	return rng
