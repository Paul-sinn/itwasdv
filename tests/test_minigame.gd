## v11 C7 미니게임 (minigame.gd): 짐 싣기 퍼즐 (판이 항상 풀림, 점수, 쿨타임, 버프가 바퀴 수만큼만), 지름길 찾기 (길이·최단, 급송 한 번만,
## 급송 단가에 배수), 중고 부품 복권 (방문마다 한 번, 확률 합 1·10만 장 분포), json 검사, 저장 형식 17
extends "res://tests/test_base.gd"

const Balance = preload("res://scripts/core/balance.gd")
const Company = preload("res://scripts/core/company.gd")
const GameState = preload("res://scripts/core/game_state.gd")
const Minigame = preload("res://scripts/core/minigame.gd")
const Quest = preload("res://scripts/core/quest.gd")
const Rush = preload("res://scripts/core/rush.gd")
const Save = preload("res://scripts/core/save.gd")
const Stats = preload("res://scripts/core/stats.gd")
const TruckState = preload("res://scripts/core/truck_state.gd")
const Trip = preload("res://scripts/core/trip.gd")

var b: Balance = Balance.from_dict(short_lap(real_balance_dict()))   # v11 C46 전 짧은 바퀴 (버프 3바퀴·20건 손 계산). 진짜 json 1바퀴는 test_numbers


## 트럭 1대, 퀘스트 다 끝냄 (보상 돈이 안 섞이게)
func _game() -> GameState:
	var s := GameState.new_game()
	s.quest_index = Quest.count(b)
	return s


func _rng(seed_value: int) -> RandomNumberGenerator:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	return rng


## 조각을 전부 놓아 판을 꽉 채우는 자리 (조각 번호 → 왼쪽 위). 못 찾으면 {}. 줄 순서로 첫 빈칸을 각 조각의 첫 칸으로 채워 봄
func _solve(p: Dictionary) -> Dictionary:
	var used := {}
	var placed := {}
	return placed if _fill(p, used, placed) else {}


func _fill(p: Dictionary, used: Dictionary, placed: Dictionary) -> bool:
	if placed.size() == p["pieces"].size():
		return true
	var hole := Vector2i(-1, -1)
	for y in p["h"]:
		for x in p["w"]:
			if hole.x < 0 and not used.has(Vector2i(x, y)):
				hole = Vector2i(x, y)
	for k in p["pieces"].size():
		if placed.has(k):
			continue
		var cells: Array = p["pieces"][k]
		var at: Vector2i = hole - cells[0]   # 조각 첫 칸(줄 순서로 가장 앞)이 빈칸에
		var fits := true
		for c: Vector2i in cells:
			var q: Vector2i = c + at
			if q.x < 0 or q.y < 0 or q.x >= p["w"] or q.y >= p["h"] or used.has(q):
				fits = false
		if not fits:
			continue
		for c: Vector2i in cells:
			used[c + at] = true
		placed[k] = at
		if _fill(p, used, placed):
			return true
		placed.erase(k)
		for c: Vector2i in cells:
			used.erase(c + at)
	return false


## 조각 칸이 서로 붙어 있나 (가로·세로)
func _connected(cells: Array) -> bool:
	var seen := { cells[0]: true }
	var todo: Array = [cells[0]]
	while not todo.is_empty():
		var c: Vector2i = todo.pop_back()
		for d in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
			if cells.has(c + d) and not seen.has(c + d):
				seen[c + d] = true
				todo.append(c + d)
	return seen.size() == cells.size()


## ① json = 지시서 [초안] 숫자
func test_numbers() -> void:
	check_eq([b.mini_load_w, b.mini_load_h, b.mini_load_pieces, b.mini_load_limit, b.mini_load_cooldown, Balance.load_file().mini_load_laps],
			[6, 4, PackedInt64Array([5, 7]), 45.0, 1200.0, 1], "짐 싣기 6×4, 조각 5~7, 45초, 쿨타임 20분, 1바퀴 (v11 C46 한 바퀴 3배 → 예전 3바퀴와 같은 건수)")
	check_eq(b.mini_load_tiers, [[1.0, 0.2], [0.8, 0.1]], "다 채우면 +20%, 80% 이상 +10%")
	check_eq([b.mini_route_w, b.mini_route_h, b.mini_route_points, b.mini_route_tiers], [7, 5, 6, [[1.0, 1.5], [1.2, 1.25]]],
			"지름길 7×5·집 6곳, 최단 ×1.5, 120% 안 ×1.25")
	check_eq(b.mini_scratch_cards, 3, "복권 3장")
	check_eq(b.mini_scratch_prizes.map(func(p): return [p["kind"], p.get("minutes", p.get("count")), p["chance"]]),
			[["money", 10.0, 0.6], ["money", 30.0, 0.3], ["money", 120.0, 0.09], ["spare", 1, 0.01]], "돈 10분 60% / 30분 30% / 2시간 9% / 스페어 1%")
	check_near(b.mini_scratch_prizes.reduce(func(a, p): return a + p["chance"], 0.0), 1.0, 1e-9, "확률 합 1")


## ② 틀린 숫자는 시작할 때 막힘
func test_bad_numbers() -> void:
	var cases := [
		["minigame.scratch.prizes 확률 합", func(d): d["minigame"]["scratch"]["prizes"][0]["chance"] = 0.5],
		["kind = gem", func(d): d["minigame"]["scratch"]["prizes"][3]["kind"] = "gem"],
		["minigame.load.pieces", func(d): d["minigame"]["load"]["pieces"] = [5, 25]],
		["minigame.load.pieces", func(d): d["minigame"]["load"]["pieces"] = [7, 5]],
		["minigame.route.points", func(d): d["minigame"]["route"]["points"] = 9],
		["minigame.route.tiers[1].mult", func(d): d["minigame"]["route"]["tiers"][1]["mult"] = 0.9],
		["minigame.route.tiers[1].within", func(d): d["minigame"]["route"]["tiers"][1]["within"] = 1.0],
		["minigame.load.tiers[1].score", func(d): d["minigame"]["load"]["tiers"][1]["score"] = 1.0],
		["minigame.load.laps", func(d): d["minigame"]["load"]["laps"] = 0],
		["\"minigame\" 묶음이 없음", func(d): d.erase("minigame")],
	]
	for c in cases:
		var d := real_balance_dict()
		c[1].call(d)
		var bad: Balance = Balance.from_dict(d)
		check(not bad.is_ok() and Array(bad.errors).any(func(e): return e.contains(c[0])), "%s 를 못 막음: %s" % [c[0], bad.errors])


## ③ 짐 싣기 판: 씨앗 500개 전부 조각 5~7개·각 조각이 붙어 있음·왼쪽 위 기준·칸 합 24, 풀이가 있음 (점수 1). 같은 씨앗 = 같은 판
func test_load_puzzle_always_solvable() -> void:
	var counts := {}
	var bad := []
	for seed in 500:
		var p := Minigame.load_puzzle(b, seed)
		var pieces: Array = p["pieces"]
		counts[pieces.size()] = counts.get(pieces.size(), 0) + 1
		var total := 0
		for cells: Array in pieces:
			total += cells.size()
			var top := Vector2i(99, 99)
			for c: Vector2i in cells:
				top = top.min(c)
			if top != Vector2i.ZERO or not _connected(cells):
				bad.append([seed, "조각 모양", cells])
		var sol := _solve(p)
		if [p["w"], p["h"], total] != [6, 4, 24] or sol.is_empty() or Minigame.load_score(p, sol) != 1.0:
			bad.append([seed, "판·풀이", total, sol])
	check(bad.is_empty(), "틀린 판 %d개: %s" % [bad.size(), bad.slice(0, 3)])
	check_eq(counts.keys().filter(func(k): return k < 5 or k > 7), [], "조각 수 5~7만")
	check(counts.size() == 3, "조각 수 5·6·7이 다 나옴: %s" % counts)
	check_eq(Minigame.load_puzzle(b, 42), Minigame.load_puzzle(b, 42), "같은 씨앗 = 같은 판")
	check(Minigame.load_puzzle(b, 42) != Minigame.load_puzzle(b, 43), "다른 씨앗인데 같은 판")
	note("짐 싣기 판 500개 조각 수: %s" % counts)


## ④ 점수 = 제대로 놓은 칸 ÷ 24: 다 놓음 1, 하나 빼면 그만큼 빠짐, 밖으로 나간 조각 0, 겹친 두 조각 둘 다 0, 없는 번호는 버림
func test_load_score() -> void:
	var p := Minigame.load_puzzle(b, 7)
	var sol := _solve(p)
	var n0: int = p["pieces"][0].size()
	check_eq(Minigame.load_score(p, sol), 1.0, "다 놓음")
	check_eq(Minigame.load_score(p, {}), 0.0, "하나도 안 놓음")
	var less := sol.duplicate()
	less.erase(0)
	check_near(Minigame.load_score(p, less), (24.0 - n0) / 24.0, 1e-12, "조각 0 빼면")
	var out := sol.duplicate()
	out[0] = Vector2i(6, 0)   # 판 밖
	check_near(Minigame.load_score(p, out), (24.0 - n0) / 24.0, 1e-12, "밖으로 나간 조각은 0")
	var tiny := { "w": 2, "h": 2, "pieces": [[Vector2i(0, 0), Vector2i(1, 0)], [Vector2i(0, 0)], [Vector2i(0, 0)]] }
	check_eq(Minigame.load_score(tiny, { 0: Vector2i(0, 0), 1: Vector2i(0, 0), 2: Vector2i(1, 1) }), 0.25, "겹친 두 조각 둘 다 0 (나머지 1칸 = 1/4)")
	check_eq(Minigame.load_score(tiny, { 0: Vector2i(0, 1), 1: Vector2i(0, 0), 2: Vector2i(1, 0) }), 1.0, "다른 자리로 다 채워도 1")
	check_eq(Minigame.load_score(tiny, { 0: Vector2i(1, 1) }), 0.0, "반만 판 안이어도 0")
	var extra := sol.duplicate()
	extra[99] = Vector2i.ZERO
	check_eq(Minigame.load_score(p, extra), 1.0, "없는 조각 번호는 버림")


## ⑤ 쿨타임 (켜 둔 시간 20분) + 점수 단계: 다 채움 +20%·3바퀴, 80% 이상 +10%, 그 아래 버프 없음(쿨타임은 시작), 쿨타임 중엔 아무것도 안 함
func test_apply_load_cooldown() -> void:
	var s := _game()
	check(Minigame.load_ready(s, b) and Minigame.load_wait(s, b) == 0.0, "처음엔 바로 가능")
	check_eq(Minigame.apply_load(s, b, 1.0), { "laps": 3, "bonus": 0.2 }, "다 채움")
	check_eq([s.load_laps, s.load_bonus], [3, 0.2], "상태에 버프")
	check_eq([Minigame.load_ready(s, b), Minigame.load_wait(s, b)], [false, 1200.0], "쿨타임 20분")
	check_eq(Minigame.apply_load(s, b, 1.0), { "laps": 0, "bonus": 0.0 }, "쿨타임 중엔 안 됨")
	check_eq([s.load_laps, Minigame.load_wait(s, b)], [3, 1200.0], "쿨타임 중엔 상태 그대로")
	Trip.advance(s, b, 0, 600.0, _rng(1))   # 바퀴 시간은 쿨타임을 안 줄임 (켜 둔 시간 = Stats.tick)
	check_eq(Minigame.load_wait(s, b), 1200.0, "Stats.tick 없이는 안 줄어듦")
	Stats.tick(s, 1199.0)
	check_near(Minigame.load_wait(s, b), 1.0, 1e-9, "켜 둔 1199초 뒤 1초 남음")
	Stats.tick(s, 1.0)
	check(Minigame.load_ready(s, b), "켜 둔 20분 뒤 다시 가능")
	s.load_laps = 0
	check_eq(Minigame.apply_load(s, b, 20.0 / 24.0), { "laps": 3, "bonus": 0.1 }, "20/24 = 83% → +10%")
	Stats.tick(s, 1200.0)
	s.load_laps = 0
	s.load_bonus = 0.0
	check_eq(Minigame.apply_load(s, b, 19.0 / 24.0), { "laps": 0, "bonus": 0.0 }, "19/24 = 79% → 없음")
	check_eq([s.load_laps, s.load_bonus, Minigame.load_ready(s, b)], [0, 0.0, false], "버프 없어도 쿨타임은 시작")


## ⑥ 버프는 내 트럭 다음 3바퀴만 적재량 × 1.2 (20 → 24건, 집도 24곳), 그 뒤 20건. 보조 트럭·평균 시간당 수입은 그대로
func test_load_buff_laps() -> void:
	var s := _game()
	s.trucks.append(TruckState.new())
	var c0 := Trip.cargo(b, s, 0)
	check_eq(c0, 20.0, "+0 적재량 20 (정수라 굴림 없음)")
	var hourly := Trip.hourly_income(b, s, 0)
	check_eq(Minigame.load_buff(s), { "laps": 0, "bonus": 0.0 }, "처음엔 버프 없음")
	Minigame.apply_load(s, b, 1.0)
	check_eq(Minigame.load_buff(s), { "laps": 3, "bonus": 0.2 }, "load_buff = 3바퀴 +20%")
	check_eq(Trip.hourly_income(b, s, 0), hourly, "평균 시간당 수입엔 안 들어감")
	var rng := _rng(3)
	var laps := [[], []]   # 트럭마다 바퀴별 실은 건수
	var stops := []
	for i in [1, 0]:   # 보조 트럭 먼저 (버프가 남은 동안)
		var t := s.truck(i)
		var last := -1.0
		while laps[i].size() < 6:
			Trip.advance(s, b, i, 1.0, rng)
			if t.lap_clock < last or last < 0.0:   # 새 바퀴 (처음 진행 포함)
				laps[i].append(t.lap_cargo)
				if i == 0:
					stops.append(Trip.stops(b, s, 0))
			last = t.lap_clock
		if i == 1:
			check_eq(s.load_laps, 3, "보조 트럭 바퀴는 버프 바퀴를 안 씀")
	check_eq(laps[0], [24, 24, 24, 20, 20, 20], "내 트럭: 3바퀴만 24건")
	check_eq(stops, [24, 24, 24, 20, 20, 20], "서는 곳도 같이")
	check_eq(laps[1], [20, 20, 20, 20, 20, 20], "보조 트럭은 버프 없음 (그동안 버프 바퀴 안 줄어듦)")
	check_eq([s.load_laps, s.load_bonus], [0, 0.0], "버프 바퀴 다 쓰면 보너스도 0")
	check_eq(Minigame.load_buff(s), { "laps": 0, "bonus": 0.0 }, "다 쓴 뒤 load_buff")


## ⑦ 지름길 판: 씨앗 300개 출발점 + 집 6곳이 다 다른 칸, 7×5 안. 최단 ≤ 아무 순서. 손으로 푼 판: 길이·최단
func test_route_puzzle() -> void:
	var bad := []
	var rng := _rng(5)
	for seed in 300:
		var p := Minigame.route_puzzle(b, seed)
		var all: Array = [p["start"]] + p["points"]
		var distinct := {}
		for c: Vector2i in all:
			distinct[c] = true
			if c.x < 0 or c.y < 0 or c.x >= 7 or c.y >= 5:
				bad.append([seed, c])
		if p["points"].size() != 6 or distinct.size() != 7:
			bad.append([seed, all])
		var best := Minigame.route_best(p)
		for k in 20:
			var order := range(6)
			order.shuffle()   # 시험용 순서 (게임 난수 아님)
			if Minigame.route_len(p, order) < best:
				bad.append([seed, "최단보다 짧은 순서", order])
	check(bad.is_empty(), "틀린 판: %s" % [bad.slice(0, 3)])
	check_eq(Minigame.route_puzzle(b, 9), Minigame.route_puzzle(b, 9), "같은 씨앗 = 같은 판")
	check_eq([Minigame.route_puzzle(b, 9)["w"], Minigame.route_puzzle(b, 9)["h"]], [7, 5], "격자 크기도 돌려줌")
	var hand := { "start": Vector2i(0, 0), "points": [Vector2i(2, 0), Vector2i(2, 3), Vector2i(0, 3)] }
	check_eq([Minigame.route_len(hand, [0, 1, 2]), Minigame.route_len(hand, [2, 1, 0]), Minigame.route_len(hand, [0, 2, 1])], [7, 8, 9],
			"길이 = 가로 + 세로, 출발점으로 안 돌아옴")
	check_eq([Minigame.route_len(hand, []), Minigame.route_len(hand, [1])], [0, 5], "다 안 이어도 지금 길이")
	check_eq(Minigame.route_best(hand), 7, "최단")


## ⑧ 급송 받은 뒤 한 번만: 최단 ×1.5 / 최단의 120% 안 ×1.25 / 그 밖 ×1.0. 다 안 이은 길·겹친 집은 1.0이고 그대로. 다음 급송에서 다시
func test_apply_route() -> void:
	var hand := { "start": Vector2i(0, 0), "points": [Vector2i(2, 0), Vector2i(2, 3), Vector2i(0, 3)] }
	var s := _game()
	check(not Minigame.route_ready(s), "급송 전엔 안 됨")
	check_eq(Minigame.apply_route(s, b, hand, [0, 1, 2]), 1.0, "급송 전 → 1.0")
	check_eq(s.rush_route, 0.0, "급송 전엔 그대로")
	var r := _rng(8)
	Rush.tick(s, b, 0.0, r)
	Rush.tick(s, b, s.rush_next, r)
	check(Rush.accept(s, b), "급송 받기")
	check(Minigame.route_ready(s), "받은 뒤 가능")
	check_eq([Minigame.apply_route(s, b, hand, [0, 1]), Minigame.apply_route(s, b, hand, [0, 0, 1]), Minigame.apply_route(s, b, hand, [0, 1, 5])],
			[1.0, 1.0, 1.0], "다 안 이음·겹침·없는 집 → 1.0")
	check(Minigame.route_ready(s), "그래도 아직 가능")
	check_eq(Minigame.apply_route(s, b, hand, [0, 1, 2]), 1.5, "최단 → ×1.5")
	check_eq([s.rush_route, Minigame.route_ready(s)], [1.5, false], "한 번만")
	check_eq(Minigame.apply_route(s, b, hand, [0, 1, 2]), 1.0, "두 번째는 1.0")
	check_eq(s.rush_route, 1.5, "두 번째가 배수를 안 바꿈")
	for want in [[[2, 1, 0], 1.25], [[0, 2, 1], 1.0]]:   # 8 ÷ 7 = 1.14 → 120% 안, 9 ÷ 7 = 1.29 → 밖
		s.rush_route = 0.0
		check_eq(Minigame.apply_route(s, b, hand, want[0]), want[1], "길이 %d" % Minigame.route_len(hand, want[0]))
	check(not Minigame.route_ready(s), "×1.0이어도 했음으로 침")
	s.rush_left = 0
	s.rush_route = 1.5
	Rush.tick(s, b, 0.0, r)   # 다음 벨 간격 굴림
	Rush.tick(s, b, s.rush_next, r)
	check(Rush.accept(s, b), "다음 급송 받기")
	check_eq([s.rush_route, Minigame.route_ready(s)], [0.0, true], "다음 급송에서 다시 가능")


## ⑨ 지름길 배수는 남은 급송 배송 단가에 rush.pay_mult와 같이 곱함: 1875 × 2 × 1.5 = 5625. 급송이 끝나면 보통
func test_route_pay() -> void:
	var s := _game()
	s.rush_left = 3
	s.rush_route = 1.5
	var rng := _rng(2)
	var parcels := []
	while parcels.size() < 4:
		parcels.append_array(Trip.advance(s, b, 0, 1.0, rng).filter(func(e): return e["type"] == "parcel"))
	check_eq(parcels.slice(0, 4).map(func(e): return [e["rush"], e["gross"]]), [[true, 5625], [true, 5625], [true, 5625], [false, 1875]],
			"급송 3건 ×3 (2 × 1.5), 그 뒤 보통")
	var plain := _game()
	plain.rush_left = 1
	var e := {}
	while true:
		var got := Trip.advance(plain, b, 0, 1.0, rng).filter(func(x): return x["type"] == "parcel")
		if not got.is_empty():
			e = got[0]
			break
	check_eq(e["gross"], 3750, "지름길 안 하면 급송 그대로 ×2")


## ⑩ 복권: 부품상이 온 날 그 방문에 한 번. 3장, 돈 = floor(시간당 내 돈 × 분 ÷ 60), 고른 상만 받음. 다음 방문엔 다시
func test_scratch_once() -> void:
	var s := _game()
	s.truck(0).star = 10
	check(not Minigame.scratch_ready(s, b), "부품상이 없으면 안 됨")
	s.visitor_today = "insurer"
	s.visitor_day = 100
	check(not Minigame.scratch_ready(s, b), "다른 NPC 날엔 안 됨")
	s.visitor_today = "dealer"
	check(Minigame.scratch_ready(s, b), "부품상 날 가능")
	var h := Company.hourly_net(b, s)
	var money_ok := [floori(h * 10.0 / 60.0), floori(h * 30.0 / 60.0), floori(h * 120.0 / 60.0)]
	var rng := _rng(4)
	var cards := Minigame.scratch_cards(s, b, rng)
	check_eq(cards.size(), 3, "3장")
	check(cards.all(func(c): return (c["kind"] == "money" and money_ok.has(c["amount"])) or (c["kind"] == "spare" and c["amount"] == 1)),
			"상은 돈(10·30·120분치) 또는 스페어 1개: %s" % [cards])
	check_eq(Minigame.apply_scratch(s, b, cards, 3), {}, "범위 밖 고르기")
	check_eq(Minigame.apply_scratch(s, b, cards, -1), {}, "범위 밖 고르기 (음수)")
	var money := s.money
	var spares := s.spares
	var got := Minigame.apply_scratch(s, b, cards, 1)
	check_eq(got, cards[1], "고른 상")
	check_eq([s.money - money, s.spares - spares], [cards[1]["amount"], 0] if got["kind"] == "money" else [0, cards[1]["amount"]], "그 상만 받음")
	check_eq([Minigame.scratch_ready(s, b), s.scratch_day], [false, 100], "이 방문은 끝")
	check_eq(Minigame.apply_scratch(s, b, cards, 0), {}, "두 번째는 안 됨")
	check_eq([s.money - money, s.spares - spares], [cards[1]["amount"], 0] if got["kind"] == "money" else [0, cards[1]["amount"]], "두 번째는 그대로")
	var spare_card := [{ "kind": "spare", "amount": 1 }]
	s.visitor_day = 107
	check(Minigame.scratch_ready(s, b), "다음 방문엔 다시")
	check_eq(Minigame.apply_scratch(s, b, spare_card, 0), { "kind": "spare", "amount": 1 }, "스페어 상")
	check_eq(s.spares - spares, 1, "스페어 +1")


## ⑪ 복권 10만 장 (씨앗 고정): 돈 10분 60% / 30분 30% / 2시간 9% / 스페어 1% 각각 1%p 안
func test_scratch_odds() -> void:
	var s := _game()
	s.truck(0).star = 10
	var h := Company.hourly_net(b, s)
	var names := { floori(h * 10.0 / 60.0): 0, floori(h * 30.0 / 60.0): 1, floori(h * 120.0 / 60.0): 2 }
	var count := [0, 0, 0, 0]
	var rng := _rng(11)
	for k in 33334:
		for c: Dictionary in Minigame.scratch_cards(s, b, rng):
			count[3 if c["kind"] == "spare" else names[c["amount"]]] += 1
	var n: int = count.reduce(func(a, x): return a + x, 0)
	var want := [0.6, 0.3, 0.09, 0.01]
	for k in 4:
		check_near(count[k] / float(n), want[k], 0.01, "복권 상 %d 몫" % k)
	note("복권 %d장: %s" % [n, count.map(func(x): return "%.2f%%" % (x * 100.0 / n))])


## ⑫ 저장 형식 17: 왕복, 옛 형식(16) = 처음 값, 범위 밖은 자름, 숫자가 아니면 깨진 저장
func test_save_minigame_fields() -> void:
	var s := _game()
	Stats.tick(s, 500.0)
	s.load_ready_at = 1700.0
	s.load_laps = 2
	s.load_bonus = 0.1
	s.rush_route = 1.25
	s.scratch_day = 20400
	var d: Dictionary = JSON.parse_string(JSON.stringify(Save.to_dict(s, 1_700_000_000)))
	check_eq(d["version"], float(Save.FORMAT_VERSION), "지금 저장 형식")
	var r := Save.from_dict(d, b)
	check_eq(r["status"], Save.Status.OK, "읽기 (%s)" % r["error"])
	var t: GameState = r["state"]
	check_eq([t.load_ready_at, t.load_laps, t.load_bonus, t.rush_route, t.scratch_day], [1700.0, 2, 0.1, 1.25, 20400], "왕복")
	var old := d.duplicate(true)
	for k in Save.MINIGAME_FIELDS:
		old.erase(k)
	old["version"] = 16.0
	var ro := Save.from_dict(old, b)
	check_eq(ro["status"], Save.Status.OK, "옛 형식 16 읽기 (%s)" % ro["error"])
	var to: GameState = ro["state"]
	check_eq([to.load_ready_at, to.load_laps, to.load_bonus, to.rush_route, to.scratch_day], [0.0, 0, 0.0, 0.0, -1], "옛 저장 = 처음 값")
	var bad := d.duplicate(true)
	bad["load_ready_at"] = 99999.0
	bad["load_laps"] = 99.0
	bad["load_bonus"] = 5.0
	bad["rush_route"] = 9.0
	var rb: GameState = Save.from_dict(bad, b)["state"]
	check_eq([rb.load_ready_at, rb.load_laps, rb.load_bonus, rb.rush_route], [1700.0, 3, 0.2, 1.5], "켜 둔 초 + 쿨타임, 3바퀴, +20%, ×1.5까지")
	bad["load_laps"] = 0.0
	bad["rush_route"] = 0.5
	bad["load_ready_at"] = -3.0
	rb = Save.from_dict(bad, b)["state"]
	check_eq([rb.load_ready_at, rb.load_bonus, rb.rush_route], [0.0, 0.0, 1.0], "음수 → 0, 바퀴 0이면 보너스 0, 했으면 1.0 아래로 안 감")
	bad["scratch_day"] = "어제"
	check_eq(Save.from_dict(bad, b)["status"], Save.Status.BROKEN, "숫자가 아니면 깨진 저장")
