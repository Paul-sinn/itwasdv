## v11 C20 처음 2시간 할 일: 새 종류 (boxes_opened·map_open·upgrades_bought·minigames·rolls·junk_book·small_minutes), Quest.note_small, 순서
extends "res://tests/test_base.gd"

const Balance = preload("res://scripts/core/balance.gd")
const GameState = preload("res://scripts/core/game_state.gd")
const Achievement = preload("res://scripts/core/achievement.gd")
const Box = preload("res://scripts/core/box.gd")
const Minigame = preload("res://scripts/core/minigame.gd")
const Quest = preload("res://scripts/core/quest.gd")
const Save = preload("res://scripts/core/save.gd")
const Wrap = preload("res://scripts/core/wrap.gd")

var b: Balance = Balance.load_file()


## 새 종류를 json이 받음
func test_kinds() -> void:
	var d := real_balance_dict()
	for k in ["boxes_opened", "upgrades_bought", "minigames", "rolls", "small_minutes", "tickets_used"]:
		d["quests"].append({ "id": "t_" + k, "kind": k, "target": 3, "xp": 0, "money": 0 })
	check_eq(Balance.from_dict(d).errors, PackedStringArray(), "새 종류 받음")


## 순서 (지시서 C20 고침, C24 ticket_first): 앞 12개 튜토리얼 (small_10까지) → star_3 … roll_10 → box_3 (C18b 예전 box_5, 2026-11-26 roll_10 뒤로) … junk_5
## → warehouse_2부터 옛 순서, night_2는 옛 자리 (setting_sport 뒤). 겹치는 first_junk·first_upgrade·parcels_200은 빠짐
## C27 (사용자 2026-11-26): 배송 N건 할 일 8개를 사이사이로. 100 (minigame_first 뒤, 튜토리얼 안)·250 (level_5 뒤)·550 (box_3 뒤) = 50만,
## 1200 (warehouse_2 뒤)·1700 (star_8 뒤)·2000 (night_2 뒤)·3500 (star_10 뒤)·3750 (star_12 뒤) = 5만 (_reports/core_v11_c27.md ㉰-5)
func test_order() -> void:
	var ids: Array = b.quests.map(func(q): return q["id"])
	check_eq(ids.slice(0, 24), ["first_parcel", "parcels_20", "first_enhance", "first_setting", "fuse_first", "box_first", "ticket_first", "map_open", "first_ability",
			"upgrade_3", "minigame_first", "parcels_100", "small_10", "star_3", "setting_street", "level_5", "parcels_250", "roll_10", "box_3",
			"parcels_550", "star_5", "ecu_first", "junk_5", "warehouse_2"], "앞 순서")
	check_eq(ids.find("night_2"), ids.find("setting_sport") + 1, "night_2는 setting_sport 바로 뒤")
	for gone in ["first_junk", "first_upgrade", "parcels_200", "parcels_600", "parcels_800", "parcels_1400"]:
		check(not ids.has(gone), "%s 빠짐" % gone)
	check_eq(ids.back(), "long_first", "장거리 의뢰는 맨 끝 그대로")
	var big := b.quests.filter(func(q): return q["kind"] == "parcels" and q["target"] >= 100)
	check_eq(big.map(func(q): return [ids[ids.find(q["id"]) - 1], q["target"], q["money"], q["xp"]]),
			[["minigame_first", 100, 500000, 200], ["level_5", 250, 500000, 200], ["box_3", 550, 500000, 200], ["warehouse_2", 1200, 50000, 200],
			["star_8", 1700, 50000, 200], ["night_2", 2000, 50000, 200], ["star_10", 3500, 50000, 200], ["first_spare", 3750, 50000, 200]],
			"배송 N건 할 일 8개: 바로 앞 할 일·목표·돈·경험치 (C27 ㉰-5, v11 C36: 3,750건 앞에 first_spare)")


## 세는 곳: 상자를 열면 (자동 열기·한도 넘침에 열린 것도) +1, 미니게임은 끝냈을 때만 +1 (쿨타임 중 거절은 안 셈),
## 작은 창 초는 분으로 내림 (음수 무시), rolls = 세팅 돌린 수, upgrades_bought = 업그레이드 레벨 합
func test_counts() -> void:
	var rng := RandomNumberGenerator.new()
	var s := GameState.new_game()
	s.box_first = 2
	s.boxes = ["brown", "blue"]
	Box.open_all(s, b, rng)
	check_eq(Quest.value_of(s, { "kind": "boxes_opened" }), 2, "상자 2개 열음")
	Box.open(s, b, "gold", rng)
	check_eq(s.boxes_opened, 2, "없는 상자는 안 셈")
	Minigame.apply_load(s, b, 1.0)
	Minigame.apply_load(s, b, 1.0)
	check_eq(Quest.value_of(s, { "kind": "minigames" }), 1, "짐 싣기 1번 (두 번째는 쿨타임)")
	Quest.note_small(s, 59.0)
	check_eq(Quest.value_of(s, { "kind": "small_minutes" }), 0, "59초 = 0분")
	Quest.note_small(s, -100.0)
	Quest.note_small(s, 541.0)
	check_eq(Quest.value_of(s, { "kind": "small_minutes" }), 10, "600초 = 10분 (음수 무시)")
	s.setting_rolls = 7
	s.depot_upgrades = { "a": 2, "b": 1 }
	check_eq([Quest.value_of(s, { "kind": "rolls" }), Quest.value_of(s, { "kind": "upgrades_bought" })], [7, 3], "rolls·upgrades_bought")
	s.tickets_used = 2
	check_eq(Quest.value_of(s, { "kind": "tickets_used" }), 2, "tickets_used (v11 C24)")


## 저장 형식 26: 할 일 기록 왕복, 형식 25까지는 0, 숫자가 아니면 깨진 저장
func test_save26() -> void:
	var s := GameState.new_game()
	s.boxes_opened = 5
	s.minigames = 2
	s.small_seconds = 612.5
	s.tickets_used = 3
	var d: Dictionary = JSON.parse_string(JSON.stringify(Save.to_dict(s, 1794000000)))
	check(d["version"] >= 28.0, "형식 28 이상 (v11 C24 tickets_used)")
	var g: GameState = Save.from_dict(d, b)["state"]
	check_eq([g.boxes_opened, g.minigames, g.small_seconds, g.tickets_used], [5, 2, 612.5, 3], "왕복")
	var d27 := d.duplicate(true)
	d27["version"] = 27
	d27.erase("tickets_used")
	check_eq((Save.from_dict(d27, b)["state"] as GameState).tickets_used, 0, "형식 27: tickets_used 0")
	var d25 := d.duplicate(true)
	d25["version"] = 25
	for key in Save.QUEST_LOG_FIELDS:
		d25.erase(key)
	var g25: GameState = Save.from_dict(d25, b)["state"]
	check_eq([g25.boxes_opened, g25.minigames, g25.small_seconds], [0, 0, 0.0], "형식 25: 0")
	for key in Save.QUEST_LOG_FIELDS:
		var db := d.duplicate(true)
		db[key] = "x"
		check_eq(Save.from_dict(db, b)["status"], Save.Status.BROKEN, "%s = x 를 못 걸러냄" % key)


## 튜토리얼 진행 = 앞에서부터 업적 tutorial_done의 할 일(small_10)까지 13개 (v11 C24 ticket_first, C27 parcels_100, C65 fuse_first). 끝나면 done == total, 그 할 일을 끝내면 rookie 랩핑
func test_tutorial() -> void:
	var s := GameState.new_game()
	check_eq(Quest.tutorial_progress(s, b), { "done": 0, "total": 13 }, "새 게임 0/13")
	s.quest_index = 3
	check_eq(Quest.tutorial_progress(s, b), { "done": 3, "total": 13 }, "3/13")
	s.quest_index = Quest.index_of(b, "small_10")
	Quest.note_small(s, 600.0)
	check(Quest.check(s, b), "small_10 끝")
	check_eq(Quest.tutorial_progress(s, b), { "done": 13, "total": 13 }, "끝: 13/13")
	Achievement.check(s, b)
	check(Wrap.owned(s, "rookie"), "튜토리얼 끝 → rookie 랩핑")
	s.quest_index = Quest.count(b)
	check_eq(Quest.tutorial_progress(s, b), { "done": 13, "total": 13 }, "다 끝나도 13/13")
