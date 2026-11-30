## v9 C1: 주간 방문 (visitor.gd: 예고 전화·요일 고르기·방문·놓침·명함·다시 부르기), 저장 형식 14
## v9b: 뽑힐 무게(명장·마술사 3, 보험사·부품상 1), 명함 = 켜 둔 시간 기준 (on_time). 평균 주기·24시간 4%·꺼 둔 동안 0은 test_v9b.gd
## v7-bal C1부터: NPC 효과 (보험·제휴 할인·복구 보험 economy.gd·enhance.gd, 고급 스페어, 마술사 ×2 setting.gd)
## 주간 돈 보상은 test_v6b.gd test_weekly, 급송 300초·50건은 test_rush, 싣는 시간은 test_ability.gd test_unload, 상한 따로는 test_trip.gd
## 명장 보너스 효과(v11 C32: 와 있는 날 강화비 할인·성공 확률·2단계 셋 다)는 test_master.gd test_bonuses
extends "res://tests/test_base.gd"

const Balance = preload("res://scripts/core/balance.gd")
const Economy = preload("res://scripts/core/economy.gd")
const Enhance = preload("res://scripts/core/enhance.gd")
const GameState = preload("res://scripts/core/game_state.gd")
const Master = preload("res://scripts/core/master.gd")
const Quest = preload("res://scripts/core/quest.gd")
const Save = preload("res://scripts/core/save.gd")
const Setting = preload("res://scripts/core/setting.gd")
const Stats = preload("res://scripts/core/stats.gd")
const Trip = preload("res://scripts/core/trip.gd")
const Visitor = preload("res://scripts/core/visitor.gd")

const DAY := 86400
const WEEK := 7 * DAY
## 현지 시각: 2026-11-16 월요일 0시. NOW = 그 주 수요일 1시, 그날 날짜 번호 = D
const MON_1116 := 1794787200
const NOW := MON_1116 + 2 * DAY + 3600
const D := 20775   # floor(NOW / 86400)

var b: Balance = Balance.load_file()


func _rng(seed_value: int) -> RandomNumberGenerator:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	return rng


## 주간 방문이 열린 +star 트럭 1대 (아직 한 번도 안 굴림), 퀘스트 끝, 돈 넉넉
func _game(star: int, money: int = 10 ** 15) -> GameState:
	var s := GameState.new_game()
	s.truck(0).star = star
	s.quest_index = Quest.count(b)
	s.money = money
	s.master_unlocked = true
	s.milestones_done = [10]
	return s


## now 주의 첫 tick 뒤 이번 주 NPC를 who로 놓고(준비) 예고 전화에서 now 요일을 골라 tick → 그날 방문
func _arrive(s: GameState, who: String, now: int, rng: RandomNumberGenerator) -> void:
	Master.tick(s, b, now, rng)
	s.visit_who = who
	Visitor.pick_day(s, Master.weekday(now), now)
	Master.tick(s, b, now, rng)


## who가 오늘(NOW) 와 있는 상태. event를 주면 보험사 이벤트를 그것으로. join = 보험 가입
func _day_with(who: String, star: int, event: String = "", join: bool = false, money: int = 10 ** 15) -> GameState:
	var s := _game(star, money)
	_arrive(s, who, NOW, _rng(1))
	if event != "":
		s.insurer_event = event
	if join:
		Visitor.join_insurance(s, NOW)
	s.take_events()
	return s


## 성공·퍼짐 확률을 그 단계만 바꾼 balance
func _balance_at(star: int, success: float, destroy: float) -> Balance:
	var d := real_balance_dict()
	d["engine"]["success"][star] = success
	d["engine"]["destroy"][star] = destroy
	var bal: Balance = Balance.from_dict(d)
	assert(bal.is_ok(), ", ".join(bal.errors))
	return bal


## 명함 확률(24시간 켜 둘 때)만 바꾼 balance
func _card_balance(p: float) -> Balance:
	var d := real_balance_dict()
	d["visitors"]["card_per_day"] = p
	var bal: Balance = Balance.from_dict(d)
	assert(bal.is_ok(), ", ".join(bal.errors))
	return bal


func _events(s: GameState, type: String) -> Array:
	return s.take_events().filter(func(e): return e["type"] == type)


## 이번 주 명장이 no_show로 놓친 상태 (월요일에 화요일을 고르고 수요일 NOW에 켬)
func _no_show_master() -> GameState:
	var s := _game(10)
	Master.tick(s, b, MON_1116 + 60, _rng(30))   # 열린 주 = 명장
	Visitor.pick_day(s, 1, MON_1116 + 60)
	Master.tick(s, b, NOW, _rng(30))
	s.take_events()
	return s


## json "visitors" = 지시서 "옮길 숫자"
func test_json_matches_spec() -> void:
	check(b.is_ok(), "진짜 balance.json에 문제가 있음: %s" % ", ".join(b.errors))
	check_eq([Array(b.visitor_cooldown_weeks), b.visitor_card_per_day], [[3, 4], 0.04], "쿨타임 3~4주, 명함 24시간 4% (v9b)")
	check_eq(b.visitor_weights, { "master": 3.0, "magician": 3.0, "insurer": 1.0, "dealer": 1.0 }, "뽑힐 무게 명장·마술사 3, 보험사·부품상 1 (v9b)")
	check_eq([b.insure_fee_mult, b.partner_discount, b.recovery_star], [10.0, 0.5, 17], "보험료 × 10, 제휴 할인 50%, 복구 보험 +17")
	check_eq([b.magician_up_mult, b.dealer_premium_spares, b.premium_drop_to], [2.0, 1, 17], "마술사 ×2, 고급 스페어 1개 → +17")
	check_eq(Visitor.IDS, ["master", "magician", "insurer", "dealer"], "NPC 4명")
	check_eq([D, Master.weekday(NOW)], [floori(NOW / 86400.0), 2], "테스트 날짜 번호, 수요일")


## ① 잠겼으면 전화 없음. +10 첫 달성 → 그 주 첫 tick에 바로 명장 예고 전화 (한 주에 한 번)
func test_first_week_master() -> void:
	var locked := GameState.new_game()
	locked.truck(0).star = 9
	Master.tick(locked, b, NOW, _rng(2))
	check_eq([Visitor.week_who(locked), Visitor.call_pending(locked), Visitor.pick_days(locked, NOW), Visitor.today(locked),
			_events(locked, "weekly_call").size()], ["", false, [], "", 0], "+9: 잠김, 전화 없음")
	var first := 0
	for seed_value in 30:
		var s := GameState.new_game()
		s.truck(0).star = 10
		Master.tick(s, b, NOW + seed_value * 600, _rng(seed_value))
		var calls := _events(s, "weekly_call")
		if calls == [{ "type": "weekly_call", "who": "master" }] and Visitor.week_who(s) == "master" and Visitor.call_pending(s):
			first += 1
	check_eq(first, 30, "열린 주: 바로 명장 예고 전화 (seed 30개)")
	# 강화 성공으로 열림 → 다음 tick에 명장 전화
	var e := GameState.new_game()
	e.truck(0).star = 9
	e.milestones_done = [10]   # 준비: 퍼져서 내려온 +10 달성 기록
	Master.tick(e, b, NOW, _rng(3))
	check_eq([Visitor.week_who(e), _events(e, "weekly_call").size()], ["master", 1], "+10 달성 기록: 명장 전화")
	Master.tick(e, b, NOW + 3600, _rng(3))
	Master.tick(e, b, NOW + 3 * DAY, _rng(3))
	check_eq(_events(e, "weekly_call").size(), 0, "같은 주 다시 tick: 전화 안 옴")


## ② 한 주에 한 명 (전화 한 번, 방문 한 번), 올 수 있는 NPC에서 무게 비율 (v9b), 명장·마술사 쿨타임 3~4주 (1,000주)
func test_one_per_week_and_cooldown() -> void:
	var s := _game(10)
	var rng := _rng(4)
	var last := {}     # 명장·마술사 id → [뽑힌 주, 쿨타임 주 수]
	var lens := { 3: 0, 4: 0 }
	var gaps := {}     # id → 다음에 다시 뽑힐 때까지 주 수들
	var got := {}
	var expect := {}
	var bad_bonus := 0
	var bad_cool := 0
	var bad_count := 0
	for id in Visitor.IDS:
		got[id] = 0
		expect[id] = 0.0
		gaps[id] = []
	for w in 1000:
		var mon := MON_1116 + w * WEEK
		var week := Master.week_index(mon)
		var free := Visitor.IDS.filter(func(id): return not last.has(id) or week - last[id][0] > last[id][1])
		Master.tick(s, b, mon + 3600, rng)
		var who := Visitor.week_who(s)
		if w > 0:   # 열린 주는 늘 명장
			got[who] += 1
			var wsum: float = free.reduce(func(a, id): return a + b.visitor_weights[id], 0.0)
			for id in free:
				expect[id] += b.visitor_weights[id] / wsum
		if not free.has(who) and w > 0:
			bad_cool += 1
		if Visitor.COOLDOWN_IDS.has(who):
			var k: int = s.visit_cooldown[who] - week
			lens[k] = lens.get(k, 0) + 1
			if last.has(who):
				gaps[who].append(week - last[who][0])
			last[who] = [week, k]
		Visitor.pick_day(s, 3, mon + 3600)   # 목요일
		Master.tick(s, b, mon + 3 * DAY + 60, rng)
		Master.tick(s, b, mon + 3 * DAY + 7200, rng)   # 같은 날 두 번
		if Visitor.master_bonuses_on(s, b) != (b.master_bonus_ids if who == "master" else []):   # v11 C32: 명장 날 셋 다, 다른 NPC 날 없음
			bad_bonus += 1
		Master.tick(s, b, mon + 6 * DAY, rng)
		var ev := s.take_events()
		var calls := ev.filter(func(e): return e["type"] == "weekly_call")
		var visits := ev.filter(func(e): return e["type"] == "visitor")
		var missed := ev.filter(func(e): return e["type"] == "visit_missed")
		if calls.size() != 1 or visits.size() != 1 or missed.size() != 0 or visits[0]["who"] != who or calls[0]["who"] != who:
			bad_count += 1
	check_eq(bad_count, 0, "1000주 중 전화·방문이 한 번이 아닌 주")
	check_eq(bad_cool, 0, "쿨타임 중에 뽑힌 주")
	check_eq(lens.keys().size(), 2, "쿨타임 주 수는 3·4만: %s" % [lens])
	check_near(lens[3] / float(lens[3] + lens[4]), 0.5, 0.1, "쿨타임 3주 비율 (%s)" % [lens])
	for id in Visitor.COOLDOWN_IDS:
		check_eq(gaps[id].min(), 4, "%s 다시 뽑힐 때까지 가장 짧은 간격 = 4주 (쿨타임 3주 + 바로)" % id)
	for id in Visitor.IDS:
		check_near(got[id] / expect[id], 1.0, 0.1, "%s: 뽑힌 수 / 무게 비율일 때 기대 = %d / %.1f" % [id, got[id], expect[id]])
	check_eq(bad_bonus, 0, "방문 날 켜진 보너스가 명장이면 셋 다, 아니면 없음이 아닌 주 (v11 C32)")
	note("1000주: %s, 쿨타임 %s, 명장 간격 평균 %.1f주" % [got, lens, gaps["master"].reduce(func(a, x): return a + x, 0) / float(gaps["master"].size())])


## ③ 고를 수 있는 요일 = 오늘 ~ 일요일, 고르면 못 바꿈
func test_pick_days() -> void:
	var s := _game(10)
	Master.tick(s, b, NOW, _rng(5))   # 수요일 1시, 열린 주 명장
	check_eq(Visitor.pick_days(s, NOW), [2, 3, 4, 5, 6], "수요일: 수~일")
	check_eq(Visitor.pick_days(s, MON_1116 + WEEK - 3600), [6], "일요일 23시: 일요일만")
	check_eq(Visitor.pick_days(s, NOW + WEEK), [], "다음 주 시각 (그 주 tick 전): 없음")
	check_eq([Visitor.pick_day(s, 1, NOW), Visitor.pick_day(s, 7, NOW), Visitor.pick_day(s, -1, NOW), Visitor.visit_day(s)], [false, false, false, -1],
			"지난 요일·0~6 밖: 못 고름")
	check_eq([Visitor.pick_day(s, 4, NOW), Visitor.visit_day(s), Visitor.call_pending(s)], [true, 4, false], "금요일 고름 → 전화 끝")
	check_eq([Visitor.pick_day(s, 5, NOW), Visitor.pick_day(s, 4, NOW), Visitor.visit_day(s), Visitor.pick_days(s, NOW)], [false, false, 4, []],
			"고른 뒤 못 바꿈")
	var m := _game(10)
	Master.tick(m, b, MON_1116, _rng(5))
	check_eq(Visitor.pick_days(m, MON_1116), [0, 1, 2, 3, 4, 5, 6], "월요일 0시: 월~일")
	var locked := GameState.new_game()
	Master.tick(locked, b, NOW, _rng(5))
	check_eq([Visitor.pick_days(locked, NOW), Visitor.pick_day(locked, 3, NOW)], [[], false], "잠김: 못 고름")


## ④ 고른 날 0~24시에 켜면 방문 (알림 한 번, 효과), 다른 날은 효과 없음. 오늘을 고르면 바로
func test_visit_on_day() -> void:
	var fri := MON_1116 + 4 * DAY
	for who in Visitor.IDS:
		var s := _game(18)
		Master.tick(s, b, NOW, _rng(6))
		s.visit_who = who   # 준비: 이번 주 NPC
		s.take_events()
		Visitor.pick_day(s, 4, NOW)   # 금요일
		Master.tick(s, b, fri - 1, _rng(6))   # 목 23:59:59
		check_eq([_events(s, "visitor").size(), Visitor.today(s), s.active_bonus, Master.week_bonus(s), s.premium_spares, Setting.up_chance(b, 1, s)],
				[0, "", "", "", 0, b.up_chance[1]], "%s: 고른 날 전엔 효과 없음" % who)
		Master.tick(s, b, fri, _rng(6))   # 금 0:00:00
		var ev := _events(s, "visitor")
		check_eq(ev.size(), 1, "%s: 금요일 0시 방문 알림 한 번" % who)
		if ev.size() != 1:
			continue
		check_eq(ev[0].keys(), ["type", "who", "event", "gift", "bonus"], "알림 모양")
		check_eq([ev[0]["who"], Visitor.today(s), Visitor.missed(s)], [who, who, ""], "%s: 오늘 와 있음" % who)
		match who:
			"master":
				check(b.master_bonuses.has(ev[0]["bonus"]), "명장 보너스: %s" % ev[0]["bonus"])
				check_eq([Visitor.master_bonuses_on(s, b), s.active_bonus, Master.week_bonus(s), Stats.get_all(s)["master_visits"]], [b.master_bonus_ids, ev[0]["bonus"], ev[0]["bonus"], 1],
						"명장: 그날 보너스 셋 다 (v11 C32), 방문 수 1")
			"insurer":
				check(Visitor.INSURER_EVENTS.has(ev[0]["event"]), "보험사 이벤트: %s" % ev[0]["event"])
				check_eq(Visitor.insurer_event(s), ev[0]["event"], "오늘 보험사 이벤트")
			"dealer":
				check_eq([ev[0]["gift"], s.premium_spares], [1, 1], "부품상: 고급 스페어 바로 +1")
			"magician":
				check_eq(Setting.up_chance(b, 1, s), b.up_chance[1] * 2.0, "마술사: 등급업 × 2")
		if who != "master":
			check_eq([ev[0]["bonus"], s.active_bonus, Visitor.master_bonuses_on(s, b)], ["", "", []], "%s: 명장 보너스 없음" % who)
		Master.tick(s, b, fri + DAY - 1, _rng(6))
		check_eq([_events(s, "visitor").size(), Visitor.today(s), s.premium_spares], [0, who, 1 if who == "dealer" else 0], "%s: 금 23:59:59 그대로, 알림·선물 한 번" % who)
		Master.tick(s, b, fri + DAY, _rng(6))
		check_eq([Visitor.today(s), s.active_bonus, Visitor.master_bonuses_on(s, b), Visitor.insurer_event(s), Setting.up_chance(b, 1, s)], ["", "", [], "", b.up_chance[1]], "%s: 토요일 효과 끝" % who)
	# 오늘을 고르면 다음 tick에서 바로 방문
	var t := _game(10)
	Master.tick(t, b, NOW, _rng(7))
	t.take_events()
	Visitor.pick_day(t, 2, NOW)
	Master.tick(t, b, NOW + 1, _rng(7))
	check_eq([_events(t, "visitor").size(), Visitor.today(t)], [1, "master"], "오늘을 고름: 바로 방문")


## ⑤ 놓침: no_call(요일을 안 고르고 주가 끝남) / no_show(고른 날 안 켬) → 다음에 켰을 때 알림 한 번, 쿨타임은 방문한 걸로 침
func test_missed() -> void:
	var s := _game(10)
	Master.tick(s, b, NOW, _rng(8))   # 명장 주, 전화만 받고 안 고름
	s.take_events()
	var week := Master.week_index(NOW)
	Master.tick(s, b, MON_1116 + WEEK + 60, _rng(8))
	var ev := s.take_events()
	check_eq(ev.filter(func(e): return e["type"] == "visit_missed"), [{ "type": "visit_missed", "who": "master", "reason": "no_call" }], "no_call 알림")
	check_eq(ev.map(func(e): return e["type"]), ["visit_missed", "weekly_call"], "놓침 알림 → 새 주 전화 순서")
	check(s.visit_cooldown["master"] >= week + 3, "놓쳐도 명장 쿨타임")
	check(Visitor.week_who(s) != "master", "다음 주 명장 안 옴 (쿨타임)")
	check_eq([Visitor.missed(s), Visitor.today(s)], ["", ""], "no_call은 missed가 아님 (끝난 주)")
	Master.tick(s, b, MON_1116 + WEEK + 3600, _rng(8))
	check_eq(_events(s, "visit_missed").size(), 0, "놓침 알림 두 번")
	# 몇 주를 안 켜도 놓침 알림은 한 번 (안 켠 주는 아무도 안 굴림)
	var g := _game(10)
	Master.tick(g, b, NOW, _rng(9))
	g.take_events()
	Master.tick(g, b, NOW + 5 * WEEK, _rng(9))
	var gev := g.take_events()
	check_eq([gev.filter(func(e): return e["type"] == "visit_missed").size(), gev.filter(func(e): return e["type"] == "weekly_call").size()], [1, 1],
			"5주 만에 켬: 놓침 한 번, 전화 한 번")
	# no_show: 화요일을 골랐는데 수요일에 켬 → 그 자리에서 알림, 남은 주 동안 missed
	var n := _game(10)
	Master.tick(n, b, MON_1116 + 60, _rng(10))
	Visitor.pick_day(n, 1, MON_1116 + 60)
	n.take_events()
	Master.tick(n, b, NOW, _rng(10))
	var nev := n.take_events()
	check_eq(nev, [{ "type": "visit_missed", "who": "master", "reason": "no_show" }], "no_show 알림 (방문 알림 없음)")
	check_eq([Visitor.missed(n), Visitor.today(n), n.active_bonus, Master.week_bonus(n)], ["master", "", "", ""], "no_show: 이번 주 missed = 명장, 효과 없음")
	Master.tick(n, b, NOW + 3 * DAY, _rng(10))
	Master.tick(n, b, MON_1116 + WEEK + 60, _rng(10))
	check_eq(_events(n, "visit_missed").size(), 0, "no_show 알림은 한 번 (주가 바뀌어도)")
	# 일요일을 골랐는데 다음 주 월요일에 켬 → 그때 no_show
	var u := _game(10)
	Master.tick(u, b, NOW, _rng(11))
	Visitor.pick_day(u, 6, NOW)
	u.take_events()
	Master.tick(u, b, MON_1116 + WEEK + 60, _rng(11))
	check_eq(_events(u, "visit_missed"), [{ "type": "visit_missed", "who": "master", "reason": "no_show" }], "일요일을 놓치고 월요일에 켬: no_show")
	# 방문을 받은 주는 놓침 없음
	var v := _day_with("dealer", 10)
	Master.tick(v, b, MON_1116 + WEEK + 60, _rng(12))
	check_eq(_events(v, "visit_missed").size(), 0, "방문 받은 주: 놓침 없음")


## ⑥ 명함: no_show로 놓친 주에만, 그 NPC 것만, 가진 명함은 안 나옴 (v9b: 켜 둔 시간으로 굴림). 다시 부르기 조건
func test_cards_and_recall() -> void:
	var b1 := _card_balance(1.0)
	var s := _game(10)
	Master.tick(s, b, MON_1116 + 60, _rng(13))   # 명장 주, 전화 안 받음
	Visitor.on_time(s, b1, 3600.0, _rng(13))
	check_eq([Visitor.cards(s), _events(s, "card").size()], [[], 0], "놓친 주가 아님 (아직 기다림): 명함 없음")
	Visitor.pick_day(s, 1, MON_1116 + 60)
	Master.tick(s, b, NOW, _rng(13))   # 수요일: no_show
	s.take_events()
	var r := _rng(14)
	Visitor.on_time(s, b1, 0.0, r)
	check_eq(Visitor.cards(s), [], "켜 둔 0초: 없음")
	Visitor.on_time(s, b1, 1.0, r)
	check_eq([Visitor.cards(s), _events(s, "card")], [["master"], [{ "type": "card", "who": "master" }]], "놓친 주 켜 둔 1초 (24시간 확률 1): 명장 명함")
	var st := r.state
	Visitor.on_time(s, b1, 3600.0, r)
	check_eq([Visitor.cards(s), _events(s, "card").size(), r.state == st], [["master"], 0, true], "가진 명함은 안 나옴 (난수도 안 씀)")
	# 확률: 하루 1%로 24시간 10만 번 / 50일 치 2만 번
	var p1 := _no_show_master()
	var bp := _card_balance(0.01)
	var rr := _rng(15)
	var hits := 0
	for k in 100000:
		p1.visit_cards = []   # 준비: 다시 명함 없음
		Visitor.on_time(p1, bp, DAY, rr)
		hits += p1.visit_cards.size()
	check_near(hits / 100000.0, 0.01, 0.002, "24시간에 1%: 10만 번")
	var hits50 := 0
	for k in 20000:
		p1.visit_cards = []
		Visitor.on_time(p1, bp, 50.0 * DAY, rr)
		hits50 += p1.visit_cards.size()
	p1.take_events()
	check_near(hits50 / 20000.0, 1.0 - pow(0.99, 50), 0.015, "50일 치에 한 번 이상 (1 − 0.99^50)")
	# 켜 둔 진행(Trip.advance 트럭 0)이 명함을 굴림
	var t := _no_show_master()
	Trip.advance(t, b1, 0, 600.0, _rng(16))
	check_eq([Visitor.cards(t), _events(t, "card").size()], [["master"], 1], "켜 둔 배송 10분: 명함")
	# 다시 부르기: 거절 4가지 + 명함 없음
	s.visit_cards.append("magician")   # 준비: 마술사 명함도 있음
	check(not Visitor.can_recall(s, "magician", NOW), "놓친 사람이 다른 NPC: 거절")
	check(not Visitor.recall(s, b, "magician", NOW, _rng(17)), "다른 NPC recall: false")
	check(not Visitor.can_recall(s, "master", NOW + WEEK), "놓친 주가 아님 (다음 주 시각): 거절")
	var nc := _no_show_master()
	check(not Visitor.can_recall(nc, "master", NOW), "명함 없음: 거절")
	check(Visitor.can_recall(s, "master", NOW + 3600), "놓친 주 + 그 NPC + 명함: 됨")
	check(Visitor.recall(s, b, "master", NOW + 3600, _rng(18)), "다시 부름")
	var ev := _events(s, "visitor")
	check_eq(ev.size(), 1, "다시 부르면 방문 알림")
	if ev.size() == 1:
		check_eq([ev[0]["who"], Visitor.today(s), s.active_bonus, Visitor.missed(s)], ["master", "master", ev[0]["bonus"], ""], "그 자리에서 오늘 방문 (보너스)")
	check(not Visitor.can_recall(s, "master", NOW + 7200), "이미 다시 부름: 거절")
	Master.tick(s, b, NOW + DAY - 3600 - 1, _rng(18))
	check_eq([Visitor.today(s), _events(s, "visitor").size()], ["master", 0], "자정 전까지 와 있음, 알림 한 번")
	Master.tick(s, b, MON_1116 + 3 * DAY, _rng(18))
	check_eq(Visitor.today(s), "", "다음 날: 없음")
	var got := _day_with("insurer", 10)
	got.visit_cards = ["insurer"]
	check(not Visitor.can_recall(got, "insurer", NOW), "이미 방문을 받은 주: 거절")
	Master.tick(s, b, MON_1116 + WEEK + 60, _rng(19))
	check_eq([_events(s, "visit_missed").size(), Visitor.missed(s), Visitor.cards(s)], [0, "", ["master", "magician"]], "다음 주: 놓침 알림 없음, 명함은 남음")
	note("진짜 확률: 놓친 주에 24시간 켜 두면 %s" % b.visitor_card_per_day)


## ⑦ 시계가 거꾸로 가도·몇 주를 건너뛰어도 오류 없이 상태가 맞음 (무작위 3000번: 요일 고르기·다시 부르기·배송 섞어서)
func test_clock_jumps() -> void:
	var s := _game(10)
	s.visit_cards = Visitor.IDS.duplicate()   # 준비: 다시 부르기도 섞음
	var rng := _rng(21)
	var now := NOW
	var bad := 0
	for k in 3000:
		match rng.randi_range(0, 7):
			0: now += rng.randi_range(1, 50) * WEEK
			1: now -= rng.randi_range(1, 50) * WEEK
			2: now += rng.randi_range(0, 3 * DAY)
			3: now -= rng.randi_range(0, 3 * DAY)
			4: Visitor.pick_day(s, rng.randi_range(-1, 7), now)
			5: now = int(rng.randf_range(-1.0e9, 4.0e9))   # 1938년 ~ 2096년
			6: Visitor.recall(s, b, Visitor.IDS[rng.randi_range(0, 3)], now, rng)
			7: Visitor.on_time(s, b, rng.randf_range(0.0, 3.0 * DAY), rng)
		Master.tick(s, b, now, rng)
		s.take_events()
		var ok := Visitor.IDS.has(s.visit_who) and s.visit_weekday >= -1 and s.visit_weekday <= 6 and Visitor.STATUSES.has(s.visit_status)
		ok = ok and s.visit_week == Master.week_index(now) and (Visitor.today(s) == "" or Visitor.today(s) == s.visit_who)
		ok = ok and (s.active_bonus == "" or (Visitor.today(s) == "master" and b.master_bonuses.has(s.active_bonus)))
		ok = ok and (Visitor.today(s) == "" or s.visit_status == Visitor.VISITED) and Master.week_index(now) == s.weekly_week
		if not ok:
			bad += 1
	check_eq(bad, 0, "3000번 중 상태가 이상한 번")
	# 거꾸로 한 주: 새 주로 봄 (전화), 쿨타임이 너무 멀어지면 풀림
	var c := _game(10)
	Master.tick(c, b, NOW, _rng(22))   # 명장 주 (쿨타임 걸림)
	c.take_events()
	Master.tick(c, b, NOW - WEEK, _rng(22))
	check_eq(_events(c, "weekly_call").size(), 1, "시계가 한 주 거꾸로: 새 주 전화")
	var masters := 0
	for seed_value in 40:
		var m := _game(10)
		Master.tick(m, b, NOW, _rng(100 + seed_value))
		Master.tick(m, b, NOW - 50 * WEEK, _rng(200 + seed_value))
		if Visitor.week_who(m) == "master":
			masters += 1
	check(masters > 0, "50주 거꾸로: 명장 쿨타임이 풀림 (40번 중 %d번 명장)" % masters)


## [예]: 보험사가 온 날만 가입, 그날만 유효. [아니오]를 눌러도(= 아무 함수도 안 부름) 그날 다시 [예] 가능
func test_join() -> void:
	var m := _day_with("magician", 18)
	check_eq([Visitor.join_insurance(m, NOW), Visitor.is_insured(m), Visitor.insurer_event(m)], [false, false, ""], "마술사 날: 가입 안 됨")
	var s := _day_with("insurer", 18)
	check(Visitor.INSURER_EVENTS.has(Visitor.insurer_event(s)), "보험사 이벤트: %s" % Visitor.insurer_event(s))
	check(not Visitor.is_insured(s), "누르기 전에 가입됨")
	check_eq([Visitor.join_insurance(s, NOW + 3600), Visitor.is_insured(s), s.insured_day], [true, true, D], "[예] → 가입")
	check(Visitor.join_insurance(s, NOW + 7200), "두 번 눌러도 true")
	check(not Visitor.join_insurance(s, NOW + DAY), "다음 날 시각으로는 가입 안 됨")
	Master.tick(s, b, NOW + DAY, _rng(11))
	check_eq([Visitor.today(s), Visitor.is_insured(s), Visitor.insurer_event(s)], ["", false, ""], "다음 날: 보험 끝")
	# 보험사 이벤트는 두 가지가 다 나옴 (많이 굴려 비율)
	var counts := { "partner_discount": 0, "recovery": 0 }
	var r := _rng(12)
	for k in 2000:
		var v := _game(10)
		_arrive(v, "insurer", NOW, r)
		counts[_events(v, "visitor")[0]["event"]] += 1
	check_near(counts["partner_discount"] / 2000.0, 0.5, 0.05, "제휴 할인 비율 (%s)" % [counts])


## 보험료 = round(강화 비용(할인 전) × 퍼짐 확률(표 값) × 10). +17 이하·가입 안 함 → 0. 엔진 보호·명장 감소는 보험료에 안 들어감
func test_insure_fee() -> void:
	var s := _day_with("insurer", 18, "recovery", true)
	for star in [18, 20, 22, 29]:
		s.truck(0).star = star
		var want := roundi(Economy.base_enhance_cost(b, star) * b.destroy[star] * 10.0)
		check_eq([Enhance.insure_fee(s, b, 0), Economy.insure_fee(b, star, s)], [want, want], "+%d 보험료" % star)
		note("+%d: 강화 비용 %d원, 보험료 %d원 (%.2f배)" % [star, Economy.base_enhance_cost(b, star), want, want / float(Economy.base_enhance_cost(b, star))])
	check_eq(Economy.insure_fee(b, 20, s), roundi(Economy.base_enhance_cost(b, 20) * 0.4), "+20 = 비용 × 0.4 (퍼짐 4% × 10)")
	for star in [0, 10, 17]:
		s.truck(0).star = star
		check_eq(Enhance.insure_fee(s, b, 0), 0, "+%d 보험료 0 (퍼짐 0)" % star)
	s.truck(0).star = 30
	check_eq(Enhance.insure_fee(s, b, 0), 0, "+30 보험료 0")
	s.truck(0).star = 20
	var ecu := s.truck(0).part("ecu")
	ecu["grade"] = 4
	ecu["lines"] = ["engine_guard", "engine_guard", "engine_guard"]
	check_eq(Enhance.insure_fee(s, b, 0), roundi(Economy.base_enhance_cost(b, 20) * 0.4), "엔진 보호가 있어도 표 값으로")
	var no := _day_with("insurer", 20, "recovery", false)
	check_eq(Enhance.insure_fee(no, b, 0), 0, "가입 안 함: 0")
	var p := _day_with("insurer", 20, "partner_discount", true)
	check_eq([Enhance.insure_fee(p, b, 0), Economy.enhance_cost(b, 20, p)],
			[roundi(Economy.base_enhance_cost(b, 20) * 0.4), roundi(Economy.base_enhance_cost(b, 20) * 0.5)], "제휴 할인 날: 보험료는 원래 비용 기준")


## 가입한 날 +18 이상: 강화 비용 + 보험료가 나가고, 퍼짐이 떠도 실패(단계 유지), 스페어 안 씀. 스페어 없이도 누름. 확률 표시는 퍼짐 0
func test_insured_enhance() -> void:
	var bd := _balance_at(18, 0.0, 1.0)   # +18 늘 퍼짐
	var s := _day_with("insurer", 18, "recovery", true)
	s.spares = 0
	var t := s.truck(0)
	check_eq(Enhance.block_reason(s, bd, 0), Enhance.Block.NONE, "보험: 스페어 0이어도 누름")
	var pay := Economy.enhance_cost(bd, 18, s) + Economy.insure_fee(bd, 18, s)
	check_eq(pay, Economy.base_enhance_cost(bd, 18) + roundi(Economy.base_enhance_cost(bd, 18) * 10.0), "+18 퍼짐 100%: 비용 + 비용 × 10")
	var m0 := s.money
	var r := Enhance.try_enhance(s, bd, 0, _rng(13))
	check_eq([r["result"], r["insured"], r["drop_to"], t.star, s.spares, m0 - s.money, t.fail_count, t.destroy_count],
			[Enhance.Result.FAIL, true, -1, 18, 0, pay, 1, 0], "보험: 퍼짐 → 실패, +18 그대로, 돈 = 비용 + 보험료")
	check_eq(Enhance.chances_for(bd, s, 0), { "success": 0.0, "fail": 1.0, "destroy": 0.0 }, "보험 확률: 퍼짐 0, 실패 1")
	var c := Enhance.chances_for(b, s, 0)
	check_near(c["fail"], 1.0 - b.success[18], 1e-12, "진짜 +18: 실패 = 1 − 성공")
	s.money = pay - 1
	check_eq(Enhance.block_reason(s, bd, 0), Enhance.Block.NO_MONEY, "비용 + 보험료에 1원 모자람")
	s.money = pay
	check_eq(Enhance.block_reason(s, bd, 0), Enhance.Block.NONE, "딱 맞음")
	# +17: 보험료 0, 확률 그대로, 스페어 필요 없음 (퍼짐 0)
	t.star = 17
	s.money = 10 ** 15
	check_eq([Enhance.insure_fee(s, b, 0), Enhance.chances_for(b, s, 0), Enhance.block_reason(s, b, 0)],
			[0, Enhance.chances(b, 17), Enhance.Block.NONE], "+17: 보험료 0, 확률 그대로")
	# 가입 안 한 날: 퍼짐 → +15, 스페어 −1, 스페어 없으면 못 누름
	var n := _day_with("insurer", 18, "partner_discount", false)
	check_eq(Enhance.block_reason(n, bd, 0), Enhance.Block.NO_SPARE, "가입 안 함: 스페어 필요")
	n.spares = 2
	var rn := Enhance.try_enhance(n, bd, 0, _rng(14))
	check_eq([rn["result"], rn["insured"], rn["drop_to"], n.truck(0).star, n.spares], [Enhance.Result.DESTROY, false, 15, 15, 1], "가입 안 함: +15")
	# 10만 번: 가입한 +20은 퍼짐 0, 성공률 그대로
	var w := _day_with("insurer", 20, "recovery", true)
	var counts := [0, 0, 0]
	var rr := _rng(15)
	for k in 100000:
		w.truck(0).star = 20
		counts[Enhance.try_enhance(w, b, 0, rr)["result"]] += 1
	check_eq(counts[Enhance.Result.DESTROY], 0, "가입한 +20 10만 번: 퍼짐 0")
	check_near(counts[Enhance.Result.SUCCESS] / 100000.0, b.success[20], 0.01, "성공률 그대로")


## 제휴 할인: 그날 가입한 사람만 강화 비용 50% (모든 단계), 가입 안 했거나 복구 보험 날이면 그대로. N번 시도 = 실제로 누른 횟수
func test_partner_discount() -> void:
	var p := _day_with("insurer", 5, "partner_discount", true)
	var no := _day_with("insurer", 5, "partner_discount", false)
	var rec := _day_with("insurer", 5, "recovery", true)
	for star in [0, 5, 17, 18, 25]:
		var base := Economy.base_enhance_cost(b, star)
		check_eq([Economy.enhance_cost(b, star, p), Economy.enhance_cost(b, star, no), Economy.enhance_cost(b, star, rec)],
				[roundi(base * 0.5), base, base], "+%d 비용: 가입 50%% / 안 함 / 복구 보험 날" % star)
	var m0 := p.money
	Enhance.try_enhance(p, b, 0, _rng(16))
	check_eq(m0 - p.money, roundi(Economy.base_enhance_cost(b, 5) * 0.5), "+5 실제로 빠진 돈 = 반값 (보험료 0)")
	# tries: 늘 실패(퍼짐은 보험이 막음)하는 +18로 BLOCKED까지 누른 횟수
	var bf := _balance_at(18, 0.0, 0.05)
	var q := _day_with("insurer", 18, "partner_discount", true, 0)
	var one := Economy.enhance_cost(bf, 18, q) + Economy.insure_fee(bf, 18, q)
	check_eq(one, roundi(Economy.base_enhance_cost(bf, 18) * 0.5) + roundi(Economy.base_enhance_cost(bf, 18) * 0.05 * 10.0), "1번 = 반값 + 보험료")
	q.money = one * 7 + 123
	var want := Economy.tries(q, bf, 0)
	var pressed := 0
	while Enhance.try_enhance(q, bf, 0, _rng(17))["result"] != Enhance.Result.BLOCKED:
		pressed += 1
	check_eq([want, pressed, q.truck(0).star], [7, 7, 18], "N번 시도 가능 = 실제로 누른 횟수 (가입·제휴 할인)")


## 복구 보험: 그날 가입 안 하고 퍼지면 +15 대신 +17 (스페어는 1개 씀). 다른 날·제휴 할인 날은 +15
func test_recovery() -> void:
	var bd := _balance_at(20, 0.0, 1.0)
	for c in [["recovery", 17], ["partner_discount", 15]]:
		var s := _day_with("insurer", 20, c[0], false)
		s.spares = 3
		var r := Enhance.try_enhance(s, bd, 0, _rng(18))
		check_eq([r["result"], r["drop_to"], r["premium"], s.truck(0).star, s.spares], [Enhance.Result.DESTROY, c[1], false, c[1], 2],
				"%s 날 가입 안 하고 퍼짐 → +%d" % c)
	var other := _day_with("magician", 20)
	other.insurer_event = "recovery"   # 지난 보험사 이벤트가 남아 있어도 오늘 보험사가 없으면 안 걸림
	other.spares = 1
	check_eq(Enhance.try_enhance(other, bd, 0, _rng(19))["drop_to"], 15, "보험사 없는 날: +15")
	var cheat := _day_with("insurer", 22, "recovery", false)
	Enhance.force_destroy(cheat, b, 0)
	check_eq(cheat.truck(0).star, 17, "치트 F5도 복구 보험 날이면 +17")


## 중고 부품상: 그날 처음 tick에 고급 스페어 +1 (알림에 gift), 같은 날 다시 켜도 한 번. 고급 스페어는 [고급 스페어 쓰기]가 켜져 있으면 먼저 써서 +17
func test_dealer_and_premium() -> void:
	var s := _game(18)
	_arrive(s, "dealer", NOW, _rng(20))
	check_eq(_events(s, "visitor"), [{ "type": "visitor", "who": "dealer", "event": "", "gift": 1, "bonus": "" }], "부품상 알림 (gift 1)")
	check_eq(s.premium_spares, 1, "고급 스페어 +1")
	Master.tick(s, b, NOW + 3600, _rng(20))
	var r := Save.from_dict(JSON.parse_string(JSON.stringify(Save.to_dict(s, 1794000000))), b)   # 같은 날 껐다 켬
	var again: GameState = r["state"]
	Master.tick(again, b, NOW + 7200, _rng(21))
	check_eq([s.premium_spares, _events(s, "visitor").size(), again.premium_spares, _events(again, "visitor").size(), Visitor.today(again)],
			[1, 0, 1, 0, "dealer"], "같은 날 다시 tick·껐다 켜도 선물 한 번")
	# 퍼짐: 켜짐 + 고급 있음 → 고급 → +17 / 꺼짐 → 보통 → +15 / 켜짐 + 고급 0 → 보통 → +15
	var bd := _balance_at(20, 0.0, 1.0)
	for c in [[true, 1, 1, 17, true, 0, 1], [false, 1, 1, 15, false, 1, 0], [true, 0, 1, 15, false, 0, 0]]:
		var g := _game(20)
		g.use_premium = c[0]
		g.premium_spares = c[1]
		g.spares = c[2]
		var out := Enhance.try_enhance(g, bd, 0, _rng(22))
		check_eq([out["result"], out["drop_to"], out["premium"], g.truck(0).star, g.premium_spares, g.spares],
				[Enhance.Result.DESTROY, c[3], c[4], c[3], c[5], c[6]], "쓰기 %s, 고급 %d, 보통 %d" % [c[0], c[1], c[2]])
	# "+18 이상은 스페어 1개" = 보통 + (켜져 있으면) 고급
	var k := _game(18)
	k.premium_spares = 2
	check_eq([Enhance.block_reason(k, b, 0), Economy.tries(k, b, 0)], [Enhance.Block.NO_SPARE, 0], "꺼져 있고 보통 0: 못 누름")
	k.use_premium = true
	check_eq(Enhance.block_reason(k, b, 0), Enhance.Block.NONE, "켜져 있고 고급 2: 누름")
	check_eq(Economy.tries(k, b, 0), floori(float(k.money) / Economy.enhance_cost(b, 18, k)), "tries도 고급을 셈")
	check_eq(k.usable_spares(), 2, "쓸 수 있는 스페어 = 고급 2")
	# 복구 보험 + 고급 스페어: 둘 다 +17
	var both := _day_with("insurer", 25, "recovery", false)
	both.use_premium = true
	both.premium_spares = 1
	Enhance.force_destroy(both, b, 0)
	check_eq([both.truck(0).star, both.premium_spares], [17, 0], "복구 보험 + 고급: +17")


## 화면 안내용 Enhance.drop_to: 아무것도 안 바꾸고, 바로 뒤 force_destroy가 내려가는 단계와 같음
func test_drop_to() -> void:
	# [오늘 온 NPC, 보험사 이벤트, 단계, 고급 쓰기, 고급 수, 기대 단계]
	for c in [["magician", "", 20, false, 0, 15], ["magician", "", 20, true, 1, 17], ["magician", "", 20, true, 0, 15],
			["magician", "", 20, false, 1, 15], ["insurer", "recovery", 22, false, 0, 17], ["insurer", "recovery", 22, true, 1, 17],
			["insurer", "partner_discount", 22, false, 0, 15], ["insurer", "recovery", 16, false, 0, 16], ["magician", "", 16, true, 1, 16]]:
		var s := _day_with(c[0], c[2], c[1], false)
		s.use_premium = c[3]
		s.premium_spares = c[4]
		s.spares = 2
		var what := "%s %s +%d 고급 쓰기 %s 고급 %d" % c.slice(0, 5)
		check_eq(Enhance.drop_to(s, b, 0), c[5], what)
		check_eq([s.truck(0).star, s.spares, s.premium_spares], [c[2], 2, c[4]], what + ": 상태 그대로")
		check_eq(Enhance.force_destroy(s, b, 0)["drop_to"], c[5], what + ": force_destroy와 같음")


## 마술사 날: 세팅 등급업 확률 × 2 (최대 1), 천장 카운터는 그대로 쌓임. 다른 날은 그대로
func test_magician() -> void:
	var m := _day_with("magician", 10)
	var plain := _day_with("insurer", 10)
	check_eq([Setting.up_chance(b, 0, m), Setting.up_chance(b, 1, m), Setting.up_chance(b, 2, m), Setting.up_chance(b, 3, m), Setting.up_chance(b, 4, m)],
			[0.6, 0.16, 0.04, 0.016, 0.0], "마술사 날 × 2 (스냅샷 4번 '마술사 날 확률', v11 C47 레이싱 0.8% → 1.6%)")
	check_eq(Setting.up_chance(b, 1, plain), 0.08, "보험사 날: 그대로")
	var d := real_balance_dict()
	d["setting"]["up_chance"][0] = 0.7
	check_eq(Setting.up_chance(Balance.from_dict(d), 0, m), 1.0, "70% × 2 → 1")
	d["setting"]["ceiling"] = [1000000000, 1000000000, 1000000000, 1000000000]
	var bnc: Balance = Balance.from_dict(d)
	var rng := _rng(23)
	var ups := 0
	for k in 100000:
		var p := m.truck(0).part("cargo_box")
		p["grade"] = 1
		p["pending"] = null
		if Setting.try_roll(m, bnc, 0, "cargo_box", rng)["grade_up"]:
			ups += 1
	check_near(ups / 100000.0, 0.16, 0.01, "스트리트 → 스포츠 10만 번 (8% × 2)")
	# 천장 카운터: 마술사 날에도 등급업 못 하면 +1
	var c := _day_with("magician", 10)
	var box := c.truck(0).part("cargo_box")
	box["grade"] = 3
	var cr := _rng(24)
	var before: int = box["counters"][3]
	var res := Setting.try_roll(c, b, 0, "cargo_box", cr)
	Setting.choose(c, 0, "cargo_box", false)
	check_eq(box["counters"][3], 0 if res["grade_up"] else before + 1, "천장 카운터 쌓임")
	note("마술사 날 스트리트 → 스포츠 %d/10만" % ups)


## ⑩ 저장 형식 14: 주간 방문 칸 왕복 (visitor_today·active_bonus는 저장 안 함 → tick이 같은 NPC·보너스로, 알림 다시 안 줌),
## 형식 13(명장 요일·visitor_next 있음) 읽힘 → 버리고 첫 tick에 명장 전화, 범위·모양
func test_save_v14() -> void:
	var keys := ["master_unlocked", "master_bonus", "premium_spares", "use_premium", "visitor_day", "insurer_event", "insured_day",
			"visit_week", "visit_who", "visit_weekday", "visit_status", "visit_cooldown", "visit_cards"]
	var s := _day_with("insurer", 20, "partner_discount", true)
	s.premium_spares = 3
	s.use_premium = true
	s.visit_cards = ["dealer", "master"]
	var want := []
	for k in keys:
		want.append(s.get(k))
	var r := Save.from_dict(JSON.parse_string(JSON.stringify(Save.to_dict(s, 1794000000))), b)
	check_eq(r["status"], Save.Status.OK, "읽기 (%s)" % r["error"])
	if r["state"] != null:
		var g: GameState = r["state"]
		var got := []
		for k in keys:
			got.append(g.get(k))
		check_eq(got, want, "형식 14 칸")
		check_eq([g.visitor_today, g.active_bonus, Visitor.is_insured(g)], ["", "", false], "visitor_today·active_bonus는 저장 안 함 (tick 전)")
		Master.tick(g, b, NOW + 3600, _rng(25))
		check_eq([Visitor.today(g), Visitor.is_insured(g), Visitor.insurer_event(g), g.take_events()],
				["insurer", true, "partner_discount", []], "다시 켜고 tick: 같은 보험사·가입 그대로·이벤트 같음, 알림 없음")
		check_eq(Economy.enhance_cost(b, 20, g), roundi(Economy.base_enhance_cost(b, 20) * 0.5), "다시 켜도 제휴 할인")
	# 명장 날 껐다 켬: 같은 보너스, 방문 수 그대로
	var m := _day_with("master", 20)
	var bonus := m.active_bonus
	var rm := Save.from_dict(JSON.parse_string(JSON.stringify(Save.to_dict(m, 1794000000))), b)
	if rm["state"] != null:
		var gm: GameState = rm["state"]
		Master.tick(gm, b, NOW + 7200, _rng(26))
		check_eq([gm.active_bonus, Master.week_bonus(gm), Stats.get_all(gm)["master_visits"], _events(gm, "visitor").size()], [bonus, bonus, 1, 0],
				"명장 날 다시 켬: 같은 보너스, 방문 한 번")
	# 기다리는 중(고른 요일) 저장 → 그날 켜면 방문
	var w := _game(10)
	Master.tick(w, b, NOW, _rng(27))
	Visitor.pick_day(w, 5, NOW)
	var rw := Save.from_dict(JSON.parse_string(JSON.stringify(Save.to_dict(w, 1794000000))), b)
	if rw["state"] != null:
		var gw: GameState = rw["state"]
		Master.tick(gw, b, MON_1116 + 5 * DAY + 60, _rng(27))
		check_eq([Visitor.visit_day(gw), Visitor.today(gw), _events(gw, "weekly_call").size()], [5, "master", 0], "고른 토요일 저장 → 토요일에 방문")
	# 형식 13: 명장 요일·visitor_next는 버리고 처음 값 → 첫 tick에 명장 예고 전화
	var d13 := Save.to_dict(_game(18), 1794000000)
	d13["version"] = 13
	for k in ["visit_week", "visit_who", "visit_weekday", "visit_status", "visit_cooldown", "visit_cards"]:
		d13.erase(k)
	d13.merge({ "master_day": 2, "master_next_day": 4, "master_week": 2967, "master_bonus": "success_mult", "master_bonus_week": 2967,
			"master_next_bonus": "", "master_notice_week": 2967, "master_visit_week": -1, "visitor_next": { "insurer": D + 3, "dealer": D + 9 } }, true)
	var r13 := Save.from_dict(JSON.parse_string(JSON.stringify(d13)), b)
	check_eq(r13["status"], Save.Status.OK, "형식 13 읽기 (%s)" % r13["error"])
	if r13["state"] != null:
		var g13: GameState = r13["state"]
		check_eq([g13.visit_week, g13.visit_who, g13.visit_weekday, g13.visit_status, g13.visit_cooldown, g13.visit_cards, g13.get("master_day"),
				g13.get("visitor_next")], [-1, "", -1, "", {}, [], null, null], "형식 13: 주간 방문 처음 값, 명장 요일·visitor_next 없음")
		Master.tick(g13, b, NOW, _rng(28))
		check_eq([_events(g13, "weekly_call"), Master.week_bonus(g13)], [[{ "type": "weekly_call", "who": "master" }], ""], "형식 13 +18: 첫 tick에 명장 전화")
	# 범위 밖·모르는 값
	var dc := Save.to_dict(s, 1794000000)
	dc["visit_weekday"] = 9
	dc["visit_status"] = "lost"
	dc["visit_cooldown"] = { "master": 2970.7, "clown": 3 }
	dc["visit_cards"] = ["dealer", "clown", "dealer", 3]
	var rc := Save.from_dict(dc, b)
	if rc["state"] != null:
		check_eq([rc["state"].visit_weekday, rc["state"].visit_status, rc["state"].visit_cooldown, rc["state"].visit_cards],
				[6, "", { "master": 2970 }, ["dealer"]], "요일 9 → 6, 모르는 상태 → \"\", 모르는 NPC·겹친 명함 버림, 소수 버림")
	var du := Save.to_dict(s, 1794000000)
	du["visit_who"] = "clown"
	var ru := Save.from_dict(du, b)
	if ru["state"] != null:
		check_eq([ru["state"].visit_who, ru["state"].visit_week, ru["state"].visit_weekday], ["", -1, -1], "모르는 이번 주 NPC → 다시 굴리게 비움")
	for bad in [["visit_week", "이번 주"], ["visit_who", 3], ["visit_weekday", null], ["visit_status", []], ["visit_cooldown", [1]],
			["visit_cards", {}], ["master_unlocked", 1], ["master_bonus", 3], ["visitor_day", "어제"], ["premium_spares", "많이"]]:
		var db := Save.to_dict(s, 1794000000)
		db[bad[0]] = bad[1]
		check_eq(Save.from_dict(db, b)["status"], Save.Status.BROKEN, "%s = %s 를 못 걸러냄" % bad)
	var dn := Save.to_dict(s, 1794000000)
	dn["visit_cooldown"] = { "master": "다음 주" }
	check_eq(Save.from_dict(dn, b)["status"], Save.Status.BROKEN, "visit_cooldown 값이 숫자가 아님")


## visitors 숫자 검사
func test_bad_numbers() -> void:
	var cases := [
		[func(d): d.erase("visitors"), "\"visitors\" 묶음이 없음"],
		[func(d): d["visitors"].erase("cooldown_weeks"), "visitors.cooldown_weeks 이 없음"],
		[func(d): d["visitors"]["cooldown_weeks"] = [4, 3], "visitors.cooldown_weeks = [4, 3]"],
		[func(d): d["visitors"]["cooldown_weeks"] = [0, 4], "visitors.cooldown_weeks[0] = 0"],
		[func(d): d["visitors"]["cooldown_weeks"] = [3, 4.5], "visitors.cooldown_weeks[1] = 4.5"],
		[func(d): d["visitors"]["cooldown_weeks"] = [3], "visitors.cooldown_weeks 길이가 1개"],
		[func(d): d["visitors"].erase("card_per_day"), "visitors.card_per_day 이 없음"],
		[func(d): d["visitors"]["card_per_day"] = -0.1, "visitors.card_per_day = -0.1"],
		[func(d): d["visitors"]["card_per_day"] = 1.5, "visitors.card_per_day = 1.5"],
		[func(d): d["visitors"].erase("weights"), "visitors.weights 가 없거나"],
		[func(d): d["visitors"]["weights"].erase("dealer"), "visitors.weights.dealer 이 없음"],
		[func(d): d["visitors"]["weights"]["master"] = 0, "visitors.weights.master = 0"],
		[func(d): d["visitors"]["weights"]["clown"] = 1, "visitors.weights.clown 는 모르는 NPC"],
		[func(d): d["visitors"]["insurer"]["fee_mult"] = -1, "visitors.insurer.fee_mult = -1"],
		[func(d): d["visitors"]["insurer"]["events"]["partner_discount"] = 1.0, "visitors.insurer.events.partner_discount = 1"],
		[func(d): d["visitors"]["insurer"]["events"]["recovery_star"] = 30, "visitors.insurer.events.recovery_star = 30"],
		[func(d): d["visitors"]["insurer"].erase("events"), "visitors.insurer.events 가 없거나"],
		[func(d): d["visitors"]["magician"]["up_mult"] = 0.5, "visitors.magician.up_mult = 0.5"],
		[func(d): d["visitors"]["dealer"]["premium_spares"] = 1.5, "visitors.dealer.premium_spares = 1.5"],
		[func(d): d["visitors"]["dealer"]["premium_drop_to"] = -1, "visitors.dealer.premium_drop_to = -1"],
		[func(d): d["visitors"].erase("dealer"), "visitors.dealer 가 없거나"],
		[func(d): d["setting"]["maint_cut_cap"] = 1.5, "setting.maint_cut_cap = 1.5"],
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
