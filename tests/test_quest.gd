## quest.gd: 퀘스트 목록 순서·조건·보상, 조건 기록(배송·세팅·스페어), 새 게임 1시간 (v5)
extends "res://tests/test_base.gd"

const Balance = preload("res://scripts/core/balance.gd")
const Driver = preload("res://scripts/core/driver.gd")
const GameState = preload("res://scripts/core/game_state.gd")
const Quest = preload("res://scripts/core/quest.gd")
const Setting = preload("res://scripts/core/setting.gd")
const Stats = preload("res://scripts/core/stats.gd")
const Trip = preload("res://scripts/core/trip.gd")
const TruckState = preload("res://scripts/core/truck_state.gd")

var b: Balance = Balance.load_file()

## v9 C2: 첫 3시간용 4개를 끼움 (first_ability, first_junk, parcels_100, first_upgrade).
## v9 C3: 첫 3시간 빈 구간 20분 이하로 순서를 바꾸고 배송 N건 9개를 더함 (tune_sim --first3h)
## v11 C15: long_first (장거리 의뢰 1번 완료)는 맨 끝으로 (전화가 와야 해서 끝내지 못하는 유저가 장 할 일을 못 보지 않게)
## v11 C20: 손으로 하는 할 일 (상자·지도·업그레이드 3·미니게임·상자 5·돌리기 10·잡옵 5·작은 창 10분), first_junk·parcels_100·
##   first_upgrade·parcels_200 뺌. C20 고침: 앞 10개 = 튜토리얼 (small_10까지), level_5 앞으로, night_2 옛 자리 (test_quest_v20). C24: box_first 뒤 ticket_first (튜토리얼 11개)
## v11 C27: 배송 N건 할 일 8개를 사이사이로 (100·250·550 = 첫 1시간, 1200~3750 뒤로 펴기, 튜토리얼 12개, test_quest_v20)
const IDS := ["first_parcel", "parcels_20", "first_enhance", "first_setting", "fuse_first", "box_first", "ticket_first", "map_open", "first_ability", "upgrade_3",
		"minigame_first", "parcels_100", "small_10", "star_3", "setting_street", "level_5", "parcels_250", "roll_10", "box_3", "parcels_550",
		"star_5", "ecu_first", "junk_5", "warehouse_2", "parcels_1200", "star_8", "parcels_1700", "setting_sport", "night_2", "parcels_2000",
		"star_10", "parcels_3500", "level_10", "warehouse_3", "star_12", "first_spare", "parcels_3750", "level_20", "setting_racing", "star_15", "star_18", "found_agency", "first_helper", "tire_first",
		"turbo_first", "contract_first", "suburb_rank3", "suburb_first", "go_downtown", "downtown_rank5", "downtown_first", "long_first"]


func _quest_ids(events: Array) -> Array:
	return events.filter(func(ev): return ev["type"] == "quest_done").map(func(ev): return ev["id"])


## v5 C1 ⑨: 목록 22개 (v7a +3, v7b +3, v9 +4 +9 = 41, v11 C9 장 +5 = 46, v11 C20 +8 −4 = 50), 처음 차례·진행, 조건이 안 찼으면 아무 일 없음
func test_list_and_first() -> void:
	check_eq(Quest.count(b), 52, "퀘스트 수 (v11 C65 fuse_first)")
	var ids := []
	for q in b.quests:
		ids.append(q["id"])
	check_eq(ids, IDS, "순서")
	var s := GameState.new_game()
	check_eq(Quest.current(b, s)["id"], "first_parcel", "처음 차례")
	check_eq(Quest.progress(b, s), [0, 1], "처음 진행")
	check(not Quest.check(s, b), "조건이 안 찼는데 끝남")
	check_eq([s.quest_index, s.money, s.take_events()], [0, 0, []], "안 끝났는데 상태가 바뀜")
	s.parcels_total = 7
	s.quest_index = 1
	check_eq(Quest.progress(b, s), [7, 20], "parcels_20 진행 7/20")


## v5 C1 ⑨: 조건을 미리 넘긴 퀘스트는 check 한 번에 하나씩, 보상(돈·경험치)은 정확히 한 번, 다 끝나면 {}
func test_all_in_order_one_per_check() -> void:
	var s := GameState.new_game()
	# 41개 조건을 전부 미리 채움 (v7a: 창업, 보조 트럭 1대, 타이어 돌림, v7b: 장거리 1바퀴, 터보 돌림, 계약 1개,
	# v9: 능력치 1포인트, 잡옵 도감 1칸, 배송 3,750건, 업그레이드 Lv1)
	s.parcels_total = 3750
	s.ability_points = 1
	s.abilities = { "unload": 1 }
	s.junk_seen[Stats.cell("junk_ride", 0)] = 1
	s.depot_upgrades = { "zone": 3 }
	s.truck(0).star = 18
	s.setting_rolls = 10
	for g in 5:   # v11 C20: 잡옵 도감 5칸, 상자 5개, 지도, 미니게임, 작은 창 10분
		s.junk_seen[Stats.cell("junk_ride", g)] = 1
	s.boxes_opened = 5
	s.tickets_used = 1   # v11 C24
	s.fusions = 1   # v11 C65
	s.map_opened = true
	s.minigames = 1
	s.small_seconds = 600.0
	s.truck(0).part("cargo_box")["grade"] = 3
	s.parts_rolled["ecu"] = true
	s.warehouse_level = 3
	s.night_level = 2
	s.driver_level = 20
	s.spares_bought = 1
	s.company_stage = GameState.AGENCY
	s.trucks.append(TruckState.new())
	s.parts_rolled["tire"] = true
	s.long_jobs = 1   # v11 C15 장거리 의뢰 1번 완료
	s.parts_rolled["turbo"] = true
	s.contracts = [1]
	s.company_stage = 2   # v11 C9: 도시 진출, 주택가·도시 1위를 한 적 있음
	s.chapter_firsts = { 2: { "day": -1, "sales": 0.0, "rival": 0.0 }, 3: { "day": -1, "sales": 0.0, "rival": 0.0 } }
	var money := 0
	var xp := 0
	for k in IDS.size():
		var q := Quest.current(b, s)
		check_eq(q["id"], IDS[k], "%d번째 차례" % (k + 1))
		check(Quest.check(s, b), "%d번째(%s)가 안 끝남" % [k + 1, IDS[k]])
		check_eq(s.quest_index, k + 1, "%d번째 뒤 번호 (한 번에 하나)" % (k + 1))
		money += q["money"]
		xp += q["xp"]
	check_eq(s.money, money, "보상 돈 합")
	var events := s.take_events()
	check_eq(_quest_ids(events), IDS, "끝난 알림 순서")
	var done: Array = events.filter(func(ev): return ev["type"] == "quest_done")
	check_eq(done[0], { "type": "quest_done", "id": "first_parcel", "xp": 200, "money": 10000 }, "첫 알림 모양")
	check_eq(Quest.current(b, s), {}, "다 끝나면 current {}")
	check_eq(Quest.progress(b, s), [0, 0], "다 끝나면 progress [0, 0]")
	check(not Quest.check(s, b), "다 끝났는데 또 끝남")
	check_eq([s.money, s.quest_index], [money, IDS.size()], "다 끝난 뒤 check: 상태 그대로")
	note("%d개 보상 합: 경험치 %d, 돈 %d원" % [IDS.size(), xp, money])


## v5 C1 ⑨: 종류별 조건 — 차례가 왔을 때 지금 값 ≥ target이면 끝남. 세팅 등급은 고른 뒤에만, 단계는 트럭 중 가장 높은 것
func test_conditions_by_kind() -> void:
	var cases := [   # [퀘스트 id, 상태를 바꾸는 함수, 바꾸기 전 진행, 바꾼 뒤 진행]
		["first_parcel", func(s): s.parcels_total = 1, [0, 1], [1, 1]],
		["first_enhance", func(s): s.truck(1).star = 1, [0, 1], [1, 1]],   # 트럭 1이 올라도
		["first_setting", func(s): s.setting_rolls = 1, [0, 1], [1, 1]],
		["ecu_first", func(s): s.parts_rolled["ecu"] = true, [0, 1], [1, 1]],
		["warehouse_2", func(s): s.warehouse_level = 2, [1, 2], [2, 2]],
		["level_5", func(s): s.driver_level = 5, [1, 5], [5, 5]],
		["night_2", func(s): s.night_level = 2, [1, 2], [2, 2]],
		["first_spare", func(s): s.spares_bought = 1, [0, 1], [1, 1]],
		["first_ability", func(s): s.abilities = { "kind": 1 }, [0, 1], [1, 1]],   # v9
		["junk_5", func(s): for g in 5: s.junk_seen[Stats.cell("junk_gloss", g)] = 3, [0, 5], [5, 5]],   # v11 C20
		["upgrade_3", func(s): s.depot_upgrades = { "box": 2, "zone": 1 }, [0, 3], [3, 3]],
		["fuse_first", func(s): s.fusions = 1, [0, 1], [1, 1]],   # v11 C65
		["box_first", func(s): s.boxes_opened = 1, [0, 1], [1, 1]],
		["ticket_first", func(s): s.tickets_used = 1, [0, 1], [1, 1]],   # v11 C24
		["box_3", func(s): s.boxes_opened = 4, [0, 3], [4, 3]],   # v11 C18b box_5 → box_3
		["map_open", func(s): Quest.note_map_open(s), [0, 1], [1, 1]],
		["minigame_first", func(s): s.minigames = 1, [0, 1], [1, 1]],
		["roll_10", func(s): s.setting_rolls = 10, [0, 10], [10, 10]],
		["small_10", func(s): Quest.note_small(s, 600.0), [0, 10], [10, 10]],
	]
	for c in cases:
		var s := GameState.new_game()
		s.trucks.append(TruckState.new())
		s.quest_index = IDS.find(c[0])
		var id: String = c[0]
		check_eq(Quest.progress(b, s), c[2], "%s 바꾸기 전 진행" % id)
		check(not Quest.check(s, b), "%s: 조건 전에 끝남" % id)
		c[1].call(s)
		check_eq(Quest.progress(b, s), c[3], "%s 바꾼 뒤 진행" % id)
		check(Quest.check(s, b), "%s: 조건이 찼는데 안 끝남" % id)
	# 세팅 등급: 돌려서 등급업이 떠도 고르기 전에는 안 셈
	var s2 := GameState.new_game()
	s2.quest_index = IDS.find("setting_street")
	var p := s2.truck(0).part("cargo_box")
	p["pending"] = { "grade": 1, "lines": ["speed", "speed"] }
	check(not Quest.check(s2, b), "고르기 전 새 상태로 끝남")
	Setting.choose(s2, 0, "cargo_box", true)
	check_eq(Quest.progress(b, s2), [1, 1], "고른 뒤 세팅 등급 진행")
	check(Quest.check(s2, b), "새 것을 골랐는데 안 끝남")


## v5 C1 ⑨: 조건 기록 — 세팅 돌리기(횟수·부품), 스페어 사기, 창고 사기가 퀘스트 값을 올림
func test_condition_sources() -> void:
	var s := GameState.new_game()
	s.money = 1_000_000_000
	s.truck(0).star = 5
	var rng := RandomNumberGenerator.new()
	rng.seed = 3
	check(Setting.try_roll(s, b, 0, "ecu", rng)["ok"], "ECU 돌리기")
	check_eq([s.setting_rolls, s.parts_rolled], [1, { "ecu": true }], "돌린 뒤 횟수·부품")
	Setting.choose(s, 0, "ecu", false)
	check(Setting.try_roll(s, b, 0, "cargo_box", rng)["ok"], "적재함 돌리기")
	check_eq([s.setting_rolls, s.parts_rolled.size()], [2, 2], "두 번째 돌린 뒤")
	check_eq(Setting.try_roll(s, b, 0, "cargo_box", rng), { "ok": false }, "고르기 전 막힘")
	check_eq(s.setting_rolls, 2, "막힌 돌리기는 안 셈")
	check(s.buy_spare(b), "스페어 사기")
	check_eq(s.spares_bought, 1, "산 스페어 수")
	s.money = 0
	check(not s.buy_spare(b), "돈 없이 스페어를 삼")
	check_eq(s.spares_bought, 1, "못 산 스페어는 안 셈")


## v5 C1 ⑫: +0 새 게임으로 1초씩 1시간 advance → 레벨·끝난 퀘스트 수 (강화를 안 하면 first_enhance에서 멈춤)
func test_new_game_first_hour() -> void:
	var s := GameState.new_game()
	var rng := RandomNumberGenerator.new()
	rng.seed = 1
	var parcels := 0
	var tips := 0
	for k in 3600:
		for ev in Trip.advance(s, b, 0, 1.0, rng):
			if ev["type"] == "parcel":
				parcels += 1
			elif ev["type"] == "tip":
				tips += ev["pay"]
	var events := s.take_events()
	check_eq(_quest_ids(events), ["first_parcel", "parcels_20"], "1시간에 끝난 퀘스트")
	check_eq(Quest.current(b, s)["id"], "first_enhance", "다음 차례")
	var spent := 0
	for lv in range(1, s.driver_level):
		spent += Driver.xp_need(b, lv)
	check_eq(spent + s.driver_xp, parcels * 10 + 200 + 200, "경험치 = 배송 × 10 + 퀘스트 2개 보상")
	check_eq(net_money(s), parcels * 1875 + tips + 10000 + 20000, "돈 − 쌓인 기름값 = 배송 돈(1건 1875, 기름값 20%) + 팁 + 퀘스트 보상")
	check_eq(s.parcels_total, parcels, "배송 수")
	note("+0 새 게임 1시간: 배송 %d건, 레벨 %d (경험치 %d/%d), 포인트 %d, 끝난 퀘스트 %d개, 돈 %d원"
			% [parcels, s.driver_level, s.driver_xp, Driver.xp_need(b, s.driver_level), s.ability_points, s.quest_index, s.money])


## v11 C63 "세팅 N번 돌리기" (roll_10, kind rolls) 는 돌리다 등급이 오르면 횟수가 모자라도 바로 완료 (보상·알림 그대로).
## 등급업 없이는 횟수대로. 다른 할 일·업적 (같은 kind 의 횟수) 은 그대로
func test_roll_quest_done_on_grade_up() -> void:
	var dup := real_balance_dict()
	dup["setting"]["up_chance"][1] = 1.0   # 스트리트 → 스포츠 늘 오름
	var bu: Balance = Balance.from_dict(dup)
	var dno := real_balance_dict()
	dno["setting"]["up_chance"][1] = 0.0   # 천장 50 그대로라 한 번으로는 안 오름
	var bn: Balance = Balance.from_dict(dno)
	assert(bu.is_ok() and bn.is_ok(), ", ".join(bu.errors + bn.errors))
	var rng := RandomNumberGenerator.new()
	rng.seed = 63
	for c in [[bu, true], [bn, false]]:
		var bal: Balance = c[0]
		var s := GameState.new_game()
		s.truck(0).star = 10
		s.quest_index = Quest.index_of(bal, "roll_10")
		s.setting_rolls = 3
		s.money = 10 ** 12
		var part := "cargo_box"   # +0 부터 열림 (시골)
		s.truck(0).part(part)["grade"] = 1   # 스트리트
		s.take_events()
		var m0 := s.money
		var r := Setting.try_roll(s, bal, 0, part, rng)
		check_eq([r["ok"], r["grade_up"]], [true, c[1]], "돌리기 (등급업 %s)" % c[1])
		var done := _quest_ids(s.take_events())
		if c[1]:
			check_eq([done, s.quest_index, s.setting_rolls, s.money - m0], [["roll_10"], Quest.index_of(bal, "roll_10") + 1, 4, bal.quests[Quest.index_of(bal, "roll_10")]["money"] - Setting.roll_cost(bal, 1, s)],
					"등급업: 4번째 돌리기에서 roll_10 완료 (보상 돈 들어옴)")
		else:
			check_eq([done, s.quest_index], [[], Quest.index_of(bal, "roll_10")], "등급업 없음: 그대로 (4/10)")
	# 지금 할 일이 돌리기 횟수가 아니면 등급업이 아무것도 안 함
	var o := GameState.new_game()
	o.quest_index = Quest.index_of(b, "box_3")
	check_eq([Quest.on_grade_up(o, b), o.quest_index, o.take_events().size()], [false, Quest.index_of(b, "box_3"), 0], "다른 할 일: 그대로")
	check_eq(Quest.ROLL_KINDS, ["setting_rolls", "rolls"], "돌리기 횟수 종류")
