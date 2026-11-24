## v11 C20 처음 2시간 할 일: 새 종류 (boxes_opened·map_open·upgrades_bought·minigames·rolls·junk_book·small_minutes), Quest.note_small, 순서
extends "res://tests/test_base.gd"

const Balance = preload("res://scripts/core/balance.gd")
const GameState = preload("res://scripts/core/game_state.gd")
const Quest = preload("res://scripts/core/quest.gd")

var b: Balance = Balance.load_file()


## 새 종류를 json이 받음
func test_kinds() -> void:
	var d := real_balance_dict()
	for k in ["boxes_opened", "upgrades_bought", "minigames", "rolls", "small_minutes"]:
		d["quests"].append({ "id": "t_" + k, "kind": k, "target": 3, "xp": 0, "money": 0 })
	check_eq(Balance.from_dict(d).errors, PackedStringArray(), "새 종류 받음")
