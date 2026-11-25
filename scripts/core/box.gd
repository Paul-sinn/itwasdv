## 택배 보관함 (v11 C18, 지시서 "택배 보관함"): 배달하다가 상자가 들어와 보관함에 쌓이고, 열면 돈·큐브 무료권·스페어·잡동사니·랩핑·명장 호출권.
## 상자 3종 (갈색 반송 / 파란 테이프 희귀 / 황금) + 분실물 (돌려주기 / 가지기). 숫자는 전부 json box [초안].
## 오는 빈도 = box.kinds.*.per_hour: 배송 1시간에 오는 평균 수. 켜 둔 동안은 내 트럭 배송 1건마다 그 확률 (per_hour × 배송 1건 시간),
##   꺼 둔 동안은 (꺼 둔 시간, 창고 시간까지) × 야간 배송팀 비율 시간만큼 (apply_offline). 큐브 줄(모든 트럭 합): 갈색 × (1 + return_box),
##   분실물 × (1 + lost_find), 특수 treasure가 있으면 길에서 줍는 것 (갈색·파랑·분실물) × 2 (황금 제외)
## v11 C18b 집마다 드롭률 (json box.per_stop이 있을 때만, 없으면 위 옛 규칙): 내 트럭이 서는 집마다 한 번 굴려 지금 장 확률에 걸리면 종류를 무게로.
##   꺼 둔 동안은 켜 둔 1시간에 서는 집 × 집마다 확률 × box.offline_rate (야간팀 비율 대신, 창고 시간 한도는 그대로). 빈도 배수는 같게 곱함
## 새 게임 첫 상자: 내 트럭 배송 box.first.parcels건에 갈색 1개 (그 전엔 다른 상자 없음). 열면 무료권 + 돈 (정해진 내용)
## 상자 하나에 내용 하나 (종류마다 무게표). 돈 = 회사 시간당 내 돈 (Company.hourly_net) × 분. 잡동사니는 이미 있으면, 랩핑은 줄 것이 없으면 그 분만큼 돈.
## 한도 box.cap: 차면 가장 오래된 갈색을 돈으로 (갈색 돈 무게표의 분). 분실물은 하나씩 (기다리는 동안은 안 주움).
## 화면 없이 돌아가는 계산 코드 (scripts/core 규칙). 상자 굴리기(오기·내용)는 이 파일에만. 세팅 돌리기는 무료권을 먼저 씀 (Setting.try_roll)
extends RefCounted

const Balance = preload("res://scripts/core/balance.gd")
const Company = preload("res://scripts/core/company.gd")
const Depot = preload("res://scripts/core/depot.gd")
const Driver = preload("res://scripts/core/driver.gd")
const Enhance = preload("res://scripts/core/enhance.gd")
const GameState = preload("res://scripts/core/game_state.gd")
const Setting = preload("res://scripts/core/setting.gd")
const Trip = preload("res://scripts/core/trip.gd")

const KINDS := ["brown", "blue", "gold"]


## 종류별 쌓인 상자 수 { "brown": int, "blue": int, "gold": int }
static func count(state: GameState) -> Dictionary:
	var c := { "brown": 0, "blue": 0, "gold": 0 }
	for k: String in state.boxes:
		c[k] += 1
	return c


## 트럭 i 배송 1건마다 (Trip이 부름. 내 트럭만, 보조 트럭은 그냥 돌아감 = 빈도는 회사 하나 기준): 첫 상자 → 아니면 종류마다 확률로 상자, 분실물.
## 알림 { "type": "box", "kind" } (자동 열기면 "items"도) / { "type": "lost_found", "id" } (state).
## chances = parcel_chances 결과 (Trip이 진행 한 번에 한 번 계산해 넘김. 비었으면 여기서 계산). 확률 0이면 난수를 안 씀
## per_stop이면 new_stop (그 집의 첫 배송, Trip이 넘김)일 때만 _roll_stop
static func tick_parcel(state: GameState, b: Balance, i: int, rng: RandomNumberGenerator, chances: Array = [], new_stop := true) -> void:
	if i != 0:
		return
	if state.box_first == 0:
		if state.parcels_total >= b.box_first["parcels"]:
			state.box_first = 1
			_add(state, b, "brown", rng, 1)
		return
	var p := chances if not chances.is_empty() else parcel_chances(b, state)
	if not b.box_per_stop.is_empty():
		if new_stop:
			_roll_stop(state, b, p, rng)
		return
	for k in KINDS.size():
		if p[k] > 0.0 and Enhance.random01(rng) < p[k]:
			_add(state, b, KINDS[k], rng, 1)
	if p[3] > 0.0 and state.box_lost == "" and Enhance.random01(rng) < p[3]:
		_find_lost(state, b, rng)


## v11 C18b 서는 집 하나: 한 번 굴려 [갈색, 파랑, 황금, 분실물] 확률을 차례로 빼며 걸린 종류 하나 (합이 걸릴 확률, 종류는 무게대로).
## 분실물이 걸렸는데 기다리는 분실물이 있으면 아무것도 안 옴. 확률이 다 0이면 난수를 안 씀
static func _roll_stop(state: GameState, b: Balance, p: Array, rng: RandomNumberGenerator) -> void:
	if p.all(func(x): return x <= 0.0):
		return
	var r := Enhance.random01(rng)
	for k in p.size():
		r -= p[k]
		if r < 0.0:
			if k < KINDS.size():
				_add(state, b, KINDS[k], rng, 1)
			elif state.box_lost == "":
				_find_lost(state, b, rng)
			return


## 내 트럭 배송 1건마다 [갈색, 파랑, 황금, 분실물]이 올 확률 = per_hour × 빈도 배수 × 배송 1건 시간 (평균 한 바퀴 ÷ 적재량).
## per_stop (v11 C18b)이면 서는 집마다 = 지금 장 (chapters[company_stage].id) 확률 × 무게 ÷ 무게 합 × 빈도 배수 (장거리 바퀴도 지금 장 확률)
static func parcel_chances(b: Balance, state: GameState) -> Array:
	if not b.box_per_stop.is_empty():
		var w: Dictionary = b.box_per_stop["weights"]
		var hit: float = b.box_per_stop[b.chapters[state.company_stage]["id"]] / (w["brown"] + w["blue"] + w["gold"] + w["lost"])
		return (KINDS + ["lost"]).map(func(k): return hit * w[k] * _mult(b, state, k))
	var per := Trip.avg_lap_seconds(b, state, 0) / maxf(Trip.cargo(b, state, 0), 1e-9) / 3600.0
	var out := []
	for k: String in KINDS:
		out.append(b.box_kinds[k]["per_hour"] * _mult(b, state, k) * per)
	out.append(b.box_lost["per_hour"] * _mult(b, state, "lost") * per)
	return out


## 꺼 둔 seconds초 동안 들어온 상자·분실물: 배송 시간 = min(꺼 둔 시간, 창고 시간) × 야간팀 비율 (Trip.apply_offline과 같은 시간),
## per_stop (v11 C18b)이면 min(꺼 둔 시간, 창고 시간) × box.offline_rate × 켜 둔 1시간에 서는 집 (적재량 ÷ boxes_per_stop × 3600 ÷ 평균 한 바퀴) × 집마다 확률.
## 종류마다 평균 수의 정수 + 소수는 확률로. 3분 미만·첫 상자 전이면 아무것도 안 옴. 화면이 Trip.apply_offline 뒤에 부름.
## 알림은 종류마다 하나 { "type": "box", "kind", "count" } (자동 열기면 "items"). 돌려줌 { "brown": n, "blue": n, "gold": n, "lost": 0/1 }
static func apply_offline(state: GameState, b: Balance, seconds: float, rng: RandomNumberGenerator) -> Dictionary:
	var out := { "brown": 0, "blue": 0, "gold": 0, "lost": 0 }
	if seconds < b.offline_ignore_under_seconds or state.box_first == 0:
		return out
	var hours := minf(seconds / 3600.0, Depot.cap_hours(b, state))
	var per := []   # 꺼 둔 1시간 평균 수 [갈색, 파랑, 황금, 분실물] (빈도 배수 곱함)
	if b.box_per_stop.is_empty():
		hours *= Depot.rate(b, state)
		for k: String in KINDS:
			per.append(b.box_kinds[k]["per_hour"] * _mult(b, state, k))
		per.append(b.box_lost["per_hour"] * _mult(b, state, "lost"))
	else:
		hours *= b.box_offline_rate
		var stops_h := Trip.cargo(b, state, 0) / float(b.routes[Trip.route_id(state, 0, b)]["boxes_per_stop"]) * 3600.0 / Trip.avg_lap_seconds(b, state, 0)
		per = parcel_chances(b, state).map(func(x): return x * stops_h)
	for k in KINDS.size():
		var n := _whole(per[k] * hours, rng)
		if n > 0:
			out[KINDS[k]] = n
			_add(state, b, KINDS[k], rng, n)
	if state.box_lost == "" and _whole(per[3] * hours, rng) > 0:
		out["lost"] = 1
		_find_lost(state, b, rng)
	return out


## v11 C22 택배 도감: 물건(box.junk 20종)마다 [ { "id", "count": 모은 수, "step": 닿은 단계 0~4 (box.book.steps), "next": 다음 단계 수 (맥스면 0) } ].
## 단계에 닿으면 알림 { "type": "book_step", "id", "step" }, 20종 전부가 세트 단계에 닿으면 { "type": "book_set", "step" } (규칙은 C22 ①)
static func book(state: GameState, b: Balance) -> Array:
	var steps: PackedInt64Array = b.box_book_rule["steps"]
	return Array(b.box_junk).map(func(id):
		var n: int = state.box_book.get(id, 0)
		var st := _book_step(b, n)
		return { "id": id, "count": n, "step": st, "next": steps[st] if st < steps.size() else 0 })


## v11 C22 도감 보너스 { "drop": 상자 드롭률 배수 (1 + 앞 단계 수 × drop_per_step), "gold": 황금 상자 무게 배수 (1 + 맥스 수 × gold_per_max) }
static func book_bonus(state: GameState, b: Balance) -> Dictionary:
	var top: int = b.box_book_rule["steps"].size()
	var low := 0
	var full := 0
	for id in b.box_junk:
		var st := _book_step(b, state.box_book.get(id, 0))
		low += mini(st, top - 1)
		full += 1 if st == top else 0
	return { "drop": 1.0 + low * b.box_book_rule["drop_per_step"], "gold": 1.0 + full * b.box_book_rule["gold_per_max"] }


## v11 C22 세트 보상 [ { "step", "done": 20종 전부 그 단계에 닿았나, "reward": 보상 id } ] (json box.book.sets 순서)
static func book_sets(state: GameState, b: Balance) -> Array:
	var low := _book_min(state, b)
	return b.box_book_rule["sets"].map(func(x): return { "step": x["step"], "done": low >= x["step"], "reward": x["reward"] })


## 모은 수 n이 닿은 단계 0~단계 수 (box.book.steps 중 n 이하인 것 수)
static func _book_step(b: Balance, n: int) -> int:
	var st := 0
	for need in b.box_book_rule["steps"]:
		st += 1 if n >= need else 0
	return st


## 물건 전부 중 가장 낮은 단계 (세트 판정)
static func _book_min(state: GameState, b: Balance) -> int:
	var low: int = b.box_book_rule["steps"].size()
	for id in b.box_junk:
		low = mini(low, _book_step(b, state.box_book.get(id, 0)))
	return low


## 물건 id 하나를 도감에 (맥스 전이면 +1 → true, 단계·세트 알림). 맥스면 false (부른 쪽이 돈으로)
static func _book_add(state: GameState, b: Balance, id: String) -> bool:
	var n: int = state.box_book.get(id, 0)
	var steps: PackedInt64Array = b.box_book_rule["steps"]
	if n >= steps[steps.size() - 1]:
		return false
	var before := _book_min(state, b)
	state.box_book[id] = n + 1
	var st := _book_step(b, n + 1)
	if st > _book_step(b, n):
		state.add_event({ "type": "book_step", "id": id, "step": st })
	var after := _book_min(state, b)
	for x: Dictionary in b.box_book_rule["sets"]:
		if before < x["step"] and x["step"] <= after:
			state.add_event({ "type": "book_set", "step": x["step"] })
	return true


## v11 C21 인벤토리 칸 (들어온 순서, 왼쪽 위부터): [ { "kind": "brown"|"blue"|"gold", "id": "" } …, 기다리는 분실물이 있으면 맨 끝 { "kind": "lost", "id" } ].
## 분실물은 하나씩이라 들어온 자리를 따로 안 둠 (늘 상자들 뒤)
static func list(state: GameState) -> Array:
	var out: Array = state.boxes.map(func(k): return { "kind": k, "id": "" })
	if state.box_lost != "":
		out.append({ "kind": "lost", "id": state.box_lost })
	return out


## v11 C21 list의 index 칸 상자를 엶 (그 칸이 빠지고 뒤 칸이 당겨짐). open과 같은 모양. 범위 밖·분실물 칸이면 { } (분실물은 lost_return·lost_keep)
static func open_at(state: GameState, b: Balance, index: int, rng: RandomNumberGenerator) -> Dictionary:
	if index < 0 or index >= state.boxes.size():
		return {}
	var kind: String = state.boxes[index]
	state.boxes.remove_at(index)
	state.boxes_opened += 1   # v11 C20 할 일 boxes_opened
	if kind == "brown" and state.box_first == 1:   # 새 게임 첫 상자 (정해진 내용)
		state.box_first = 2
		var f: Dictionary = b.box_first
		return { "kind": kind, "items": [_give(state, "ticket", f["tickets"], ""), _give(state, "money", _money(b, state, [f["minutes"], f["minutes"]], rng), "")] }
	return { "kind": kind, "items": [_roll_item(state, b, _pick(b.box_kinds[kind]["items"], rng), rng)] }


## kind 상자 하나 열기 (가장 오래된 것 = open_at). 내용을 상태에 넣고 { "kind", "items": [ { "type": "money"|"ticket"|"spare"|"junk"|"wrap"|"master_call",
## "amount": int, "id": String } ] }. 잡동사니가 이미 있거나 줄 랩핑이 없으면 "money" (id = 그 잡동사니, 랩핑은 ""). 그 종류가 없으면 { }
static func open(state: GameState, b: Balance, kind: String, rng: RandomNumberGenerator) -> Dictionary:
	return open_at(state, b, state.boxes.find(kind), rng)


## 쌓인 상자를 다 열기 (들어온 순서). open 결과 목록
static func open_all(state: GameState, b: Balance, rng: RandomNumberGenerator) -> Array:
	var out := []
	while not state.boxes.is_empty():
		out.append(open(state, b, state.boxes[0], rng))
	return out


## 자동 열기 설정 (켜면 들어오는 대로 열림. 켤 때 쌓인 것은 그대로: 화면이 open_all)
static func auto_open(state: GameState) -> bool:
	return state.box_auto


static func set_auto_open(state: GameState, on: bool) -> void:
	state.box_auto = on


## 주운 분실물이 기다리는 중인가 ([돌려주기] / [가지기])
static func lost_pending(state: GameState) -> bool:
	return state.box_lost != ""


## 분실물 돌려주기: 돈 (시간당 × return_minutes) + 경험치. { "id", "money", "xp" }. 없으면 { }
static func lost_return(state: GameState, b: Balance) -> Dictionary:
	if not lost_pending(state):
		return {}
	var id := state.box_lost
	var money := roundi(Company.hourly_net(b, state) * b.box_lost["return_minutes"] / 60.0)
	state.money += money
	Driver.add_xp(state, b, b.box_lost["return_xp"])
	state.box_lost = ""
	return { "id": id, "money": money, "xp": b.box_lost["return_xp"] }


## 분실물 가지기: 분실물 도감에. { "id", "new": 처음 가진 것인가 }. 없으면 { }
static func lost_keep(state: GameState, b: Balance) -> Dictionary:
	if not lost_pending(state):
		return {}
	var id := state.box_lost
	var fresh := not state.box_lost_book.has(id)
	if fresh:
		state.box_lost_book.append(id)
	state.box_lost = ""
	return { "id": id, "new": fresh }


## 큐브 무료권 수 (세팅 돌리기 1번 = 1장, 등급과 상관없이)
static func tickets(state: GameState) -> int:
	return state.box_tickets


## 오는 빈도 배수: 상자(갈색·파랑·황금) × 도감 drop (황금은 × 도감 gold도, v11 C22) × 큐브 줄 (모든 트럭 합): 갈색 × (1 + return_box), 분실물 × (1 + lost_find), treasure 줄이 있으면 황금 말고 × 2
static func _mult(b: Balance, state: GameState, kind: String) -> float:
	var sum := func(op: String) -> float:
		var v := 0.0
		for t in state.trucks:
			v += Setting.total(b, t, op)
		return v
	var m := 1.0
	if kind != "lost":   # v11 C22 도감 보너스: 상자 드롭률 (분실물은 상자가 아님), 황금 무게
		var bonus := book_bonus(state, b)
		m = bonus["drop"] * (bonus["gold"] if kind == "gold" else 1.0)
	if kind == "brown":
		m *= 1.0 + sum.call("return_box")
	elif kind == "lost":
		m *= 1.0 + sum.call("lost_find")
	if kind != "gold" and sum.call("treasure") >= 1.0:
		m *= 2.0
	return m


## kind 상자 n개를 넣음. 자동 열기면 바로 열고, 아니면 한도가 차면 가장 오래된 갈색부터 돈으로. 알림 하나 (n > 1이면 "count")
static func _add(state: GameState, b: Balance, kind: String, rng: RandomNumberGenerator, n: int) -> void:
	var e := { "type": "box", "kind": kind }
	if n > 1:
		e["count"] = n
	var items := []
	for j in n:
		state.boxes.append(kind)
		if state.box_auto:
			items.append_array(open(state, b, kind, rng)["items"])
		else:
			while state.boxes.size() > b.box_cap:
				_overflow(state, b, rng)
	if state.box_auto:
		e["items"] = items
	state.add_event(e)


## 한도 넘침: 가장 오래된 갈색을 돈으로 (갈색 돈 무게표의 분. 첫 상자였으면 그것도 끝). 갈색이 없으면 가장 오래된 상자를 엶
static func _overflow(state: GameState, b: Balance, rng: RandomNumberGenerator) -> void:
	var at := state.boxes.find("brown")
	if at < 0:
		open(state, b, state.boxes[0], rng)
		return
	state.boxes.remove_at(at)
	if state.box_first == 1:
		state.box_first = 2
	var minutes := [0.0, 0.0]
	for it: Dictionary in b.box_kinds["brown"]["items"]:
		if it["type"] == "money":
			minutes = it["minutes"]
			break
	state.money += _money(b, state, minutes, rng)


## 분실물 하나 주움 (json box.lost.items 중 고르게). 알림 { "type": "lost_found", "id" }
static func _find_lost(state: GameState, b: Balance, rng: RandomNumberGenerator) -> void:
	var items: PackedStringArray = b.box_lost["items"]
	state.box_lost = items[mini(floori(Enhance.random01(rng) * items.size()), items.size() - 1)]
	state.add_event({ "type": "lost_found", "id": state.box_lost })


## 무게표에서 내용 하나
static func _pick(items: Array, rng: RandomNumberGenerator) -> Dictionary:
	var total := 0.0
	for it: Dictionary in items:
		total += it["weight"]
	var r := Enhance.random01(rng) * total
	for it: Dictionary in items:
		r -= it["weight"]
		if r < 0.0:
			return it
	return items.back()


## 고른 내용을 상태에 넣고 { "type", "amount", "id" }
static func _roll_item(state: GameState, b: Balance, it: Dictionary, rng: RandomNumberGenerator) -> Dictionary:
	match it["type"]:
		"money":
			return _give(state, "money", _money(b, state, it["minutes"], rng), "")
		"junk":
			var id: String = b.box_junk[mini(floori(Enhance.random01(rng) * b.box_junk.size()), b.box_junk.size() - 1)]
			if not _book_add(state, b, id):   # v11 C22 맥스(30개)를 넘긴 것만 돈
				return _give(state, "money", _money(b, state, it["minutes"], rng), id)
			return { "type": "junk", "amount": 1, "id": id }
		"wrap":
			var free := Array(b.box_wraps).filter(func(w): return not state.wraps.has(w))
			if free.is_empty():
				return _give(state, "money", _money(b, state, it["minutes"], rng), "")
			var w: String = free[mini(floori(Enhance.random01(rng) * free.size()), free.size() - 1)]
			state.wraps.append(w)
			return { "type": "wrap", "amount": 1, "id": w }
	var lo: int = it["amount"][0]
	var hi: int = it["amount"][1]
	return _give(state, it["type"], lo + mini(floori(Enhance.random01(rng) * (hi - lo + 1)), hi - lo) if hi > lo else lo, "")


## 돈·무료권·스페어·호출권을 상태에 더하고 내용 한 줄
static func _give(state: GameState, type: String, amount: int, id: String) -> Dictionary:
	match type:
		"money":
			state.money += amount
		"ticket":
			state.box_tickets += amount
		"spare":
			state.spares += amount
		"master_call":
			state.box_calls += amount
	return { "type": type, "amount": amount, "id": id }


## 돈 = 회사 시간당 내 돈 × [최소, 최대] 분 사이 고르게 ÷ 60 (같으면 난수를 안 씀)
static func _money(b: Balance, state: GameState, minutes: Array, rng: RandomNumberGenerator) -> int:
	var m: float = minutes[0] if minutes[1] <= minutes[0] else minutes[0] + Enhance.random01(rng) * (minutes[1] - minutes[0])
	return roundi(Company.hourly_net(b, state) * m / 60.0)


## 평균 x개 → 정수 + 소수는 확률로 1
static func _whole(x: float, rng: RandomNumberGenerator) -> int:
	var n := floori(x)
	return n + (1 if x > n and Enhance.random01(rng) < x - n else 0)
