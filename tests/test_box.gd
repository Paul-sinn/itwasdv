## v11 C18 택배 보관함 (box.gd)
extends "res://tests/test_base.gd"

const Balance = preload("res://scripts/core/balance.gd")
const Box = preload("res://scripts/core/box.gd")
const GameState = preload("res://scripts/core/game_state.gd")

var b: Balance = Balance.load_file()


func _errors_of(change: Callable) -> PackedStringArray:
	var d := real_balance_dict()
	change.call(d)
	return Balance.from_dict(d).errors


## json box 숫자 [초안] 읽기
func test_numbers() -> void:
	check(b.is_ok(), "진짜 balance.json에 문제가 있음: %s" % ", ".join(b.errors))
	check_eq([b.box_cap, b.box_first], [200, { "parcels": 30, "tickets": 1, "minutes": 2.0 }], "한도 200, 첫 상자 = 배송 30건에 무료권 1장 + 2분치 [초안]")
	check_eq(Box.KINDS.map(func(k): return b.box_kinds[k]["per_hour"]), [6.0, 0.1, 0.08], "배송 1시간에 갈색 6 · 파랑 0.1 · 황금 0.08 [초안]")
	check_eq(b.box_kinds["brown"]["items"][0], { "type": "money", "weight": 5.0, "amount": [0, 0], "minutes": [1.0, 3.0] }, "갈색 돈 1~3분치")
	check_eq(b.box_kinds["blue"]["items"][0], { "type": "spare", "weight": 15.0, "amount": [1, 1], "minutes": [0.0, 0.0] }, "파랑 스페어 15%")
	check_eq([b.box_lost["per_hour"], b.box_lost["return_minutes"], b.box_lost["return_xp"], b.box_lost["items"].size()], [0.03, 60.0, 500, 8],
			"분실물 배송 1시간에 0.03, 돌려주면 60분치 + 경험치 500, 8가지")
	check_eq([b.box_junk.size(), b.box_wraps.size()], [12, 0], "잡동사니 12가지, 상자 랩핑 아직 없음 (2차 그림)")
	check_eq(Balance.BOX_KINDS, Box.KINDS, "종류 이름이 같음")


## 틀린 숫자는 시작할 때 막힘
func test_validation() -> void:
	for c: Array in [[func(d): d.erase("box"), "\"box\" 묶음이 없음"],
			[func(d): d["box"]["cap"] = 0, "box.cap"],
			[func(d): d["box"]["first"]["parcels"] = -1, "box.first.parcels"],
			[func(d): d["box"]["kinds"].erase("gold"), "box.kinds 가"],
			[func(d): d["box"]["kinds"]["brown"]["per_hour"] = -1, "box.kinds.brown.per_hour"],
			[func(d): d["box"]["kinds"]["blue"]["items"][0]["type"] = "car", "box.kinds.blue.items[0].type"],
			[func(d): d["box"]["kinds"]["blue"]["items"][1]["amount"] = [3, 2], "box.kinds.blue.items[1].amount"],
			[func(d): d["box"]["kinds"]["gold"]["items"][1]["amount"] = [1.5, 2], "box.kinds.gold.items[1].amount[0]"],
			[func(d): d["box"]["kinds"]["brown"]["items"][0]["minutes"] = [1], "box.kinds.brown.items[0].minutes 길이"],
			[func(d): d["box"]["kinds"]["brown"]["items"].map(func(it): it["weight"] = 0), "box.kinds.brown.items 무게 합이 0"],
			[func(d): d["box"]["lost"]["return_xp"] = 0.5, "box.lost.return_xp"],
			[func(d): d["box"]["lost"]["items"] = [], "box.lost.items"],
			[func(d): d["box"]["junk"] = ["duck", "duck"], "box.junk 의 duck"],
			[func(d): d["box"]["wraps"] = ["nope"], "box.wraps 의 nope 가 wraps 에 없음"]]:
		var errs := _errors_of(c[0])
		check(Array(errs).any(func(e): return e.contains(c[1])), "%s 막힘 (%s)" % [c[1], errs])
	check(Balance.from_dict(_with_wraps(["stripe"])).is_ok(), "box.wraps 에 있는 랩핑 id는 됨")


func _with_wraps(ids: Array) -> Dictionary:
	var d := real_balance_dict()
	d["box"]["wraps"] = ids
	return d
