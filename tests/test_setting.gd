## setting.gd: 세팅 돌리기 (등급업·천장·옵션 뽑기·고르기·잠금) + balance.json setting 묶음
extends "res://tests/test_base.gd"

const Balance = preload("res://scripts/core/balance.gd")
const GameState = preload("res://scripts/core/game_state.gd")
const Setting = preload("res://scripts/core/setting.gd")
const TruckState = preload("res://scripts/core/truck_state.gd")

const JUNK := ["junk_ride", "junk_scent", "junk_cupholder", "junk_radio", "junk_gloss"]
const ROLLS := 100000

var b: Balance = Balance.load_file()


func _rng(seed_value: int) -> RandomNumberGenerator:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	return rng


## 돈 많은 트럭 1대. star = 강화 단계
func _game(star: int = 10) -> GameState:
	var s := GameState.new_game()
	s.truck(0).star = star
	s.money = 10 ** 15
	return s


## setting 묶음 일부를 바꾼 balance
func _balance_with(changes: Dictionary) -> Balance:
	var d := real_balance_dict()
	for k in changes:
		d["setting"][k] = changes[k]
	var b2: Balance = Balance.from_dict(d)
	check(b2.is_ok(), "바꾼 balance가 막힘: %s" % ", ".join(b2.errors))
	return b2


## 천장 없이 (아주 큰 천장)
func _no_ceiling() -> Balance:
	return _balance_with({ "ceiling": [1000000000, 1000000000, 1000000000, 1000000000] })


## v4 C1 ①: json 값이 지시서 "옮길 숫자" 표와 같음
func test_json_matches_spec() -> void:
	check(b.is_ok(), "진짜 balance.json에 문제가 있음: %s" % ", ".join(b.errors))
	check_eq(b.lines_by_grade, PackedInt64Array([1, 2, 3, 3, 3]), "lines_by_grade")
	check_eq([b.fuel_cut_cap, b.maint_cut_cap, b.engine_guard_cap], [0.6, 0.6, 0.3], "fuel_cut_cap·maint_cut_cap (v7-bal: 각자 60%), engine_guard_cap")
	check_eq(b.up_chance, PackedFloat64Array([0.3, 0.08, 0.02, 0.008]), "up_chance (v11 C47 레이싱 → 프로토타입 0.3% → 0.8%)")
	check_eq(b.ceiling, PackedInt64Array([0, 50, 80, 500]), "ceiling (사용자 2026-11-23: 순정 천장 없음, 스트리트 50)")
	check_eq(b.roll_cost, PackedInt64Array([20000, 80000, 1600000, 6000000, 10000000]), "roll_cost (v6-bal Q7-1)")
	check_eq(b.overboost_mult, 2.0, "오버부스트 걸린 바퀴 2배 (v6-bal: 초 제한 없음)")
	var want := {
		"speed": ["common", 10.0, [0.03, 0.05, 0.08, 0.13, 0.20]],
		"fuel_cut": ["common", 10.0, [0.07, 0.12, 0.20, 0.30, 0.45]],   # v7-bal Q17-3
		"cargo": ["own", 10.0, [0.035, 0.055, 0.085, 0.14, 0.21]],   # v7-bal 시작값 (시뮬로 다시)
		"engine_guard": ["own", 10.0, [0.0, 0.0, 0.04, 0.06, 0.10]],
		"overboost": ["own", 10.0, [0.03, 0.06, 0.09, 0.15, 0.24]],
		"maint_cut": ["own", 10.0, [0.18, 0.30, 0.45, 0.55, 0.60]],   # v7-bal C4 시뮬 (순정 15 → 18%)
		"unload_speed": ["own", 10.0, [0.05, 0.08, 0.12, 0.20, 0.30]],   # v9 사이드 스텝 (스냅샷 5번)
		"city_fare": ["common", b.setting_options["city_fare"]["weight"], b.setting_options["city_fare"]["values"]],
		"chain": ["own", b.setting_options["chain"]["weight"], b.setting_options["chain"]["values"]],
	}
	# v11 C13 새 옵션 (값은 [초안] → 시뮬로 맞춤: 종류만 지시서대로)
	var kinds := { "fare_all": "own", "downtown_fare": "common", "return_box": "own", "lost_find": "own", "tip_chance": "own",
			"jackpot": "special", "full_boost": "special", "treasure": "special", "nitro_fare": "special", "chain_again": "special" }
	for id in kinds:
		want[id] = [kinds[id], b.setting_options[id]["weight"], b.setting_options[id]["values"]]
	# v11 C13 잡옵: 가중치 8, 값 = 짝 옵션 같은 등급 값 × junk_share 0.25
	var pairs := { "junk_ride": "speed", "junk_scent": "unload_speed", "junk_cupholder": "fuel_cut", "junk_radio": "overboost", "junk_gloss": "maint_cut" }
	check_eq(b.junk_share, 0.25, "junk_share")
	for j in JUNK:
		var v := PackedFloat64Array()
		for x in b.setting_options[pairs[j]]["values"]:
			v.append(x * 0.25)
		want[j] = ["junk", 8.0, v]
		check_eq(Setting.junk_pair(b, j), pairs[j], "%s 짝" % j)
	check_eq(b.setting_options.keys(), want.keys(), "옵션 id")
	for id in want:
		var o: Dictionary = b.setting_options[id]
		check_eq([o["kind"], o["weight"], o["values"]], [want[id][0], want[id][1], PackedFloat64Array(want[id][2])], "옵션 %s" % id)
		check_eq(Setting.option_kind(b, id), want[id][0], "option_kind %s" % id)
		note("%s: %s, 가중치 %s, 수치 %s" % [id, o["kind"], o["weight"], o["values"]])
	check_eq(Setting.part_ids(b), ["cargo_box", "ecu", "tire", "turbo", "side_step"], "부품 (json 순서)")
	check_eq([Setting.unlock_star(b, "cargo_box"), Setting.unlock_star(b, "ecu")], [0, 5], "열리는 단계")
	check_eq(b.setting_parts["cargo_box"]["options"], PackedStringArray(["speed", "fuel_cut", "cargo", "city_fare", "downtown_fare", "return_box"] + JUNK + ["jackpot"]),
			"적재함 옵션 (v11 C13)")
	check_eq(b.setting_parts["ecu"]["options"], PackedStringArray(["speed", "fuel_cut", "engine_guard", "overboost", "city_fare", "downtown_fare"] + JUNK + ["full_boost"]),
			"ECU 옵션 (v11 C13)")
	note("줄 수 %s / 등급업 %s / 천장 %s / 돌리기 비용 %s" % [b.lines_by_grade, b.up_chance, b.ceiling, b.roll_cost])


## 작은 함수들: 최고 등급, 최고 등급에서 등급업 0·천장 0, 잡옵 수치 0
func test_small_functions() -> void:
	check_eq(Setting.max_grade(b), 4, "최고 등급")
	check_eq(Setting.up_chance(b, 4, GameState.new()), 0.0, "프로토타입 등급업 확률")
	check_eq(Setting.ceiling(b, 4), 0, "프로토타입 천장")
	check_eq(Setting.up_chance(b, 3, GameState.new()), 0.008, "레이싱 등급업 확률 (v11 C47)")
	check_eq(Setting.ceiling(b, 0), 0, "순정 천장 없음 (0)")
	check_eq(Setting.roll_cost(b, 4, GameState.new()), 10000000, "프로토타입 돌리기 비용")
	check_eq(Setting.option_value(b, "speed", 4), 0.2, "프로토타입 이동 속도")
	check_eq(Setting.option_value(b, "junk_cupholder", 3), 0.3 * 0.25, "잡옵 수치 = 짝(기름값 절감 레이싱 30%) × 1/4 (v11 C13)")
	var t := TruckState.new()
	var p := t.part("cargo_box")
	check_eq([p["grade"], p["lines"], p["counters"], p["pending"]], [0, [], [0, 0, 0, 0, 0], null], "처음 상태")
	check(t.part("cargo_box") == p, "part()가 같은 묶음을 안 돌려줌")


## v4 C1 ②: 등급별 등급업 비율 (천장 없이 10만 번)이 up_chance와 1%p 안쪽 (레이싱→프로토타입 0.3%는 0.1%p)
func test_up_rates() -> void:
	var b2 := _no_ceiling()
	var rng := _rng(2024)
	for grade in 4:
		var s := _game(10)
		var p := s.truck(0).part("ecu")
		var ups := 0
		for k in ROLLS:
			p["grade"] = grade
			var r := Setting.try_roll(s, b2, 0, "ecu", rng)
			if r["grade_up"]:
				ups += 1
				check(not r["pity"], "천장 없이 pity")
			Setting.choose(s, 0, "ecu", false)
		var rate := ups / float(ROLLS)
		var tol := 0.001 if grade == 3 else 0.01
		check_near(rate, b.up_chance[grade], tol, "등급 %d 등급업 비율" % grade)
		note("등급 %d → %d: 10만 번 중 %d번 = %.3f%% (표 %.1f%%, 허용 %.1f%%p)" % [grade, grade + 1, ups, rate * 100.0, b.up_chance[grade] * 100.0, tol * 100.0])


## v4 C1 ③: 천장 — 확률 0인 balance에서 정확히 ceiling번째에 등급업 + pity, 카운터 0
func test_ceiling() -> void:
	var b0 := _balance_with({ "up_chance": [0, 0, 0, 0], "ceiling": [5, 50, 80, 500] })   # 확률 0이라 천장 없는 등급은 시험 숫자에서 5로
	var rng := _rng(1)
	for grade in 4:
		var need := Setting.ceiling(b0, grade)
		if need == 0:
			continue   # 천장 없는 등급은 아래 따로
		var s := _game(10)
		var p := s.truck(0).part("cargo_box")
		p["grade"] = grade
		for k in range(1, need):
			var r := Setting.try_roll(s, b0, 0, "cargo_box", rng)
			check(r["ok"] and not r["grade_up"], "등급 %d: %d번째에 등급업" % [grade, k])
			check_eq(p["counters"][grade], k, "등급 %d: %d번째 뒤 카운터" % [grade, k])
			Setting.choose(s, 0, "cargo_box", true)
		var last := Setting.try_roll(s, b0, 0, "cargo_box", rng)
		check(last["grade_up"] and last["pity"], "등급 %d: %d번째(천장)에 등급업 + pity가 아님: %s" % [grade, need, last])
		check_eq(p["counters"][grade], 0, "등급 %d: 천장 뒤 카운터" % grade)
		check_eq(p["pending"]["grade"], grade + 1, "등급 %d: 새 상태 등급" % grade)
		check_eq(p["grade"], grade, "등급 %d: 고르기 전에는 등급 그대로" % grade)
	# 천장 없음(0, 순정): 확률 0이면 몇 번을 돌려도 안 오르고 카운터도 안 셈. 확률 1이면 바로
	var d00 := real_balance_dict()   # 일부러 틀린 숫자 (_balance_with는 막히면 실패로 셈)
	d00["setting"]["up_chance"] = [0, 0.1, 0.1, 0.1]
	var b00: Balance = Balance.from_dict(d00)
	check(not b00.is_ok() and _has_error(b00, "setting.ceiling[0] = 0 (천장 없음)인데 up_chance[0]도 0"), "천장 없음 + 확률 0을 못 막음")
	var bnc := _balance_with({ "up_chance": [0.000001, 0, 0, 0], "ceiling": [0, 50, 80, 500] })
	var sn := _game(10)
	var pn := sn.truck(0).part("cargo_box")
	var ups := 0
	for k in 300:
		ups += 1 if Setting.try_roll(sn, bnc, 0, "cargo_box", rng)["grade_up"] else 0
		Setting.choose(sn, 0, "cargo_box", false)
	check_eq([ups, pn["counters"][0], Setting.ceiling(bnc, 0)], [0, 0, 0], "천장 없음: 300번 돌려도 천장으로 안 오름, 카운터 0, ceiling 0")
	# 최고 등급은 카운터를 안 셈
	var s4 := _game(10)
	var p4 := s4.truck(0).part("cargo_box")
	p4["grade"] = 4
	var r4 := Setting.try_roll(s4, b0, 0, "cargo_box", rng)
	check(r4["ok"] and not r4["grade_up"], "프로토타입에서 등급업")
	check_eq(p4["counters"], [0, 0, 0, 0, 0], "프로토타입에서 카운터를 셈")
	check_eq(p4["pending"]["lines"].size(), 3, "프로토타입 다시 돌리기 3줄")


## v4 C1 ④: 순정→스트리트 평균 횟수 10만 번 = 2.77 ± 0.05 (30%, 천장 5: 1 + 0.7 + 0.49 + 0.343 + 0.2401)
func test_average_rolls_to_street() -> void:
	var rng := _rng(77)
	var total := 0
	var s := _game(10)
	for k in ROLLS:
		s.truck(0).settings.erase("cargo_box")   # 처음 상태 (카운터 0)
		var n := 0
		while true:
			n += 1
			var r := Setting.try_roll(s, b, 0, "cargo_box", rng)
			Setting.choose(s, 0, "cargo_box", true)
			if r["grade_up"]:
				break
		total += n
	var avg := total / float(ROLLS)
	var p0: float = b.up_chance[0]
	var want := 1.0 / p0 if b.ceiling[0] == 0 else (1.0 - pow(1.0 - p0, b.ceiling[0])) / p0   # 천장 없음 = 1/p, 천장 C = Σ(1−p)^k (k<C)
	check_near(avg, want, 0.05, "순정→스트리트 평균 횟수")
	note("순정→스트리트: 10만 번 평균 %.4f번 (식 %.4f, 천장 %d)" % [avg, want, b.ceiling[0]])


## v4 C1 ⑤: 옵션 뽑기 10만 줄이 option_chances와 1%p 안쪽, 순정·스트리트 ECU에서 engine_guard 0번
func test_option_draws() -> void:
	var b2 := _balance_with({ "up_chance": [0, 0, 0, 0], "ceiling": [1000000000, 1000000000, 1000000000, 1000000000], "line_keep_chance": 1.0 })   # 줄 등급은 test_line_grades
	var rng := _rng(99)
	for part in ["cargo_box", "ecu"]:
		var chances := Setting.option_chances(b2, part, 2, _game(10))   # 개인 기사: 운임 두 개(v9c 대리점부터) 빠짐
		var sum := 0.0
		for op in chances:
			sum += chances[op]
		check_near(sum, 1.0, 1e-12, "%s 확률 합" % part)
		var counts := {}
		var lines := 0
		var s := _game(10)
		s.truck(0).part(part)["grade"] = 2
		while lines < ROLLS:
			Setting.try_roll(s, b2, 0, part, rng)
			for line in s.truck(0).part(part)["pending"]["lines"]:
				var op := Setting.line_option(line)
				counts[op] = counts.get(op, 0) + 1
				lines += 1
			Setting.choose(s, 0, part, false)
		var worst := 0.0
		for op in chances:
			var rate: float = counts.get(op, 0) / float(lines)
			check_near(rate, chances[op], 0.01, "%s 스포츠 %s" % [part, op])
			worst = maxf(worst, absf(rate - chances[op]))
		for op in counts:
			check(chances.has(op), "%s: 뽑히면 안 되는 옵션 %s" % [part, op])
		note("%s 스포츠 %d줄: 표와 가장 큰 차이 %.3f%%p, 확률 %s" % [part, lines, worst * 100.0, chances])
	# 순정·스트리트 ECU: 엔진 보호 수치 0 → 안 뽑힘
	for grade in [0, 1]:
		var chances := Setting.option_chances(b2, "ecu", grade)
		check(not chances.has("engine_guard"), "ECU 등급 %d 확률표에 엔진 보호가 있음" % grade)
		var s := _game(10)
		var guard := 0
		for k in 20000:
			s.truck(0).part("ecu")["grade"] = grade
			Setting.try_roll(s, b2, 0, "ecu", rng)
			guard += s.truck(0).part("ecu")["pending"]["lines"].count("engine_guard")
			Setting.choose(s, 0, "ecu", false)
		check_eq(guard, 0, "ECU 등급 %d에서 엔진 보호가 뽑힘" % grade)
	check(Setting.option_chances(b2, "ecu", 2).has("engine_guard"), "ECU 스포츠부터는 엔진 보호가 뽑혀야 함")
	# 가중치 비율 (개인 기사: 주택가 운임은 대리점부터, 반송 택배는 v11 C18부터 들어감): 적재함 순정 = 이동 속도·기름값·적재량·반송 택배 10, 잡옵 8 × 5 → 합 80
	check_near(Setting.option_chances(b, "cargo_box", 0, _game(10))["speed"], 10.0 / 80.0, 1e-12, "적재함 이동 속도 확률")
	check_near(Setting.option_chances(b, "cargo_box", 0, _game(10))["junk_gloss"], 8.0 / 80.0, 1e-12, "적재함 잡옵 하나 확률")


## v4 C1 ⑥: 줄 수 1/2/3/3/3 (새 상태 줄 수도)
func test_line_counts() -> void:
	var b0 := _balance_with({ "up_chance": [0, 0, 0, 0], "ceiling": [1000000000, 1000000000, 1000000000, 1000000000] })
	var want := [1, 2, 3, 3, 3]
	var rng := _rng(3)
	for grade in 5:
		check_eq(Setting.line_count(b, grade), want[grade], "등급 %d 줄 수" % grade)
		var s := _game(10)
		s.truck(0).part("cargo_box")["grade"] = grade
		Setting.try_roll(s, b0, 0, "cargo_box", rng)
		check_eq(s.truck(0).part("cargo_box")["pending"]["lines"].size(), want[grade], "등급 %d 새 상태 줄 수" % grade)


## v4 C1 ⑦: 고르기 — 등급업 뒤 예전 것: 등급·줄 그대로, 카운터 0 / 새 것: 바뀜 / 고르기 전: PENDING
func test_choose() -> void:
	var b1 := _balance_with({ "up_chance": [1, 1, 1, 1] })   # 늘 등급업
	var rng := _rng(8)
	var s := _game(10)
	var p := s.truck(0).part("cargo_box")
	p["grade"] = 1
	p["lines"] = ["speed", "junk_radio"]
	p["counters"][1] = 7
	var money0 := s.money
	var r := Setting.try_roll(s, b1, 0, "cargo_box", rng)
	check(r["ok"] and r["grade_up"] and not r["pity"], "확률 100%%인데 등급업이 아님: %s" % r)
	check_eq(s.money, money0 - 80000, "스트리트 돌리기 비용 8만")
	check_eq(p["counters"][1], 0, "등급업 뒤 카운터 0")
	check_eq(p["pending"]["grade"], 2, "새 상태 등급")
	check_eq(Setting.block_reason(s, b1, 0, "cargo_box"), Setting.Block.PENDING, "고르기 전 막힌 이유")
	check_eq(Setting.try_roll(s, b1, 0, "cargo_box", rng), { "ok": false }, "고르기 전에 또 돌려짐")
	check_eq(s.money, money0 - 80000, "막혔는데 돈이 빠짐")
	Setting.choose(s, 0, "cargo_box", false)
	check_eq([p["grade"], p["lines"], p["pending"]], [1, ["speed", "junk_radio"], null], "예전 것 고름: 그대로")
	check_eq(p["counters"][1], 0, "예전 것 골라도 카운터 0")
	check_eq(Setting.block_reason(s, b1, 0, "cargo_box"), Setting.Block.NONE, "고른 뒤 다시 돌릴 수 있음")
	Setting.try_roll(s, b1, 0, "cargo_box", rng)
	var new_lines: Array = p["pending"]["lines"].duplicate()
	Setting.choose(s, 0, "cargo_box", true)
	check_eq([p["grade"], p["lines"], p["pending"]], [2, new_lines, null], "새 것 고름: 바뀜")
	Setting.choose(s, 0, "cargo_box", true)   # pending 없음 → 아무 일 없음
	check_eq([p["grade"], p["lines"]], [2, new_lines], "pending 없이 choose")
	# 고른 줄이 효과에 들어감 (스포츠 수치로)
	var want := 0.0   # v11 C11: 줄마다 그 줄 등급 값
	for line in new_lines:
		if Setting.line_option(line) == "speed":
			want += Setting.option_value(b, "speed", Setting.line_grade(line, 2))
	check_near(Setting.total(b, s.truck(0), "speed"), want, 1e-12, "고른 줄의 이동 속도 합 (줄 등급 값)")


## v10c C2: 고르지 않고 10번 다시 돌리기 = 예전 것 고르고 돌리기 10번 (같은 씨앗: 돈·천장 카운터·결과·반환값)
func test_reroll_same_as_choose_old() -> void:
	var a := _game(10)
	var c := _game(10)
	var rng_a := _rng(4242)
	var rng_c := _rng(4242)
	var pa := a.truck(0).part("cargo_box")
	var pc := c.truck(0).part("cargo_box")
	Setting.try_roll(a, b, 0, "cargo_box", rng_a)
	Setting.try_roll(c, b, 0, "cargo_box", rng_c)
	var ups := 0
	for n in 10:
		check_eq(Setting.reroll_block(a, b, 0, "cargo_box"), Setting.Block.NONE, "%d번째: 고르는 중인데 다시 못 돌림" % (n + 1))
		var ra := Setting.try_reroll(a, b, 0, "cargo_box", rng_a)
		Setting.choose(c, 0, "cargo_box", false)
		var rc := Setting.try_roll(c, b, 0, "cargo_box", rng_c)
		check(ra["ok"], "%d번째 try_reroll이 실패" % (n + 1))
		check_eq(ra, rc, "%d번째 반환값" % (n + 1))
		check_eq([pa["grade"], pa["lines"]], [0, []], "%d번째: 예전 것(왼쪽)이 바뀜" % (n + 1))
		check_eq(pa["pending"], pc["pending"], "%d번째 새 결과" % (n + 1))
		ups += int(ra["grade_up"])
	check_eq([a.money, pa["counters"]], [c.money, pc["counters"]], "돈·천장 카운터")
	check_eq(a.setting_rolls, 11, "돌린 횟수")
	check(ups > 0, "11번에 등급업이 한 번도 없음 (천장 5라 카운터 초기화까지 못 봄)")


## v10c C2: 고르는 중에 못 돌리면 (돈 모자람·잠김) 새 결과를 안 버리고 실패, 돈·카운터 그대로
func test_reroll_blocked_keeps_pending() -> void:
	var rng := _rng(7)
	var s := _game(10)
	var p := s.truck(0).part("cargo_box")
	Setting.try_roll(s, b, 0, "cargo_box", rng)
	var pending: Dictionary = p["pending"].duplicate(true)
	var counters: Array = p["counters"].duplicate()
	s.money = Setting.roll_cost(b, p["grade"], s) - 1
	check_eq(Setting.reroll_block(s, b, 0, "cargo_box"), Setting.Block.NO_MONEY, "1원 모자람")
	check_eq(Setting.try_reroll(s, b, 0, "cargo_box", rng), { "ok": false }, "돈이 모자란데 돌려짐")
	check_eq([p["pending"], p["counters"], s.money], [pending, counters, Setting.roll_cost(b, p["grade"], s) - 1], "새 결과·카운터·돈 그대로")
	s.money += 1
	check_eq(Setting.reroll_block(s, b, 0, "cargo_box"), Setting.Block.NONE, "딱 맞는 돈")
	check_eq(p["pending"], pending, "reroll_block이 새 결과를 건드림")
	# 잠김: ECU를 +5에서 돌려 놓고 +4로 내리면 잠김이 먼저
	s.money = 10 ** 15
	s.truck(0).star = 5
	var e := s.truck(0).part("ecu")
	Setting.try_roll(s, b, 0, "ecu", rng)
	var e_pending: Dictionary = e["pending"].duplicate(true)
	s.truck(0).star = 4
	check_eq(Setting.reroll_block(s, b, 0, "ecu"), Setting.Block.LOCKED, "+4로 내린 ECU")
	check_eq(Setting.try_reroll(s, b, 0, "ecu", rng), { "ok": false }, "잠긴 ECU가 돌려짐")
	check_eq(e["pending"], e_pending, "잠겼는데 새 결과가 없어짐")


## v10c C2: 고르는 중이 아니면 reroll_block = block_reason, try_reroll = try_roll (같은 씨앗)
func test_reroll_not_pending_same_as_roll() -> void:
	var s := _game(4)
	s.money = 19999
	for part: String in ["cargo_box", "ecu"]:   # NO_MONEY, LOCKED
		check_eq(Setting.reroll_block(s, b, 0, part), Setting.block_reason(s, b, 0, part), "%s 막힌 이유" % part)
		check_eq(Setting.try_reroll(s, b, 0, part, _rng(1)), { "ok": false }, "%s 막혔는데 돌려짐" % part)
	check_eq(s.money, 19999, "막혔는데 돈이 빠짐")
	var a := _game(10)
	var c := _game(10)
	var rng_a := _rng(99)
	var rng_c := _rng(99)
	check_eq(Setting.reroll_block(a, b, 0, "cargo_box"), Setting.Block.NONE, "열린 부품")
	check_eq(Setting.try_reroll(a, b, 0, "cargo_box", rng_a), Setting.try_roll(c, b, 0, "cargo_box", rng_c), "반환값")
	check_eq([a.money, a.truck(0).part("cargo_box")], [c.money, c.truck(0).part("cargo_box")], "돈·부품 상태")


## v4 C1 ⑧: ECU는 +4에서 LOCKED, +5에서 열림. 돈 모자라면 NO_MONEY
func test_lock_and_money() -> void:
	var rng := _rng(4)
	var s := _game(4)
	check(not Setting.unlocked(b, s, 0, "ecu"), "+4에서 ECU가 열림")
	check_eq(Setting.block_reason(s, b, 0, "ecu"), Setting.Block.LOCKED, "+4 ECU")
	check_eq(Setting.try_roll(s, b, 0, "ecu", rng), { "ok": false }, "+4에서 ECU가 돌려짐")
	check_eq(Setting.block_reason(s, b, 0, "cargo_box"), Setting.Block.NONE, "+4 적재함은 열림")
	s.truck(0).star = 5
	check(Setting.unlocked(b, s, 0, "ecu"), "+5에서 ECU가 안 열림")
	check_eq(Setting.block_reason(s, b, 0, "ecu"), Setting.Block.NONE, "+5 ECU")
	var s0 := _game(0)
	s0.money = 19999
	check_eq(Setting.block_reason(s0, b, 0, "cargo_box"), Setting.Block.NO_MONEY, "19999원으로 순정 돌리기")
	check_eq(Setting.try_roll(s0, b, 0, "cargo_box", rng), { "ok": false }, "돈이 모자란데 돌려짐")
	check_eq(s0.money, 19999, "막혔는데 돈이 빠짐")
	s0.money = 20000
	check(Setting.try_roll(s0, b, 0, "cargo_box", rng)["ok"], "2만 원 딱 맞는데 못 돌림")
	check_eq(s0.money, 0, "돌린 뒤 돈")


## total: 그 트럭의 모든 부품, 지금 쓰는 줄만 (pending 줄은 안 셈)
func test_total() -> void:
	var s := _game(10)
	var t := s.truck(0)
	t.part("cargo_box")["grade"] = 2
	t.part("cargo_box")["lines"] = ["speed", "speed", "junk_ride"]
	t.part("ecu")["grade"] = 0
	t.part("ecu")["lines"] = ["speed"]
	t.part("ecu")["pending"] = { "grade": 1, "lines": ["speed", "speed"] }
	check_near(Setting.total(b, t, "speed"), 0.08 + 0.08 + 0.03 + 0.08 * 0.25, 1e-12, "이동 속도 합 (pending 빼고, 승차감 = 짝 이동 속도 스포츠 8% × 1/4)")
	check_eq(Setting.total(b, t, "cargo"), 0.0, "없는 옵션 0")
	check_near(Setting.total(b, t, "junk_ride"), 0.02, 1e-12, "잡옵 자기 이름 합 = 그 잡옵 값 (짝 합에도 들어감)")


## balance setting 검사: 길이, 범위, 등급이 오를수록 줄지 않음, 모르는 옵션, 뽑을 옵션 없음
func test_setting_validation() -> void:
	var d := real_balance_dict()
	var st: Dictionary = d["setting"]
	st["lines_by_grade"] = [1, 2, 3, 3]
	st["up_chance"][1] = 1.5
	st["ceiling"][0] = -1
	st["roll_cost"] = [20000, 10000, 400000, 2000000, 10000000]
	st["fuel_cut_cap"] = 1.2
	st.erase("maint_cut_cap")
	st["overboost_mult"] = 0.5
	st["options"]["speed"]["values"] = [0.03, 0.02, 0.08, 0.13, 0.2]
	st["options"]["cargo"]["kind"] = "legend"
	st["parts"]["ecu"]["options"].append("wing")
	var b2: Balance = Balance.from_dict(d)
	for part in ["setting.lines_by_grade 길이가 4개", "setting.up_chance[1] = 1.5", "setting.ceiling[0] = -1",
			"setting.roll_cost[1] = 10000 (앞 등급", "setting.fuel_cut_cap = 1.2", "setting.maint_cut_cap 이 없음", "setting.overboost_mult = 0.5",
			"setting.options.speed.values[1] = 0.02 (앞 등급", "setting.options.cargo.kind = legend",
			"setting.parts.ecu.options 에 모르는 옵션: wing"]:
		check(_has_error(b2, part), "못 찾음: %s" % part)
	note("찾은 문제: " + " / ".join(b2.errors))
	# 등급 수치가 전부 0이고 잡옵도 없는 부품 → 뽑을 옵션 없음
	var d2 := real_balance_dict()
	d2["setting"]["parts"]["ecu"]["options"] = ["engine_guard"]
	var b3: Balance = Balance.from_dict(d2)
	check(_has_error(b3, "setting.parts.ecu: 등급 0에서 뽑을 수 있는 옵션이 없음"), "뽑을 옵션 없는 등급을 못 찾음: %s" % ", ".join(b3.errors))
	var d3 := real_balance_dict()
	d3["setting"].erase("options")
	check(_has_error(Balance.from_dict(d3), "setting.options 가 없거나"), "옵션 묶음 없음을 못 찾음")


func _has_error(bb: Balance, part: String) -> bool:
	for e in bb.errors:
		if e.contains(part):
			return true
	return false


## v11 C3 ①: 옵션 없음 = 0, 고르는 중이 아니면 "new" 없음 / 효과 없는 줄(엔진 보호)만 = 0 / v11 C13 잡옵은 짝 효과만큼 (0보다 큼)
func test_income_gain_none_and_junk() -> void:
	var s := _game(0)
	check_eq(Setting.income_gain(s, b, 0, "cargo_box"), { "now": 0.0 }, "옵션 없음 → now 0, new 없음")
	s.truck(0).part("cargo_box")["lines"] = ["engine_guard", "engine_guard"]
	check_eq(Setting.income_gain(s, b, 0, "cargo_box"), { "now": 0.0 }, "돈에 안 닿는 줄만 → 0")
	s.truck(0).part("cargo_box")["lines"] = ["junk_ride", "junk_radio"]
	check(Setting.income_gain(s, b, 0, "cargo_box")["now"] > 0.0, "잡옵 (승차감·라디오) → 짝 효과만큼 올라야 함")


## v11 C3 ②: 속도·적재량 한 줄 (+0, 동네, 등급 0) = 손으로 계산한 값.
## 한 바퀴 = 싣기 10 + 도로 12000 ÷ 출력 100 ÷ (1 + 속도) + 20건 × (1 + 적재량) × 정차 0.5. 시간당 ∝ 건수 ÷ 한 바퀴 초
func test_income_gain_hand_values() -> void:
	var s := _game(0)
	var lap := func(sp: float, cg: float) -> float: return 10.0 + 120.0 / (1.0 + sp) + 20.0 * (1.0 + cg) * 0.5
	s.truck(0).part("ecu")["lines"] = ["speed"]   # 등급 0 속도 3%
	var want_speed: float = lap.call(0.0, 0.0) / lap.call(0.03, 0.0) - 1.0   # 140 ÷ 136.50… − 1 = +2.56%
	check_near(Setting.income_gain(s, b, 0, "ecu")["now"], want_speed, 1e-9, "속도 3%% → +%.2f%%" % (want_speed * 100.0))
	s.truck(0).part("cargo_box")["lines"] = ["cargo"]   # 등급 0 적재량 3.5%
	var base: float = 20.0 * 1.03 / lap.call(0.03, 0.0)   # 기준 = 적재함 줄을 뺀 상태 (ECU 속도는 그대로)
	var want_cargo: float = 20.0 * 1.035 * 1.03 / lap.call(0.03, 0.035) / base - 1.0
	check_near(Setting.income_gain(s, b, 0, "cargo_box")["now"], want_cargo, 1e-9, "적재량 3.5%% → +%.2f%%" % (want_cargo * 100.0))
	note("손 계산: 속도 3%% → +%.3f%%, 적재량 3.5%% → +%.3f%%" % [want_speed * 100.0, want_cargo * 100.0])


## v11 C3 ③: 고르는 중이면 new가 있고, 새 것을 고른 뒤 now = 그 값. 부르기만 해서는 상태가 안 바뀜
func test_income_gain_pending() -> void:
	var s := _game(0)
	var p := s.truck(0).part("ecu")
	p["lines"] = ["speed"]
	p["pending"] = { "grade": 1, "lines": ["speed", "overboost"] }
	var g := Setting.income_gain(s, b, 0, "ecu")
	check(g.has("new") and g["new"] > g["now"] and g["now"] > 0.0, "고르는 중: new > now > 0 (%s)" % [g])
	check_eq([p["grade"], p["lines"], p["pending"]], [0, ["speed"], { "grade": 1, "lines": ["speed", "overboost"] }], "부른 뒤 상태 그대로")
	Setting.choose(s, 0, "ecu", true)
	var after := Setting.income_gain(s, b, 0, "ecu")
	check(not after.has("new"), "고른 뒤 new 없음")
	check_near(after["now"], g["new"], 1e-12, "고른 뒤 now = 고르기 전 new")


## v11 C11 줄마다 등급: 첫째 줄은 늘 부품 등급, 둘째·셋째 줄은 line_keep_chance(0.15)로 부품 등급 아니면 한 단계 아래 (순정은 그대로).
## 줄 옵션은 그 줄 등급 확률표에서, Setting.total은 줄 등급 값, 물음표 창용 line_grade_chances, 옛 글자 줄은 부품 등급
func test_line_grades() -> void:
	var keep := b.line_keep_chance
	check_eq(keep, 0.15, "json line_keep_chance 0.15 (사용자 확정)")
	check_eq([Setting.line_grade_chances(b, 3, 0), Setting.line_grade_chances(b, 3, 1), Setting.line_grade_chances(b, 3, 2), Setting.line_grade_chances(b, 0, 1)],
			[{ 3: 1.0 }, { 3: keep, 2: 1.0 - keep }, { 3: keep, 2: 1.0 - keep }, { 0: 1.0 }], "물음표 창 확률: 첫째 줄 100%, 둘째·셋째 15% / 85%, 순정 그대로")
	var b2 := _balance_with({ "up_chance": [0, 0, 0, 0], "ceiling": [1000000000, 1000000000, 1000000000, 1000000000] })
	var s := _game(20)
	s.money = 10 ** 15
	var p := s.truck(0).part("cargo_box")
	p["grade"] = 3
	var rng := _rng(7)
	var same := [0, 0, 0]
	var bad := 0
	var n := 20000
	for k in n:
		Setting.try_roll(s, b2, 0, "cargo_box", rng)
		var lines: Array = p["pending"]["lines"]
		for j in lines.size():
			var lg := Setting.line_grade(lines[j], -1)
			same[j] += 1 if lg == 3 else 0
			if not (lg == 3 or (j > 0 and lg == 2)) or not Setting.option_chances(b2, "cargo_box", lg, s).has(Setting.line_option(lines[j])):
				bad += 1
		Setting.choose(s, 0, "cargo_box", false)
	check_eq([same[0], bad], [n, 0], "첫째 줄은 늘 부품 등급, 줄 등급은 3 또는 2, 옵션은 그 줄 등급 표에서")
	check_near(same[1] / float(n), keep, 0.01, "둘째 줄 부품 등급 비율")
	check_near(same[2] / float(n), keep, 0.01, "셋째 줄 부품 등급 비율")
	var t := s.truck(0)
	p["lines"] = [{ "option": "speed", "grade": 3 }, { "option": "speed", "grade": 2 }, "speed"]   # 옛 글자 줄 = 부품 등급
	check_near(Setting.total(b, t, "speed"), Setting.option_value(b, "speed", 3) * 2 + Setting.option_value(b, "speed", 2), 1e-12, "total = 줄 등급 값 합")
	check_eq([Setting.line_option("speed"), Setting.line_grade("speed", 3), Setting.line_option({ "option": "cargo", "grade": 1 }), Setting.line_grade({ "option": "cargo", "grade": 1 }, 3)],
			["speed", 3, "cargo", 1], "줄 읽기: 옛 글자 줄은 부품 등급")
	var s0 := _game(20)
	s0.money = 10 ** 15
	Setting.try_roll(s0, b2, 0, "cargo_box", rng)
	check(s0.truck(0).part("cargo_box")["pending"]["lines"].all(func(l): return Setting.line_grade(l, -1) == 0), "순정은 줄도 순정")
	note("등급 3 %d번: 둘째 줄 부품 등급 %.3f, 셋째 줄 %.3f" % [n, same[1] / float(n), same[2] / float(n)])
