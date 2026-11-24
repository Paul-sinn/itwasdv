## v11 C19 지도 (company.gd map_list·set_view_map·view_map, Quest map_open): 씰 id, 여는 조건, 보는 동네 (그림만), 저장
extends "res://tests/test_base.gd"

const Balance = preload("res://scripts/core/balance.gd")
const Company = preload("res://scripts/core/company.gd")
const GameState = preload("res://scripts/core/game_state.gd")
const Quest = preload("res://scripts/core/quest.gd")
const Save = preload("res://scripts/core/save.gd")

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


## 새 게임 지도: 시골만 열림 (돈 버는 곳·보는 곳), 주택가 = 창업 (내 돈 / 창업 값), 도시 = 주택가 1위 (대리점 전이면 순위 0)
func test_list() -> void:
	var s := GameState.new_game()
	s.money = 1234
	check_eq(Company.map_list(s, b), [
		{ "id": "rural", "unlocked": true, "current": true, "viewing": true, "need": {} },
		{ "id": "suburb", "unlocked": false, "current": false, "viewing": false, "need": { "kind": "agency", "have": 1234, "target": b.agency_price } },
		{ "id": "downtown", "unlocked": false, "current": false, "viewing": false, "need": { "kind": "rank1", "have": 0, "target": 1 } },
	], "새 게임")
	check(not Company.set_view_map(s, "suburb"), "안 연 주택가로는 못 감")
	check(not Company.set_view_map(s, "moon"), "모르는 id")
	check_eq([Company.view_map(s), s.view_map], ["rural", ""], "그대로")


## 창업하면 보는 동네도 주택가로. 시골로 다시 가 봐도 돈·순위는 주택가 그대로 (그림만). 도시 조건 = 지금 주택가 순위.
## 주택가 1위 → [도시 진출]이면 보는 동네도 도시로
func test_view() -> void:
	var s := GameState.new_game()
	s.truck(0).star = 15
	s.money = b.agency_price
	check(Company.found(b, s), "창업")
	check_eq(Company.view_map(s), "suburb", "창업하면 주택가로")
	var net := Company.hourly_net(b, s)
	var sales := Company.hourly_sales(b, s)
	var rk := Company.rank(b, s)
	check(rk > 1, "주택가 %d위" % rk)
	check(Company.set_view_map(s, "rural"), "연 시골로 가 보기")
	check_eq([Company.view_map(s), Company.chapter_id(b, s)], ["rural", "suburb"], "보는 곳 시골, 돈 버는 곳 주택가")
	check_eq([Company.hourly_net(b, s), Company.hourly_sales(b, s), Company.rank(b, s)], [net, sales, rk], "돈·순위 그대로")
	var l := Company.map_list(s, b)
	check_eq([l[0]["viewing"], l[0]["current"], l[1]["viewing"], l[1]["current"], l[1]["need"]], [true, false, false, true, {}], "목록: 시골 보는 중, 주택가 돈 버는 중")
	check_eq(l[2]["need"], { "kind": "rank1", "have": rk, "target": 1 }, "도시 조건 = 지금 순위")
	check(Company.set_view_map(s, "suburb"), "주택가로 돌아옴")
	check_eq(s.view_map, "", "돈 버는 동네로 돌아오면 다시 따라감")
	Company.set_view_map(s, "rural")
	s.chapter_firsts[2] = { "day": 0, "sales": 1.0, "rival": 1.0 }
	check(Company.advance(b, s), "도시 진출")
	check_eq([Company.view_map(s), s.view_map], ["downtown", ""], "도시로 자동 전환")
	check(Company.set_view_map(s, "suburb") and Company.set_view_map(s, "rural"), "앞 동네 둘 다 갈 수 있음")


## 할 일 map_open = 지도를 연 적 있나 (Quest.note_map_open)
func test_quest() -> void:
	var s := GameState.new_game()
	var q := { "kind": "map_open", "target": 1 }
	check_eq(Quest.value_of(s, q), 0, "안 열음")
	Quest.note_map_open(s)
	Quest.note_map_open(s)
	check_eq(Quest.value_of(s, q), 1, "열음 (여러 번이어도 1)")


## 저장 형식 25: 보는 동네·지도 연 적 왕복. 안 연 동네·모르는 id는 "" (돈 버는 동네), 틀린 모양은 깨진 저장, 형식 24는 처음 값
func test_save25() -> void:
	var s := GameState.new_game()
	s.company_stage = GameState.AGENCY
	Company.set_view_map(s, "rural")
	Quest.note_map_open(s)
	var d: Dictionary = JSON.parse_string(JSON.stringify(Save.to_dict(s, 1794000000)))
	check(d["version"] >= 25.0, "형식 25 이상")
	var g: GameState = Save.from_dict(d, b)["state"]
	check_eq([Company.view_map(g), g.map_opened], ["rural", true], "왕복")
	for v in ["downtown", "moon"]:
		var dv := d.duplicate(true)
		dv["view_map"] = v
		check_eq(Company.view_map(Save.from_dict(dv, b)["state"]), "suburb", "%s → 돈 버는 동네" % v)
	var d24 := d.duplicate(true)
	d24["version"] = 24
	for key in Save.MAP_FIELDS:
		d24.erase(key)
	var g24: GameState = Save.from_dict(d24, b)["state"]
	check_eq([Company.view_map(g24), g24.map_opened], ["suburb", false], "형식 24: 처음 값")
	for bad in [["view_map", 3], ["map_opened", "yes"]]:
		var db := d.duplicate(true)
		db[bad[0]] = bad[1]
		check_eq(Save.from_dict(db, b)["status"], Save.Status.BROKEN, "%s = %s 를 못 걸러냄" % bad)
