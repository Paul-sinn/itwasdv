## v11 C19 지도 (company.gd map_list·set_view_map·view_map, Quest map_open): 씰 id, 여는 조건, 보는 동네 (그림만), 저장
extends "res://tests/test_base.gd"

const Balance = preload("res://scripts/core/balance.gd")
const Company = preload("res://scripts/core/company.gd")
const GameState = preload("res://scripts/core/game_state.gd")
const Quest = preload("res://scripts/core/quest.gd")

var b: Balance = Balance.load_file()


## 씰 id = json 장 앞 3개 id (같은 순서. view_map이 b 없이 장 번호로 id를 찾음)
func test_ids() -> void:
	check_eq(Company.MAP_IDS, b.chapters.slice(0, 3).map(func(c): return c["id"]), "MAP_IDS = chapters id")
	check_eq(Company.view_map(GameState.new_game()), "rural", "새 게임은 시골")


## 할 일 종류 map_open (목표 1까지)
func test_quest_kind() -> void:
	var d := real_balance_dict()
	d["quests"].append({ "id": "map_test", "kind": "map_open", "target": 1, "xp": 0, "money": 0 })
	check_eq(Balance.from_dict(d).errors, PackedStringArray(), "map_open 받음")
	d["quests"][-1]["target"] = 2
	check(Balance.from_dict(d).errors.size() == 1, "map_open 목표 2는 막음")
