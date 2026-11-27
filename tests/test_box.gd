## v11 C18 택배 보관함 (box.gd): 첫 상자, 배송마다 확률, 큐브 줄 배수, 내용 무게표, 잡동사니·랩핑, 한도, 자동 열기, 꺼 둔 동안, 분실물, 큐브 무료권, 저장 23
extends "res://tests/test_base.gd"

const Balance = preload("res://scripts/core/balance.gd")
const Box = preload("res://scripts/core/box.gd")
const Company = preload("res://scripts/core/company.gd")
const GameState = preload("res://scripts/core/game_state.gd")
const Quest = preload("res://scripts/core/quest.gd")
const Save = preload("res://scripts/core/save.gd")
const Setting = preload("res://scripts/core/setting.gd")
const TruckState = preload("res://scripts/core/truck_state.gd")
const Trip = preload("res://scripts/core/trip.gd")

var b: Balance = Balance.load_file()


func _errors_of(change: Callable) -> PackedStringArray:
	var d := real_balance_dict()
	change.call(d)
	return Balance.from_dict(d).errors


func _rng(seed_value: int) -> RandomNumberGenerator:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	return rng


## +star 내 트럭 하나, 할 일·주간 목표 끝 (보상이 안 섞이게), 첫 상자는 이미 엶 (first = false면 아직)
func _game(star := 10, first := true) -> GameState:
	var s := GameState.new_game()
	s.truck(0).star = star
	s.quest_index = Quest.count(b)
	s.weekly_done = true
	if first:   # 첫 상자는 이미 엶 (v11 C24 처음 여는 상자 = 무료권만)
		s.box_first = 2
		s.boxes_opened = 1
	return s


func _bal(change: Callable) -> Balance:
	var d := real_balance_dict()
	change.call(d)
	var bal: Balance = Balance.from_dict(d)
	assert(bal.is_ok(), ", ".join(bal.errors))
	return bal


func _types(events: Array, type: String) -> Array:
	return events.filter(func(e): return e["type"] == type)


## v11 C18b 옛 규칙 (per_hour) json: 진짜 json에서 box.per_stop·offline_rate를 뺌 (옛 규칙 테스트용, 옛 규칙을 지울 때 같이 지움)
func _old_rule(d: Dictionary) -> void:
	d["box"].erase("per_stop")
	d["box"].erase("offline_rate")


## json box 숫자 [초안] 읽기
func test_numbers() -> void:
	check(b.is_ok(), "진짜 balance.json에 문제가 있음: %s" % ", ".join(b.errors))
	check_eq([b.box_cap, b.box_first], [100, { "parcels": 30, "tickets": 1 }], "한도 100 (v11 C21 칸 10×10), 첫 상자 = 배송 30건, 처음 여는 상자는 무료권 1장 (v11 C24)")
	check_eq(Box.KINDS.map(func(k): return b.box_kinds[k]["per_hour"]), [6.0, 0.1, 0.08], "배송 1시간에 갈색 6 · 파랑 0.1 · 황금 0.08 [초안]")
	check_eq(b.box_kinds["brown"]["items"][0], { "type": "money", "weight": 5.0, "amount": [0, 0], "minutes": [0.2, 0.6] }, "갈색 돈 0.2~0.6분치 (안 P 허락 2026-11-24)")
	check_eq(b.box_kinds["blue"]["items"][0], { "type": "spare", "weight": 5.0, "amount": [1, 1], "minutes": [0.0, 0.0] }, "파랑 스페어 5% (㉰ 2026-11-24)")
	check_eq(b.box_kinds["gold"]["items"][0], { "type": "money", "weight": 50.0, "amount": [0, 0], "minutes": [20.0, 40.0] }, "황금 돈 20~40분치 (㉰)")
	check_eq([b.box_lost["per_hour"], b.box_lost["return_minutes"], b.box_lost["return_xp"], b.box_lost["items"].size()], [0.03, 20.0, 500, 8],
			"분실물 (옛 규칙) 배송 1시간에 0.03, 돌려주면 20분치 (㉰) + 경험치 500, 8가지")
	check_eq([b.box_junk.size(), b.box_wraps.size()], [20, 0], "도감 물건 20가지 (v11 C22), 상자 랩핑 아직 없음 (2차 그림)")
	check_eq(b.box_book_rule, { "steps": PackedInt64Array([1, 5, 10, 30]), "drop_per_step": 0.005, "gold_per_max": 0.02,
			"sets": [{ "step": 1, "reward": "deco_book" }, { "step": 3, "reward": "wrap_book_rare" }, { "step": 4, "reward": "wrap_book_gold" }] },
			"도감 단계 1·5·10·30, 앞 단계마다 상자 +0.5%, 맥스마다 황금 +2%, 세트 3개 [초안]")
	check_eq(Balance.BOX_KINDS, Box.KINDS, "종류 이름이 같음")
	check_eq(b.spare_drop_chance, 0.0, "배송 스페어 드랍 0 (스페어는 파란 상자에서)")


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
			[func(d): d["box"]["book"]["steps"] = [1, 10, 5, 30], "box.book.steps"],
			[func(d): d["box"]["book"]["drop_per_step"] = -0.1, "box.book.drop_per_step"],
			[func(d): d["box"]["book"]["sets"][0]["step"] = 5, "box.book.sets[0]"],
			[func(d): d["box"].erase("book"), "box.book 이 없거나"],
			[func(d): d["box"]["wraps"] = ["nope"], "box.wraps 의 nope 가 wraps 에 없음"]]:
		var errs := _errors_of(c[0])
		check(Array(errs).any(func(e): return e.contains(c[1])), "%s 막힘 (%s)" % [c[1], errs])
	var d := real_balance_dict()
	d["box"]["wraps"] = ["stripe"]
	check(Balance.from_dict(d).is_ok(), "box.wraps 에 있는 랩핑 id는 됨")


## 새 게임 첫 상자: 내 트럭 배송 30건에 갈색 1개 (그 전엔 상자 없음). v11 C24 처음 여는 상자는 종류와 상관없이 돌리기 무료권 1장만 (돈 없음, 굴리지 않음), 두 번째부터 보통
func test_first_box() -> void:
	var s := _game(0, false)
	var rng := _rng(1)
	while s.parcels_total < 29:
		Trip.advance(s, b, 0, 0.5, rng)
	check_eq([s.boxes, s.box_first], [[], 0], "29건까지 상자 없음")
	s.take_events()
	while s.parcels_total < 30:
		Trip.advance(s, b, 0, 0.5, rng)
	check_eq([s.boxes, s.box_first], [["brown"], 1], "30건째 갈색 1개")
	check_eq(_types(s.take_events(), "box"), [{ "type": "box", "kind": "brown" }], "알림")
	var money := s.money
	var got := Box.open(s, b, "brown", rng)
	check_eq(got, { "kind": "brown", "items": [{ "type": "ticket", "amount": 1, "id": "" }] }, "무료권 1장만")
	check_eq([s.box_tickets, s.money - money, s.box_first, s.boxes_opened, Box.count(s)], [1, 0, 2, 1, { "brown": 0, "blue": 0, "gold": 0 }], "상태에 들어감")
	check_eq(Box.open(s, b, "brown", rng), {}, "없는 상자")
	# 처음 여는 것이 파랑이어도 무료권 1장, 두 번째 파랑은 파랑 내용
	var g := _game(10)
	g.boxes_opened = 0
	g.boxes = ["blue", "blue"]
	check_eq(Box.open(g, b, "blue", rng), { "kind": "blue", "items": [{ "type": "ticket", "amount": 1, "id": "" }] }, "처음 여는 파랑도 무료권 1장")
	var second: Dictionary = Box.open(g, b, "blue", rng)
	check(["spare", "ticket", "money", "wrap"].has(second["items"][0]["type"]) and g.boxes_opened == 2, "두 번째는 보통 (%s)" % [second])


## (옛 규칙) 배송 1건마다 확률 = per_hour × 배송 1건 시간 (평균 한 바퀴 ÷ 적재량). 20만 건 굴려 갈색 수가 기대와 맞음 (±4%). 보조 트럭 배송은 안 굴림
func test_parcel_rate() -> void:
	var ob := _bal(_old_rule)
	var s := _game(10)
	s.company_stage = GameState.AGENCY
	s.trucks.append(TruckState.new())
	var p := Box.parcel_chances(ob, s)
	var per := Trip.avg_lap_seconds(ob, s, 0) / Trip.cargo(ob, s, 0) / 3600.0
	check_near(p[0], 6.0 * per, 1e-12, "갈색 = 6 × 배송 1건 시간")
	check_near(p[1] / p[0], 0.1 / 6.0, 1e-12, "파랑 = 0.1")
	check_near(p[3] / p[0], 0.03 / 6.0, 1e-12, "분실물 = 0.03")
	var big := _bal(func(d): _old_rule(d); d["box"]["cap"] = 1000000)
	var rng := _rng(2)
	var n := 200000
	for k in n:
		Box.tick_parcel(s, big, 0, rng, p)
		Box.tick_parcel(s, big, 1, rng)
	var c := Box.count(s)
	check_near(c["brown"] / (n * p[0]), 1.0, 0.04, "갈색 %d개 ≈ %.0f개" % [c["brown"], n * p[0]])
	note("+10 대리점 배송 1건 = %.1f초 → 갈색 확률 %.4f%% (켜 둔 1시간 6개), 20만 건에 갈색 %d · 파랑 %d · 황금 %d" % [per * 3600.0, p[0] * 100.0,
			c["brown"], c["blue"], c["gold"]])
	# Trip 진행으로도 들어옴 (켜 둔 2시간 ≈ 갈색 12개)
	var g := _game(10)
	var r2 := _rng(22)
	for k in 7200:
		Trip.advance(g, ob, 0, 1.0, r2)
	check(Box.count(g)["brown"] >= 5 and Box.count(g)["brown"] <= 22, "켜 둔 2시간 갈색 %d개 (평균 12)" % Box.count(g)["brown"])


## 큐브 줄 (모든 트럭 합): 반송 택배 → 갈색 × (1 + 값), 분실물 → 분실물 × (1 + 값), 보물(특수)이 있으면 갈색·파랑·분실물 × 2 (황금은 그대로)
func test_mult() -> void:
	var s := _game(20)
	s.company_stage = GameState.AGENCY
	var h := TruckState.new()
	h.star = 20
	s.trucks.append(h)
	var base := Box.parcel_chances(b, s)
	var cb := s.truck(0).part("cargo_box")
	cb["grade"] = 4
	cb["lines"] = [{ "option": "return_box", "grade": 4 }]
	var tire := h.part("tire")   # 보조 트럭 줄도 셈
	tire["grade"] = 4
	tire["lines"] = [{ "option": "lost_find", "grade": 4 }]
	var m := Box.parcel_chances(b, s)
	check_near(m[0] / base[0], 1.3, 1e-9, "반송 택배 30% → 갈색 × 1.3")
	check_near(m[3] / base[3], 1.3, 1e-9, "보조 트럭 분실물 30% → × 1.3")
	check_near(m[1] / base[1], 1.0, 1e-9, "파랑 그대로")
	tire["lines"] = [{ "option": "treasure", "grade": 4 }]
	var t := Box.parcel_chances(b, s)
	check_near(t[0] / base[0], 1.3 * 2.0, 1e-9, "보물: 갈색 × 2")
	check_near(t[1] / base[1], 2.0, 1e-9, "파랑 × 2")
	check_near(t[2] / base[2], 1.0, 1e-9, "황금은 그대로")
	check_near(t[3] / base[3], 2.0, 1e-9, "분실물 × 2")


## 내용 무게표 (㉰): 파랑 스페어 5% · 무료권 1~2장 70% · 랩핑 25% (줄 랩핑이 없어 돈), 황금 무료권 5장 37% · 호출권 6%. 2만 개씩 (±1.5%p). 갈색 돈 0.2~0.6분치
func test_contents() -> void:
	var s := _game(10)
	var big := _bal(func(d): d["box"]["cap"] = 1000000)
	var rng := _rng(3)
	var n := 20000
	for k in n:
		s.boxes.append("blue")
	var got := { "spare": 0, "ticket": 0, "money": 0 }
	var tickets := {}
	for r in Box.open_all(s, big, rng):
		var it: Dictionary = r["items"][0]
		got[it["type"]] += 1
		if it["type"] == "ticket":
			tickets[it["amount"]] = true
	check_near(got["spare"] / float(n), 0.05, 0.015, "스페어 5%")
	check_near(got["ticket"] / float(n), 0.7, 0.015, "무료권 70%")
	check_near(got["money"] / float(n), 0.25, 0.015, "랩핑 → 돈 25%")
	check_eq([s.spares, tickets.keys().filter(func(x): return x < 1 or x > 2)], [got["spare"], []], "스페어가 늘고 무료권은 1~2장")
	for k in n:
		s.boxes.append("gold")
	var calls := s.box_calls
	var gold_tickets := {}
	for r in Box.open_all(s, big, rng):
		if r["items"][0]["type"] == "ticket":
			gold_tickets[r["items"][0]["amount"]] = true
	check_near((s.box_calls - calls) / float(n), 0.06, 0.01, "황금 명장 호출권 6%")
	check_eq(gold_tickets.keys(), [5], "황금 무료권 5장 (사용자 2026-11-24)")
	var hourly := Company.hourly_net(b, s)
	for k in 200:
		s.boxes.append("brown")
	var bad := 0
	for r in Box.open_all(s, big, rng):
		var it: Dictionary = r["items"][0]
		if it["type"] == "money" and (it["amount"] < roundi(hourly * 0.2 / 60.0) or it["amount"] > roundi(hourly * 0.6 / 60.0)):
			bad += 1
	check_eq(bad, 0, "갈색 돈 0.2~0.6분치 밖")


## 잡동사니: 도감 맥스 전이면 도감 수 +1, 맥스면 그만큼 돈 (id 붙음, 여기는 맥스 1개). 랩핑: 줄 것(box.wraps 중 안 가진 것)이 있으면 랩핑, 없으면 돈
func test_junk_and_wrap() -> void:
	var one := _bal(func(d):
		d["box"]["junk"] = ["duck"]
		d["box"]["book"]["steps"] = [1]
		d["box"]["book"]["sets"] = [{ "step": 1, "reward": "deco_book" }]
		d["box"]["wraps"] = ["stripe"]
		d["box"]["kinds"]["brown"]["items"] = [{ "type": "junk", "minutes": [2, 2], "weight": 1 }]
		d["box"]["kinds"]["blue"]["items"] = [{ "type": "wrap", "minutes": [30, 30], "weight": 1 }])
	var s := _game(10)
	var rng := _rng(4)
	s.boxes = ["brown", "brown", "blue", "blue"]
	var m2 := roundi(Company.hourly_net(one, s) * 2.0 / 60.0)
	var m30 := roundi(Company.hourly_net(one, s) * 30.0 / 60.0)
	var r := Box.open_all(s, one, rng).map(func(x): return x["items"][0])
	check_eq(r, [{ "type": "junk", "amount": 1, "id": "duck" }, { "type": "money", "amount": m2, "id": "duck" },
			{ "type": "wrap", "amount": 1, "id": "stripe" }, { "type": "money", "amount": m30, "id": "" }], "도감·돈·랩핑·돈")
	check_eq([s.box_book, s.wraps.has("stripe")], [{ "duck": 1 }, true], "가진 것")


## 한도: 넘치면 가장 오래된 갈색을 돈으로 (갈색이 없으면 가장 오래된 상자를 엶)
func test_cap() -> void:
	var c3 := _bal(func(d): d["box"]["cap"] = 3)
	var s := _game(10)
	var rng := _rng(5)
	s.boxes = ["blue", "brown", "gold"]
	var money := s.money
	Box._add(s, c3, "brown", rng, 1)
	check_eq(s.boxes, ["blue", "gold", "brown"], "가장 오래된 갈색이 빠짐")
	check(s.money > money, "그 갈색은 돈으로")
	s.boxes = ["blue", "gold", "gold"]
	var before := [s.money, s.spares, s.box_tickets]
	Box._add(s, c3, "gold", rng, 1)
	check_eq(s.boxes, ["gold", "gold", "gold"], "갈색이 없으면 가장 오래된 파랑을 엶")
	check(s.money > before[0] or s.spares > before[1] or s.box_tickets > before[2], "파랑 내용이 들어감")


## 자동 열기: 들어오는 대로 열림, 알림에 내용
func test_auto_open() -> void:
	var s := _game(10)
	var rng := _rng(6)
	check(not Box.auto_open(s), "처음은 꺼짐")
	Box.set_auto_open(s, true)
	Box._add(s, b, "blue", rng, 1)
	var e: Array = _types(s.take_events(), "box")
	check_eq([s.boxes, e.size(), e[0]["kind"], e[0]["items"].size()], [[], 1, "blue", 1], "바로 열림, 알림에 내용 1줄")


## (옛 규칙) 꺼 둔 동안: 배송 시간 = min(꺼 둔 시간, 창고 시간) × 야간팀 비율. 창고 Lv1 4시간 × 30% = 1.2시간 → 갈색 6 × 1.2 = 7.2 → 7~8개.
## 3분 미만·첫 상자 전이면 없음. 알림은 종류마다 하나 (count)
func test_offline() -> void:
	var ob := _bal(_old_rule)
	var rng := _rng(7)
	var s := _game(10)
	check_eq(Box.apply_offline(s, ob, 120.0, rng), { "brown": 0, "blue": 0, "gold": 0, "lost": 0 }, "3분 미만")
	check_eq(Box.apply_offline(_game(10, false), ob, 8 * 3600.0, rng)["brown"], 0, "첫 상자 전")
	var browns := {}
	var lost := 0
	for k in 300:
		var g := _game(10)
		var r := Box.apply_offline(g, ob, 8 * 3600.0, rng)
		browns[r["brown"]] = true
		lost += r["lost"]
		if k == 0:
			check_eq(_types(g.take_events(), "box").filter(func(e): return e["kind"] == "brown"), [{ "type": "box", "kind": "brown", "count": r["brown"] }],
					"갈색 알림 하나 (count)")
	check_eq(browns.keys().filter(func(x): return x < 7 or x > 8), [], "갈색 7~8개 (%s)" % [browns.keys()])
	check_near(lost / 300.0, 0.03 * 1.2, 0.03, "분실물 확률 0.036")


## 분실물: 하나씩 (기다리는 동안은 안 주움), 돌려주기 = 20분치 (㉰) + 경험치 500, 가지기 = 도감 (처음인지)
func test_lost() -> void:
	var s := _game(10)
	var rng := _rng(8)
	check_eq([Box.lost_pending(s), Box.lost_return(s, b), Box.lost_keep(s, b)], [false, {}, {}], "없을 때")
	Box._find_lost(s, b, rng)
	var id := s.box_lost
	check(b.box_lost["items"].has(id) and Box.lost_pending(s), "주움 (%s)" % id)
	check_eq(_types(s.take_events(), "lost_found"), [{ "type": "lost_found", "id": id }], "알림")
	var big := _bal(func(d): _old_rule(d); d["box"]["lost"]["per_hour"] = 1000000)
	Box.tick_parcel(s, big, 0, rng)
	check_eq(s.box_lost, id, "기다리는 동안은 안 주움")
	var money := s.money
	var xp := [s.driver_level, s.driver_xp]
	var r := Box.lost_return(s, b)
	check_eq([r["id"], r["money"], r["xp"], s.money - money, Box.lost_pending(s)], [id, roundi(Company.hourly_net(b, s) * 20.0 / 60.0), 500, r["money"], false], "돌려주기 20분치")
	check([s.driver_level, s.driver_xp] != xp, "경험치가 들어감")
	s.box_lost = id
	check_eq(Box.lost_keep(s, b), { "id": id, "new": true }, "가지기 처음")
	s.box_lost = id
	check_eq([Box.lost_keep(s, b), s.box_lost_book], [{ "id": id, "new": false }, [id]], "두 번째")


## 큐브 무료권: 돈이 없어도 돌릴 수 있고, 돈 대신 1장 (등급과 상관없이). 돈이 있어도 무료권 먼저
func test_ticket_roll() -> void:
	var s := _game(10)
	s.money = 0
	var rng := _rng(9)
	check_eq(Setting.block_reason(s, b, 0, "cargo_box"), Setting.Block.NO_MONEY, "무료권 없고 돈 없음")
	s.box_tickets = 1
	check_eq(Setting.block_reason(s, b, 0, "cargo_box"), Setting.Block.NONE, "무료권 있으면 됨")
	check(Setting.try_roll(s, b, 0, "cargo_box", rng)["ok"], "돌아감")
	check_eq([s.box_tickets, s.money, Box.tickets(s), s.tickets_used], [0, 0, 0, 1], "무료권 1장 씀, 돈 그대로, 무료권으로 돌린 수 1 (v11 C24)")
	Setting.choose(s, 0, "cargo_box", false)
	s.money = 1000000000
	s.box_tickets = 2
	Setting.try_roll(s, b, 0, "cargo_box", rng)
	check_eq([s.box_tickets, s.money, s.tickets_used], [1, 1000000000, 2], "돈이 있어도 무료권 먼저")
	s.box_tickets = 0
	Setting.choose(s, 0, "cargo_box", false)
	Setting.try_roll(s, b, 0, "cargo_box", rng)
	check_eq(s.tickets_used, 2, "돈으로 돌리면 안 셈")


## 저장 형식 23: 왕복, 모르는 종류·id는 버림, 상자는 한도까지, 범위로 자름, 틀린 모양은 깨진 저장, 형식 22는 처음 값
func test_save23() -> void:
	var s := _game(10)
	s.boxes = ["brown", "gold", "blue"]
	s.box_tickets = 4
	s.box_calls = 1
	s.box_book = { "mug": 3 }
	s.box_lost = "wallet"
	s.box_lost_book = ["teddy"]
	s.box_auto = true
	var d: Dictionary = JSON.parse_string(JSON.stringify(Save.to_dict(s, 1794000000)))
	check(d["version"] >= 23.0, "형식 23 이상 (v11 C17 = 24)")
	var r := Save.from_dict(d, b)
	check_eq(r["status"], Save.Status.OK, "읽힘 (%s)" % r["error"])
	var g: GameState = r["state"]
	check_eq([g.boxes, g.box_tickets, g.box_calls, g.box_book, g.box_lost, g.box_lost_book, g.box_auto, g.box_first],
			[["brown", "gold", "blue"], 4, 1, { "mug": 3 }, "wallet", ["teddy"], true, 2], "왕복")
	var dx := d.duplicate(true)
	dx["boxes"] = ["brown", "car", "blue"]
	dx["box_book"] = { "mug": 99, "ufo": 2, "cassette": 0 }
	dx["box_lost"] = "ufo"
	dx["box_tickets"] = -3
	dx["box_first"] = 9
	var gx: GameState = Save.from_dict(dx, b)["state"]
	check_eq([gx.boxes, gx.box_book, gx.box_lost, gx.box_tickets, gx.box_first], [["brown", "blue"], { "mug": 30 }, "", 0, 2], "걸러냄·자름 (도감 맥스 30)")
	var d26 := d.duplicate(true)
	d26["version"] = 26
	d26["box_book"] = ["mug", "mug", "ufo", "stamp"]
	check_eq(Save.from_dict(d26, b)["state"].box_book, { "mug": 1, "stamp": 1 }, "형식 26 목록 → 1개씩")
	var c2 := _bal(func(x): x["box"]["cap"] = 2)
	check_eq(Save.from_dict(d, c2)["state"].boxes, ["brown", "gold"], "한도까지")
	for bad in [["boxes", "brown"], ["box_tickets", "x"], ["box_lost", 3], ["box_auto", 1], ["box_book", "mug"], ["box_book", { "mug": "x" }]]:
		var db := d.duplicate(true)
		db[bad[0]] = bad[1]
		check_eq(Save.from_dict(db, b)["status"], Save.Status.BROKEN, "%s = %s 를 못 걸러냄" % bad)
	var d22 := d.duplicate(true)
	d22["version"] = 22
	for key in Save.BOX_FIELDS:
		d22.erase(key)
	var g22: GameState = Save.from_dict(d22, b)["state"]
	check_eq([g22.boxes, g22.box_tickets, g22.box_first, g22.box_auto], [[], 0, 0, false], "형식 22: 처음 값 (다음 배송에 첫 상자)")


## v11 C21 인벤토리: list = 들어온 순서 상자 + 맨 끝 분실물, open_at = 누른 칸이 빠짐 (같은 종류라도 그 칸), 범위 밖·분실물 칸은 { }
func test_list_open_at() -> void:
	var s := _game(10)
	var rng := _rng(21)
	s.boxes = ["brown", "blue", "brown", "gold"]
	s.box_lost = "watch"
	check_eq(Box.list(s), [{ "kind": "brown", "id": "" }, { "kind": "blue", "id": "" }, { "kind": "brown", "id": "" },
			{ "kind": "gold", "id": "" }, { "kind": "lost", "id": "watch" }], "칸 목록")
	var r := Box.open_at(s, b, 2, rng)
	check_eq([r["kind"], r["items"].size(), s.boxes, s.boxes_opened], ["brown", 1, ["brown", "blue", "gold"], 2], "3번째 칸(갈색)이 빠짐 (_game은 첫 상자를 연 뒤라 1부터)")
	check_eq([Box.open_at(s, b, 3, rng), Box.open_at(s, b, -1, rng), Box.open_at(s, b, 9, rng)], [{}, {}, {}], "분실물 칸·범위 밖")
	check_eq([s.boxes.size(), s.box_lost, s.boxes_opened], [3, "watch", 2], "그대로")
	check_eq(Box.open(s, b, "gold", rng)["kind"], "gold", "open(종류)도 그대로")


## v11 C22 도감 약속 모양: 물건 20개 { id, count, step, next }, 보너스 { drop, gold }, 세트 3개 { step, done, reward }
func test_book_shape() -> void:
	var s := _game(10)
	var l := Box.book(s, b)
	check_eq([l.size(), l[0].keys(), l[19]["id"]], [20, ["id", "count", "step", "next"], "teddy"], "도감 20칸")
	check_eq(Box.book_bonus(s, b).keys(), ["drop", "gold"], "보너스 칸")
	check_eq(Box.book_sets(s, b).map(func(x): return [x["step"], x["reward"]]), [[1, "deco_book"], [3, "wrap_book_rare"], [4, "wrap_book_gold"]], "세트 3개")


## v11 C22 도감: 갈색 물건마다 +1, 단계 1·5·10·30 (닿을 때 book_step 알림), 30개 넘으면 돈, 보너스 = 앞 단계마다 상자 +0.5% · 맥스마다 황금 +2%,
## 20종 전부 단계에 닿으면 세트 (book_set 알림 한 번, done). 보너스는 상자 확률에 곱함 (분실물 말고)
func test_book() -> void:
	var s := _game(10)
	var only := func(d):
		d["box"]["kinds"]["brown"]["items"] = [{ "type": "junk", "minutes": [1, 1], "weight": 1 }]
		d["box"]["cap"] = 1000
	var jb := _bal(only)
	var rng := _rng(22)
	var id: String = jb.box_junk[0]
	for n in 30:
		Box._book_add(s, jb, id)
	var steps := _types(s.take_events(), "book_step").map(func(e): return e["step"])
	check_eq([s.box_book[id], steps], [30, [1, 2, 3, 4]], "30개: 단계 알림 1·2·3·4")
	check(not Box._book_add(s, jb, id), "맥스 뒤는 도감에 안 들어감 (돈)")
	check_eq(Box.book(s, jb)[0], { "id": id, "count": 30, "step": 4, "next": 0 }, "맥스 칸")
	check_eq(Box.book(s, jb)[1], { "id": jb.box_junk[1], "count": 0, "step": 0, "next": 1 }, "빈 칸")
	check_eq(Box.book_bonus(s, jb), { "drop": 1.0 + 3 * 0.005, "gold": 1.02 }, "맥스 하나 = 앞 단계 3개 + 맥스 1개")
	s.box_book[jb.box_junk[1]] = 6
	check_near(Box.book_bonus(s, jb)["drop"], 1.0 + 5 * 0.005, 1e-12, "5개짜리 하나 더 = 단계 2개")
	var p0 := Box.parcel_chances(jb, _game(10))
	var p1 := Box.parcel_chances(jb, s)
	check_near(p1[0] / p0[0], 1.025, 1e-9, "갈색 확률 × 1.025")
	check_near(p1[2] / p0[2], 1.025 * 1.02, 1e-9, "황금 × 1.025 × 1.02")
	check_near(p1[3], p0[3], 1e-15, "분실물 그대로")
	for k in jb.box_junk.size() - 1:
		s.box_book[jb.box_junk[k]] = 9
	s.take_events()
	Box._book_add(s, jb, jb.box_junk[19])
	check_eq(_types(s.take_events(), "book_set"), [{ "type": "book_set", "step": 1 }], "20종 전부 1개 → 세트 1 알림")
	check_eq(Box.book_sets(s, jb).map(func(x): return x["done"]), [true, false, false], "세트 1 끝")
	for k in 10:   # 상자를 열면 도감 수가 늘고 (맥스 전) 돈은 안 나옴
		s.boxes.append("brown")
	var got := Box.open_all(s, jb, rng).filter(func(r): return r["items"][0]["type"] == "money").size()
	check_eq(got, 0, "도감에 들어간 물건은 돈이 아님")


## v11 C18b 집마다 드롭률: 진짜 json = ㉰ (Q55 허락 2026-11-24). 아래 숫자 확인은 테스트용 json 값 (PER_STOP)으로
const PER_STOP := { "rural": 0.02, "suburb": 0.002, "downtown": 0.001, "weights": { "brown": 70, "blue": 20, "gold": 5, "lost": 5 } }


func _add_per_stop(d: Dictionary) -> void:
	d["box"]["per_stop"] = PER_STOP.duplicate(true)
	d["box"]["offline_rate"] = 0.5
	d["box"]["cap"] = 1000000


## 장마다 확률 1, 분실물 무게 0: 서는 집마다 상자가 딱 하나
func _sure_stop(d: Dictionary) -> void:
	_add_per_stop(d)
	for id in ["rural", "suburb", "downtown"]:
		d["box"]["per_stop"][id] = 1.0
	d["box"]["per_stop"]["weights"]["lost"] = 0


func _box_total(s: GameState) -> int:
	return Box.count(s).values().reduce(func(a, x): return a + x, 0)


## 읽기·검사, 서는 집마다 = 지금 장 확률 × 무게 ÷ 합 × 빈도 배수, 한 번 굴려 하나만 (집의 첫 배송에만)
func test_per_stop() -> void:
	check_eq([b.box_per_stop, b.box_offline_rate], [{ "rural": 0.005, "suburb": 0.0006, "downtown": 0.0004,
		"weights": { "brown": 88.0, "blue": 8.0, "gold": 2.0, "lost": 2.0 } }, 0.5], "진짜 json = ㉰ (Q55 허락)")
	check_eq([Balance.BOX_STOP_MAPS, Balance.BOX_STOP_MAPS], [b.chapters.map(func(c): return c["id"]), Company.MAP_IDS], "장 id = company.chapters = 지도")
	var ps := _bal(_add_per_stop)
	check_eq([ps.box_per_stop, ps.box_offline_rate], [{ "rural": 0.02, "suburb": 0.002, "downtown": 0.001,
			"weights": { "brown": 70.0, "blue": 20.0, "gold": 5.0, "lost": 5.0 } }, 0.5], "읽기")
	for c: Array in [[func(d): _add_per_stop(d); d["box"]["per_stop"]["suburb"] = 1.5, "box.per_stop.suburb"],
			[func(d): _add_per_stop(d); d["box"]["per_stop"]["weights"].erase("lost"), "box.per_stop.weights.lost"],
			[func(d): _add_per_stop(d); d["box"]["per_stop"]["weights"] = { "brown": 0, "blue": 0, "gold": 0, "lost": 0 }, "box.per_stop.weights 무게 합이 0"],
			[func(d): _add_per_stop(d); d["box"].erase("offline_rate"), "box.offline_rate"],
			[func(d): d["box"]["per_stop"] = [0.01], "box.per_stop 가"]]:
		var errs := _errors_of(c[0])
		check(Array(errs).any(func(e): return e.contains(c[1])), "%s 막힘 (%s)" % [c[1], errs])
	var s := _game(10)
	for st in 3:
		s.company_stage = st
		var hit: float = [0.02, 0.002, 0.001][st]
		var p := Box.parcel_chances(ps, s)
		for k in 4:
			check_near(p[k], hit * [0.7, 0.2, 0.05, 0.05][k], 1e-12, "%s 집마다 %s" % [Balance.BOX_STOP_MAPS[st], ["갈색", "파랑", "황금", "분실물"][k]])
	s.company_stage = 0
	var cb := s.truck(0).part("cargo_box")
	cb["grade"] = 4
	cb["lines"] = [{ "option": "return_box", "grade": 4 }]
	check_near(Box.parcel_chances(ps, s)[0], 0.02 * 0.7 * 1.3, 1e-12, "빈도 배수도 곱함 (반송 택배 30%)")
	cb["lines"] = []
	# 10만 집: 걸린 수 ≈ 2%, 종류 비율 ≈ 무게
	var p := Box.parcel_chances(ps, s)
	var rng := _rng(18)
	var lost := 0
	for k in 100000:
		Box.tick_parcel(s, ps, 0, rng, p)
		if s.box_lost != "":
			lost += 1
			s.box_lost = ""
	var c := Box.count(s)
	var hits := _box_total(s) + lost
	check_near(hits / 2000.0, 1.0, 0.07, "걸린 집 %d ≈ 2000" % hits)
	check_near(c["brown"] / float(hits), 0.7, 0.035, "갈색 70%")
	check_near(c["blue"] / float(hits), 0.2, 0.03, "파랑 20%")
	check_near((c["gold"] + lost) / float(hits), 0.1, 0.02, "황금 + 분실물 10%")
	var before := [Box.count(s), rng.state]
	for k in 1000:
		Box.tick_parcel(s, ps, 0, rng, p, false)
	check_eq([Box.count(s), rng.state], before, "그 집 첫 배송이 아니면 안 굴림 (난수도 안 씀)")
	var one := _bal(_sure_stop)
	var g := _game(10)
	var pp := Box.parcel_chances(one, g)
	for k in 500:
		Box.tick_parcel(g, one, 0, rng, pp)
	check_eq(_box_total(g), 500, "확률 1이면 집마다 딱 하나 (종류마다 따로 굴리지 않음)")
	note("집마다 테스트 확률 2%%: 10만 집에 갈색 %d · 파랑 %d · 황금 %d · 분실물 %d" % [c["brown"], c["blue"], c["gold"], lost])


## Trip: 서는 집의 첫 배송에만 굴림 (시골은 배송 1건 = 1곳, 장거리 의뢰 바퀴는 5건에 1곳)
func test_per_stop_trip() -> void:
	var one := _bal(_sure_stop)
	var rng := _rng(19)
	var s := _game(10)
	var start := s.parcels_total
	for k in 300:
		Trip.advance(s, one, 0, 1.0, rng)
	check(s.parcels_total - start > 20, "시골 배송 %d건" % (s.parcels_total - start))
	check_eq(_box_total(s), s.parcels_total - start, "시골: 배송마다 (서는 집마다) 하나")
	var g := _game(10)
	g.company_stage = GameState.AGENCY
	g.long_left = 1e9
	var places := 0
	var last := -1
	for k in 600:
		for e in Trip.advance(g, one, 0, 1.0, rng):
			if e["type"] == "parcel":
				places += 1 if e["house"] != last else 0
				last = e["house"]
	check(g.long_laps >= 1 and Trip.route_id(g, 0) == "long", "장거리 의뢰 바퀴")
	check_eq(_box_total(g), places, "장거리: 서는 곳마다 하나 (%d곳, 배송 %d건)" % [places, g.parcels_total])
	check(places * 5 >= g.parcels_total - 5 and places < g.parcels_total, "곳마다 5건")


## 꺼 둔 동안: min(꺼 둔 시간, 창고 4시간) × 0.5 (야간팀 0.3 아님) × 켜 둔 1시간에 서는 집 × 집마다 확률. 황금·분실물도 뜸
func test_per_stop_offline() -> void:
	var ps := _bal(_add_per_stop)
	var rng := _rng(20)
	var s := _game(10)
	var hours := 4.0 * 0.5
	var stops_h := Trip.cargo(ps, s, 0) * 3600.0 / Trip.avg_lap_seconds(ps, s, 0)
	var p := Box.parcel_chances(ps, s)
	var r := Box.apply_offline(s, ps, 8 * 3600.0, rng)
	for k in 3:
		var x: float = p[k] * stops_h * hours
		check(r[Box.KINDS[k]] in [floori(x), ceili(x)], "%s %d개 (평균 %.2f)" % [Box.KINDS[k], r[Box.KINDS[k]], x])
	check(p[2] * stops_h * hours >= 1.0 and r["gold"] >= 1 and r["lost"] == 1, "황금·분실물도 옴")
	note("집마다 테스트 확률 2%%, 시골 +10 서는 집 %.0f/시간 → 꺼 둔 8시간 (창고 4h × 0.5): %s" % [stops_h, r])
	check_eq(Box.apply_offline(_game(10, false), ps, 8 * 3600.0, rng)["brown"], 0, "첫 상자 전이면 없음")
