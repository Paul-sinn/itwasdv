## v11 C65 부품 합성 (gear.gd, 다듬기 27): json fusion 검사, 확정 지급 (할 일 끝낸 순간), 합성·모두 합성·자동 합성, 깡스탯 5칸이 식에 들어감
## (회사 전체 = 보조 트럭도), 켜 둔 시계 드랍·지역 등급·찾는 부품 몫, 졸업 (매각·찾는 부품 넘김), 다 졸업한 뒤 매각 돈, 꺼 둔 동안, 할 일 fuse_first, 저장 형식 39
extends "res://tests/test_base.gd"

const Balance = preload("res://scripts/core/balance.gd")
const Company = preload("res://scripts/core/company.gd")
const Depot = preload("res://scripts/core/depot.gd")
const GameState = preload("res://scripts/core/game_state.gd")
const Gear = preload("res://scripts/core/gear.gd")
const Quest = preload("res://scripts/core/quest.gd")
const Save = preload("res://scripts/core/save.gd")
const Trip = preload("res://scripts/core/trip.gd")
const TruckState = preload("res://scripts/core/truck_state.gd")

var b: Balance = Balance.load_file()


func _rng(seed_ := 65) -> RandomNumberGenerator:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_
	return rng


## 할 일 다 끝낸 새 판 (보상이 안 섞이게), 확정 지급은 안 받음
func _game(star := 0) -> GameState:
	var s := GameState.new_game()
	s.quest_index = Quest.count(b)
	s.truck(0).star = star
	return s


func _bag(s: GameState, part: String, row: Array) -> void:
	s.gear_bag[part] = row.duplicate()


func _types(events: Array) -> Array:
	return events.map(func(e): return e["type"])


func _errors_of(change: Callable) -> String:
	var d := real_balance_dict()
	change.call(d["fusion"], d)
	return " / ".join(Balance.from_dict(d).errors)


func test_json() -> void:
	check(b.is_ok(), "진짜 json 읽힘")
	check_eq(Gear.parts(b), ["cargo_box", "ecu", "tire", "turbo", "side_step"], "부품 5개 (json 순서 = 찾는 부품 기본 차례)")
	check_eq(b.fusion_parts.values().map(func(p): return p["stat"]), ["cargo", "fare", "fuel", "drive", "tip"], "깡스탯 칸: 적재함 적재량, ECU 운임, 타이어 기름값, 터보 이동 시간, 사이드 스텝 팁")
	check_eq(b.fusion_fuse_n, 3, "같은 것 3개 → 다음 등급")
	check_eq(Array(b.fusion_grades["rural"]), [0.0, 1.0, 0.0, 0.0, 0.0], "시골 = 스트리트만")
	check_eq(b.fusion_gift["quest"], "first_setting", "확정 지급 = 첫 세팅 돌리기를 끝내면")
	var d := real_balance_dict()
	d.erase("fusion")
	var none := Balance.from_dict(d)
	check(none.is_ok() and none.fusion_parts.is_empty(), "fusion 칸이 없으면 합성 없음 (오류 아님)")
	var s := _game()
	check_eq(Gear.value(none, s, "cargo"), 0.0, "합성 없음 = 깡스탯 0")
	check(_errors_of(func(f, _d): f["parts"]["ecu"]["values"][0] = 0.01).contains("values[0]"), "순정 칸은 0")
	check(_errors_of(func(f, _d): f["parts"]["ecu"]["values"] = [0, 0.05, 0.04, 0.06, 0.08]).contains("등급이 오를수록 줄면 안 됨"), "등급이 오르면 줄지 않음")
	check(_errors_of(func(f, _d): f["parts"]["ecu"]["stat"] = "cargo").contains("겹침"), "깡스탯 칸은 부품마다 다름")
	check(_errors_of(func(f, _d): f["parts"]["turbo"]["values"] = [0, 0.5, 0.8, 0.9, 1.0]).contains("1 미만"), "이동 시간 −100%는 안 됨")
	check(_errors_of(func(f, _d): f["parts"]["wing"] = { "stat": "tip", "values": [0, 1, 1, 1, 1] }).contains("setting.parts 에 없는"), "모르는 부품")
	check(_errors_of(func(f, _d): f["grade_chances"]["suburb"] = [0, 0.8, 0.1, 0, 0]).contains("합이 1"), "등급 확률 합 1")
	check(_errors_of(func(f, _d): f["grade_chances"]["downtown"] = [0, 0, 0.8, 0.1, 0.1]).contains("프로토"), "프로토는 드랍 안 됨")
	check(_errors_of(func(f, _d): f["gift"]["quest"] = "nope").contains("fusion.gift.quest"), "지급 할 일 id")
	check(_errors_of(func(f, _d): f["drop_steps"] = [[0, 0]]).contains("drop_steps"), "드랍 간격 > 0")
	check(_errors_of(func(f, _d): f["drop_steps"] = [[1, 8]]).contains("첫 칸"), "간격표 첫 칸 = 떨어진 수 0")
	check(_errors_of(func(f, _d): f["drop_steps"] = [[0, 20], [5, 10]]).contains("drop_steps[1]"), "간격은 점점 줄지 않음")
	check(_errors_of(func(f, _d): f["drop_steps"] = [[0, 8], [0, 10]]).contains("drop_steps[1]"), "떨어진 수는 커짐")


func test_gift_and_fuse() -> void:
	var s := GameState.new_game()
	check_eq([Gear.level(s, "cargo_box"), Gear.value(b, s, "cargo"), s.gear_gift], [0, 0.0, false], "새 판: 전부 순정, 지급 전")
	Gear.on_time(b, s, 99999.0, _rng())
	check(s.gear_bag.is_empty(), "지급 전에는 드랍 시계가 안 돎")
	var cargo0 := Trip.cargo(b, s, 0)
	s.quest_index = b.quests.map(func(q): return q["id"]).find("first_setting")
	s.setting_rolls = 1
	check(Quest.check(s, b), "첫 세팅 돌리기 완료")
	var ev := s.take_events()
	check_eq([s.gear_gift, Gear.count(s, "cargo_box", 1), Gear.level(s, "cargo_box")], [true, 3, 1], "끝낸 순간 스트리트 적재함 3개 → 바로 스트리트 장착")
	check_eq(_types(ev).filter(func(t): return t != "quest_done" and t != "level_up"), ["part_drop", "part_drop", "part_drop", "fusion_ready"], "알림: 드랍 3번 + 합성 준비")
	check_eq(ev.filter(func(e): return e["type"] == "part_drop")[0], { "type": "part_drop", "part": "cargo_box", "grade": 1, "gift": true, "level_from": 0, "level_to": 1 }, "첫 드랍 알림 모양")
	check_eq(Trip.cargo(b, s, 0), cargo0 + 1.0 * b.routes["town"]["stops_mult"], "기본 적재량 +1 (노선 배수 곱)")
	check_eq(Quest.current(b, s)["id"], "fuse_first", "다음 할 일 = 첫 합성")
	check_eq(Gear.fusable(b, s), [["cargo_box", 1]], "합성할 수 있음 (튜닝숍 점)")
	check(not Gear.fuse(b, s, "cargo_box", 2) and not Gear.fuse(b, s, "ecu", 1), "모자라면 안 됨")
	check(Gear.fuse(b, s, "cargo_box", 1), "스트리트 3개 → 스포츠")
	ev = s.take_events()
	check(ev[0]["gain"] > 0, "합성 알림 gain = 시간당 늘어난 돈 (%d)" % ev[0]["gain"])
	ev[0].erase("gain")
	check_eq(ev[0], { "type": "fused", "part": "cargo_box", "grade": 2, "level_from": 1, "level_to": 2, "stat": "cargo",
			"value_from": b.fusion_parts["cargo_box"]["values"][1], "value_to": b.fusion_parts["cargo_box"]["values"][2] }, "합성 알림")
	check_eq([Gear.count(s, "cargo_box", 1), Gear.count(s, "cargo_box", 2), Gear.level(s, "cargo_box"), s.fusions], [0, 1, 2, 1], "부품함·장착 등급·합성 수")
	check(Quest.check(s, b) and s.quest_index > b.quests.map(func(q): return q["id"]).find("fuse_first"), "할 일 fuse_first 완료")
	Gear.give_gift(b, s)
	check_eq(Gear.count(s, "cargo_box", 1), 0, "확정 지급은 한 번만")


func test_fuse_all_and_auto() -> void:
	var s := _game()
	_bag(s, "cargo_box", [0, 9, 2, 0, 0])
	check_eq(Gear.fuse_all(b, s), 4, "스트리트 9 → 스포츠 3 (+2 = 5) → 레이싱 1 (스포츠 2 남음)")
	check_eq(s.gear_bag["cargo_box"], [0, 0, 2, 1, 0], "모두 합성 뒤 부품함")
	s.gear_gift = true
	_bag(s, "cargo_box", [0, 2, 0, 0, 0])
	Gear.set_auto(b, s, true)
	s.take_events()
	s.gear_clock = 0.0
	Gear.on_time(b, s, Gear.drop_minutes(b, 0) * 60.0, _rng())   # 시골 +0: 적재함만 떨어짐
	check_eq(s.gear_bag["cargo_box"], [0, 0, 1, 0, 0], "자동 합성: 3개가 되자마자 합침")
	check_eq(_types(s.take_events()), ["part_drop", "fused"], "자동이면 합성 준비 알림 없이 합성")


func test_stats_in_formulas() -> void:
	var s := _game(25)
	s.company_stage = 2
	s.trucks.append(TruckState.new())
	s.truck(1).star = 25
	var base := [Trip._unit(b, s, 0), Trip._fuel(b, s, 0, 1.0), Trip._tip(b, s, 0, 1.0), Trip._drive_at(b, s, 0, 25, false), Trip.cargo(b, s, 1)]
	for part in Gear.parts(b):
		_bag(s, part, [0, 0, 0, 0, 1])
	var after := [Trip._unit(b, s, 0), Trip._fuel(b, s, 0, 1.0), Trip._tip(b, s, 0, 1.0), Trip._drive_at(b, s, 0, 25, false), Trip.cargo(b, s, 1)]
	var v := func(part): return b.fusion_parts[part]["values"][4]
	check_eq(after[0], roundi(base[0] * (1.0 + v.call("ecu"))), "ECU 프로토: 단가 × (1 + 운임)")
	check(after[1] < base[1] and after[1] == roundi(after[0] * b.fuel_rate * (1.0 - v.call("tire"))), "타이어 프로토: 기름값 × (1 − 절감) (세팅 줄 없음)")
	check_eq(after[2], roundi(after[0] * b.tip_rate * (1.0 + v.call("side_step"))), "사이드 스텝 프로토: 팁 × (1 + 값)")
	check_near(after[3], base[3] * (1.0 - v.call("turbo")), 1e-6, "터보 프로토: 달리는 초 × (1 − 값)")
	check_eq(after[4], base[4] + v.call("cargo_box") * b.routes["downtown"]["stops_mult"], "보조 트럭도 같은 부품 등급 (회사 전체)")
	check(Trip.hourly_income(b, s, 1) > 0.0, "보조 트럭 시간당")


func test_drops() -> void:
	# 간격표 (C65 덧): 떨어진 수 구간마다 분, 처음엔 잦게
	var steps: Array = b.fusion_drop_steps
	check(steps.size() >= 2 and steps[0][1] < steps[-1][1], "간격표: 처음 %s분 → 끝 %s분" % [steps[0][1], steps[-1][1]])
	check_eq([Gear.drop_minutes(b, 0), Gear.drop_minutes(b, steps[1][0] - 1), Gear.drop_minutes(b, steps[1][0]), Gear.drop_minutes(b, 99999)],
			[steps[0][1], steps[0][1], steps[1][1], steps[-1][1]], "떨어진 수로 칸 고름")
	var s := _game(0)
	s.gear_gift = true
	var every: float = Gear.drop_minutes(b, 0) * 60.0
	check_eq(Gear.seconds_to_drop(b, s), every, "다음 드랍까지 = 첫 칸")
	Gear.on_time(b, s, every * 0.5, _rng())
	check(s.gear_bag.is_empty() and Gear.seconds_to_drop(b, s) == every * 0.5, "간격 전에는 없음")
	var k: int = steps[1][0] + 2   # 둘째 칸으로 넘어가 2개 더
	var secs: float = steps[1][0] * every + 2 * Gear.drop_minutes(b, steps[1][0]) * 60.0
	Gear.on_time(b, s, secs - every * 0.5, _rng())
	check_eq([s.gear_bag.get("cargo_box"), s.gear_drops], [[0, k, 0, 0, 0], k], "시골 +0: 열린 부품 = 적재함만, 등급 = 스트리트, 칸마다 그 간격 (트럭 수와 무관)")
	# 주택가 +10: 다섯 부품 다 열림, 찾는 부품 = ECU → 절반이 ECU
	s = _game(10)
	s.company_stage = 1
	s.gear_gift = true
	check(Gear.set_wanted(b, s, "ecu") and Gear.wanted(b, s) == "ecu", "찾는 부품 고름")
	s.gear_drops = 99999   # 마지막 칸 간격으로
	Gear.on_time(b, s, Gear.drop_minutes(b, 99999) * 60.0 * 4000.0, _rng())
	var n := func(part): return s.gear_bag.get(part, [0, 0, 0, 0, 0]).reduce(func(a, x): return a + x, 0)
	check_near(n.call("ecu") / 4000.0, b.fusion_wanted_share, 0.03, "찾는 부품 몫 ≈ 절반")
	check_near(n.call("tire") / 4000.0, (1.0 - b.fusion_wanted_share) / 4.0, 0.03, "나머지는 고르게")
	var sport := 0
	for part in Gear.parts(b):
		sport += s.gear_bag[part][2]
	check_near(sport / 4000.0, b.fusion_grades["suburb"][2], 0.03, "주택가 스포츠 확률")
	check(Gear.parts(b).all(func(p): return s.gear_bag[p][3] == 0 and s.gear_bag[p][4] == 0), "주택가에서 레이싱·프로토는 안 떨어짐")


func test_graduation() -> void:
	var s := _game(10)
	s.company_stage = 1
	s.gear_gift = true
	_bag(s, "cargo_box", [0, 2, 1, 3, 0])
	var m0 := s.money
	s.take_events()
	check(Gear.fuse(b, s, "cargo_box", 3), "레이싱 3 → 프로토")
	var ev := s.take_events()
	check_eq(_types(ev), ["fused", "part_graduated", "part_sold", "wanted_changed"], "졸업: 남은 아래 등급 매각, 찾는 부품 다음으로")
	check_eq(s.gear_bag["cargo_box"], [0, 0, 0, 0, 1], "남은 것 팔림 (부품함 정리할 일 없음)")
	var sold: int = 2 * Gear.sell_value(b, s, 1) + Gear.sell_value(b, s, 2)
	check(sold > 0 and s.money - m0 == sold and ev[2]["money"] == sold and ev[2]["count"] == 3, "매각 돈 = 회사 시간당 × 분")
	check_eq([ev[3]["part"], Gear.wanted(b, s)], ["ecu", "ecu"], "찾는 부품 = 다음 졸업 안 한 부품")
	check(not Gear.pool(b, s).has("cargo_box") and not Gear.set_wanted(b, s, "cargo_box"), "졸업한 부품은 안 떨어지고 못 고름")
	check_eq(Gear.level(s, "cargo_box"), 4, "프로토 장착")
	# 다 졸업: 드랍 = 매각 돈
	for part in Gear.parts(b):
		_bag(s, part, [0, 0, 0, 0, 1])
	check_eq(Gear.wanted(b, s), "", "다 졸업하면 찾는 부품 없음")
	m0 = s.money
	s.take_events()
	Gear.on_time(b, s, Gear.drop_minutes(b, s.gear_drops) * 60.0, _rng())
	ev = s.take_events()
	check(ev.size() == 1 and ev[0]["type"] == "part_sold" and ev[0]["part"] == "" and s.money - m0 == ev[0]["money"] and ev[0]["money"] > 0, "다 졸업 뒤 드랍 = 남는 부품 매각 돈")


func test_offline() -> void:
	var s := _game(0)
	var r := Trip.apply_offline(s, b, 8 * 3600.0)
	check_eq(r["gear"], { "count": 0, "parts": [], "money": 0 }, "지급 전: 꺼 둔 동안 드랍 없음")
	s.gear_gift = true
	s.take_events()
	s.gear_drops = 99999   # 마지막 칸 간격 (한 칸 안에서 셈)
	var every: float = Gear.drop_minutes(b, 99999) * 60.0
	s.gear_clock = every - 60.0   # 다음 드랍 1분 전에 끔
	var secs := 30 * 3600.0
	var eff: float = minf(secs / 3600.0, Depot.cap_hours(b, s)) * Depot.rate(b, s)
	r = Trip.apply_offline(s, b, secs)
	var want := floori((every - 60.0 + eff * 3600.0) / every + 1e-9)
	check(want >= 1, "꺼 둔 동안 드랍이 있는 경우를 봄")
	check_eq(r["gear"]["count"], want, "꺼 둔 동안 = 창고 시간까지 × 야간팀 비율 (%.2f h → %d개)" % [eff, want])
	check_eq(r["gear"]["parts"].size(), want, "들어온 부품 목록")
	check(not _types(s.take_events()).has("part_drop"), "꺼 둔 동안은 드랍 알림 대신 결과 한 줄")


func test_save() -> void:
	var s := _game(10)
	s.gear_gift = true
	s.gear_auto = true
	s.gear_wanted = "tire"
	s.gear_clock = 123.5
	s.gear_drops = 12
	s.fusions = 7
	_bag(s, "ecu", [0, 1, 2, 0, 0])
	var sd: Dictionary = JSON.parse_string(JSON.stringify(Save.to_dict(s, 1_700_000_000)))
	check_eq(sd["version"], 39, "저장 형식 39")
	var back: GameState = Save.from_dict(sd, b)["state"]
	check_eq([back.gear_bag, back.gear_wanted, back.gear_clock, back.gear_drops, back.gear_auto, back.gear_gift, back.fusions],
			[{ "ecu": [0, 1, 2, 0, 0] }, "tire", 123.5, 12, true, true, 7], "저장 왕복")
	check(typeof(back.gear_bag["ecu"][1]) == TYPE_INT, "개수는 정수로")
	for key in Save.GEAR_FIELDS:
		sd.erase(key)
	sd["version"] = 38
	back = Save.from_dict(sd, b)["state"]
	check_eq([back.gear_bag, back.gear_wanted, back.fusions, back.gear_gift], [{}, "", 0, true], "형식 38: 빈 부품함·순정, 지급 할 일을 지났으면 드랍 시계만 켬")
	sd["quest_index"] = 0
	sd.erase("quest_id")
	check(not Save.from_dict(sd, b)["state"].gear_gift, "지급 할 일 전이면 안 켬 (끝내면 그때 3개)")
	var bad := sd.duplicate(true)
	bad["gear_bag"] = { "ecu": [0, 1] }
	check(Save.from_dict(bad, b)["status"] != Save.Status.OK, "부품함 줄 모양이 틀리면 깨진 저장")
	bad = sd.duplicate(true)
	bad["gear_bag"] = { "wing": [0, 1, 0, 0, 0] }
	bad["gear_wanted"] = "wing"
	var w: GameState = Save.from_dict(bad, b)["state"]
	check(w.gear_bag.is_empty() and w.gear_wanted == "", "모르는 부품 줄·찾는 부품은 버림")
