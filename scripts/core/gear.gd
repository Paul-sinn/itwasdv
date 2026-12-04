## v11 C65 부품 합성 (지시서 다듬기 27). 부품 등급 (깡스탯) 은 회사 전체가 함께 (보조 트럭도 같은 등급). 세팅 옵션 등급 (돌리기) 과 따로.
## 부품함 = 부품마다 등급별 개수 (GameState.gear_bag). 장착 등급 = 가진 가장 높은 등급 (장착 단계 없음).
## 드랍 = 켜 둔 시간 시계 하나 (트럭 수·배달 속도와 무관). 간격 = 지금까지 떨어진 수로 간격표에서 (C65 덧: 처음엔 잦게, 점점 느리게),
## 장은 떨어지는 등급만 정함. 꺼 둔 동안 = 같은 간격표, 창고 시간까지 × 야간팀 비율 (Trip.apply_offline 이 부름).
## 같은 부품·같은 등급 fuse_n개 → 다음 등급 1개 (실패 없음). 프로토 (최고) = 졸업: 더 안 떨어지고 남은 아래 등급은 팔림.
## 다섯 개가 다 졸업하면 드랍 = "남는 부품 매각" 돈. 숫자는 json fusion (없으면 합성 없음)
extends RefCounted

const Balance = preload("res://scripts/core/balance.gd")
const Company = preload("res://scripts/core/company.gd")   # 매각 돈 = 회사 시간당 내 돈 × 분 (gear ↔ trip ↔ company 고리)
const GameState = preload("res://scripts/core/game_state.gd")
const Setting = preload("res://scripts/core/setting.gd")

const PROTO := Balance.SETTING_GRADES - 1   ## 프로토타입 = 졸업 등급 (합성으로만)


## 부품 id 목록 (json 순서 = 찾는 부품 기본 차례)
static func parts(b: Balance) -> Array:
	return b.fusion_parts.keys()


## 부품함에 있는 그 부품·등급 개수
static func count(state: GameState, part: String, grade: int) -> int:
	var row = state.gear_bag.get(part)
	return 0 if row == null else int(row[grade])


## 그 부품의 장착 등급 (0 순정 = 없음 ~ PROTO)
static func level(state: GameState, part: String) -> int:
	var row = state.gear_bag.get(part)
	if row == null:
		return 0
	for g in range(PROTO, 0, -1):
		if row[g] > 0:
			return g
	return 0


static func graduated(state: GameState, part: String) -> bool:
	return level(state, part) == PROTO


## 깡스탯 칸 stat (Balance.GEAR_STATS) 의 지금 값 (회사 전체). 합성이 없으면 0
static func value(b: Balance, state: GameState, stat: String) -> float:
	var sum := 0.0
	for part: String in b.fusion_parts:
		var p: Dictionary = b.fusion_parts[part]
		if p["stat"] == stat:
			sum += p["values"][level(state, part)]
	return sum


## 그 부품·등급 하나의 깡스탯 값 (화면 "부품 등급: 스포츠 · 기본 적재량 +2")
static func stat_of(b: Balance, part: String, grade: int) -> float:
	return b.fusion_parts[part]["values"][grade]


## 찾는 부품: 고른 것 (졸업 안 함), 아니면 json 순서로 졸업 안 한 첫 부품. 다 졸업했으면 ""
static func wanted(b: Balance, state: GameState) -> String:
	if b.fusion_parts.has(state.gear_wanted) and not graduated(state, state.gear_wanted):
		return state.gear_wanted
	for part: String in b.fusion_parts:
		if not graduated(state, part):
			return part
	return ""


## 찾는 부품을 고름. 모르는 부품·졸업한 부품이면 false
static func set_wanted(b: Balance, state: GameState, part: String) -> bool:
	if not b.fusion_parts.has(part) or graduated(state, part):
		return false
	state.gear_wanted = part
	return true


## 지금 떨어질 수 있는 부품: 내 트럭에서 열린 부품 중 졸업 안 한 것 (json 순서)
static func pool(b: Balance, state: GameState) -> Array:
	return parts(b).filter(func(p): return not graduated(state, p) and Setting.unlocked(b, state, 0, p))


## 다음 드랍까지 남은 켜 둔 초 (확정 지급 전이면 −1)
static func seconds_to_drop(b: Balance, state: GameState) -> float:
	if b.fusion_parts.is_empty() or not state.gear_gift:
		return -1.0
	return maxf(0.0, drop_minutes(b, state.gear_drops) * 60.0 - state.gear_clock)


## 떨어진 수 n 다음 드랍까지 켜 둔 분 (간격표 json fusion.drop_steps)
static func drop_minutes(b: Balance, n: int) -> float:
	var m: float = b.fusion_drop_steps[0][1]
	for step: Array in b.fusion_drop_steps:
		if n >= step[0]:
			m = step[1]
	return m


## 합성할 수 있는 [부품, 등급] 목록 (등급 = 재료 등급. 튜닝숍 점)
static func fusable(b: Balance, state: GameState) -> Array:
	var out := []
	for part: String in b.fusion_parts:
		for g in range(1, PROTO):
			if count(state, part, g) >= b.fusion_fuse_n:
				out.append([part, g])
	return out


## 그 부품·등급 fuse_n개 → 다음 등급 1개. 모자라거나 프로토면 false. 알림 fused (프로토가 되면 part_graduated·part_sold 도)
## fused.gain = 회사 시간당 내 돈 차이 (화면 "시간당 +$N")
static func fuse(b: Balance, state: GameState, part: String, grade: int) -> bool:
	if not b.fusion_parts.has(part) or grade < 1 or grade >= PROTO or count(state, part, grade) < b.fusion_fuse_n:
		return false
	var before := level(state, part)
	var want_before := wanted(b, state)
	var hourly0 := Company.hourly_net(b, state)
	var row: Array = state.gear_bag[part]
	row[grade] -= b.fusion_fuse_n
	row[grade + 1] += 1
	state.fusions += 1
	var after := level(state, part)
	var stat: String = b.fusion_parts[part]["stat"]
	state.add_event({ "type": "fused", "part": part, "grade": grade + 1, "level_from": before, "level_to": after,
			"stat": stat, "value_from": stat_of(b, part, before), "value_to": stat_of(b, part, after),
			"gain": roundi(Company.hourly_net(b, state) - hourly0) })   # 회사 시간당 내 돈이 늘어난 만큼 (장착 등급이 안 오르면 0)
	if grade + 1 == PROTO:
		_graduate(b, state, part, want_before)
	elif not state.gear_auto:
		_note_ready(b, state, part, grade + 1)
	return true


## 합성할 수 있는 것을 전부 (낮은 등급부터, 합친 것이 또 모이면 이어서). 합성한 수
static func fuse_all(b: Balance, state: GameState) -> int:
	var n := 0
	for part: String in b.fusion_parts:
		for g in range(1, PROTO):
			while fuse(b, state, part, g):
				n += 1
	return n


## 자동 합성 스위치. 켜면 지금 모인 것도 바로 합성
static func set_auto(b: Balance, state: GameState, on: bool) -> void:
	state.gear_auto = on
	if on:
		fuse_all(b, state)


## 매각 값 1개 = 회사 시간당 내 돈 × sell_minutes[등급] ÷ 60
static func sell_value(b: Balance, state: GameState, grade: int) -> int:
	return roundi(Company.hourly_net(b, state) * b.fusion_sell_minutes[grade] / 60.0)


## 켜 둔 dt초 (Trip.advance 내 트럭). 확정 지급을 받은 뒤부터 시계가 돌아 간격마다 1개
static func on_time(b: Balance, state: GameState, dt: float, rng: RandomNumberGenerator) -> void:
	if b.fusion_parts.is_empty() or not state.gear_gift:
		return
	state.gear_clock += dt
	_run_clock(b, state, rng, {})


## 꺼 둔 동안: hours = 창고 시간까지 자른 시간 × 야간팀 비율 (Trip.apply_offline 이 부름). 부품마다 알림 대신 묶어서 돌려줌
## { "count": 떨어진 수, "parts": [[부품, 등급], …] (들어온 순서), "money": 매각 돈 }. 합성할 게 생기면 fusion_ready 알림 한 번
static func apply_offline(b: Balance, state: GameState, hours: float, rng: RandomNumberGenerator) -> Dictionary:
	var out := { "count": 0, "parts": [], "money": 0 }
	if b.fusion_parts.is_empty() or hours <= 0.0 or not state.gear_gift:
		return out
	state.gear_clock += hours * 3600.0
	_run_clock(b, state, rng, out)
	return out


# --- 안쪽 ---

## 쌓인 시계로 간격이 찰 때마다 드랍 (간격은 떨어질 때마다 다시 봄)
static func _run_clock(b: Balance, state: GameState, rng: RandomNumberGenerator, out: Dictionary) -> void:
	var every := drop_minutes(b, state.gear_drops) * 60.0
	while state.gear_clock >= every:
		state.gear_clock -= every
		state.gear_drops += 1
		_drop(b, state, rng, out)
		every = drop_minutes(b, state.gear_drops) * 60.0


## 확정 지급 (json fusion.gift): 그 할 일을 끝낸 순간 Quest._complete 가 부름. 한 번만. 받은 뒤부터 드랍 시계가 돎
## (할 일 번호를 직접 바꾼 확인 스크립트·옛 저장은 안 받음: 옛 저장은 Save._v39_from 이 시계만 켬)
static func give_gift(b: Balance, state: GameState) -> void:
	if state.gear_gift or b.fusion_parts.is_empty():
		return
	state.gear_gift = true
	var g: Dictionary = b.fusion_gift
	for k in g["n"]:
		_add(b, state, g["part"], g["grade"], {}, true)


## 지금 차례가 확정 지급 할 일보다 뒤인가 (옛 저장 읽을 때)
static func past_gift(b: Balance, state: GameState) -> bool:
	for k in b.quests.size():
		if b.quests[k]["id"] == b.fusion_gift.get("quest", ""):
			return state.quest_index > k
	return false


## 드랍 하나. out = {} 이면 켜 둔 동안 (알림 part_drop), 아니면 꺼 둔 동안 묶음에 적음
static func _drop(b: Balance, state: GameState, rng: RandomNumberGenerator, out: Dictionary) -> void:
	var grade := _roll_grade(b, state, rng)
	var can := pool(b, state)
	if can.is_empty():
		if parts(b).all(func(p): return graduated(state, p)):   # 다 졸업: 매각 돈
			var money := sell_value(b, state, grade)
			state.money += money
			if out.is_empty():
				state.add_event({ "type": "part_sold", "part": "", "count": 1, "money": money })
			else:
				out["money"] += money
		return
	var want := wanted(b, state)
	var part: String
	if can.has(want) and (can.size() == 1 or rng.randf() < b.fusion_wanted_share):
		part = want
	else:
		var rest := can.filter(func(p): return p != want)
		part = rest[rng.randi_range(0, rest.size() - 1)]
	_add(b, state, part, grade, out, false)


static func _roll_grade(b: Balance, state: GameState, rng: RandomNumberGenerator) -> int:
	var c: PackedFloat64Array = b.fusion_grades[b.chapters[state.company_stage]["id"]]
	var r := rng.randf()
	var acc := 0.0
	var last := 1
	for g in range(1, PROTO):
		if c[g] <= 0.0:
			continue
		last = g
		acc += c[g]
		if r < acc:
			return g
	return last


## 부품함에 1개. 알림 part_drop (꺼 둔 동안이면 out 에), 딱 fuse_n개가 되면 자동 합성 또는 fusion_ready
static func _add(b: Balance, state: GameState, part: String, grade: int, out: Dictionary, gift: bool) -> void:
	if not state.gear_bag.has(part):
		state.gear_bag[part] = [0, 0, 0, 0, 0]
	var before := level(state, part)
	state.gear_bag[part][grade] += 1
	if out.is_empty():
		state.add_event({ "type": "part_drop", "part": part, "grade": grade, "gift": gift, "level_from": before, "level_to": level(state, part) })
	else:
		out["count"] += 1
		out["parts"].append([part, grade])
	if count(state, part, grade) == b.fusion_fuse_n:
		if state.gear_auto:
			fuse_all(b, state)
		else:
			_note_ready(b, state, part, grade)


static func _note_ready(b: Balance, state: GameState, part: String, grade: int) -> void:
	if grade < PROTO and count(state, part, grade) == b.fusion_fuse_n:
		state.add_event({ "type": "fusion_ready", "part": part, "grade": grade })


## 프로토가 됨: 졸업 알림, 남은 아래 등급은 팔아 돈 (part_sold), 찾는 부품이었으면 다음으로 (wanted_changed)
static func _graduate(b: Balance, state: GameState, part: String, want_before: String) -> void:
	state.add_event({ "type": "part_graduated", "part": part })
	var row: Array = state.gear_bag[part]
	var n := 0
	var money := 0
	for g in range(1, PROTO):
		if row[g] > 0:
			n += row[g]
			money += row[g] * sell_value(b, state, g)
			row[g] = 0
	if n > 0:
		state.money += money
		state.add_event({ "type": "part_sold", "part": part, "count": n, "money": money })
	if want_before == part:
		state.gear_wanted = ""
		state.add_event({ "type": "wanted_changed", "part": wanted(b, state) })
