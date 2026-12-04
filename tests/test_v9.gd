## v9 C2: 사이드 스텝·상하차 곱하기 (⑧), 라이벌 성장 (⑨), 주간 보상 6시간치 (⑪), 랩핑 5개·튜토리얼 완료, 첫 3시간용 퀘스트·업적. C3: 시뮬 숫자, C4: 라이벌 성장 N주 뒤 멈춤, json 0.23
## 주간 방문(①~⑦⑩)은 test_visitor.gd
extends "res://tests/test_base.gd"

const Achievement = preload("res://scripts/core/achievement.gd")
const Ability = preload("res://scripts/core/ability.gd")
const Balance = preload("res://scripts/core/balance.gd")
const Company = preload("res://scripts/core/company.gd")
const GameState = preload("res://scripts/core/game_state.gd")
const Master = preload("res://scripts/core/master.gd")
const Quest = preload("res://scripts/core/quest.gd")
const Save = preload("res://scripts/core/save.gd")
const Setting = preload("res://scripts/core/setting.gd")
const Stats = preload("res://scripts/core/stats.gd")
const Trip = preload("res://scripts/core/trip.gd")
const TruckState = preload("res://scripts/core/truck_state.gd")
const Upgrade = preload("res://scripts/core/upgrade.gd")
const Weekly = preload("res://scripts/core/weekly.gd")
const Wrap = preload("res://scripts/core/wrap.gd")

const WEEK := 7 * 86400
const MON_1116 := 1794787200   ## 2026-11-16 월요일 0시 (현지)
const V9_QUESTS := ["first_ability", "junk_5", "upgrade_3"]   # v11 C20: first_junk·parcels_100·first_upgrade는 junk_5·upgrade_3로
const V9_ACHIEVEMENTS := ["parcels_100", "first_roll", "first_junk", "first_ability", "first_upgrade", "tutorial_done"]

var b: Balance = Balance.load_file()


func _rng(seed_value: int) -> RandomNumberGenerator:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	return rng


## real json을 고친 balance (검사 통과해야 함)
func _with(change: Callable) -> Balance:
	var d := real_balance_dict()
	change.call(d)
	var bal: Balance = Balance.from_dict(d)
	assert(bal.is_ok(), ", ".join(bal.errors))
	return bal


func _errors_of(change: Callable) -> PackedStringArray:
	var d := real_balance_dict()
	change.call(d)
	return Balance.from_dict(d).errors


func _events(s: GameState, type: String) -> Array:
	return s.take_events().filter(func(e): return e["type"] == type)


## 대리점 + 트럭 n대 (+0), 돈 넉넉
func _agency(trucks: int = 1) -> GameState:
	var s := GameState.new_game()
	s.company_stage = GameState.AGENCY
	s.money = 10 ** 15
	for k in trucks - 1:
		s.trucks.append(TruckState.new())
	return s


## 지시서 "옮길 숫자" (C2) + C3 시뮬 숫자 (_reports/balance_v9.md)
func test_json_matches_spec() -> void:
	check(b.is_ok(), "진짜 balance.json에 문제가 있음: %s" % ", ".join(b.errors))
	check_eq(real_balance_dict()["version"], "0.69", "json 0.69 (v11 C65 부품 합성)")
	check_eq(b.weekly_reward_hours, 6.0, "주간 보상 6시간치 (Q27-1)")
	check_eq(b.setting_options["unload_speed"]["values"], PackedFloat64Array([0.05, 0.08, 0.12, 0.2, 0.3]), "상하차 속도 5~30% (Q27-3)")
	check_eq(Upgrade.IDS.map(func(id): return b.depot_upgrades[id]["per_level"]), [0.02, 0.06, 1.0], "물류센터 효과 원래 세기 (Q30-1)")
	check_eq([b.rival_growth, b.rival_growth_weeks, b.chapters[2]["rivals"][-1]], [0.016, 3, 515880000.0], "라이벌 (v11 C9 안 D, v11 C14 도시 × 1.65, v11 C18 × 1.05, v11 C34 × 0.98, v11 C36 × 1.05, v11 C39 × 1.16, v11 C44 × 2.45, v11 C58 덧 × 1.05, v11 C65 위 5곳 × 1.25: 도시 1위 5.159억, v11 C32: 주 1.6%, 3주 뒤 멈춤)")
	check_eq(Upgrade.IDS.map(func(id): return Array(b.depot_upgrades[id]["prices"])),
			[[7500, 110000, 160000, 210000, 600000], [1700, 36000, 52000, 68000, 300000], [16000, 150000, 310000, 380000, 700000]],
			"업그레이드 값 (C3: Lv1 본전 약 20분, Lv5는 열심히 첫 3시간 끝·가볍게 이틀째)")
	var tut: Dictionary = Achievement.all(b).filter(func(a): return a["id"] == "tutorial_done")[0]
	check_eq(tut["quest"], "small_10", "튜토리얼 완료 = 작은 창 10분 (v11 C20 고침: 튜토리얼 10개 끝)")


## 5번째 부품 사이드 스텝: 대리점 창업 때 열림 (모든 트럭), 옵션 = 공용 2 + 상하차 속도 + 잡옵 5, 확률 틀은 다른 부품과 같음
func test_side_step_part() -> void:
	check_eq(Setting.part_ids(b)[4], "side_step", "5번째 부품")
	check_eq([Setting.unlock_stage(b, "side_step"), Setting.unlock_star(b, "side_step")],
			[Setting.unlock_stage(b, "tire"), Setting.unlock_star(b, "tire")], "타이어와 같은 조건 (대리점, 단계 조건 없음)")
	check_eq(b.setting_parts["side_step"]["options"], PackedStringArray(["speed", "fuel_cut", "unload_speed", "bundle", "tip_chance", "city_fare",
			"downtown_fare", "junk_ride", "junk_scent", "junk_cupholder", "junk_radio", "junk_gloss", "bundle_chain"]), "옵션 (v11 C13: 팁 확률·도시 운임, C51: 묶음 배송·연쇄 묶음)")
	check_eq(Setting.option_kind(b, "unload_speed"), "own", "전용 옵션")
	var c := Setting.option_chances(b, "side_step", 0)
	check_near(c["unload_speed"], 2.0 * c["speed"], 1e-12, "상하차 속도 뽑힐 확률 = 이동 속도의 2배 (v11 C14 사이드 스텝 가중치 20, %.4f)" % c["unload_speed"])
	check_near(Setting.option_chances(b, "ecu", 0).get("speed", 0.0) / Setting.option_chances(b, "ecu", 0).get("fuel_cut", 1.0), 1.0, 1e-12,
			"다른 부품 가중치는 옵션 weight 그대로")
	check_near(c.values().reduce(func(a, x): return a + x, 0.0), 1.0, 1e-12, "확률 합 1")
	var solo := GameState.new_game()
	solo.money = 10 ** 15
	solo.truck(0).star = 30
	check_eq([Setting.unlocked(b, solo, 0, "side_step"), Setting.block_reason(solo, b, 0, "side_step")], [false, Setting.Block.LOCKED], "개인 기사 +30: 잠김")
	var s := _agency(3)
	for i in 3:
		check(Setting.unlocked(b, s, i, "side_step"), "대리점 트럭 %d (+0): 열림" % i)
	var r := Setting.try_roll(s, b, 2, "side_step", _rng(1))
	check(r["ok"], "보조 트럭에서 돌림")
	Setting.choose(s, 2, "side_step", true)
	var got := s.truck(2).part("side_step")
	check_eq([got["lines"].size(), s.parts_rolled.has("side_step")], [Setting.line_count(b, got["grade"]), true], "그 등급 줄 수, 돌린 부품 기록")
	# 10만 번 굴려 순정 상하차 속도 비율 (1%p)
	var rr := _rng(2)
	var hits := 0
	for k in 100000:
		if Setting._draw(c, rr) == "unload_speed":
			hits += 1
	check_near(hits / 100000.0, c["unload_speed"], 0.01, "상하차 속도 뽑힌 비율 10만 번")


## ⑧ 상하차 (v11 C14 더하기): 줄임 = 능력치 + 큐브 합 (잡옵 방향제 포함), 합 ≥ 80%면 싣기·정차 0초, 아래면 × (1 − 합).
## 싣는 시간 + 집 앞 정차 둘 다, 큐브는 모든 트럭 (능력치는 내 트럭만)
func test_unload_add() -> void:
	var s := _agency(2)
	s.ability_points = 30
	s.abilities = { "unload": 30 }
	var step := s.truck(0).part("side_step")
	step["grade"] = 4
	step["lines"] = ["unload_speed", "speed", "speed"]
	check_near(Trip.unload_cut(b, s, 0), 0.6, 1e-12, "능력치 30% + 큐브 30% = 줄임 60% (더하기)")
	check_near(Trip.unload_left(b, s, 0), 0.4, 1e-12, "남는 시간 40%")
	check(not Trip.unload_zero(b, s, 0), "60%: 0초 아님")
	var city: Dictionary = b.routes["city"]
	check_near(Trip._load(b, s, 0), b.load_seconds * city["stops_mult"] * 0.4, 1e-9, "싣는 시간 × 0.4 (시내)")
	check_near(Trip._stop(b, s, 0), b.stop_seconds * 0.4, 1e-12, "집 앞 정차 × 0.4")
	step["lines"] = ["unload_speed", "unload_speed", "speed"]
	s.abilities = { "unload": 20 }
	check_near(Trip.unload_cut(b, s, 0), 0.8, 1e-12, "능력치 20% + 큐브 60% = 80%")
	check(Trip.unload_zero(b, s, 0), "80%: 0초")
	check_eq([Trip.unload_left(b, s, 0), Trip._load(b, s, 0), Trip._stop(b, s, 0)], [0.0, 0.0, 0.0], "0초: 싣기·정차 0")
	s.abilities = { "unload": 19 }
	check(not Trip.unload_zero(b, s, 0), "79%: 0초 아님")
	check_near(Trip.unload_left(b, s, 0), 0.21, 1e-12, "79%: 남는 시간 21%")
	step["lines"] = ["unload_speed", "unload_speed", "junk_scent"]   # 방향제 = 상하차 프로토 30% × 1/4 = 7.5%
	s.abilities = { "unload": 12 }
	check_near(Trip.unload_cut(b, s, 0), 0.795, 1e-12, "능력치 12% + 큐브 60% + 방향제 7.5% = 79.5%")
	check(not Trip.unload_zero(b, s, 0), "79.5%: 0초 아님")
	s.abilities = { "unload": 13 }
	check(Trip.unload_zero(b, s, 0), "능력치 13% + 큐브 67.5% = 80.5%: 0초")
	var later := _with(func(d): d["trip"]["unload_zero_at"] = 0.9)
	check(not Trip.unload_zero(later, s, 0), "경계 90%면 80.5%는 0초 아님 (trip.unload_zero_at)")
	check_near(Trip.unload_left(later, s, 0), 1.0 - 0.805, 1e-12, "경계 아래: 1 − 합")
	var helper := s.truck(1).part("side_step")
	helper["grade"] = 2
	helper["lines"] = ["unload_speed", "speed", "unload_speed"]
	check_near(Trip.unload_left(b, s, 1), 1.0 - 0.24, 1e-12, "보조 트럭: 큐브만 (스포츠 12% × 2줄, 능력치 없음)")
	step["lines"] = ["unload_speed", "unload_speed", "unload_speed"]
	s.abilities = {}
	check(Trip.unload_zero(b, s, 0), "능력치 0 + 큐브 90%: 0초")
	step["lines"] = ["speed"]
	s.abilities = { "unload": 30 }
	check_near(Trip.unload_left(b, s, 0), 0.7, 1e-12, "큐브 없음 + 능력치 30%")
	var plain := _agency()
	check_near(Trip.unload_left(b, plain, 0), 1.0, 1e-12, "아무것도 없음: 1")
	step["lines"] = ["unload_speed", "unload_speed", "unload_speed"]
	check(Trip.hourly_income(b, s, 0) > Trip.hourly_income(b, plain, 0), "사이드 스텝 + 능력치면 시간당 수입이 늘어남")
	var big := _with(func(d): d["setting"]["options"]["unload_speed"]["values"] = [0.05, 0.08, 0.12, 0.2, 0.5])
	check_eq(Trip.unload_left(big, s, 0), 0.0, "큐브 합 150%: 0 아래로 안 감")
	check(Trip.lap_seconds(big, s, 0) > 0.0, "그래도 한 바퀴 > 0초 (달리는 시간)")
	note("능력치 30%% + 큐브 90%%: 시내 싣는 %.2f초, 정차 %.3f초" % [Trip._load(b, s, 0), Trip._stop(b, s, 0)])


## ⑨ 라이벌 성장 (C4): json 값(다 자란 값) ÷ (1 + rival_growth)^max(0, rival_growth_weeks − 창업 뒤 지난 주).
## 창업한 주에 낮게 시작해 매주 자라고(꺼둔 주 포함) N주 뒤 json 값에서 멈춤. 순위·다음 순위까지·1위 판정이 그 값으로
func test_rival_growth() -> void:
	var s := GameState.new_game()
	s.money = 10 ** 15
	var w0 := Master.week_index(MON_1116)
	Master.tick(s, b, MON_1116 + 60, _rng(3))
	rural_first(s)   # v11 C34 창업 조건
	check(Company.found(b, s), "창업")
	check_eq(s.chapter_week, w0, "창업 주 = 그 주")
	var mine := Company.hourly_sales(b, s)
	var grow := func(d):
		set_rivals(d, [mine * 1.2, mine * 1.3])
		d["company"]["rival_growth"] = 0.1
		d["company"]["rival_growth_weeks"] = 3
		d["company"]["rival_wobble"] = [0.0, 0.0]   # 다 자란 뒤 오르락내리락(v9b)은 test_v9b.gd
	var bg := _with(grow)
	var at := func(k: int, left: int) -> float: return bg.chapters[1]["rivals"][k] / pow(1.1, left)
	check_near(Company.rival_sales(bg, s)[1], at.call(1, 3), 1e-6, "창업 주: json ÷ 1.1^3")
	check_eq(Company.rank(bg, s), 1, "창업 주: 0.90 / 0.98 → 1위")
	Master.tick(s, bg, MON_1116 + WEEK + 60, _rng(3))
	check_near(Company.rival_sales(bg, s)[1], at.call(1, 2), 1e-6, "1주 뒤 × 1.1 (json ÷ 1.1^2)")
	check_eq(Company.rank(bg, s), 2, "1주 뒤: 0.99 / 1.07 → 2위")
	check_near(Company.next_gap(bg, s), at.call(1, 2) - mine, 1e-6, "다음 순위까지 = 자란 라이벌 − 나")
	Master.tick(s, bg, MON_1116 + 3 * WEEK + 60, _rng(3))   # 사이 주는 안 켬
	check_eq(Company.rival_sales(bg, s), bg.chapters[1]["rivals"], "꺼둔 주 포함 3주: json 값에 닿음")
	Master.tick(s, bg, MON_1116 + 8 * WEEK + 60, _rng(3))
	var grown := Company.rival_sales(bg, s)
	check_eq(grown, bg.chapters[1]["rivals"], "8주 뒤: json 값에서 멈춤 (더 안 자람)")
	check_eq([Company.rank(bg, s), grown[0] < grown[1]], [3, true], "3위, 순서 그대로")
	var late := _agency()
	late.weekly_week = w0 + 8
	late.chapter_week = w0 + 8
	check_eq(Company.rank(bg, late), 1, "늦게 창업한 유저는 자기 창업 주부터 (같은 주에 1위)")
	Company.check_first(s, bg)
	check_eq([s.rank_first_done, _events(s, "rank_first").size()], [false, 0], "3위면 1위 알림 없음")
	var flat := _with(func(d):
		d["company"]["rival_growth_weeks"] = 0
		d["company"]["rival_wobble"] = [0.0, 0.0])
	check_eq(Company.rival_sales(flat, late), flat.chapters[1]["rivals"], "rival_growth_weeks 0: json 그대로 (성장 없음)")
	Master.tick(s, bg, MON_1116 - 2 * WEEK, _rng(3))   # 시계가 창업 전으로
	check_near(Company.rival_sales(bg, s)[0], at.call(0, 3), 1e-6, "시계가 창업 주보다 앞: 창업한 주 값")
	check_near(Company.rival_sales(b, s)[0], b.chapters[1]["rivals"][0] / pow(1.0 + b.rival_growth, b.rival_growth_weeks), 1e-6, "진짜 json: 창업한 주 값")
	# 창업 주를 모름: tick 전 창업·옛 저장 → 다음 tick의 주
	var t := GameState.new_game()
	t.money = 10 ** 15
	rural_first(t)
	Company.found(b, t)
	check_eq(t.chapter_week, -1, "tick 전 창업: 모름")
	Master.tick(t, b, MON_1116 + 3 * WEEK, _rng(4))
	check_eq(t.chapter_week, w0 + 3, "다음 tick의 주로")
	var solo := GameState.new_game()
	check_eq(Company.rival_sales(bg, solo), bg.chapters[0]["rivals"], "개인 기사 tick 전: 시골 라이벌 json 그대로")
	Master.tick(solo, b, MON_1116, _rng(5))
	check_eq(solo.chapter_week, w0, "v11 C34 개인 기사: 처음 켠 주 = 1장 시작 주")
	check_near(Company.rival_sales(bg, solo)[9], bg.chapters[0]["rivals"][9] / pow(1.1, 3), 1e-6, "시골 라이벌도 시작 주에 json ÷ 1.1^3 (같은 성장 규칙)")
	Master.tick(solo, bg, MON_1116 + 3 * WEEK, _rng(5))
	check_eq(Company.rival_sales(bg, solo), bg.chapters[0]["rivals"], "3주 뒤 시골도 json 값")
	# 저장 (형식 14 안): 왕복, 없으면(옛 저장) −1
	var r := Save.from_dict(JSON.parse_string(JSON.stringify(Save.to_dict(s, 1794000000))), b)
	check_eq(r["state"].chapter_week if r["state"] != null else null, w0, "창업 주 저장 왕복")
	var d := Save.to_dict(s, 1794000000)
	d.erase("chapter_week")
	var old := Save.from_dict(d, b)
	check_eq(old["state"].chapter_week if old["state"] != null else null, -1, "창업 주가 없는 저장: −1 (다음 tick에서 채움)")
	var bad := Save.to_dict(s, 1794000000)
	bad["chapter_week"] = "지난주"
	check_eq(Save.from_dict(bad, b)["status"], Save.Status.BROKEN, "창업 주가 숫자가 아니면 깨진 저장")


## ⑪ 주간 보상 = 받는 순간 켜 둔 시간당 내 돈 × 6시간
func test_weekly_six_hours() -> void:
	var s := _agency(2)
	check_eq(Weekly.reward_money(b, s), floori(Company.hourly_net(b, s) * 6.0), "보상 = floor(시간당 내 돈 × 6)")
	check(Weekly.reward_money(b, s) > 0, "보상 0원")


## 랩핑 5개: 튜토리얼 완료(퀘스트 X를 끝냄, X = json) → 업적 tutorial_done → 랩핑 rookie
func test_rookie_wrap() -> void:
	check_eq(Wrap.ids(b), ["stripe", "flame", "gold18", "bandage", "rookie", "wrap_prototype"], "랩핑 6개 (v11 C26 wrap_prototype)")
	check_eq([Wrap.price(b, "rookie"), Wrap.reward_of(b, "rookie"), Wrap.for_achievement(b, "tutorial_done")], [-1, "tutorial_done", "rookie"], "보상용")
	var tut: Dictionary = Achievement.all(b).filter(func(a): return a["id"] == "tutorial_done")[0]
	check_eq([tut["kind"], tut["target"]], ["quest_done", 1], "퀘스트 끝냄 업적")
	var at := Quest.index_of(b, tut["quest"])
	check(at >= 0, "튜토리얼 퀘스트 %s 가 퀘스트 목록에 있음" % tut["quest"])
	note("튜토리얼 완료 = 퀘스트 %s (%d번째)" % [tut["quest"], at + 1])
	var s := GameState.new_game()
	s.quest_index = at
	Achievement.check(s, b)
	check(not Achievement.is_done(s, "tutorial_done"), "그 퀘스트 차례(아직 안 끝냄)인데 달성")
	check_eq(Achievement.progress(b, s, "tutorial_done"), [0, 1], "진행 0/1")
	s.take_events()
	s.quest_index = at + 1   # 그 퀘스트를 끝냄 (Quest.check가 하는 일)
	Achievement.check(s, b)
	check_eq(_events(s, "achievement").filter(func(e): return e["id"] == "tutorial_done"),
			[{ "type": "achievement", "id": "tutorial_done", "wrap": "rookie" }], "튜토리얼 완료 알림 + rookie")
	check(Wrap.owned(s, "rookie") and Wrap.wear(s, 0, "rookie"), "rookie를 가지고 입힘")
	# 진짜 흐름: 그 퀘스트 조건을 채우고 Quest.check
	var f := GameState.new_game()
	f.quest_index = at
	Quest.check(f, b)   # 아직 조건 안 됨
	var q: Dictionary = b.quests[at]
	match q["kind"]:
		"star":
			f.truck(0).star = q["target"]
		"parcels":
			f.parcels_total = q["target"]
		"setting_grade":   # v9 C3: setting_street
			f.truck(0).part("cargo_box")["grade"] = q["target"]
		"small_minutes":   # v11 C20 고침: small_10 (작은 창 10분 = 튜토리얼 끝)
			Quest.note_small(f, q["target"] * 60.0)
	check(Quest.check(f, b), "튜토리얼 퀘스트 %s 끝남" % q["id"])
	Achievement.check(f, b)
	check(Wrap.owned(f, "rookie"), "퀘스트를 끝내고 check → rookie")


## 첫 3시간용 퀘스트 4개 (순서·보상은 C3), 새 kind 값: 찍은 능력치·업그레이드 레벨 합·잡옵 도감 칸
func test_first_hours_quests() -> void:
	for id in V9_QUESTS:
		var at := Quest.index_of(b, id)
		check(at >= 0 and at < Quest.index_of(b, "parcels_1200"), "%s: 초반(앞 2시간)에 있음 (%d)" % [id, at])
	var by_id := {}
	for q in b.quests:
		by_id[q["id"]] = [q["kind"], q["target"]]
	check_eq(V9_QUESTS.map(func(id): return by_id[id]), [["abilities", 1], ["junk_book", 5], ["upgrades_bought", 3]], "kind·목표")
	var s := GameState.new_game()
	s.money = 10 ** 9
	check_eq([Quest.value_of(s, { "kind": "abilities" }), Quest.value_of(s, { "kind": "upgrades" }), Quest.value_of(s, { "kind": "junk_book" })],
			[0, 0, 0], "새 게임: 0")
	s.ability_points = 2
	Ability.add(b, s, "unload")
	Ability.add(b, s, "kind")
	Upgrade.buy(b, s, "sort")
	Upgrade.buy(b, s, "sort")
	Upgrade.buy(b, s, "zone")
	check_eq([Quest.value_of(s, { "kind": "abilities" }), Quest.value_of(s, { "kind": "upgrades" })], [2, 3], "능력치 2포인트, 업그레이드 Lv 합 3")
	var rng := _rng(6)
	var rolls := 0
	while Quest.value_of(s, { "kind": "junk_book" }) == 0 and rolls < 50:
		Setting.try_roll(s, b, 0, "cargo_box", rng)
		Setting.choose(s, 0, "cargo_box", false)
		rolls += 1
	check_eq(Quest.value_of(s, { "kind": "junk_book" }), Stats.junk_book_count(s), "잡옵 도감 칸 수 (%d번 돌려서)" % rolls)
	check(Stats.junk_book_count(s) >= 1, "50번 돌려도 잡옵이 안 나옴")
	# 차례가 오면 하나씩 끝남 (보상 돈·경험치)
	var f := GameState.new_game()
	f.quest_index = Quest.index_of(b, "first_ability")
	f.ability_points = 1
	var m0 := f.money
	check(not Quest.check(f, b), "안 찍었는데 끝남")
	Ability.add(b, f, "unload")
	check(Quest.check(f, b), "능력치 처음 찍기 끝남")
	check_eq(f.money - m0, b.quests[Quest.index_of(b, "first_ability")]["money"], "보상 돈")


## 첫 3시간용 업적 6개: 배달 100건, 첫 큐브, 첫 잡옵, 첫 능력치, 첫 업그레이드, 튜토리얼 완료
func test_first_hours_achievements() -> void:
	var ids := Achievement.all(b).map(func(a): return a["id"])
	for id in V9_ACHIEVEMENTS:
		check(ids.has(id), "업적 %s 없음" % id)
	var s := GameState.new_game()
	s.money = 10 ** 9
	s.parcels_total = 100
	s.ability_points = 1
	Ability.add(b, s, "unload")
	Upgrade.buy(b, s, "sort")
	var rng := _rng(7)
	while Stats.junk_book_count(s) == 0:
		Setting.try_roll(s, b, 0, "cargo_box", rng)
		Setting.choose(s, 0, "cargo_box", false)
	Achievement.check(s, b)
	var got := _events(s, "achievement").map(func(e): return e["id"])
	for id in ["parcels_100", "first_roll", "first_junk", "first_ability", "first_upgrade"]:
		check(got.has(id), "%s 달성 안 됨 (%s)" % [id, got])
	check(not got.has("tutorial_done"), "퀘스트를 안 끝냈는데 튜토리얼 완료")


## 숫자 검사: 업그레이드 퀘스트는 묶음이 있어야, quest_done은 있는 퀘스트, rival_growth 0~1 미만, rival_growth_weeks 0 이상 정수
func test_validation() -> void:
	var up_q: int = real_balance_dict()["quests"].map(func(q): return q["id"]).find("upgrade_3")
	var tut_a: int = real_balance_dict()["achievements"].map(func(a): return a["id"]).find("tutorial_done")
	var cases := [
		[func(d): d.erase("depot_upgrades"), "quests[%d].target = 3" % up_q],   # 1 이상 0 이하 (못 끝내는 퀘스트)
		[func(d): d["achievements"][tut_a]["quest"] = "nope", "achievements[%d].quest = nope" % tut_a],
		[func(d): d["achievements"][tut_a].erase("quest"), "achievements[%d].quest = <null>" % tut_a],
		[func(d): d["quests"].append({ "id": "x", "kind": "dance", "target": 1, "xp": 0, "money": 0 }), "kind = dance"],
		[func(d): d["company"]["rival_growth"] = -0.1, "company.rival_growth = -0.1"],
		[func(d): d["company"]["rival_growth"] = 1.0, "company.rival_growth = 1"],
		[func(d): d["company"].erase("rival_growth"), "company.rival_growth 이 없음"],
		[func(d): d["company"]["rival_growth_weeks"] = -1, "company.rival_growth_weeks = -1"],
		[func(d): d["company"]["rival_growth_weeks"] = 2.5, "company.rival_growth_weeks = 2.5"],
		[func(d): d["company"].erase("rival_growth_weeks"), "company.rival_growth_weeks 이 없음"],
	]
	var found := PackedStringArray()
	for c in cases:
		var errs := _errors_of(c[0])
		var hit := false
		for e in errs:
			if e.contains(c[1]):
				hit = true
				found.append(e)
		check(hit, "못 찾음: %s (찾은 것: %s)" % [c[1], ", ".join(errs)])
	note("찾은 문제: %s" % " / ".join(found))
	check(_with(func(d): d["quests"][0]["kind"] = "abilities").is_ok(), "abilities 퀘스트는 됨")


## v11 C14 json 검사: trip.unload_zero_at (0 초과 1 이하), setting.parts.<부품>.weights (그 부품 옵션만, 0 이상, 없으면 옵션 weight)
func test_c14_validation() -> void:
	for v in [0.0, 1.5, "x"]:
		var errs := _errors_of(func(d): d["trip"]["unload_zero_at"] = v)
		check(Array(errs).any(func(e): return e.contains("unload_zero_at")), "unload_zero_at = %s 막힘" % [v])
	check(Array(_errors_of(func(d): d["trip"].erase("unload_zero_at"))).any(func(e): return e.contains("unload_zero_at")), "unload_zero_at 없음 막힘")
	check(Array(_errors_of(func(d): d["setting"]["parts"]["side_step"]["weights"] = { "cargo": 5 })).any(func(e): return e.contains("weights.cargo")),
			"그 부품 옵션이 아닌 가중치 막힘")
	check(Array(_errors_of(func(d): d["setting"]["parts"]["side_step"]["weights"] = { "unload_speed": -1 })).any(func(e): return e.contains("weights")),
			"음수 가중치 막힘")
	check(Array(_errors_of(func(d): d["setting"]["parts"]["side_step"]["weights"] = [1])).any(func(e): return e.contains("weights")), "묶음이 아닌 weights 막힘")
	var no_w := _with(func(d): d["setting"]["parts"]["side_step"].erase("weights"))
	var c := Setting.option_chances(no_w, "side_step", 0)
	check_near(c["unload_speed"], c["speed"], 1e-12, "weights 없으면 옵션 weight (10 = 이동 속도와 같음)")
