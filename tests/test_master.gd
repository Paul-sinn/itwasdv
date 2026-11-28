## v6b C2: 명장 열림·요일·주 (master.gd), 보너스 (enhance.gd)
## v7-bal: 보너스 3개만 (퍼짐 감소·성공 확률·2단계). 보험·제휴 할인·마술사 등은 보험사 날로 옮겨서 test_visitor.gd
## v9: 명장 요일 고르기·예고는 없앰. 누가 언제 오는지(명장 포함)·저장은 주간 방문 test_visitor.gd
extends "res://tests/test_base.gd"

const Balance = preload("res://scripts/core/balance.gd")
const Economy = preload("res://scripts/core/economy.gd")
const Enhance = preload("res://scripts/core/enhance.gd")
const GameState = preload("res://scripts/core/game_state.gd")
const Master = preload("res://scripts/core/master.gd")
const Quest = preload("res://scripts/core/quest.gd")
const Save = preload("res://scripts/core/save.gd")
const Setting = preload("res://scripts/core/setting.gd")
const TruckState = preload("res://scripts/core/truck_state.gd")
const Trip = preload("res://scripts/core/trip.gd")
const Visitor = preload("res://scripts/core/visitor.gd")

const DAY := 86400
## 현지 시각: 2026-11-15 일요일, 11-16 월요일 0시, 11-23 월요일 0시
const SUN_1115 := 1794700800
const MON_1116 := 1794787200
const MON_1123 := 1795392000
const WED_1118 := MON_1116 + 2 * DAY

var b: Balance = Balance.load_file()


func _rng(seed_value: int) -> RandomNumberGenerator:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	return rng


## 명장이 열린 +star 트럭 1대, 퀘스트 끝, 돈 넉넉
func _game(star: int, money: int = 10 ** 15) -> GameState:
	var s := GameState.new_game()
	s.truck(0).star = star
	s.quest_index = Quest.count(b)
	s.money = money
	s.master_unlocked = true
	s.milestones_done = [10]
	return s


## now에 명장이 와 있는 상태 (열린 주 = 명장 → 예고 전화에서 오늘을 고르고 tick). v11 C32: 보너스 셋 다
func _visiting(star: int, now: int, money: int = 10 ** 15) -> GameState:
	var s := _game(star, money)
	Master.tick(s, b, now, _rng(1))
	Visitor.pick_day(s, Master.weekday(now), now)
	Master.tick(s, b, now, _rng(1))
	s.take_events()
	return s


func _balance_with(engine: Dictionary) -> Balance:
	var d := real_balance_dict()
	for k in engine:
		d["engine"][k] = engine[k]
	var bal: Balance = Balance.from_dict(d)
	assert(bal.is_ok(), ", ".join(bal.errors))
	return bal


## 늘 성공하는 balance (퍼짐 0: 성공 + 퍼짐 ≤ 1 검사를 지키게)
func _always_win() -> Balance:
	var ones := []
	ones.resize(30)
	ones.fill(1.0)
	var zeros := []
	zeros.resize(30)
	zeros.fill(0.0)
	return _balance_with({ "success": ones, "destroy": zeros })


func _events(s: GameState, type: String) -> Array:
	return s.take_events().filter(func(e): return e["type"] == type)


## json "master" = 지시서 "옮길 숫자"
func test_json_matches_spec() -> void:
	check(b.is_ok(), "진짜 balance.json에 문제가 있음: %s" % ", ".join(b.errors))
	check_eq(b.master_unlock_star, 10, "열리는 단계 +10")
	check_eq(b.master_bonuses, { "cost_cut": 0.2, "success_mult": 1.2, "double_step": 0.1 }, "보너스 3개 (v11 C30: 강화비 할인 20%, 퍼짐 감소 뺌)")
	check_eq(b.master_bonus_ids, ["cost_cut", "success_mult", "double_step"], "보너스 id 3개 (json 순서)")


## ① 주 번호·요일이 월요일 0시에 바뀜 (현지 시각 몇 개로)
func test_week_and_weekday() -> void:
	var names := []
	for k in 8:
		names.append(Master.weekday(MON_1116 + k * DAY + 3600))
	check_eq(names, [0, 1, 2, 3, 4, 5, 6, 0], "월 1시부터 8일: 월~일, 월")
	check_eq([Master.weekday(MON_1116 - 1), Master.weekday(MON_1116)], [6, 0], "일 23:59:59 → 월 0:00:00")
	check_eq(Master.week_index(MON_1116) - Master.week_index(MON_1116 - 1), 1, "월요일 0시에 주 +1")
	check_eq(Master.week_index(MON_1123 - 1), Master.week_index(MON_1116), "월 0시 ~ 일 24시 같은 주")
	check_eq(Master.week_index(MON_1123 + 7 * DAY) - Master.week_index(MON_1116), 2, "2주 뒤")
	check_eq([Master.weekday(SUN_1115 + 12 * 3600), Master.week_index(SUN_1115 + 12 * 3600)], [6, Master.week_index(MON_1116) - 1], "일요일 정오")


## ② +10 전에는 잠김, 첫 달성 때 master_unlocked 한 번 (강화 성공으로, 옛 저장은 tick으로)
func test_unlock() -> void:
	var s := GameState.new_game()
	s.truck(0).star = 9
	s.money = 10 ** 12
	s.quest_index = Quest.count(b)
	Master.tick(s, b, WED_1118, _rng(2))
	check(not Master.is_unlocked(s), "+9인데 열림")
	check_eq([Visitor.week_who(s), Visitor.call_pending(s), Visitor.pick_day(s, 2, WED_1118), Visitor.today(s), s.active_bonus, Master.week_bonus(s)],
			["", false, false, "", "", ""], "잠겼을 때: 예고 전화 없음, 요일 못 고름, 방문 없음")
	var b1 := _always_win()
	s.take_events()
	var r := Enhance.try_enhance(s, b1, 0, _rng(2))
	check_eq([r["result"], s.truck(0).star], [Enhance.Result.SUCCESS, 10], "+9 → +10")
	check_eq(_events(s, "master_unlocked").size(), 1, "+10 첫 달성: master_unlocked 한 번")
	check(Master.is_unlocked(s), "+10인데 안 열림")
	Enhance.try_enhance(s, b1, 0, _rng(3))
	Master.tick(s, b, WED_1118, _rng(3))
	check_eq(_events(s, "master_unlocked").size(), 0, "두 번째 알림")
	# v6b 전 저장 (+12인데 안 열림) → tick이 열고 한 번 알림
	var old := GameState.new_game()
	old.truck(0).star = 12
	Master.tick(old, b, WED_1118, _rng(4))
	Master.tick(old, b, WED_1118 + 60, _rng(4))
	check_eq([Master.is_unlocked(old), _events(old, "master_unlocked").size()], [true, 1], "옛 저장 +12: tick에서 열림, 알림 한 번")
	# 퍼져서 +15 아래로 내려가도 열림은 그대로 (강화 첫 달성 기록)
	var down := GameState.new_game()
	down.milestones_done = [10, 15]
	Master.tick(down, b, WED_1118, _rng(5))
	check(Master.is_unlocked(down), "+10 달성 기록이 있는데 안 열림")


## ⑤ 보너스 (v11 C32: 명장이 와 있는 날 셋 다, 아닌 날 셋 다 없음): 수치가 맞음 (많이 굴리는 것은 평균)
func test_bonuses() -> void:
	var now := WED_1118 + 3600
	# 방문 중 아니면 셋 다 없음. 옛 화면 칸(master_bonus·active_bonus)에 무엇이 있어도 효과 없음
	var off := _game(20)
	Master.tick(off, b, MON_1116, _rng(10))
	Visitor.pick_day(off, 4, MON_1116)   # 열린 주 명장, 금요일
	Master.tick(off, b, now, _rng(10))
	check_eq([Visitor.master_bonuses_on(off, b), off.active_bonus], [[], ""], "방문일 아님: 켜진 보너스 없음")
	var plain := _game(20)
	off.master_bonus = "success_mult"
	off.active_bonus = "double_step"
	check_eq([Enhance.chances_for(b, off, 0), Economy.enhance_cost(b, 20, off)], [Enhance.chances_for(b, plain, 0), 219000000], "방문일 아님: 옛 칸을 채워도 확률·비용 그대로")
	# 같은 방문 날: 비용 × 0.8 이면서 성공 × 1.2 이면서 한 단계 더 (화면·tries·실제로 빠지는 돈이 같은 값)
	var on := _visiting(20, now)
	check_eq(Visitor.master_bonuses_on(on, b), ["cost_cut", "success_mult", "double_step"], "방문 중: 셋 다 (json 순서)")
	check_eq([Economy.enhance_cost(b, 20, on), Economy.enhance_cost(b, 20, plain), Economy.enhance_cost(b, 18, off)], [175200000, 219000000, 140000000],
			"강화비 할인: +20 2.19억 × 0.8 = 1.752억, 보너스 없음·방문일 아님은 그대로")
	check_near(Enhance.chances_for(b, on, 0)["success"], 0.216, 1e-12, "같은 날 성공 18% × 1.2")
	check_eq(Enhance.chances_for(b, on, 0)["destroy"], Enhance.chances_for(b, plain, 0)["destroy"], "퍼짐은 그대로 (v11 C30에 퍼짐 감소 뺌)")
	var bw0 := _always_win()
	var on_doubles := 0
	var r0 := _rng(9)
	on.spares = 10 ** 6
	for k in 1000:
		on.truck(0).star = 20
		if Enhance.try_enhance(on, bw0, 0, r0)["double"]:
			on_doubles += 1
	check(on_doubles > 50 and on_doubles < 150, "같은 날 한 단계 더도 나옴 (1000번 중 %d)" % on_doubles)
	on.truck(0).star = 20
	on.spares = 1
	on.money = 175200000
	check_eq(Economy.tries(on, b, 0), 1, "지금 돈이면 1번 (할인된 값)")
	Enhance.try_enhance(on, b, 0, _rng(11))
	check_eq(on.money, 0, "할인된 값만큼 빠짐")
	# 명장과 보험사 제휴 할인은 같은 날 못 옴 (오늘 와 있는 NPC는 하나): 보험사 날이면 제휴 할인만
	var ins := _visiting(20, now)
	ins.visitor_today = "insurer"
	ins.insured_day = ins.visitor_day
	ins.insurer_event = "partner_discount"
	check_eq([Visitor.master_bonuses_on(ins, b), Economy.enhance_cost(b, 20, ins)], [[], 109500000], "보험사 날: 명장 보너스 없음, 제휴 할인 2.19억 × 0.5")
	# success_mult: 성공 × 1.2, 성공 + 퍼짐이 1을 넘으면 성공을 자름, 10만 번 평균
	var sm := _visiting(20, now)
	check_near(Enhance.chances_for(b, sm, 0)["success"], 0.216, 1e-12, "+20 성공 18% × 1.2 (v11 C5)")
	sm.truck(0).star = 0
	check_near(Enhance.chances_for(b, sm, 0)["success"], 1.0, 1e-12, "+0 95% × 1.2 → 1 (퍼짐 0)")
	var succ := b.success.duplicate()
	succ[20] = 0.9
	var b9 := _balance_with({ "success": Array(succ) })
	sm.truck(0).star = 20
	check_near(Enhance.chances_for(b9, sm, 0)["success"], 0.96, 1e-12, "90% × 1.2 = 1.08 → 1 − 퍼짐 4% = 0.96")
	sm.spares = 10 ** 6
	var wins := 0
	var r2 := _rng(12)
	for k in 100000:
		sm.truck(0).star = 20
		if Enhance.try_enhance(sm, b, 0, r2)["result"] == Enhance.Result.SUCCESS:
			wins += 1
	check_near(wins / 100000.0, 0.216, 0.01, "+20 10만 번 성공률 (18% × 1.2)")
	# 뺀 보너스(퍼짐 감소·세팅 등급업·드랍 2배·세팅 비용 할인)는 명장 날에도 없음
	var gone := _visiting(18, now)
	check_eq(Enhance.chances_for(b, gone, 0)["destroy"], Enhance.chances_for(b, _game(18), 0)["destroy"], "퍼짐 감소 없음")
	check_eq(Setting.roll_cost(b, 2, gone), b.roll_cost[2], "세팅 비용 할인 없음")
	check_eq(Setting.up_chance(b, 1, gone), b.up_chance[1], "세팅 등급업 상승 없음")
	check_eq(Trip.spare_chance(b, gone, 0), b.spare_drop_chance, "스페어 드랍 2배 없음")
	# double_step: 성공의 10%가 한 단계 더 (+30은 안 넘음)
	var bw := _always_win()
	var ds := _visiting(5, now)
	var doubles := 0
	var r3 := _rng(14)
	for k in 100000:
		ds.truck(0).star = 5
		var res := Enhance.try_enhance(ds, bw, 0, r3)
		if res["double"]:
			doubles += 1
			if ds.truck(0).star != 7:
				check_eq(ds.truck(0).star, 7, "2단계면 +7")
	check_near(doubles / 100000.0, 0.10, 0.01, "성공 10만 번 중 2단계 비율")
	var top := 0
	for k in 2000:
		ds.truck(0).star = 29
		Enhance.try_enhance(ds, bw, 0, r3)
		top = maxi(top, ds.truck(0).star)
	check_eq(top, 30, "+29에서 2단계여도 +30까지")
	var nd := _game(5)
	var nd_doubles := 0
	for k in 2000:
		nd.truck(0).star = 5
		if Enhance.try_enhance(nd, bw, 0, r3)["double"]:
			nd_doubles += 1
	check_eq(nd_doubles, 0, "보너스 없으면 2단계 없음")
	note("성공 1.2배: %d/10만, 2단계: %d/10만" % [wins, doubles])


## master 숫자 검사
func test_bad_numbers() -> void:
	var cases := [
		[func(d): d["master"]["bonuses"].erase("double_step"), "master.bonuses.double_step 이 없음"],
		[func(d): d["master"]["bonuses"]["luck"] = 0.5, "모르는 보너스: luck"],
		[func(d): d["master"]["bonuses"]["cost_cut"] = 1.0, "master.bonuses.cost_cut = 1"],
		[func(d): d["master"]["bonuses"]["destroy_cut"] = 0.3, "모르는 보너스: destroy_cut"],
		[func(d): d["master"]["bonuses"]["spare_mult"] = 2, "모르는 보너스: spare_mult"],
		[func(d): d["master"]["bonuses"]["success_mult"] = 0.8, "master.bonuses.success_mult = 0.8"],
		[func(d): d["master"]["bonuses"]["double_step"] = 1.5, "master.bonuses.double_step = 1.5"],
		[func(d): d["master"]["unlock_star"] = 31, "master.unlock_star = 31"],
		[func(d): d.erase("master"), "\"master\" 묶음이 없음"],
	]
	var found := PackedStringArray()
	for c in cases:
		var d := real_balance_dict()
		c[0].call(d)
		var bad: Balance = Balance.from_dict(d)
		var hit := false
		for e in bad.errors:
			if e.contains(c[1]):
				hit = true
				found.append(e)
		check(hit, "못 찾음: %s (찾은 것: %s)" % [c[1], ", ".join(bad.errors)])
	note("찾은 문제: %s" % " / ".join(found))


## v11 C32: 하나만 뽑힌 옛 명장 방문 저장 (뺀 퍼짐 감소 포함) → 그날 다시 켜면 셋 다 (비용 × 0.8, 성공 × 1.2)
func test_old_one_bonus_save() -> void:
	var now := WED_1118 + 3600
	for old: String in ["destroy_cut", "success_mult", "double_step", "cost_cut", "spare_mult"]:
		var d := Save.to_dict(_visiting(20, now), 1794000000)
		d["master_bonus"] = old
		var r := Save.from_dict(JSON.parse_string(JSON.stringify(d)), b)
		check_eq(r["status"], Save.Status.OK, "%s 읽기 (%s)" % [old, r["error"]])
		if r["state"] == null:
			continue
		var g: GameState = r["state"]
		check_eq(g.master_bonus, "cost_cut", "%s → 옛 화면 칸은 첫 id" % old)
		Master.tick(g, b, now + 60, _rng(13))
		check_eq([Visitor.master_bonuses_on(g, b), Economy.enhance_cost(b, 20, g)], [["cost_cut", "success_mult", "double_step"], 175200000], "%s: 다시 켜고 tick → 셋 다, 강화비 할인" % old)
		check_near(Enhance.chances_for(b, g, 0)["success"], 0.216, 1e-12, "%s: 성공 × 1.2" % old)
