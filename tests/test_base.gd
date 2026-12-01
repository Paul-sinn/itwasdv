## 테스트 파일들이 같이 쓰는 확인 도구.
extends RefCounted

var failures := PackedStringArray()
var notes := PackedStringArray()   ## 통과/실패와 별개로 보여줄 참고 숫자
var check_count := 0


const _Trip = preload("res://scripts/core/trip.gd")
const _Balance = preload("res://scripts/core/balance.gd")


## 옛 Trip.route_income (v11 C15 마지막 단계에서 지움): 트럭 i가 노선 id ("long" 또는 주 노선)로 돌 때 시간당 번 돈. 상태는 안 바꿈
func route_income(b, s, i: int, id: String) -> float:
	return _Trip._as_route(s, i, "long" if id == "long" else "", func(): return _Trip.hourly_income(b, s, i))


## 옛 Trip.route (지움): 다음 바퀴 노선 "long" (장거리 의뢰 중인 내 트럭) / "city"
func next_route(s, i: int) -> String:
	return "long" if _Trip._next_lap_route(s, i) == "long" else "city"


func check(ok: bool, what: String) -> void:
	check_count += 1
	if not ok:
		failures.append(what)


func check_eq(actual, expected, what: String) -> void:
	check(actual == expected, "%s: 기대 %s, 실제 %s" % [what, expected, actual])


func check_near(actual: float, expected: float, tolerance: float, what: String) -> void:
	check(absf(actual - expected) <= tolerance,
			"%s: 기대 %s (±%s), 실제 %s" % [what, expected, tolerance, actual])


func note(text: String) -> void:
	notes.append(text)


## 진짜 data/balance.json 내용을 Dictionary로 (일부러 틀린 숫자를 넣어볼 때 씀)
func real_balance_dict() -> Dictionary:
	var f := FileAccess.open("res://data/balance.json", FileAccess.READ)
	return JSON.parse_string(f.get_as_text())


## v11 C18 택배 보관함을 끈 json d (상자·분실물이 안 옴 → 난수도 안 씀. 돈을 손으로 세는 테스트용. 첫 상자는 와도 안 열면 돈이 안 듦)
func no_box(d: Dictionary) -> Dictionary:
	for k in d["box"]["kinds"]:
		d["box"]["kinds"][k]["per_hour"] = 0
	d["box"]["lost"]["per_hour"] = 0
	if d["box"].has("per_stop"):   # v11 C18b 집마다 드롭률 (확률 0이면 난수도 안 씀)
		for id in ["rural", "suburb", "downtown"]:
			d["box"]["per_stop"][id] = 0
	return d


## v11 C39 json d에서 엔진 구간 보너스(engine.tiers)를 뺌 (손 계산 테스트용: 구간 적재 +N건이 안 섞이게. 구간은 test_tier.gd)
func no_tiers(d: Dictionary) -> Dictionary:
	d["engine"].erase("tiers")
	return d


## v11 C44 손 계산 json: 구간 덤 없음 (no_tiers) + 출력이 싣기·정차에 안 드는 옛 규칙 (trip.power_on_unload 0) + C46 전 짧은 바퀴 (short_lap).
## 새 규칙 손 계산은 test_trip test_power_on_unload, 3배 바퀴는 test_trip test_lap_x3_same_hourly
func hand_calc(d: Dictionary) -> Dictionary:
	d["trip"]["power_on_unload"] = 0
	return short_lap(no_tiers(d))


## v11 C46 전 한 바퀴 json d: 시골·주택가·도시 길·집 수를 ÷ 3 (C46 전 숫자 그대로), 주유 3바퀴, 짐 싣기 버프 3바퀴.
## 손 계산 테스트가 예전 숫자 (동네 140초·20집, 시내 88초·40집 …) 로 식을 보게
const SHORT_LAP := { "town": [1.0, 1.0], "city": [0.4, 2.0], "downtown": [0.4, 2.0] }   # [road_mult, stops_mult]
func short_lap(d: Dictionary) -> Dictionary:
	for r: String in SHORT_LAP:
		d["routes"][r]["road_mult"] = SHORT_LAP[r][0]
		d["routes"][r]["stops_mult"] = SHORT_LAP[r][1]
	d["trip"]["fuel_every_laps"] = 3
	d["minigame"]["load"]["laps"] = 3
	return d


## v11 C9: 시험 json d의 장 k(기본 [1] = 2장 주택가) 라이벌을 rivals로 (트럭 1대씩, 이름 키 RIVAL_<번호>)
func set_rivals(d: Dictionary, rivals: Array, k := 1) -> void:
	var ch: Dictionary = d["company"]["chapters"][k]
	ch["rivals"] = rivals
	ch["rival_trucks"] = rivals.map(func(_r): return 1)
	ch["rival_names"] = range(rivals.size()).map(func(i): return "RIVAL_%d" % i)
	for q in d["quests"]:   # 그 장 "rank" 할 일은 라이벌 수까지 (넘으면 검사가 막음)
		if q["kind"] == "rank" and q.get("part") == ch["id"]:
			q["target"] = mini(q["target"], rivals.size())


## v11 C34 창업 조건인 시골 1위를 한 것으로 (Company.check_first가 남기는 chapter_firsts[1]). 창업이 시험 준비일 때 Company.found 전에
func rural_first(s) -> void:
	s.chapter_firsts[1] = { "day": 0, "sales": 0.0, "rival": 0.0 }


## v11 C4 주유소: 예전 식의 내 돈 = 돈 − 아직 안 낸 기름값 (켜 둔 동안 배송 돈에 기름값이 들어 있다가 주유 때 빠지므로)
func net_money(s) -> int:
	return s.money - s.fuel_due


## v11 C4: 배송·팁 이벤트의 예전 식 돈 = pay − 그 건 기름값 (팁은 기름값 없음)
func old_pay(e: Dictionary) -> int:
	return e["pay"] - e.get("fuel", 0)


## v11 C49 트럭 t의 이번 바퀴를 통째로 오버부스트 (구간 전부 = 예전 "걸린 바퀴") / 끔
func set_boost(t, on: bool) -> void:
	t.boost_legs = PackedByteArray()
	if on:
		t.boost_legs.resize(_Balance.MAX_BOOST_LEGS)
		t.boost_legs.fill(1)
	t.boost_lap = on
