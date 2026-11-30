## v11 C38 엔진 구간 보너스 (tier.gd): 진짜 json = 가 (v11 C39 사용자 허락: +5·+10·+15·+20·+25 적재 +1건씩), 구간 칸이 없으면 덤 0. 시험 json 구간 +5 적재 1건 · +10 수익 10% ·
## +15 강화비 20% · +20 오버부스트 30% · +25 장거리 의뢰(글만)로: 처음 닿을 때 알림·결과, 덤 효과, 퍼져 내려가도 남음, 트럭마다 따로,
## 화면 함수 (목록·지금 구간·다음 구간·남은 단계·덤), 저장 형식 32 (top_star), json 검사
extends "res://tests/test_base.gd"

const Balance = preload("res://scripts/core/balance.gd")
const Economy = preload("res://scripts/core/economy.gd")
const Enhance = preload("res://scripts/core/enhance.gd")
const GameState = preload("res://scripts/core/game_state.gd")
const Quest = preload("res://scripts/core/quest.gd")
const Save = preload("res://scripts/core/save.gd")
const Setting = preload("res://scripts/core/setting.gd")
const Tier = preload("res://scripts/core/tier.gd")
const Trip = preload("res://scripts/core/trip.gd")
const TruckState = preload("res://scripts/core/truck_state.gd")

const TIERS := [{ "star": 5, "cargo": 1 }, { "star": 10, "income": 0.1 }, { "star": 15, "enhance_cut": 0.2 },
		{ "star": 20, "overboost": 0.3 }, { "star": 25, "long_job": 1 }]

var b: Balance = Balance.load_file()
var b0: Balance = Balance.from_dict(no_tiers(real_balance_dict()))   # 구간 없음 (비교 기준)


## 구간 TIERS, 강화는 늘 성공 (퍼짐 0: 스페어 없이 누름)
func _tiered() -> Balance:
	var d := real_balance_dict()
	d["engine"]["tiers"] = TIERS.duplicate(true)
	var n: int = d["engine"]["max_star"]
	d["engine"]["success"] = range(n).map(func(_k): return 1.0)
	d["engine"]["destroy"] = range(n).map(func(_k): return 0.0)
	var bt: Balance = Balance.from_dict(d)
	check(bt.is_ok(), "시험 json: %s" % [bt.errors])
	return bt


func _game(star: int) -> GameState:
	var s := GameState.new_game()
	s.quest_index = Quest.count(b)
	s.truck(0).star = star
	return s


func _rng() -> RandomNumberGenerator:
	var rng := RandomNumberGenerator.new()
	rng.seed = 38
	return rng


func _errors_of(tiers) -> String:
	var d := real_balance_dict()
	d["engine"]["tiers"] = tiers
	return " / ".join(Balance.from_dict(d).errors)


func test_real_json() -> void:
	check_eq(Tier.list(b), [5, 10, 15, 20, 25].map(func(st): return { "star": st, "cargo": 1.0 }), "진짜 json: 가 (v11 C39) 구간마다 적재 +1건")
	var s := _game(24)
	var t := s.truck(0)
	check_eq([Tier.reached(b, t), Tier.current_star(b, t), Tier.next_star(b, t), Tier.steps_left(b, t), Tier.value(b, t, "cargo")],
			[4, 20, 25, 1, 4.0], "+24: 4구간 (적재 +4건), 다음 +25까지 1단계")
	var d := real_balance_dict()
	d["engine"].erase("tiers")
	var none: Balance = Balance.from_dict(d)
	check_eq([Trip.cargo(b, s, 0) - Trip.cargo(none, s, 0), Tier.list(none), Tier.value(none, t, "cargo"), Tier.next_star(none, t)], [12.0, [], 0.0, -1],
			"진짜 json 적재 +4건 × 동네 집 수 3배 (v11 C46) = +12, 칸이 없으면 구간 없음")
	s.money = 1 << 40
	s.spares = 5
	s.take_events()
	var out := Enhance.try_enhance(s, none, 0, _rng())
	check_eq([out["tiers"], s.take_events().filter(func(e): return e["type"] == "tier_reached")], [[], []], "구간 없으면 알림·결과 없음")
	t.top_star = 24   # 위 강화 결과와 상관없이
	t.star = 25
	check_eq(Tier.note(s, b, 0, 24), [25], "진짜 json +24 → +25: 마지막 구간")


func test_reach_and_perks() -> void:
	var bt := _tiered()
	var s := _game(4)
	var t := s.truck(0)
	s.money = 1 << 40
	check_eq([Tier.reached(bt, t), Tier.next_star(bt, t), Tier.steps_left(bt, t)], [0, 5, 1], "+4: 아직, 다음 +5까지 1단계")
	s.take_events()
	var out := Enhance.try_enhance(s, bt, 0, _rng())
	check_eq([t.star, t.top_star, out["tiers"], s.take_events().filter(func(e): return e["type"] == "tier_reached")],
			[5, 5, [5], [{ "type": "tier_reached", "truck": 0, "star": 5 }]], "+5 처음: 결과·알림")
	check_eq([Tier.reached(bt, t), Tier.current_star(bt, t), Tier.next_star(bt, t), Tier.steps_left(bt, t)], [1, 5, 10, 5], "+5: 1구간, 다음 +10까지 5단계")
	out = Enhance.try_enhance(s, bt, 0, _rng())
	check_eq([out["tiers"], s.take_events().filter(func(e): return e["type"] == "tier_reached")], [[], []], "+6: 구간 아님")
	check_eq(Tier.list(bt).map(func(x): return x["star"]), [5, 10, 15, 20, 25], "목록 단계")
	check_eq([Tier.perks(bt, 0), Tier.perks(bt, 2), Tier.perks(bt, 4)], [{ "cargo": 1.0 }, { "enhance_cut": 0.2 }, { "long_job": 1.0 }], "덤 (star 뺌)")


func test_effects() -> void:
	var bt := _tiered()
	var s := _game(4)
	check_eq(Trip.cargo(bt, s, 0), Trip.cargo(b0, s, 0), "+4: 적재 그대로")
	s.truck(0).star = 5
	check_eq(Trip.cargo(bt, s, 0) - Trip.cargo(b0, s, 0), 3.0, "+5: 적재 +1건 × 동네 노선 배수 3 (v11 C46)")
	check(Trip.hourly_income(bt, s, 0) > Trip.hourly_income(b0, s, 0), "+5: 시간당 수입이 늘어남")
	s.truck(0).star = 10
	check_near(float(Trip._unit(bt, s, 0)) / Trip._unit(b0, s, 0), 1.1, 0.002, "+10: 단가 × 1.1")
	s.truck(0).star = 15
	var t := s.truck(0)
	var full := Economy.enhance_cost(bt, 15, s)
	check_eq([Economy.enhance_cost(bt, 15, s, t), full], [roundi(full * 0.8), b.cost[15]], "+15: 그 트럭 강화비 × 0.8 (트럭을 안 넘기면 할인 없음)")
	s.money = roundi(full * 0.8)
	check_eq(Enhance.block_reason(s, bt, 0), Enhance.Block.NONE, "할인된 값만 있으면 누를 수 있음")
	check_eq(Enhance.block_reason(s, b, 0), Enhance.Block.NO_MONEY, "구간 없으면 모자람")
	check_eq(Enhance.try_enhance(s, bt, 0, _rng())["result"], Enhance.Result.SUCCESS, "강화에서 할인된 값만 빠짐")
	t.star = 20
	check_near(Trip.overboost_chance(bt, t), 0.3 + Setting.total(bt, t, "overboost"), 1e-9, "+20: 오버부스트 확률 +30%")
	check_near(Trip.overboost_chance(b, t), Setting.total(b, t, "overboost"), 1e-9, "구간 없으면 큐브 줄 합 그대로")


## 퍼져 내려가도 닿은 구간은 남음, 남은 단계는 지금 단계부터. 트럭마다 따로. 한 번에 두 구간 (명장 2단계 등)
func test_keep_and_trucks() -> void:
	var bt := _tiered()
	var s := _game(19)
	s.money = 1 << 40
	Enhance.try_enhance(s, bt, 0, _rng())
	var t := s.truck(0)
	check_eq([t.star, Tier.reached(bt, t)], [20, 4], "+20: 4구간")
	Enhance.force_destroy(s, bt, 0)
	check_eq([t.star, t.top_star, Tier.reached(bt, t), Tier.current_star(bt, t), Tier.next_star(bt, t), Tier.steps_left(bt, t)],
			[mini(20, bt.broken_drop_to), 20, 4, 20, 25, 25 - mini(20, bt.broken_drop_to)], "퍼져 내려가도 구간 남음, 다음 +25까지 지금 단계부터")
	check_near(Tier.value(bt, t, "overboost"), 0.3, 1e-9, "덤도 남음")
	var h := TruckState.new()
	s.trucks.append(h)
	check_eq([Tier.reached(bt, h), Trip.cargo(bt, s, 1), Trip.cargo(b, s, 1)], [0, Trip.cargo(b, s, 1), Trip.cargo(b, s, 1)], "보조 트럭 +0: 덤 없음 (트럭마다 따로)")
	var u := _game(9)
	u.truck(0).star = 16
	u.take_events()
	check_eq([Tier.note(u, bt, 0, 9), u.take_events().map(func(e): return e["star"])], [[10, 15], [10, 15]], "+9 → +16: 두 구간 다 알림")
	check_eq(Tier.note(u, bt, 0, 16), [], "다시 부르면 없음")


## v11 C43 "성공하면 시간당" (Trip.hourly_income_at·hourly_net_at → Enhance.preview, 정비소): 그 단계에서 처음 닿는 구간 덤도 넣음 (전에는 빠짐).
## 상태는 그대로, 더 낮은 단계면 닿은 구간이 남음, 보조 트럭도 (진짜 json: +20 적재 +1건)
func test_preview_tiers() -> void:
	var s := _game(19)
	var t := s.truck(0)
	t.top_star = 19
	var real := _game(20)
	real.truck(0).top_star = 20
	check_near(Trip.hourly_income_at(b, s, 0, 20), Trip.hourly_income(b, real, 0), 1e-9, "+19 → +20 미리 보기 = 진짜 +20 (구간 덤 적재 +1건 포함)")
	check(Trip.hourly_income_at(b, s, 0, 20) > Trip._hourly(b, s, 0, 20, false), "예전 식(구간 덤 빠짐)보다 큼")
	check_near(Trip.hourly_net_at(b, s, 0, 20), Trip.hourly_net(b, real, 0), 1e-9, "내 돈도")
	check_near(Enhance.preview(s, b, 0)["income_gain"], Trip.hourly_net(b, real, 0) / Trip.hourly_net(b, s, 0) - 1.0, 1e-12, "정비소 증가 몫도")
	check_eq([t.star, t.top_star, Tier.reached(b, t)], [19, 19, 3], "미리 보기가 상태를 안 바꿈")
	var low := _game(15)
	low.truck(0).top_star = 20
	check_near(Trip.hourly_income_at(b, real, 0, 15), Trip.hourly_income(b, low, 0), 1e-9, "+20 트럭의 +15 = 구간 덤 4개 남음 (퍼짐과 같음)")
	var h := TruckState.new()
	h.star = 19
	h.top_star = 19
	s.trucks.append(h)
	var h2 := TruckState.new()
	h2.star = 20
	h2.top_star = 20
	real.trucks.append(h2)
	check_near(Trip.hourly_net_at(b, s, 1, 20), Trip.hourly_net(b, real, 1), 1e-9, "보조 트럭도 (직원 몫 뗀 내 돈)")
	check_eq(h.top_star, 19, "보조 트럭 상태 그대로")


func test_save() -> void:
	var bt := _tiered()
	var s := _game(17)
	s.truck(0).top_star = 21
	var sd: Dictionary = JSON.parse_string(JSON.stringify(Save.to_dict(s, 1_700_000_000)))
	check_eq(Save.from_dict(sd, bt)["state"].truck(0).top_star, 21, "저장 왕복")
	for c in [[null, 17], [3, 17], [99, bt.max_star], [25, 25]]:
		var dc := sd.duplicate(true)
		if c[0] == null:
			dc["trucks"][0].erase("top_star")
		else:
			dc["trucks"][0]["top_star"] = c[0]
		check_eq(Save.from_dict(dc, bt)["state"].truck(0).top_star, c[1], "저장 top_star %s → %s (형식 31까지 없음 = 지금 단계)" % c)
	var bad := sd.duplicate(true)
	bad["trucks"][0]["top_star"] = "+20"
	check_eq(Save.from_dict(bad, bt)["status"], Save.Status.BROKEN, "숫자가 아니면 깨진 저장")


func test_validate() -> void:
	check_eq(_errors_of(TIERS.duplicate(true)), "", "맞는 구간")
	check(_errors_of({ "star": 5 }).contains("engine.tiers"), "목록이 아님")
	check(_errors_of([{ "star": 10 }, { "star": 5 }]).contains("engine.tiers[1].star"), "단계가 오름차순이 아님")
	check(_errors_of([{ "star": 0 }]).contains("engine.tiers[0].star"), "+0 구간")
	check(_errors_of([{ "star": 31 }]).contains("engine.tiers[0].star"), "max_star 위")
	check(_errors_of([{ "star": 5, "speed": 1 }]).contains("모르는 덤"), "모르는 덤")
	check(_errors_of([{ "star": 5, "cargo": -1 }]).contains("engine.tiers[0].cargo"), "음수 덤")
	check(_errors_of([{ "star": 5, "enhance_cut": 1 }]).contains("engine.tiers[0].enhance_cut"), "강화비 100% 할인")
	check(_errors_of(["+5"]).contains("engine.tiers[0]"), "묶음이 아님")
