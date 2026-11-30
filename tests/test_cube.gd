## v11 C13 큐브(세팅) 새로: 장거리 옵션 3개 지움, 잡옵 = 짝 옵션 1/4, 터보 전체 운임, 새 일반 옵션 (보관함 옵션은 v11 C18부터 뜸),
## 특수 옵션 (레이싱 이상, 부품 등급 줄에서만, 한 결과 1줄), 졸업 조합·스티커, 줄 하나의 실제 수익, 저장 형식 21
extends "res://tests/test_base.gd"

const Balance = preload("res://scripts/core/balance.gd")
const GameState = preload("res://scripts/core/game_state.gd")
const Quest = preload("res://scripts/core/quest.gd")
const Save = preload("res://scripts/core/save.gd")
const Setting = preload("res://scripts/core/setting.gd")
const Trip = preload("res://scripts/core/trip.gd")
const TruckState = preload("res://scripts/core/truck_state.gd")

const SPECIALS := ["jackpot", "full_boost", "treasure", "nitro_fare", "chain_again"]

var b: Balance = Balance.load_file()


func _rng(seed_value: int) -> RandomNumberGenerator:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	return rng


## 트럭 1대, 단계 star, 회사 단계 stage (2 = 3장 도시), 돈 넉넉히, 퀘스트·주간 끝 (보상이 안 섞이게)
func _game(star: int, stage := 0) -> GameState:
	var s := GameState.new_game()
	s.truck(0).star = star
	s.company_stage = stage
	s.money = 10 ** 15
	s.quest_index = Quest.count(b)
	s.weekly_done = true
	return s


func _put(s: GameState, part: String, grade: int, lines: Array) -> void:
	var p := s.truck(0).part(part)
	p["grade"] = grade
	p["lines"] = lines


func _l(op: String, g: int) -> Dictionary:
	return { "option": op, "grade": g }


## json: 지운 옵션 없음, 잡옵 가중치 8·짝, 특수 = 부품마다 하나·가중치 2·레이싱부터, 보관함 옵션은 v11 C18부터 뽑기에 들어감 (반송 택배 = 적재함, 분실물·보물 = 타이어)
func test_json_c13() -> void:
	check(b.is_ok(), "진짜 balance.json에 문제가 있음: %s" % ", ".join(b.errors))
	for gone in ["long_fare", "rest_pass", "long_speed"]:
		check(not b.setting_options.has(gone), "%s 가 남아 있음" % gone)
	var specials := {}
	for part in Setting.part_ids(b):
		var sp: Array = Array(b.setting_parts[part]["options"]).filter(func(op): return Setting.is_special(b, op))
		check_eq(sp.size(), 1, "%s 특수 옵션 하나" % part)
		specials[part] = sp[0]
	check_eq(specials, { "cargo_box": "jackpot", "ecu": "full_boost", "tire": "treasure", "turbo": "nitro_fare", "side_step": "chain_again" }, "부품별 특수 옵션")
	for op in SPECIALS:
		check_eq(b.setting_options[op]["weight"], 2.0, "%s 가중치 2" % op)
		check(b.setting_options[op]["values"][2] == 0.0 and b.setting_options[op]["values"][3] > 0.0, "%s 레이싱부터" % op)
	for op in b.setting_options:
		if Setting.option_kind(b, op) == "junk":
			check_eq(b.setting_options[op]["weight"], 8.0, "%s 가중치 8 (사용자 확정)" % op)
	check_eq([Setting.is_special(b, "speed"), Setting.junk_pair(b, "speed")], [false, ""], "보통 옵션: 특수 아님, 짝 없음")
	var s := _game(20, 2)
	for part in Setting.part_ids(b):
		for g in 5:
			var c := Setting.option_chances(b, part, g, s)
			check_eq([c.has("return_box"), c.has("lost_find"), c.has("treasure")], [part == "cargo_box", part == "tire", part == "tire" and g >= 3],
					"%s 등급 %d: 보관함 옵션 (v11 C18)" % [part, g])
			check_eq(c.keys().any(func(op): return Setting.is_special(b, op)), g >= 3, "%s 등급 %d 특수 옵션" % [part, g])
			check(not Setting.option_chances(b, part, g, s, false).keys().any(func(op): return Setting.is_special(b, op)), "specials = false 인데 특수가 뜸")
	# 적재함 프로토 3장: 이동 속도·기름값·적재량·주택가·도시 운임·반송 택배 각 10 + 잡옵 8 × 5 + 잭팟 2 = 102
	check_near(Setting.option_chances(b, "cargo_box", 4, s)["jackpot"], 2.0 / 102.0, 1e-12, "잭팟 확률 2/102")
	check_near(Setting.option_chances(b, "cargo_box", 4, s)["speed"], 10.0 / 102.0, 1e-12, "이동 속도 10/102")


## 잡옵 한 줄 = 짝 옵션 같은 등급 값 × 1/4, 짝 합에 더하고 상한도 짝과 합쳐서
func test_junk_pair_total() -> void:
	var s := _game(10)
	var t := s.truck(0)
	_put(s, "cargo_box", 3, [_l("speed", 3), _l("junk_ride", 3), _l("junk_ride", 2)])
	check_near(Setting.total(b, t, "speed"), 0.13 + 0.13 * 0.25 + 0.08 * 0.25, 1e-12, "이동 속도 13% + 승차감 레이싱 3.25% + 스포츠 2%")
	check_near(Trip.speed(b, t), Trip.power(b, 10) * (1.0 + 0.13 + 0.0325 + 0.02), 1e-9, "속도에 들어감")
	_put(s, "cargo_box", 4, [_l("fuel_cut", 4), _l("junk_cupholder", 4), _l("junk_cupholder", 4)])
	check_near(Setting.total(b, t, "fuel_cut"), 0.45 * 1.5, 1e-12, "기름값 45% + 컵홀더 11.25% × 2 (상한 전)")
	check_eq(Trip.parcel_pay(b, s, 0), 2500 - roundi(2500 * 0.2 * (1.0 - b.fuel_cut_cap)) - 125, "짝과 합쳐서 상한 60%")
	for junk in ["junk_scent", "junk_radio", "junk_gloss"]:
		_put(s, "cargo_box", 4, [_l(junk, 4)])
		var pair := Setting.junk_pair(b, junk)
		check_near(Setting.total(b, t, pair), b.setting_options[pair]["values"][4] * 0.25, 1e-12, "%s → %s 1/4" % [junk, pair])


## 굴리기: 특수는 부품 등급 줄에서만, 한 결과에 1줄까지, 스포츠 이하에서는 없음. 확률 = 1 − (1 − q)(1 − 0.15q)², q = 2/102 (v11 C18 반송 택배 10이 더 들어감)
func test_special_rolls() -> void:
	var d := real_balance_dict()
	d["setting"]["up_chance"] = [0, 0, 0, 0]
	d["setting"]["ceiling"] = [1000000000, 1000000000, 1000000000, 1000000000]
	var b2: Balance = Balance.from_dict(d)
	var s := _game(20, 2)
	var rng := _rng(13)
	var with := 0
	var bad := 0
	var n := 20000
	for k in n:
		_put(s, "cargo_box", 4, [])
		Setting.try_roll(s, b2, 0, "cargo_box", rng)
		var lines: Array = s.truck(0).part("cargo_box")["pending"]["lines"]
		var sp := lines.filter(func(l): return Setting.is_special(b2, l["option"]))
		if sp.size() > 1 or sp.any(func(l): return l["grade"] != 4):
			bad += 1
		with += 1 if sp.size() == 1 else 0
		Setting.choose(s, 0, "cargo_box", false)
	check_eq(bad, 0, "특수 2줄·한 단계 아래 줄의 특수")
	var q := 2.0 / 102.0
	var want := 1.0 - (1.0 - q) * pow(1.0 - 0.15 * q, 2)
	check_near(with / float(n), want, 0.005, "프로토 결과에 특수 %.2f%% (식 %.2f%%)" % [with * 100.0 / n, want * 100.0])
	note("적재함 프로토 2만 번: 특수 줄이 뜬 결과 %.2f%% (식 %.2f%% = 평균 %.0f번에 한 번)" % [with * 100.0 / n, want * 100.0, 1.0 / want])
	var low := 0
	for k in 3000:
		_put(s, "cargo_box", 2, [])
		Setting.try_roll(s, b2, 0, "cargo_box", rng)
		low += s.truck(0).part("cargo_box")["pending"]["lines"].filter(func(l): return Setting.is_special(b2, l["option"])).size()
		Setting.choose(s, 0, "cargo_box", false)
	check_eq(low, 0, "스포츠에서 특수")


## 졸업 조합 (프로토만): 순서 speed3 → own3 → special_speed2 → build → junk3, perfect = 세 줄 다 프로토
func test_graduation() -> void:
	var cases := [
		[3, [_l("speed", 3), _l("speed", 3), _l("speed", 3)], "", false, "레이싱은 졸업 없음"],
		[4, [_l("speed", 4), _l("speed", 4), _l("speed", 4)], "speed3", true, "이동 속도 3줄 종결"],
		[4, [_l("speed", 4), _l("speed", 3), _l("speed", 3)], "speed3", false, "이동 속도 3줄"],
		[4, [_l("cargo", 4), _l("cargo", 3), _l("cargo", 4)], "own3", false, "적재량 3줄 (전용)"],
		[4, [_l("fuel_cut", 4), _l("fuel_cut", 4), _l("fuel_cut", 4)], "", true, "기름값 3줄 (공용) = 졸업 아님"],
		[4, [_l("jackpot", 4), _l("speed", 3), _l("speed", 3)], "special_speed2", false, "특수 + 이동 속도 2줄"],
		[4, [_l("overboost", 4), _l("full_boost", 4), _l("overboost", 3)], "build", false, "풀부스트 + 오버부스트 2줄"],
		[4, [_l("junk_ride", 4), _l("junk_ride", 3), _l("junk_ride", 3)], "junk3", false, "승차감 3줄 (장난)"],
		[4, [_l("speed", 4), _l("speed", 3), _l("junk_ride", 3)], "", false, "이동 속도 2줄은 흔해서 졸업 아님"],
		[4, ["speed", "speed", "speed"], "speed3", true, "옛 글자 줄 = 부품 등급"],
	]
	for c in cases:
		check_eq(Setting.graduation_of(b, c[0], c[1]), { "kind": c[2], "perfect": c[3] }, c[4])
	var s := _game(20)
	_put(s, "ecu", 4, cases[6][1])
	check_eq(Setting.graduation(b, s.truck(0), "ecu"), { "kind": "build", "perfect": false }, "graduation = 지금 줄")


## 고를 때 졸업이면 스티커 + 알림, 같은 부품·kind는 한 장 (반짝이로만 오름), 예전 것을 고르면 없음. try_roll이 pending에 판정을 붙임
func test_stickers_on_choose() -> void:
	var s := _game(20)
	var t := s.truck(0)
	var p := t.part("cargo_box")
	var set_pending := func(lines: Array):
		p["pending"] = { "grade": 4, "lines": lines, "graduation": Setting.graduation_of(b, 4, lines) }
	set_pending.call([_l("speed", 4), _l("speed", 3), _l("speed", 3)])
	Setting.choose(s, 0, "cargo_box", false)
	check_eq(t.stickers, [], "예전 것을 고르면 스티커 없음")
	s.take_events()
	set_pending.call([_l("speed", 4), _l("speed", 3), _l("speed", 3)])
	Setting.choose(s, 0, "cargo_box", true)
	check_eq(t.stickers, [{ "part": "cargo_box", "kind": "speed3", "perfect": false }], "새 것을 고르면 스티커")
	check_eq(s.take_events().filter(func(e): return e["type"] == "graduation"),
			[{ "type": "graduation", "truck": 0, "part": "cargo_box", "kind": "speed3", "perfect": false }], "졸업 알림")
	check(Setting.graduated(t, "cargo_box") and not Setting.graduated(t, "ecu"), "적재함만 외형 업그레이드")
	set_pending.call([_l("speed", 4), _l("speed", 4), _l("speed", 3)])
	Setting.choose(s, 0, "cargo_box", true)
	check_eq([t.stickers.size(), s.take_events().size()], [1, 0], "같은 kind 다시: 그대로, 알림 없음")
	set_pending.call([_l("speed", 4), _l("speed", 4), _l("speed", 4)])
	Setting.choose(s, 0, "cargo_box", true)
	check_eq(t.stickers, [{ "part": "cargo_box", "kind": "speed3", "perfect": true }], "종결 → 반짝이로 오름")
	check_eq(s.take_events().size(), 1, "반짝이 알림")
	set_pending.call([_l("fuel_cut", 4), _l("cargo", 3), _l("speed", 3)])
	Setting.choose(s, 0, "cargo_box", true)
	check_eq(t.stickers.size(), 1, "줄을 바꿔도 스티커는 남음")
	t.part("ecu")["pending"] = { "grade": 4, "lines": [_l("junk_radio", 4), _l("junk_radio", 3), _l("junk_radio", 3)],
			"graduation": Setting.graduation_of(b, 4, [_l("junk_radio", 4), _l("junk_radio", 3), _l("junk_radio", 3)]) }
	Setting.choose(s, 0, "ecu", true)
	check(t.stickers.has({ "part": "ecu", "kind": "junk3", "perfect": false }) and not Setting.graduated(t, "ecu"), "잡옵 3줄 = 장난 스티커, 외형은 아님")
	_put(s, "cargo_box", 0, [])
	Setting.try_roll(s, b, 0, "cargo_box", _rng(1))
	check_eq(t.part("cargo_box")["pending"]["graduation"], { "kind": "", "perfect": false }, "try_roll이 판정을 붙임")


## 새 옵션 효과: 팁 확률, 잭팟 (굴림·평균), 니트로 (오버부스트 바퀴), 풀부스트 (3배), 도시 운임은 3장 노선에서만
func test_effects() -> void:
	var s := _game(10, 1)
	var plain := _game(10, 1)
	_put(s, "side_step", 4, [_l("tip_chance", 4)])
	check_near(Trip.tip_chance(b, s, 0), Trip.tip_chance(b, plain, 0) + b.setting_options["tip_chance"]["values"][4], 1e-12, "팁 확률 + 줄 값")
	# 잭팟: 배송마다 확률 p로 단가 × 10. 시간당 = (1 − p) × 보통 + p × 10배 (보통·팁 둘 다)
	var j := _game(10, 1)
	_put(j, "cargo_box", 4, [_l("jackpot", 4)])
	var p: float = b.setting_options["jackpot"]["values"][4]
	check_near(Trip.hourly_income(b, j, 0) / Trip.hourly_income(b, plain, 0), 1.0 + 9.0 * p, 1e-3, "시간당 × (1 + 9p)")
	var rng := _rng(4)
	var hits := 0
	var all := 0
	var wrong := 0
	for k in 300:
		for e in Trip.advance(j, b, 0, 60.0, rng):
			if e["type"] != "parcel":
				continue
			all += 1
			if e.get("jackpot", false):
				hits += 1
				wrong += 0 if e["gross"] == Trip._pay(b, j, 0, b.jackpot_mult) else 1
	check_eq(wrong, 0, "잭팟 배송 = 단가 × 10")
	check_near(hits / float(all), p, 0.004, "잭팟 %.2f%% (%d / %d건, 표 %.1f%%)" % [hits * 100.0 / all, hits, all, p * 100.0])
	# 니트로: 오버부스트 걸린 바퀴의 배송만 × 2. 시간당 = 1 + 오버부스트 확률 (바퀴마다 건수가 같아서)
	var nb := _game(10, 1)
	_put(nb, "ecu", 4, [_l("overboost", 4)])
	var nn := _game(10, 1)
	_put(nn, "ecu", 4, [_l("overboost", 4)])
	_put(nn, "turbo", 4, [_l("nitro_fare", 4)])
	var ob: float = b.setting_options["overboost"]["values"][4]
	check_near(Trip.hourly_income(b, nn, 0) / Trip.hourly_income(b, nb, 0), 1.0 + ob * b.setting_options["nitro_fare"]["values"][4], 1e-3, "니트로 평균")
	set_boost(nn.truck(0), true)
	nn.truck(0).lap_cargo = 40
	var ev := Trip.advance(nn, b, 0, 60.0, rng).filter(func(e): return e["type"] == "parcel")   # v11 C46 싣기가 3배라 30초로는 배송 전
	check(ev.size() > 0 and ev.all(func(e): return e["gross"] == Trip._pay(b, nn, 0, 1.0 + b.setting_options["nitro_fare"]["values"][4])), "오버부스트 바퀴 배송 = × 2")
	# v11 C49 니트로는 걸린 구간에서 내린 배송만: 시골 3구간 [걸림, 안 걸림, 걸림], 60집 → 집 k 구간 = floor(3k ÷ 61)
	var nl := _game(10)
	_put(nl, "ecu", 4, [_l("overboost", 4)])
	_put(nl, "turbo", 4, [_l("nitro_fare", 4)])
	nl.truck(0).lap_cargo = 60
	nl.truck(0).boost_legs = PackedByteArray([1, 0, 1])
	var nit := Trip._pay(b, nl, 0, 1.0 + b.setting_options["nitro_fare"]["values"][4])
	var nor := Trip._pay(b, nl, 0, 1.0)
	var evl := Trip.advance(nl, b, 0, Trip.lap_seconds(b, nl, 0) - 0.01, rng).filter(func(e): return e["type"] == "parcel")
	check(evl.size() == 60 and evl.all(func(e): return e["gross"] == (nor if (e["house"] + 1) * 3 / 61 == 1 else nit)),
			"구간마다: 1~20번째·41~60번째 집만 니트로 (%d건 중 니트로 %d)" % [evl.size(), evl.filter(func(e): return e["gross"] == nit).size()])
	# 풀부스트: 오버부스트 바퀴 운전 속도 2 → 3배
	_put(nb, "ecu", 4, [_l("overboost", 4), _l("full_boost", 4)])
	check_near(Trip.boost_mult(b, nb.truck(0)), 3.0, 1e-12, "풀부스트 3배")
	check_near(Trip._drive_at(b, nb, 0, 10, true), Trip._drive_at(b, nb, 0, 10, false) / 3.0, 1e-9, "걸린 바퀴 달리는 초 ÷ 3")
	# 도시 운임: 3장(도시 노선)에서만
	var c2 := _game(10, 1)
	_put(c2, "cargo_box", 4, [_l("downtown_fare", 4)])
	check_eq(Trip.tip_pay(b, c2, 0), Trip.tip_pay(b, plain, 0), "주택가에서는 도시 운임 0")
	c2.company_stage = 2
	check_eq(Trip.tip_pay(b, c2, 0), roundi(2500 * b.routes["downtown"]["price_mult"] * (1.0 + b.setting_options["downtown_fare"]["values"][4])), "도시: 단가 × (1 + 도시 운임)")


## 연쇄 배송: 건너뛴 곳 다음 곳도 다시 판정 → 평균 서는 곳 = 1 + (m − 1)(1 − p) (a = 1). a = 0이면 예전 식. 굴린 평균과 같음
func test_chain_again() -> void:
	for p: float in [0.2, 0.44, 0.9]:
		check_near(Trip._places(40, 1.0, p, 1.0), 1.0 + 39.0 * (1.0 - p), 1e-9, "a = 1: 1 + 39(1 − %s)" % p)
		var e2 := 0.0
		var e1 := 0.0
		for k in 40:
			var e: float = 1.0 + p * e2 + (1.0 - p) * e1
			e2 = e1
			e1 = e
		check_near(Trip._places(40, 1.0, p), e1, 1e-9, "a = 0: 예전 식 (p %s)" % p)
	var s := _game(10, 1)
	_put(s, "side_step", 4, [_l("chain", 4), _l("chain", 4), _l("chain_again", 4)])
	var t := s.truck(0)
	var rng := _rng(17)
	var sum := 0.0
	var twice := 0
	var n := 20000
	for k in n:
		Trip._start_lap(s, b, 0, rng, [])
		sum += t.lap_cargo - t.lap_chain.count(1)
		for h in range(1, t.lap_chain.size()):
			if t.lap_chain[h] == 1 and t.lap_chain[h - 1] == 1:
				twice += 1
				break
	check(twice > 0, "건너뛴 곳이 이어짐 (한 번 서서 3건 이상)")
	check_near(sum / n / Trip._avg_stops(b, s, 0), 1.0, 0.005, "평균 서는 곳 %.3f vs 굴린 평균 %.3f" % [Trip._avg_stops(b, s, 0), sum / n])


## line_income: 그 줄이 있는 결과의 다른 줄은 두고 그 줄만 넣고 뺀 시간당 순수익 비율. 상태는 그대로
func test_line_income() -> void:
	var s := _game(0)
	var line := _l("fuel_cut", 3)
	_put(s, "cargo_box", 3, [line])
	var plain := _game(0)
	var want := Trip.hourly_net(b, s, 0) / Trip.hourly_net(b, plain, 0) - 1.0
	check_near(Setting.line_income(b, s, 0, "cargo_box", line), want, 1e-12, "기름값 절감 30% 한 줄")
	check_near(Setting.line_income(b, s, 0, "cargo_box", line), Setting.income_gain(s, b, 0, "cargo_box")["now"], 1e-12, "한 줄뿐이면 income_gain과 같음")
	note("+0 동네 기름값 절감 30%% → 수익 %+.1f%%" % (want * 100.0))
	# 고르는 중인 새 결과 안의 풀부스트: 같은 결과의 오버부스트 줄과 함께 잼
	var e := _game(10)
	var fb := _l("full_boost", 4)
	var pend := [_l("overboost", 4), fb, _l("overboost", 3)]
	_put(e, "ecu", 4, [_l("speed", 4)])
	e.truck(0).part("ecu")["pending"] = { "grade": 4, "lines": pend, "graduation": Setting.graduation_of(b, 4, pend) }
	var g := Setting.line_income(b, e, 0, "ecu", fb)
	var a := _game(10)
	_put(a, "ecu", 4, [_l("overboost", 4), _l("overboost", 3)])
	var c := _game(10)
	_put(c, "ecu", 4, pend)
	check_near(g, Trip.hourly_net(b, c, 0) / Trip.hourly_net(b, a, 0) - 1.0, 1e-12, "풀부스트 = 같은 결과의 오버부스트 2줄 위에서")
	check(g > 0.0, "풀부스트 + 오버부스트 → 0보다 큼")
	check_eq(e.truck(0).part("ecu")["lines"], [_l("speed", 4)], "지금 줄 그대로")
	check_near(Setting.line_income(b, e, 0, "ecu", _l("engine_guard", 4)), 0.0, 1e-12, "돈에 안 닿는 줄 0 (어느 결과에도 없으면 그 줄 하나만)")


## 저장 형식 21: 지운 옵션 줄 → 그 부품 첫 잡옵 (같은 줄 등급), 스티커 왕복·걸러내기, 형식 20은 스티커 없음
func test_save21() -> void:
	var s := _game(20)
	s.truck(0).stickers = [{ "part": "cargo_box", "kind": "speed3", "perfect": true }, { "part": "ecu", "kind": "junk3", "perfect": false }]
	var d: Dictionary = JSON.parse_string(JSON.stringify(Save.to_dict(s, 1794000000)))
	check_eq(d["version"], float(Save.FORMAT_VERSION), "지금 저장 형식")
	check(Save.FORMAT_VERSION >= 21, "형식 21 이상 (v11 C15 = 22)")
	var got: GameState = Save.from_dict(d, b)["state"]
	check_eq(got.truck(0).stickers, s.truck(0).stickers, "스티커 왕복")
	var old := d.duplicate(true)
	old["version"] = 20
	old["trucks"][0].erase("stickers")
	old["trucks"][0]["settings"] = {
		"turbo": { "grade": 4, "lines": [{ "option": "long_speed", "grade": 4 }, { "option": "long_fare", "grade": 3 }, { "option": "speed", "grade": 3 }],
				"counters": [0, 0, 0, 0, 0], "pending": { "grade": 4, "lines": ["long_speed", "long_speed", "long_speed"] } },
		"tire": { "grade": 2, "lines": ["rest_pass", "maint_cut"], "counters": [0, 0, 0, 0, 0], "pending": null },
	}
	var r := Save.from_dict(old, b)
	check_eq(r["status"], Save.Status.OK, "형식 20 읽힘 (%s)" % r["error"])
	var t: TruckState = r["state"].truck(0)
	check_eq(t.stickers, [], "형식 20: 스티커 없음")
	check_eq(t.part("turbo")["lines"], [_l("junk_ride", 4), _l("junk_ride", 3), _l("speed", 3)], "장거리 속도·장거리 운임 → 승차감 (같은 줄 등급)")
	check_eq(t.part("turbo")["pending"]["lines"], [_l("junk_ride", 4), _l("junk_ride", 4), _l("junk_ride", 4)], "pending도")
	check_eq(t.part("turbo")["pending"]["graduation"], { "kind": "junk3", "perfect": true }, "불러온 pending도 졸업 판정")
	check_eq(t.part("tire")["lines"], [_l("junk_ride", 2), _l("maint_cut", 2)], "휴게소 패스 → 승차감")
	var odd := d.duplicate(true)
	odd["trucks"][0]["stickers"] = [{ "part": "wing", "kind": "speed3", "perfect": true }, { "part": "ecu", "kind": "moon", "perfect": true },
			{ "part": "ecu", "kind": "own3", "perfect": "yes" }, 5, { "part": "ecu", "kind": "own3", "perfect": false },
			{ "part": "ecu", "kind": "own3", "perfect": true }]
	check_eq(Save.from_dict(odd, b)["state"].truck(0).stickers, [{ "part": "ecu", "kind": "own3", "perfect": true }],
			"모르는 부품·kind·모양은 버리고 같은 것은 하나로 (반짝이 하나라도 있으면)")
	odd["trucks"][0]["stickers"] = "많음"
	check_eq(Save.from_dict(odd, b)["status"], Save.Status.BROKEN, "stickers 가 목록이 아니면 깨진 저장")
