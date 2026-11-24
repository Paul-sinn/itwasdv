## v11 C20 처음 2시간 할 일: 새 종류 (boxes_opened·map_open·upgrades_bought·minigames·rolls·junk_book·small_minutes), Quest.note_small, 순서
extends "res://tests/test_base.gd"

const Balance = preload("res://scripts/core/balance.gd")
const GameState = preload("res://scripts/core/game_state.gd")
const Box = preload("res://scripts/core/box.gd")
const Minigame = preload("res://scripts/core/minigame.gd")
const Quest = preload("res://scripts/core/quest.gd")
const Save = preload("res://scripts/core/save.gd")

var b: Balance = Balance.load_file()


## 새 종류를 json이 받음
func test_kinds() -> void:
	var d := real_balance_dict()
	for k in ["boxes_opened", "upgrades_bought", "minigames", "rolls", "small_minutes"]:
		d["quests"].append({ "id": "t_" + k, "kind": k, "target": 3, "xp": 0, "money": 0 })
	check_eq(Balance.from_dict(d).errors, PackedStringArray(), "새 종류 받음")


## 앞 2시간 순서 (지시서 C20). 겹치는 first_junk·first_upgrade·parcels_100·parcels_200은 빠지고, 그 뒤는 parcels_600부터 옛 순서
func test_order() -> void:
	var ids: Array = b.quests.map(func(q): return q["id"])
	check_eq(ids.slice(0, 20), ["first_parcel", "parcels_20", "first_enhance", "first_setting", "box_first", "map_open", "first_ability",
			"upgrade_3", "minigame_first", "star_3", "setting_street", "box_5", "roll_10", "level_5", "night_2", "star_5", "ecu_first",
			"junk_5", "small_10", "parcels_600"], "앞 2시간 순서")
	for gone in ["first_junk", "first_upgrade", "parcels_100", "parcels_200"]:
		check(not ids.has(gone), "%s 빠짐" % gone)
	check_eq(ids.back(), "long_first", "장거리 의뢰는 맨 끝 그대로")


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


## 저장 형식 26: 할 일 기록 왕복, 형식 25까지는 0, 숫자가 아니면 깨진 저장
func test_save26() -> void:
	var s := GameState.new_game()
	s.boxes_opened = 5
	s.minigames = 2
	s.small_seconds = 612.5
	var d: Dictionary = JSON.parse_string(JSON.stringify(Save.to_dict(s, 1794000000)))
	check(d["version"] >= 26.0, "형식 26 이상")
	var g: GameState = Save.from_dict(d, b)["state"]
	check_eq([g.boxes_opened, g.minigames, g.small_seconds], [5, 2, 612.5], "왕복")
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
