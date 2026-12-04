## v7a C1: 대리점 창업, 보조 트럭 + 직원 몫, 세금, 타이어·휠, 순위표, 오늘 집계, 퀘스트 3개, 저장 형식 10 (company.gd, trip.gd, save.gd)
extends "res://tests/test_base.gd"

const Balance = preload("res://scripts/core/balance.gd")
const Company = preload("res://scripts/core/company.gd")
const Depot = preload("res://scripts/core/depot.gd")
const Driver = preload("res://scripts/core/driver.gd")
const Economy = preload("res://scripts/core/economy.gd")
const Enhance = preload("res://scripts/core/enhance.gd")
const GameState = preload("res://scripts/core/game_state.gd")
const Master = preload("res://scripts/core/master.gd")
const Quest = preload("res://scripts/core/quest.gd")
const Save = preload("res://scripts/core/save.gd")
const Setting = preload("res://scripts/core/setting.gd")
const Trip = preload("res://scripts/core/trip.gd")
const TruckState = preload("res://scripts/core/truck_state.gd")

## 현지 시각 2026-11-16 월요일 0시 (1970-01-01 0시 현지부터 초)
const MON_1116 := 1794787200
const DAY := 86400
const RICH := 1_000_000_000_000

var b: Balance = Balance.from_dict(no_box(real_balance_dict()))   # v11 C18 상자 돈이 안 섞이게 (오래 돌리면 한도 넘침 → 돈)


func _rng(seed_value: int) -> RandomNumberGenerator:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	return rng


## 트럭 단계 목록대로 (첫 번째 = 내 트럭), 퀘스트는 다 끝냄 (보상 돈·경험치가 안 섞이게). agency면 대리점
func _game(stars: Array, agency: bool) -> GameState:
	var s := GameState.new_game()
	s.quest_index = Quest.count(b)
	if agency:
		s.company_stage = GameState.AGENCY
	s.truck(0).star = stars[0]
	for k in range(1, stars.size()):
		var t := TruckState.new()
		t.star = stars[k]
		s.trucks.append(t)
	return s


func _events(s: GameState, type: String) -> Array:
	return s.take_events().filter(func(e): return e["type"] == type)


func _total_xp(s: GameState) -> int:
	var sum := s.driver_xp
	for lv in range(1, s.driver_level):
		sum += Driver.xp_need(b, lv)
	return sum


## 트럭 i를 hours시간(1시간씩) 돌린 parcel·tip 이벤트
func _run(s: GameState, i: int, hours: int, rng: RandomNumberGenerator) -> Array:
	var out := []
	for h in hours:
		out.append_array(Trip.advance(s, b, i, 3600.0, rng).filter(func(e): return e["type"] == "parcel" or e["type"] == "tip"))
	return out


## json 값 = 지시서 "옮길 숫자"
func test_json_matches_spec() -> void:
	check(b.is_ok(), "진짜 balance.json에 문제가 있음: %s" % ", ".join(b.errors))
	check_eq(b.company_stages, PackedStringArray(["solo", "agency", "regional", "national", "global"]), "회사 단계")
	check_eq(b.tax_rates, PackedFloat64Array([0.0, 0.03, 0.05, 0.07, 0.10]), "세율표")
	check_eq([b.agency_price, b.staff_share, b.city_xp_per_parcel], [3000000, 0.3, 15], "창업 300만 (v11 C34: 시골 1위 무렵 40분치),  직원 몫 30%, 시내 경험치 15")
	check_eq(b.helper_prices, PackedInt64Array([350000000, 600000000, 900000000, 1300000000]), "보조 트럭 3.5억·6억·9억·13억 (v11 C9 안 D: 2장 1대, 3장 4대까지)")
	check_eq(b.chapters.map(func(c): return [c["id"], c["stage"], c["route"], c["helpers"], c["rivals"].size()]),
			[["rural", 0, "town", 0, 10], ["suburb", 1, "city", 1, 5], ["downtown", 2, "downtown", 4, 8]], "장 3개 (v11 C9 안 D, v11 C34 시골 라이벌 10곳)")
	check_eq(b.chapters[0]["rivals"], PackedFloat64Array([2520000, 3580000, 3980000, 4240000, 4510000, 4840000, 5260000, 5760000, 6060000, 7290000]),
			"시골 라이벌 10곳 (v11 C34: A 켜 둔 1.5~17.5시간 매출에 맞춤, v11 C36 순위 보상만큼 × 1.06, v11 C39 구간 보너스만큼 × 1.14, v11 C44 출력이 한 바퀴 전체에 × 1.3: 1위 = 729만)")
	check_eq(b.chapters[0]["rival_names"], PackedStringArray(range(10).map(func(k): return "RIVAL_%d" % k)), "시골 라이벌 이름 = 게시판 RIVAL_0~9")
	check_eq(b.chapters[1]["rivals"], PackedFloat64Array([56950000, 76730000, 91880000, 108110000, 126710000]),
			"주택가 라이벌 5곳 (v11 C34: 0.54 값 × 0.95, v11 C39 × 1.11, v11 C44 × 2.1, 만 원 단위)")
	check_eq(b.chapters[2]["rivals"], PackedFloat64Array([214940000, 242570000, 270210000, 390920000, 427160000, 459480000, 487690000, 515880000]),
			"도시 라이벌 8곳 (v11 C34: 0.54 값 × 0.98, v11 C36 × 1.05, v11 C39 × 1.16, v11 C44 × 2.45, v11 C58 덧 위 5곳 × 1.05, v11 C65 위 5곳 × 1.25, 만 원 단위)")
	check_eq([b.chapters[0]["rival_trucks"], b.chapters[1]["rival_trucks"], b.chapters[2]["rival_trucks"]],
			[PackedInt64Array([1, 1, 1, 1, 1, 1, 1, 1, 2, 2]), PackedInt64Array([1, 1, 1, 2, 2]), PackedInt64Array([1, 2, 2, 2, 3, 3, 4, 4])], "라이벌 트럭 수")
	check_eq(b.routes["downtown"]["price_mult"], 1.5, "도시 노선 단가 ×1.5 (주택가 ×1.2)")
	check_eq([Setting.unlock_star(b, "tire"), Setting.unlock_stage(b, "tire"), Setting.unlock_stage(b, "ecu")], [0, 1, 0], "타이어 = 대리점에 열림")
	check_eq(b.setting_parts["tire"]["options"], PackedStringArray(["speed", "fuel_cut", "maint_cut", "lost_find", "city_fare", "downtown_fare",
			"junk_ride", "junk_scent", "junk_cupholder", "junk_radio", "junk_gloss", "treasure"]), "타이어 옵션 (v11 C13: 분실물 발견·도시 운임·보물 사냥꾼)")
	check_eq([b.setting_options["maint_cut"]["kind"], b.setting_options["maint_cut"]["weight"], b.setting_options["maint_cut"]["values"]],
			["own", 10.0, PackedFloat64Array([0.18, 0.30, 0.45, 0.55, 0.60])], "정비비 감소 (v7-bal C4 시뮬)")
	var tail := []
	var at := Quest.index_of(b, "found_agency")
	for q in b.quests.slice(at, at + 3):
		tail.append([q["id"], q["kind"], q["target"], q["part"], q["xp"], q["money"]])
	check_eq(tail, [["found_agency", "agency", 1, "", 1000, 5000000], ["first_helper", "helpers", 1, "", 800, 3000000],
			["tire_first", "part_rolled", 1, "tire", 600, 2000000]], "퀘스트 끝 3개")


## company 숫자 검사: 틀리면 시작할 때 막힘
func test_bad_numbers() -> void:
	var helper_q: int = real_balance_dict()["quests"].map(func(q): return q["id"]).find("first_helper")   # 보조 트럭 퀘스트 (값 목록 수까지)
	var cases := [
		[func(d): d.erase("company"), "\"company\" 묶음이 없음"],
		[func(d): d["company"]["stages"] = ["agency", "solo"], "company.stages"],
		[func(d): d["company"]["tax_rates"] = [0.0, 0.03, 0.05, 0.07], "company.tax_rates 길이가 4개"],
		[func(d): d["company"]["tax_rates"] = [0.0, 0.05, 0.03, 0.07, 0.1], "company.tax_rates[2]"],
		[func(d): d["company"]["staff_share"] = 0.95, "staff_share + 가장 큰 세율"],
		[func(d): d["company"]["agency_price"] = -1, "company.agency_price = -1"],
		[func(d): d["company"]["helper_prices"] = [20000000, 5000000], "company.helper_prices[1]"],
		[func(d): d["company"]["chapters"][1]["rivals"] = [], "company.chapters[1].rivals = []"],
		[func(d): set_rivals(d, [9000000, 8000000]), "company.chapters[1].rivals[1]"],
		[func(d): d["company"]["chapters"][0]["rivals"] = [], "company.chapters[0].rivals = []"],   # v11 C34 시골도 라이벌 1곳 이상
		[func(d): d["company"]["chapters"][2]["stage"] = "national", "company.chapters[2].stage = national"],
		[func(d): d["company"]["chapters"][2]["route"] = "long", "company.chapters[2].route = long"],
		[func(d): d["company"]["chapters"][2]["helpers"] = 0, "company.chapters[2].helpers = 0"],
		[func(d): d["company"]["chapters"][1]["id"] = "downtown", "company.chapters[2].id = downtown"],
		[func(d): d["company"]["chapters"][1]["rival_names"].pop_back(), "company.chapters[1].rival_names"],
		[func(d): d["company"]["chapters"][1]["rival_trucks"] = [1, 1], "company.chapters[1].rival_trucks 길이"],
		[func(d): d["company"]["chapters"] = [d["company"]["chapters"][0]], "company.chapters 가"],
		[func(d): d["routes"].erase("downtown"), "routes.downtown 가 없거나"],
		[func(d): d["quests"][Quest.index_of(b, "downtown_first")]["target"] = 9, "quests[%d].target = 9" % Quest.index_of(b, "downtown_first")],
		[func(d): d["quests"][Quest.index_of(b, "suburb_first")]["part"] = "nowhere", "quests[%d].part = nowhere" % Quest.index_of(b, "suburb_first")],
		[func(d): d["quests"][Quest.index_of(b, "go_downtown")]["target"] = 4, "quests[%d].target = 4" % Quest.index_of(b, "go_downtown")],
		[func(d): d["company"]["city_xp_per_parcel"] = 1.5, "company.city_xp_per_parcel = 1.5"],
		[func(d): d["setting"]["parts"]["tire"]["unlock"] = "boss", "setting.parts.tire.unlock = boss"],
		[func(d): d["quests"][helper_q]["target"] = b.helper_prices.size() + 1, "quests[%d].target = %d" % [helper_q, b.helper_prices.size() + 1]],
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


## ① v11 C34 시골 1위 전엔 돈이 있어도 못 함 (까닭 rank1), 1위 뒤 돈이 모자라면 못 함 (money), 창업하면 돈 −창업 가격·단계 1·이벤트 한 번, 두 번 못 함 (founded)
func test_found_agency() -> void:
	var s := _game([0], false)
	var price := Company.agency_price(b)
	check_eq(price, 3000000, "창업 가격 (v11 C34 300만)")
	s.money = price * 10
	check_eq([Company.found_lock(b, s), Company.can_found(b, s), Company.found(b, s)], ["rank1", false, false], "시골 1위 전: 돈이 있어도 못 함")
	check_eq([s.money, Company.stage(s), s.take_events()], [price * 10, 0, []], "1위 전: 그대로")
	var d := real_balance_dict()
	set_rivals(d, [1.0, 2.0], 0)   # 시골 라이벌을 아주 작게 → 배송 한 번에 시골 1위
	var bt: Balance = Balance.from_dict(d)
	check(bt.is_ok(), "시험 json: %s" % [bt.errors])
	Trip.advance(s, bt, 0, 1.0, _rng(1))
	check_eq([s.chapter_firsts.has(1), _events(s, "chapter_first"), Company.rank(bt, s)], [true, [{ "type": "chapter_first", "chapter": 1 }], 1],
			"시골 1위: chapter_firsts[1] + 알림 (Trip.advance → check_first)")
	check_eq(Company.found_lock(b, s), "", "1위 기록은 진짜 json으로 순위가 밀려도 남음 → 창업 가능")
	s.money = price - 1
	check_eq(Company.found_lock(b, s), "money", "1위 뒤 1원 모자람")
	check(not Company.can_found(b, s), "1원 모자란데 창업 가능")
	check(not Company.found(b, s), "1원 모자란데 창업됨")
	check_eq([s.money, Company.stage(s), s.take_events()], [price - 1, 0, []], "못 했으면 그대로")
	s.money = price + 7
	check(Company.can_found(b, s), "돈이 되는데 창업 불가")
	check(Company.found(b, s), "창업 안 됨")
	check_eq([s.money, Company.stage(s)], [7, 1], "돈 −창업 가격, 단계 1")
	check_eq(s.take_events(), [{ "type": "agency_founded" }], "이벤트 한 번")
	s.money = price * 2
	check(not Company.can_found(b, s), "두 번째 창업 가능")
	check_eq(Company.found_lock(b, s), "founded", "창업 뒤 까닭")
	check(not Company.found(b, s), "두 번째 창업됨")
	check_eq([s.money, Company.stage(s), s.take_events()], [price * 2, 1, []], "두 번째: 그대로")


## ② 창업 전에는 보조 트럭·타이어·창고 Lv4 잠김, 뒤에는 열림
func test_locked_before_agency() -> void:
	var s := _game([30], false)
	s.money = RICH
	s.warehouse_level = 3
	check_eq(Company.helper_price(b, s), -1, "창업 전 보조 트럭 값")
	check(not Company.can_buy_helper(b, s) and not Company.buy_helper(b, s), "창업 전 보조 트럭 사짐")
	check_eq(s.trucks.size(), 1, "창업 전 트럭 수")
	check(not Setting.unlocked(b, s, 0, "tire"), "창업 전 타이어 열림 (+30이어도)")
	check_eq(Setting.block_reason(s, b, 0, "tire"), Setting.Block.LOCKED, "창업 전 타이어")
	check_eq(Setting.try_roll(s, b, 0, "tire", _rng(1)), { "ok": false }, "창업 전 타이어 돌려짐")
	check_eq([Depot.buyable_level(b, s, "warehouse"), Depot.price(b, s, "warehouse"), Depot.can_upgrade(b, s, "warehouse")], [3, 0, false],
			"창업 전 창고 Lv3까지")
	s.money = RICH + b.agency_price
	rural_first(s)
	check(Company.found(b, s), "창업 안 됨")
	check_eq(Company.helper_price(b, s), b.helper_prices[0], "창업 뒤 보조 트럭 값")
	check(Setting.unlocked(b, s, 0, "tire"), "창업 뒤 타이어 잠김")
	check_eq(Setting.block_reason(s, b, 0, "tire"), Setting.Block.NONE, "창업 뒤 타이어")
	check_eq([Depot.buyable_level(b, s, "warehouse"), Depot.price(b, s, "warehouse")], [4, 40000000], "창업 뒤 창고 Lv4 4,000만")
	check(Depot.upgrade(b, s, "warehouse"), "창고 Lv4 안 사짐")
	check_eq([s.warehouse_level, Depot.cap_hours(b, s)], [4, 12.0], "창고 Lv4 = 12시간")


## ③ 보조 트럭: 값 = json helper_prices, 장마다 살 수 있는 수까지 (v11 C9: 2장 1대, 3장 4대·값 목록 끝까지), 넘으면 −1, 새 트럭은 +0·세팅 없음
func test_buy_helpers() -> void:
	var s := _game([12], true)
	var p1: int = b.helper_prices[0]
	var p2: int = b.helper_prices[1]
	s.money = p1 - 1
	check(not Company.can_buy_helper(b, s) and not Company.buy_helper(b, s), "1원 모자란데 사짐")
	s.money = p1 + p2
	check(Company.buy_helper(b, s), "첫 보조 트럭 안 사짐")
	check_eq([s.money, s.trucks.size(), Company.helper_count(s), Company.helper_price(b, s), Company.helper_lock(b, s)],
			[p2, 2, 1, -1, "HELPER_LOCK_DOWNTOWN"], "2장 1대 뒤: 다음은 도시에서 열려요")
	check(not Company.buy_helper(b, s), "2장에서 2대째 사짐")
	s.company_stage = 2   # 3장 (도시)
	check_eq([Company.helper_price(b, s), Company.helper_lock(b, s)], [p2, ""], "3장: 둘째 값, 안 잠김")
	check(Company.buy_helper(b, s), "둘째 보조 트럭 안 사짐")
	var top: int = mini(b.helper_prices.size(), b.chapters[2]["helpers"])
	s.money = RICH
	while Company.helper_count(s) < top:
		check(Company.buy_helper(b, s), "%d호차 안 사짐" % (Company.helper_count(s) + 2))
	check_eq([Company.helper_price(b, s), Company.helper_lock(b, s), s.trucks.size()], [-1, "OFFICE_HELPER_FULL", top + 1], "다 사면 −1·더 살 수 없어요")
	var money := s.money
	check(not Company.can_buy_helper(b, s) and not Company.buy_helper(b, s), "다 샀는데 사짐")
	check_eq([s.money, s.trucks.size()], [money, top + 1], "다 산 뒤: 그대로")
	var solo := _game([12], false)
	check_eq([Company.helper_price(b, solo), Company.helper_lock(b, solo)], [-1, "HELPER_LOCK_SUBURB"], "개인 기사: 창업하면 열려요")
	check_eq(_events(s, "helper_bought").slice(0, 2), [{ "type": "helper_bought", "truck": 1 }, { "type": "helper_bought", "truck": 2 }], "이벤트")
	for k in [1, 2]:
		var t := s.truck(k)
		check_eq([t.star, t.settings, t.lap_cargo, t.success_count], [0, {}, 0, 0], "%d호차: +0·세팅 없음" % (k + 1))
	var rng := _rng(3)
	var paid := Trip.advance(s, b, 2, 3600.0, rng).filter(func(e): return e["type"] == "parcel")
	check(not paid.is_empty(), "새 트럭이 바로 안 달림")


## ④ 개인 기사: 세금 0, 내 돈 = 번 돈
func test_solo_no_tax() -> void:
	var s := _game([18], false)
	check_eq(Company.tax_rate(b, s), 0.0, "개인 기사 세율")
	var ev := _run(s, 0, 20, _rng(4))
	var gross := 0
	var bad := 0
	for e in ev:
		gross += e["gross"]
		if old_pay(e) != e["gross"]:
			bad += 1
	check_eq(bad, 0, "개인 기사 pay ≠ gross 인 이벤트 수")
	check_eq([net_money(s), s.today_sales, s.today_staff, s.today_tax], [gross, gross, 0, 0], "내 돈(돈 − 쌓인 기름값) = 번 돈, 직원 몫·세금 0")


## ⑤ 대리점 내 트럭: 내 돈 = 번 돈 − 3% (반올림한 세금)
func test_agency_my_truck_tax() -> void:
	var s := _game([18], true)
	s.rush_left = 20   # 급송 ×2 배송도 섞음
	s.weekly_done = true   # v11 C44 출력이 싣기·정차에도 들어 20시간이면 주간 목표(6만 건)를 넘어 보상 돈이 섞여서
	check_eq(Company.tax_rate(b, s), 0.03, "대리점 세율")
	var ev := _run(s, 0, 20, _rng(5))
	var gross := 0
	var bad := 0
	for e in ev:
		gross += e["gross"]
		if old_pay(e) != e["gross"] - roundi(e["gross"] * 0.03):
			bad += 1
	check_eq(bad, 0, "내 트럭 pay = 번 돈 − round(번 돈 × 3%%) 아닌 이벤트 수")
	check_eq([s.today_sales, s.today_staff, s.today_tax + net_money(s)], [gross, 0, gross], "직원 몫 0, 세금 + 내 돈(돈 − 쌓인 기름값) = 번 돈")
	note("내 트럭 +18 20시간: 번 돈 %d, 세금 %d (%.4f), 이벤트 %d개" % [gross, s.today_tax, float(s.today_tax) / gross, ev.size()])


## ⑥ 보조 트럭: 내 돈 = 번 돈 − 30% − 3%, 직원 몫·세금·내 돈의 합 = 번 돈 (1원도 안 틀림, 많이 돌려서)
func test_helper_staff_and_tax() -> void:
	var s := _game([0, 18, 15], true)
	s.weekly_done = true   # 시내에서 20시간 × 2대면 주간 목표(6만 건)를 넘어 보상 돈이 섞여서 (v7-bal C2)
	var ev := _run(s, 1, 20, _rng(6)) + _run(s, 2, 20, _rng(7))
	var gross := 0
	var bad := 0
	for e in ev:
		var g: int = e["gross"]
		gross += g
		if old_pay(e) != g - roundi(g * 0.3) - roundi(g * 0.03):
			bad += 1
	check_eq(bad, 0, "보조 트럭 pay = 번 돈 − round(30%%) − round(3%%) 아닌 이벤트 수")
	check_eq(s.today_sales, gross, "오늘 매출 = 번 돈 합")
	check_eq(s.today_staff + s.today_tax + net_money(s), gross, "직원 몫 + 세금 + 내 돈(돈 − 쌓인 기름값) = 번 돈")
	check_near(float(s.today_staff) / gross, 0.3, 0.001, "직원 몫 비율")
	check_near(float(s.today_tax) / gross, 0.03, 0.001, "세금 비율")
	# 번 돈 0~20만원 전부, 단계 0~4 세율, 내 트럭·보조 트럭: 합 = 번 돈, 음수 없음
	var wrong := 0
	for stage in b.tax_rates.size():
		s.company_stage = stage
		for g in range(0, 200001, 7):
			for i in [0, 1]:
				var parts: Array = Trip._split(b, s, i, g)
				var staff := roundi(g * 0.3) if i > 0 else 0
				if parts[0] + parts[1] + parts[2] != g or parts[2] < 0 or parts[0] != staff or parts[1] != roundi(g * b.tax_rates[stage]):
					wrong += 1
	check_eq(wrong, 0, "번 돈 0~20만 × 단계 5 × 트럭 2: 틀린 나누기 수")
	note("보조 트럭 2대 20시간: 번 돈 %d, 직원 몫 %d, 세금 %d, 내 돈 %d" % [gross, s.today_staff, s.today_tax, net_money(s)])


## ⑦ 꺼둔 동안도 같은 비율, 결과에 staff·tax
func test_offline_split() -> void:
	var s := _game([10, 15, 18], true)
	var rate := Depot.rate(b, s)
	var gs := []
	for i in 3:
		gs.append(floori(Trip.hourly_income(b, s, i) * 3.0 * rate))
	var r := Trip.apply_offline(s, b, 3 * 3600.0)
	var staff: int = roundi(gs[1] * 0.3) + roundi(gs[2] * 0.3)
	var tax: int = roundi(gs[0] * 0.03) + roundi(gs[1] * 0.03) + roundi(gs[2] * 0.03)
	var sales: int = gs[0] + gs[1] + gs[2]
	check_eq([r["staff"], r["tax"], r["money"]], [staff, tax, sales - staff - tax], "꺼둔 동안 직원 몫·세금·내 돈")
	check_eq(s.money, r["money"], "상태 돈 = 결과 money (떼고 난 내 돈)")
	check_eq([s.today_sales, s.today_staff, s.today_tax], [sales, staff, tax], "오늘 집계에 들어감")
	check_near(float(r["staff"]) / (gs[1] + gs[2]), 0.3, 0.001, "꺼둔 동안 직원 몫 비율")
	check_near(float(r["tax"]) / sales, 0.03, 0.001, "꺼둔 동안 세금 비율")
	var solo := _game([10, 15], false)   # 개인 기사(세금 0)여도 보조 트럭 몫은 뗌
	var r2 := Trip.apply_offline(solo, b, 3 * 3600.0)
	check_eq(r2["tax"], 0, "개인 기사 꺼둔 동안 세금 0")
	note("대리점 3대 3시간: 번 돈 %d → 직원 몫 %d, 세금 %d, 내 돈 %d" % [sales, staff, tax, r["money"]])


## ⑧ hourly_net = 오래 돌린 내 돈 1% 안 (트럭 3대). hourly_sales = 모든 트럭 hourly_income 합
func test_hourly_net() -> void:
	var s := _game([5, 12, 18], true)
	s.weekly_done = true   # 100시간이면 주간 목표 보상 돈(하루치)이 섞여서 (v7-bal)
	var rng := _rng(8)
	var hours := 100
	var sales := 0.0
	for i in 3:
		var before := net_money(s)
		_run(s, i, hours, rng)
		var per_hour := float(net_money(s) - before) / hours
		var net := Trip.hourly_net(b, s, i)
		check_near(per_hour, net, net * 0.01, "트럭 %d (+%d) %d시간 내 돈 / 시간 vs hourly_net" % [i, s.truck(i).star, hours])
		check(net < Trip.hourly_income(b, s, i), "트럭 %d: hourly_net이 hourly_income보다 작지 않음" % i)
		note("트럭 %d +%d: 시간당 번 돈 %.0f, hourly_net %.0f, 돌린 내 돈 %.0f" % [i, s.truck(i).star, Trip.hourly_income(b, s, i), net, per_hour])
		sales += Trip.hourly_income(b, s, i)
	check_near(Company.hourly_sales(b, s), sales, 1e-6, "hourly_sales = hourly_income 합 (떼기 전)")
	var solo := _game([12], false)
	check_near(Trip.hourly_net(b, solo, 0), Trip.hourly_income(b, solo, 0), 1e-9, "개인 기사 hourly_net = hourly_income")


## C3: Company.hourly_net = 모든 트럭 hourly_net 합 (개인 기사면 트럭 0 것), 오래 돌린 내 돈과 1% 안
func test_company_hourly_net() -> void:
	var solo := _game([12], false)
	check_eq(Company.hourly_net(b, solo), Trip.hourly_net(b, solo, 0), "개인 기사 = 트럭 0 hourly_net")
	var s := _game([5, 12, 18], true)
	var sum := Trip.hourly_net(b, s, 0) + Trip.hourly_net(b, s, 1) + Trip.hourly_net(b, s, 2)
	check_near(Company.hourly_net(b, s), sum, 1e-6, "대리점 3대 = 세 값의 합")
	s.weekly_done = true   # 주간 목표 보상 돈이 안 섞이게 (v7-bal)
	var hours := 100
	var rng := _rng(15)
	for i in 3:
		_run(s, i, hours, rng)
	var per_hour := float(net_money(s)) / hours
	check_near(per_hour, sum, sum * 0.01, "3대 %d시간 내 돈 / 시간 vs Company.hourly_net" % hours)
	note("대리점 3대 [+5, +12, +18]: Company.hourly_net %.0f, 돌린 내 돈 %.0f" % [sum, per_hour])


## ⑨ 오늘 집계: 켜 둔·꺼둔 돈이 들어가고 날짜가 바뀌면 0
func test_today() -> void:
	var s := _game([9, 9], true)
	var rng := _rng(9)
	Master.tick(s, b, MON_1116 + 3600, rng)
	check_eq(Company.today(s), { "sales": 0, "staff": 0, "tax": 0, "profit": 0, "contract": 0 }, "처음 0")
	var ev := _run(s, 0, 1, rng) + _run(s, 1, 1, rng)
	var gross := 0
	for e in ev:
		gross += e["gross"]
	var t := Company.today(s)
	check_eq([t["sales"], t["profit"]], [gross, net_money(s)], "켜 둔 동안: 매출 = 번 돈, 순이익 = 들어온 내 돈 − 쌓인 기름값")
	check_eq(t["sales"] - t["staff"] - t["tax"], t["profit"], "순이익 = 매출 − 직원 몫 − 세금")
	check(t["staff"] > 0 and t["tax"] > 0, "직원 몫·세금이 0: %s" % [t])
	var r := Trip.apply_offline(s, b, 2 * 3600.0)
	var t2 := Company.today(s)
	check_eq([t2["sales"], t2["staff"], t2["tax"], t2["profit"]],
			[t["sales"] + r["money"] + r["staff"] + r["tax"], t["staff"] + r["staff"], t["tax"] + r["tax"], t["profit"] + r["money"]],
			"꺼둔 동안 번 것이 더해짐")
	Master.tick(s, b, MON_1116 + DAY - 1, rng)
	check_eq(Company.today(s), t2, "같은 날 23:59:59: 그대로")
	Master.tick(s, b, MON_1116 + DAY, rng)
	check_eq(Company.today(s), { "sales": 0, "staff": 0, "tax": 0, "profit": 0, "contract": 0 }, "다음 날 0시: 0")
	# 새 게임·옛 저장(날짜 모름): 첫 tick 전에 번 것은 그날 것으로 남음
	var fresh := _game([0], false)
	_run(fresh, 0, 1, rng)
	var before := Company.today(fresh)
	Master.tick(fresh, b, MON_1116, rng)
	check(before["sales"] > 0 and Company.today(fresh) == before, "날짜 모름 → 첫 tick에서 0이 됨")


## ⑩ 순위: 매출이 라이벌 사이면 그 순위, next_gap 맞음, 전부 넘으면 1위·이벤트 한 번
func test_rank() -> void:
	var solo := _game([0], false)
	var rural: PackedFloat64Array = b.chapters[0]["rivals"]
	var solo_sales := Company.hourly_sales(b, solo)
	check(solo_sales < rural[0], "시험 준비: +0 매출 < 시골 꼴찌 라이벌")
	check_eq([Company.rank(b, solo), Company.next_gap(b, solo), Company.rival_sales(b, solo)], [rural.size() + 1, rural[0] - solo_sales, rural],
			"v11 C34 시골 +0: 꼴찌 (11위), 첫 라이벌까지, 장 시작 주를 모르면 json 그대로")
	var s := _game([10], true)
	var mine := Company.hourly_sales(b, s)
	var n: int = b.chapters[1]["rivals"].size()
	check_eq([Company.rank(b, s), Company.next_gap(b, s)], [n + 1, b.chapters[1]["rivals"][0] - mine], "진짜 json +10 1대: 꼴찌, 첫 라이벌까지")
	var d := real_balance_dict()
	set_rivals(d, [mine * 0.5, mine * 0.9, mine, mine * 1.1, mine * 2.0, mine * 3.0])
	var b2: Balance = Balance.from_dict(d)
	check(b2.is_ok(), "시험 json: %s" % [b2.errors])
	check_eq(Company.rank(b2, s), 4, "라이벌 셋이 위 (같은 매출은 내가 앞)")
	check_near(Company.next_gap(b2, s), mine * 0.1, 1e-6, "다음 순위까지 = 1.1배 라이벌 − 나")
	Trip.advance(s, b2, 0, 1.0, _rng(10))
	check(not s.rank_first_done and _events(s, "rank_first").is_empty(), "4위인데 1위 이벤트")
	set_rivals(d, [mine * 0.5, mine * 0.99])
	var b3: Balance = Balance.from_dict(d)
	check_eq([Company.rank(b3, s), Company.next_gap(b3, s)], [1, 0.0], "전부 넘으면 1위, gap 0")
	var solo3 := _game([10], false)
	Trip.advance(solo3, b3, 0, 1.0, _rng(10))
	check(_events(solo3, "rank_first").is_empty() and not solo3.chapter_firsts.has(1), "시골은 시골 라이벌로 (주택가 라이벌을 넘어도 시골 1위 아님)")
	Trip.advance(s, b3, 0, 1.0, _rng(11))
	check_eq([_events(s, "rank_first").size(), s.rank_first_done], [1, true], "1위 이벤트 한 번")
	Trip.advance(s, b3, 0, 1.0, _rng(12))
	check(_events(s, "rank_first").is_empty(), "1위 이벤트 두 번")


## ⑪ 타이어 정비비 감소가 1건 돈에 반영, 기름값 절감과 합쳐 60% 상한
func test_tire_maint_cut() -> void:
	var s := _game([0], true)
	var u := roundi(2500 * b.routes["city"]["price_mult"])   # 대리점 = 시내 단가 (v7-bal C2)
	var fuel := roundi(u * 0.2)
	check_eq(Trip.parcel_pay(b, s, 0), u - fuel - roundi(u * 0.05), "세팅 없음 1건 돈")
	var tire := s.truck(0).part("tire")
	tire["lines"] = ["maint_cut"]
	check_eq(Trip.parcel_pay(b, s, 0), u - fuel - roundi(u * 0.05 * (1.0 - 0.18)), "순정 정비비 감소 18% (v7-bal C4)")
	tire["grade"] = 4
	check_eq(Trip.parcel_pay(b, s, 0), u - fuel - roundi(u * 0.05 * (1.0 - 0.6)), "프로토타입 정비비 감소 60%")
	var box := s.truck(0).part("cargo_box")
	box["grade"] = 4
	box["lines"] = ["fuel_cut", "fuel_cut", "fuel_cut"]   # 기름값 절감 135%
	tire["lines"] = ["maint_cut", "maint_cut", "maint_cut"]   # 정비비 감소 180%
	check_eq(Trip.parcel_pay(b, s, 0), u - roundi(u * 0.2 * 0.4) - roundi(u * 0.05 * 0.4), "각자 60%에서 자름 (v7-bal: 합쳐서 자르지 않음)")
	check(Setting.option_chances(b, "tire", 0).has("maint_cut"), "타이어에서 정비비 감소가 안 뜸")
	check(not Setting.option_chances(b, "cargo_box", 4).has("maint_cut"), "적재함에서 정비비 감소가 뜸")
	# 진짜로 돌려서 정비비 감소 줄이 나옴 (가중치 10 / 합 90)
	var rs := _game([0], true)
	rs.money = RICH
	var rng := _rng(11)
	var hits := 0
	for k in 2000:
		Setting.try_roll(rs, b, 0, "tire", rng)
		var lines: Array = rs.truck(0).part("tire")["pending"]["lines"]
		hits += lines.filter(func(l): return Setting.line_option(l) == "maint_cut").size()
		Setting.choose(rs, 0, "tire", false)
	check(hits > 0, "타이어 2000번 돌려도 정비비 감소 없음")
	note("타이어 2000번: 정비비 감소 줄 %d개" % hits)


## ⑫ 시내 경험치 15(내 트럭), 보조 트럭 배송 경험치 0, 능력치·급송은 내 트럭만
func test_xp_abilities_rush_my_truck_only() -> void:
	var rng := _rng(12)
	for agency in [false, true]:
		var s := _game([0, 0], agency)
		var xp0 := _total_xp(s)
		var n0 := _run(s, 0, 1, rng).filter(func(e): return e["type"] == "parcel").size()
		check_eq(_total_xp(s) - xp0, n0 * (15 if agency else 10), "%s 내 트럭 배송 경험치" % ("대리점" if agency else "개인 기사"))
		var xp1 := _total_xp(s)
		var n1 := _run(s, 1, 1, rng).filter(func(e): return e["type"] == "parcel").size()
		check(n1 > 0, "보조 트럭이 안 달림")
		check_eq(_total_xp(s), xp1, "보조 트럭 배송 경험치 0")
	# 꺼둔 동안 경험치(노하우)도 시내 경험치
	var off := _game([0], true)
	off.ability_points = 59
	off.abilities = { "knowhow": 20 }
	var r := Trip.apply_offline(off, b, 3 * 3600.0)
	check_eq(r["xp"], floori(r["parcels"] * 15 * 0.5 + 1e-9), "꺼둔 동안 경험치 = 배송 × 15 × 노하우 50%")
	# 능력치: 보조 트럭에는 안 들어감
	var s2 := _game([10, 10], true)
	var plain := _game([10, 10], true)
	s2.ability_points = 59
	s2.abilities = { "nego": 20, "kind": 30, "unload": 9 }
	check_eq([Trip.parcel_pay(b, s2, 1), Trip.tip_chance(b, s2, 1)], [Trip.parcel_pay(b, plain, 1), b.tip_base_chance], "보조 트럭 협상·친절 없음")
	check_near(Trip.hourly_income(b, s2, 1), Trip.hourly_income(b, plain, 1), 1e-9, "보조 트럭 시간당 = 능력치 없는 트럭")
	check(Trip.parcel_pay(b, s2, 0) > Trip.parcel_pay(b, plain, 0), "내 트럭에 협상이 안 들어감")
	# 급송: 보조 트럭 배송은 급송 아님, 건수 안 줄어듦
	s2.rush_left = 20
	var e1 := _run(s2, 1, 1, rng).filter(func(e): return e["type"] == "parcel")
	check(e1.all(func(e): return not e["rush"]) and s2.rush_left == 20, "보조 트럭 배송이 급송이 됨")
	var e0 := Trip.advance(s2, b, 0, 3600.0, rng).filter(func(e): return e["type"] == "parcel" and e["rush"])
	check_eq([e0.size(), s2.rush_left], [20, 0], "내 트럭이 급송 20건")


## ⑬ 보조 트럭도 강화·세팅·보험·대형·VIP 됨
func test_helper_enhance_setting_insure_kinds() -> void:
	var s := _game([3, 0], true)
	s.money = RICH
	var rng := _rng(13)
	var tries := 0
	while s.truck(1).star < 3 and tries < 200:
		var out := Enhance.try_enhance(s, b, 1, rng)
		check(out["result"] != Enhance.Result.BLOCKED, "2호차 강화가 막힘")
		tries += 1
	check_eq([s.truck(1).star, s.truck(0).star], [3, 3], "2호차 +3까지, 내 트럭은 그대로")
	check_eq(s.truck(1).success_count + s.truck(1).fail_count, tries, "2호차 통계")
	for part in ["cargo_box", "tire"]:
		check_eq(Setting.try_roll(s, b, 1, part, rng)["ok"], true, "2호차 %s 돌리기" % part)
		Setting.choose(s, 1, part, true)
		check(not s.truck(1).part(part)["lines"].is_empty(), "2호차 %s 줄이 없음" % part)
	check(not s.truck(0).settings.has("tire"), "2호차 세팅이 내 트럭에 들어감")
	# v11 C54 보험사 수리: +20 2호차, 스위치를 켜도 스페어는 필요. 퍼지면 수리비를 내고 +20 그대로 (2호차도)
	s.truck(1).star = 20
	s.spares = 0
	check_eq(Enhance.block_reason(s, b, 1), Enhance.Block.NO_SPARE, "스페어 필요")
	s.visitor_today = "insurer"   # 보험사가 온 날 (Visitor.tick이 채우는 칸)
	s.visitor_day = 20408
	check(Enhance.set_repair_on(s, true), "보험사 날 수리 스위치 켬")
	s.spares = 1
	var fixed := 0
	for k in 400:
		s.truck(1).star = 20
		var m0 := s.money
		var out := Enhance.try_enhance(s, b, 1, rng)
		check(out["result"] != Enhance.Result.DESTROY and out["result"] != Enhance.Result.BLOCKED, "수리 켜짐인데 퍼지거나 막힘: %s" % [out])
		if out["insured"]:
			fixed += 1
			check_eq([s.truck(1).star, m0 - s.money, s.spares], [20, Economy.enhance_cost(b, 20, s, s.truck(1)) + Economy.repair_cost(b, 20), 1], "2호차 수리: 강화비 + 수리비")
	check(fixed > 0, "400번에 수리가 한 번도 없음")
	# 대형·VIP: +18 2호차
	s.truck(1).star = 18
	var kinds := {}
	for e in _run(s, 1, 10, rng):
		if e["type"] == "parcel":
			kinds[e["kind"]] = kinds.get(e["kind"], 0) + 1
	check(kinds.get("large", 0) > 0 and kinds.get("vip", 0) > 0, "+18 2호차에 대형·VIP 없음: %s" % [kinds])
	note("+18 2호차 10시간 배송 종류: %s" % [kinds])


## ⑭ 퀘스트 3개: 대리점 창업, 보조 트럭 1대 사기, 타이어·휠 처음 돌리기
func test_quests() -> void:
	var s := GameState.new_game()
	s.quest_index = Quest.index_of(b, "found_agency")
	s.money = b.agency_price
	check_eq([Quest.current(b, s)["id"], Quest.progress(b, s)], ["found_agency", [0, 1]], "창업 전")
	check(not Quest.check(s, b), "창업 전에 끝남")
	rural_first(s)
	Company.found(b, s)
	check(Quest.check(s, b), "창업했는데 안 끝남")
	check_eq(s.money, 5000000, "창업 퀘스트 보상 500만")
	check_eq([Quest.current(b, s)["id"], Quest.progress(b, s)], ["first_helper", [0, 1]], "보조 트럭 전")
	check(not Quest.check(s, b), "보조 트럭 전에 끝남")
	s.money += b.helper_prices[0]   # v9 C3: 보조 트럭 값(8,000만)이 창업 퀘스트 보상보다 큼
	Company.buy_helper(b, s)
	check(Quest.check(s, b), "보조 트럭 샀는데 안 끝남")
	check_eq(s.money, 5000000 + 3000000, "보조 트럭 퀘스트 보상 300만")
	check_eq([Quest.current(b, s)["id"], Quest.progress(b, s)], ["tire_first", [0, 1]], "타이어 전")
	Setting.try_roll(s, b, 1, "cargo_box", _rng(14))
	check(not Quest.check(s, b), "적재함 돌렸는데 타이어 퀘스트가 끝남")
	check(Setting.try_roll(s, b, 0, "tire", _rng(14))["ok"], "타이어 안 돌려짐")
	check(Quest.check(s, b), "타이어 돌렸는데 안 끝남")
	check_eq(Quest.current(b, s)["id"], "turbo_first", "다음은 터보 퀘스트 (v11 C15: 장거리 의뢰는 맨 끝)")
	var done := _events(s, "quest_done").map(func(e): return [e["id"], e["xp"], e["money"]])
	check_eq(done, [["found_agency", 1000, 5000000], ["first_helper", 800, 3000000], ["tire_first", 600, 2000000]], "알림")


## ⑮ 저장 (트럭 3대·회사·오늘 집계), 옛 형식 읽힘, 범위 밖은 자름
func test_save() -> void:
	var s := _game([18, 5, 0], true)
	s.truck(1).part("tire")["lines"] = ["maint_cut"]
	s.truck(1).part("tire")["grade"] = 0
	s.today_day = 20408
	s.today_sales = 123456
	s.today_staff = 30000
	s.today_tax = 3700
	s.rank_first_done = true
	var d: Dictionary = JSON.parse_string(JSON.stringify(Save.to_dict(s, 1794000000)))   # 파일처럼 글자로 한 번
	check_eq(d["version"], Save.FORMAT_VERSION, "지금 저장 형식")
	var r := Save.from_dict(d, b)
	check_eq(r["status"], Save.Status.OK, "읽힘 (%s)" % r["error"])
	var got: GameState = r["state"]
	check_eq([got.company_stage, got.today_day, got.today_sales, got.today_staff, got.today_tax, got.rank_first_done],
			[1, 20408, 123456, 30000, 3700, true], "회사·오늘 집계·1위")
	check_eq(got.trucks.map(func(t): return t.star), [18, 5, 0], "트럭 3대")
	check_eq(got.truck(1).part("tire")["lines"], [{ "option": "maint_cut", "grade": 0 }], "2호차 타이어 줄 (옛 글자 줄 → 부품 등급 줄)")
	check_eq(Company.today(got), Company.today(s), "today 같음")
	# 형식 9 (회사 칸 없음) → 개인 기사·0·날짜 모름
	var d9 := d.duplicate(true)
	for key in Save.COMPANY_FIELDS:
		d9.erase(key)
	d9["version"] = 9
	var r9 := Save.from_dict(d9, b)
	check_eq(r9["status"], Save.Status.OK, "형식 9 읽힘 (%s)" % r9["error"])
	var g9: GameState = r9["state"]
	check_eq([g9.company_stage, g9.today_day, g9.today_sales, g9.rank_first_done, g9.trucks.size()], [0, -1, 0, false, 3], "형식 9: 처음 값")
	# 범위 밖은 자름
	var dc := d.duplicate(true)
	dc["company_stage"] = 7
	dc["today_sales"] = -5
	dc["trucks"] = dc["trucks"] + dc["trucks"]
	var rc := Save.from_dict(dc, b)
	var gc: GameState = rc["state"]
	check_eq([gc.company_stage, gc.today_sales, gc.trucks.size()], [b.chapters.size() - 1, 0, mini(6, 1 + b.helper_prices.size())],
			"단계 7 → 마지막 장, 음수 → 0, 트럭 6 → 1 + 값 목록까지")
	dc["company_stage"] = -2
	check_eq(Save.from_dict(dc, b)["state"].company_stage, 0, "단계 −2 → 0")
	for bad in [["company_stage", "agency"], ["today_tax", null], ["rank_first_done", 1]]:
		var db := d.duplicate(true)
		db[bad[0]] = bad[1]
		check_eq(Save.from_dict(db, b)["status"], Save.Status.BROKEN, "%s = %s 를 못 걸러냄" % bad)


## ⑮ v11 C8/C9 엔딩 (Company.ending): 마지막 장(3장) 1위 전엔 지금 값·오늘까지 지난 날, 마지막 장 1위가 된 순간 값을 남김 (라이벌이 다시 앞서도 그대로).
##    시작 날 = 처음 Master.tick 날. 저장 형식 19: 왕복, 옛 저장(17) = 처음 값, 숫자가 아니면 깨진 저장
func test_ending() -> void:
	var s := _game([10], true)
	var t0 := 20000 * DAY + 9 * 3600
	Master.tick(s, b, t0, _rng(1))
	Master.tick(s, b, t0 + 5 * DAY, _rng(1))
	check_eq(s.start_day, 20000, "처음 tick 날 = 시작 날 (뒤 tick이 안 바꿈)")
	var e := Company.ending(s, b)
	check_eq([e["chapter"], e["final_chapter"], e["done"], e["days"]], [2, 3, false, 5], "1위 전: 2장, 마지막 3장, 아직, 5일 지남")
	check_near(e["my_sales"], Company.hourly_sales(b, s), 1e-6, "1위 전 내 매출 = 지금")
	check_near(e["top_rival_sales"], Company.rival_sales(b, s)[-1], 1e-6, "1위 전 라이벌 = 지금 가장 큰 라이벌")
	var mine := Company.hourly_sales(b, s)
	var d := real_balance_dict()
	set_rivals(d, [mine * 0.5, mine * 0.99])
	set_rivals(d, [mine * 0.6, mine * 0.98], 2)
	var b3: Balance = Balance.from_dict(d)
	check(b3.is_ok(), "시험 json: %s" % [b3.errors])
	Trip.advance(s, b3, 0, 1.0, _rng(2))
	check_eq([s.chapter_firsts.keys(), Company.ending(s, b3)["done"]], [[2], false], "2장 1위는 엔딩이 아님")
	s.take_events()
	check(Company.advance(b3, s), "도시 진출")
	Master.tick(s, b, t0 + 7 * DAY, _rng(1))
	Trip.advance(s, b3, 0, 1.0, _rng(2))
	var top3: float = Company.rival_sales(b3, s)[-1]
	check_eq([s.chapter_firsts.has(3), int(s.chapter_firsts[3]["day"]) if s.chapter_firsts.has(3) else -9], [true, 20007], "3장 1위가 된 날")
	e = Company.ending(s, b3)
	check_eq([e["chapter"], e["done"], e["days"]], [3, true, 7], "3장 1위: 끝, 7일 걸림")
	var snap: Dictionary = s.chapter_firsts.get(3, {})
	check_near(e["my_sales"], snap.get("sales", -1.0), 1e-6, "그 순간 내 매출")
	check_near(e["top_rival_sales"], top3, 1e-6, "그 순간 넘어선 라이벌")
	Master.tick(s, b, t0 + 40 * DAY, _rng(3))
	e = Company.ending(s, b)
	check(Company.rank(b, s) > 1, "진짜 json으로는 다시 뒤 (시험 준비)")
	check_eq([e["done"], e["days"], e["my_sales"], e["top_rival_sales"]], [true, 7, snap.get("sales"), snap.get("rival")], "그 뒤엔 그대로 (40일 뒤, 라이벌이 다시 앞서도)")
	var sd: Dictionary = JSON.parse_string(JSON.stringify(Save.to_dict(s, 1_700_000_000), "", false, true))   # write_file처럼 소수 전부
	var r := Save.from_dict(sd, b)
	check_eq(r["status"], Save.Status.OK, "읽기 (%s)" % r["error"])
	var t: GameState = r["state"]
	check_eq([t.start_day, t.chapter_firsts.keys(), t.company_stage, t.chapter_week], [20000, [2, 3], 2, s.chapter_week], "저장 왕복 (장 시작 주)")
	s.chapter_firsts[1] = { "day": 19990, "sales": 4.0, "rival": 3.0 }   # v11 C34 시골 1위도 남음 (형식 그대로)
	t = Save.from_dict(JSON.parse_string(JSON.stringify(Save.to_dict(s, 1_700_000_000), "", false, true)), b)["state"]
	check_eq([t.chapter_firsts.size(), t.chapter_firsts.get(1)], [3, { "day": 19990, "sales": 4.0, "rival": 3.0 }], "저장 왕복: 시골 1위도 남음 (v11 C34, 장 1·2·3)")
	for k in [2, 3]:   # JSON 왕복은 마지막 자리가 다를 수 있음
		check_eq(t.chapter_firsts.get(k, {}).get("day"), s.chapter_firsts[k]["day"], "%d장 1위 날 왕복" % k)
		check_near(t.chapter_firsts.get(k, {}).get("sales", -1.0), s.chapter_firsts[k]["sales"], 1e-6, "%d장 1위 내 매출 왕복" % k)
		check_near(t.chapter_firsts.get(k, {}).get("rival", -1.0), s.chapter_firsts[k]["rival"], 1e-6, "%d장 1위 라이벌 왕복" % k)
	var old := sd.duplicate(true)
	old.erase("start_day")
	old.erase("chapter_firsts")
	old["rank_first_done"] = false
	old["version"] = 17.0
	var to: GameState = Save.from_dict(old, b)["state"]
	check_eq([to.start_day, to.chapter_firsts], [-1, {}], "옛 저장 = 처음 값")
	var bad := sd.duplicate(true)
	bad["chapter_firsts"]["3"]["sales"] = -5.0
	bad["chapter_firsts"]["9"] = { "day": 1, "sales": 1.0, "rival": 1.0 }
	check_eq(Save.from_dict(bad, b)["state"].chapter_firsts.keys(), [2, 3], "모르는 장 9는 버림")
	check_eq(Save.from_dict(bad, b)["state"].chapter_firsts[3]["sales"], 0.0, "음수 매출 → 0")
	bad["chapter_firsts"]["3"]["day"] = "어제"
	check_eq(Save.from_dict(bad, b)["status"], Save.Status.BROKEN, "숫자가 아니면 깨진 저장")
	bad["start_day"] = "어제"
	check_eq(Save.from_dict(bad, b)["status"], Save.Status.BROKEN, "시작 날이 숫자가 아니면 깨진 저장")


## ⑯ v11 C9 장: 장 번호·id·노선·세금·라이벌·이름, 1위 → [도시 진출] → 도시 라이벌(그 주부터 다시 자람), 마지막 장은 더 못 넘어감, 할 일 "rank"·"chapter"
func test_chapters() -> void:
	var s := _game([10], false)
	var mine0 := Company.hourly_sales(b, s)
	var above := Array(b.chapters[0]["rivals"]).filter(func(r): return r > mine0).size()
	check_eq([Company.chapter(s), Company.chapter_id(b, s), Trip.route_id(s, 0, b), Company.rival_sales(b, s).size(), Company.rank(b, s),
			Company.rival_names(b, s), Company.can_advance(b, s)], [1, "rural", "town", 10, above + 1, Array(b.chapters[0]["rival_names"]), false],
			"1장: 시골, 라이벌 10곳 (v11 C34), [도시 진출]은 없음 (2장은 창업)")
	s.money = b.agency_price
	Master.tick(s, b, MON_1116 + 60, _rng(1))
	check_eq(s.chapter_week, s.weekly_week, "v11 C34 새 게임: 첫 tick 주 = 1장 시작 주")
	check_near(Company.rival_sales(b, s)[9], b.chapters[0]["rivals"][9] / pow(1.0 + b.rival_growth, b.rival_growth_weeks), 1e-6,
			"시골 라이벌도 시작 주에 낮게 (자람 규칙 같음)")
	check(not Company.found(b, s), "시골 1위 전 창업")
	rural_first(s)
	check(Company.found(b, s), "창업")
	var w0 := s.weekly_week
	check_eq([Company.chapter(s), Company.chapter_id(b, s), Trip.route_id(s, 0, b), Trip.route_id(s, 0), s.chapter_week, Company.tax_rate(b, s)],
			[2, "suburb", "city", "city", w0, 0.03], "2장: 주택가, 그 주 시작, 세금 3%")
	check_eq([Company.rival_names(b, s), Company.rival_trucks(b, s), Company.rival_trucks(b).slice(0, b.chapters[1]["rival_trucks"].size())],
			[Array(b.chapters[1]["rival_names"]), Array(b.chapters[1]["rival_trucks"]), Array(b.chapters[1]["rival_trucks"])], "2장 라이벌 이름·트럭 (state 없으면 앞은 2장)")
	check(not Company.can_advance(b, s) and not Company.advance(b, s), "1위 전 도시 진출")
	var mine := Company.hourly_sales(b, s)
	var d := real_balance_dict()
	set_rivals(d, [mine * 0.5, mine * 2.0, mine * 3.0])
	set_rivals(d, [mine * 0.7, mine * 0.8, mine * 5.0], 2)
	var bt: Balance = Balance.from_dict(d)
	check(bt.is_ok(), "시험 json: %s" % [bt.errors])
	var q := { "kind": "rank", "part": "suburb" }
	check_eq([Quest.value_of(s, q, bt), Quest.value_of(s, { "kind": "rank", "part": "downtown" }, bt), Quest.value_of(s, { "kind": "chapter" })],
			[1, 0, 2], "할 일 값: 주택가 1곳 앞지름, 도시 0, 2장")
	s.take_events()
	set_rivals(d, [mine * 0.5, mine * 0.9, mine * 0.95])
	bt = Balance.from_dict(d)
	Trip.advance(s, bt, 0, 1.0, _rng(2))
	var ev := s.take_events().filter(func(x): return x["type"] in ["chapter_first", "rank_first"])
	check_eq(ev, [{ "type": "chapter_first", "chapter": 2 }, { "type": "rank_first" }], "2장 처음 1위 알림 + 처음 1위 알림")
	check_eq([s.rank_first_done, Company.can_advance(bt, s), Quest.value_of(s, q, bt)], [true, true, 3], "1위 → 도시 진출 가능, 할 일 값 전부")
	Trip.advance(s, bt, 0, 1.0, _rng(3))
	check(s.take_events().filter(func(x): return x["type"] in ["chapter_first", "rank_first"]).is_empty(), "1위 알림 두 번")
	var money := s.money
	check(Company.advance(bt, s), "도시 진출")
	check_eq(s.take_events().filter(func(x): return x["type"] == "chapter_advance"), [{ "type": "chapter_advance", "chapter": 3 }], "진출 알림")
	check_eq([s.money, Company.chapter(s), Company.chapter_id(bt, s), Trip.route_id(s, 0, bt), Trip.route_id(s, 0), s.chapter_week, Company.tax_rate(bt, s)],
			[money, 3, "downtown", "downtown", "city", w0, 0.05], "3장: 돈 그대로, 도시 노선 (b 없으면 옛 city), 세금 5%")
	check_near(Company.rival_sales(bt, s)[2], mine * 5.0 / pow(1.0 + bt.rival_growth, bt.rival_growth_weeks), 1e-3, "도시 라이벌: 진출한 주에 낮게 시작")
	check_eq([Company.rank(bt, s), Quest.value_of(s, q, bt), Quest.value_of(s, { "kind": "chapter" })], [2, 3, 3], "도시 2위, 지난 장 할 일은 전부, 3장")
	check(not Company.can_advance(bt, s), "3장 1위 전 진출")
	var down_hour := Trip.hourly_income(b, s, 0)
	s.company_stage = 1
	var city_hour := Trip.hourly_income(b, s, 0)
	s.company_stage = 2
	check_near(down_hour / city_hour, b.routes["downtown"]["price_mult"] / b.routes["city"]["price_mult"], 0.02, "도시 시간당 ÷ 주택가 ≈ 단가 배수 비")
	set_rivals(d, [mine * 0.7, mine * 0.8, mine * 0.9], 2)
	bt = Balance.from_dict(d)
	Trip.advance(s, bt, 0, 1.0, _rng(4))
	check_eq(s.take_events().filter(func(x): return x["type"] in ["chapter_first", "rank_first"]), [{ "type": "chapter_first", "chapter": 3 }], "3장 처음 1위 (처음 1위 알림은 이미 함)")
	check_eq([Company.can_advance(bt, s), Company.advance(bt, s), Company.chapter(s), Company.ending(s, bt)["done"]], [false, false, 3, true],
			"마지막 장: 더 못 넘어감, 엔딩")


## ⑰ v11 C35 순위 보상 (v11 C36 json 0.5시간 · 1위 2시간): 숫자가 없으면 0 (알림은 감). 숫자가 있으면 이 장에서 처음 오른 순위마다 넘어선 라이벌 시간당 매출 × 시간 (1위는 top),
## 한 번에 여러 칸이면 칸마다, 다시 밟으면 안 줌, 처음(모름 −1)은 적기만, 장이 바뀌면 다시 모름, 미리 보기, 저장 왕복·옛 저장·틀린 값
func test_rank_reward() -> void:
	check_eq([b.rank_reward_hours, b.rank_reward_top_hours], [0.5, 2.0], "진짜 json: 0.5시간 · 1위 2시간 (v11 C36 사용자 허락 2026-11-28, 후보 가)")
	var s := _game([0], false)
	var at := func(star: int) -> float:
		s.truck(0).star = star
		return Company.hourly_sales(b, s)
	var s0: float = at.call(0)
	var s10: float = at.call(10)
	var s20: float = at.call(20)
	var s30: float = at.call(30)
	check(s10 > s0 * 1.2 and s20 > s10 * 1.2 and s30 > s20 * 1.2, "시험 준비: 단계마다 매출이 충분히 다름 %s" % [[s0, s10, s20, s30]])
	var d := real_balance_dict()
	set_rivals(d, [s0 * 1.1, s10 * 1.1, s20 * 1.1], 0)   # 시골: +0 → 4위, +10 → 3위, +20 → 2위, +30 → 1위
	d["company"]["rank_reward_hours"] = 2.0
	d["company"]["rank_reward_top_hours"] = 5.0
	var bt: Balance = Balance.from_dict(d)
	check(bt.is_ok(), "시험 json: %s" % [bt.errors])
	var r: PackedFloat64Array = bt.chapters[0]["rivals"]
	at.call(0)
	s.money = 0
	s.take_events()
	Company.check_rank_up(s, bt)
	check_eq([s.rank_best, s.money, _events(s, "rank_up")], [4, 0, []], "처음 = 모름 → 지금 순위 4위로만 적음 (보상 없음)")
	check_eq([Company.next_rank_reward(bt, s), Company.rank_reward(bt, s, 3), Company.rank_reward(bt, s, 1)],
			[floori(r[0] * 2.0), floori(r[0] * 2.0), floori(r[2] * 5.0)], "미리 보기: 3위 = 넘을 라이벌 × 2시간, 1위 = 1위 라이벌 × 5시간")
	at.call(10)
	Trip.advance(s, bt, 0, 1.0, _rng(20))   # Trip.advance가 check_rank_up을 부름
	var got := s.money
	var ev := _events(s, "rank_up")
	check_eq([s.rank_best, ev], [3, [{ "type": "rank_up", "chapter": 1, "rank": 3, "money": floori(r[0] * 2.0) }]], "3위 처음: 보상 + 알림")
	check(got >= floori(r[0] * 2.0), "돈에 더해짐 (배송 돈과 함께)")
	check_eq(Company.rank_reward(bt, s, 3), 0, "이미 오른 순위 미리 보기 = 0")
	at.call(0)
	Company.check_rank_up(s, bt)
	at.call(10)
	s.money = 0
	Company.check_rank_up(s, bt)
	check_eq([s.rank_best, s.money, _events(s, "rank_up")], [3, 0, []], "내려갔다 다시 3위: 또 안 줌")
	at.call(30)
	Company.check_rank_up(s, bt)
	check_eq([s.rank_best, s.money, _events(s, "rank_up")], [1, floori(r[1] * 2.0) + floori(r[2] * 5.0),
			[{ "type": "rank_up", "chapter": 1, "rank": 2, "money": floori(r[1] * 2.0) }, { "type": "rank_up", "chapter": 1, "rank": 1, "money": floori(r[2] * 5.0) }]],
			"한 번에 2칸 (3 → 1위): 칸마다, 1위는 top 시간")
	check_eq([Company.next_rank_reward(bt, s), Company.rank_reward(bt, s, 0), Company.rank_reward(bt, s, 5)], [0, 0, 0], "1위·없는 순위 = 0")
	var sd: Dictionary = JSON.parse_string(JSON.stringify(Save.to_dict(s, 1_700_000_000)))
	check_eq(Save.from_dict(sd, bt)["state"].rank_best, 1, "저장 왕복")
	for c in [[null, -1], [0, -1], [99, -1], [3, 3]]:
		var dc := sd.duplicate(true)
		if c[0] == null:
			dc.erase("rank_best")
		else:
			dc["rank_best"] = c[0]
		check_eq(Save.from_dict(dc, bt)["state"].rank_best, c[1], "저장 rank_best %s → %s (형식 30까지 없음 = 모름)" % c)
	var bad := sd.duplicate(true)
	bad["rank_best"] = "1위"
	check_eq(Save.from_dict(bad, bt)["status"], Save.Status.BROKEN, "숫자가 아니면 깨진 저장")
	s.money = b.agency_price
	rural_first(s)
	check(Company.found(b, s) and s.rank_best == -1, "창업 = 새 장: 다시 모름")
	var real := _game([30], false)
	var last: int = b.chapters[0]["rivals"].size() + 1
	real.rank_best = last
	real.money = 0
	var rs := Company.rival_sales(b, real)
	var want := range(last - 1, 0, -1).map(func(to): return floori(rs[rs.size() - to] * (2.0 if to == 1 else 0.5)))
	Company.check_rank_up(real, b)
	var real_ev := _events(real, "rank_up")
	check_eq([real.rank_best, real_ev.map(func(e): return e["money"]), real.money], [1, want, want.reduce(func(a, x): return a + x, 0)],
			"진짜 json: +30이 꼴찌에서 1위로 → 칸마다 넘어선 라이벌 × 0.5시간, 1위 × 2시간")
	var zero := real_balance_dict()
	zero["company"].erase("rank_reward_hours")
	zero["company"].erase("rank_reward_top_hours")
	var bz: Balance = Balance.from_dict(zero)
	var rz := _game([30], false)
	rz.rank_best = last
	Company.check_rank_up(rz, bz)
	check(bz.is_ok() and rz.money == 0 and _events(rz, "rank_up").size() == last - 1, "json 칸이 없으면 0 (알림은 칸마다)")
	var neg := real_balance_dict()
	neg["company"]["rank_reward_hours"] = -1
	check(" / ".join(Balance.from_dict(neg).errors).contains("company.rank_reward_hours"), "음수 시간은 막음")
