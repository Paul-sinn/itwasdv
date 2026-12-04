## 세팅 돌리기: 부품(적재함·ECU·타이어·휠)의 등급과 옵션 줄.
## 화면 없이 돌아가는 계산 코드. (scripts/core 규칙)
## 등급업·옵션 뽑기 굴리기는 이 파일에만 둔다. (오버부스트 굴리기는 trip.gd)
##
## 돌리기 1번: ① 비용 ② 그 등급 천장 카운터 +1 ③ 등급업 굴림 (카운터가 천장에 닿으면 무조건) ④ 등급업이면 카운터 0
##            ⑤ 새 등급 줄 수만큼 줄을 뽑아 pending(새 상태)에 ⑥ choose()로 예전 / 새 상태를 통째로 고름
## v11 C11 줄마다 등급: 첫째 줄은 늘 부품 등급, 둘째·셋째 줄은 각각 line_keep_chance로 부품 등급, 아니면 한 단계 아래 (순정은 그대로).
##   줄의 옵션 종류·값은 그 줄 등급으로 (option_chances·option_value). 줄 = { "option", "grade" }
## v11 C13 특수 옵션(kind "special", 값이 0이 아닌 등급 = 레이싱 이상)은 부품 등급 줄에서만, 한 결과에 1줄까지.
##   잡옵 한 줄 = 짝 옵션 같은 등급 값 × junk_share (Setting.total이 짝 옵션에 더함). 졸업(graduation)은 고를 때(choose) 스티커로 남김
## 등급 이름·옵션 이름은 번역 파일에 (여기서는 id만 쓴다).
extends RefCounted

const Balance = preload("res://scripts/core/balance.gd")
const Enhance = preload("res://scripts/core/enhance.gd")
const Quest = preload("res://scripts/core/quest.gd")   # v11 C63 등급업이면 "N번 돌리기" 할 일 완료 (setting ↔ quest ↔ trip 고리, trip ↔ company처럼)
const GameState = preload("res://scripts/core/game_state.gd")
const Stats = preload("res://scripts/core/stats.gd")
const TruckState = preload("res://scripts/core/truck_state.gd")
const Trip = preload("res://scripts/core/trip.gd")   # trip.gd도 이 파일을 불러옴 (company.gd ↔ trip.gd처럼 서로 불러와도 됨)
const Visitor = preload("res://scripts/core/visitor.gd")

## 돌릴 수 없는 이유. NONE이면 돌릴 수 있음.
enum Block { NONE, LOCKED, NO_MONEY, PENDING }


## 부품 id들 (json 순서. ["cargo_box", "ecu", "tire"])
static func part_ids(b: Balance) -> Array:
	return b.setting_parts.keys()


## 최고 등급 (4 = 프로토타입)
static func max_grade(b: Balance) -> int:
	return b.lines_by_grade.size() - 1


static func unlock_star(b: Balance, part: String) -> int:
	return b.setting_parts[part]["unlock_star"]


## 이 부품이 열리는 회사 단계 (0 = 처음부터, 1 = 대리점: 타이어·휠)
static func unlock_stage(b: Balance, part: String) -> int:
	return b.setting_parts[part]["unlock_stage"]


## 트럭 i의 이 부품이 열렸나: 그 트럭 강화 단계 ≥ unlock_star 이고 회사 단계 ≥ unlock_stage
static func unlocked(b: Balance, state: GameState, i: int, part: String) -> bool:
	return state.truck(i).star >= unlock_star(b, part) and state.company_stage >= unlock_stage(b, part)


## 돌리기 1번 비용 (할인 없음: v7-bal에서 명장 "세팅 비용 할인"을 뺌. 인자는 부르는 곳이 그대로 쓰게 둠). 화면 = 실제
static func roll_cost(b: Balance, grade: int, _s: GameState) -> int:
	return b.roll_cost[grade]


## 한 번 돌릴 때 등급업 확률. 최고 등급은 0. 마술사가 온 날이면 × magician_up_mult (최대 1, 천장 카운터는 그대로 쌓임)
static func up_chance(b: Balance, grade: int, s: GameState) -> float:
	if grade >= max_grade(b):
		return 0.0
	var p := b.up_chance[grade]
	if Visitor.today(s) == "magician":
		p = minf(1.0, p * b.magician_up_mult)
	return p


## 천장 (이 횟수째는 무조건 등급업). 0 = 천장 없음 (최고 등급, json 0인 등급 = 순정). 화면은 0이면 천장 글을 안 그림
static func ceiling(b: Balance, grade: int) -> int:
	return b.ceiling[grade] if grade < max_grade(b) else 0


static func line_count(b: Balance, grade: int) -> int:
	return b.lines_by_grade[grade]


## "common" / "own" / "junk" / "special" (v11 C13)
static func option_kind(b: Balance, option: String) -> String:
	return b.setting_options[option]["kind"]


## v11 C13 특수 옵션인가 (도파민 담당: 레이싱 이상, 부품 등급 줄에서만, 한 부품에 1줄까지)
static func is_special(b: Balance, option: String) -> bool:
	return b.setting_options[option]["kind"] == "special"


## v11 C13 잡옵의 짝 옵션 id (잡옵 한 줄 = 짝의 같은 등급 값 × junk_share). 잡옵이 아니면 ""
static func junk_pair(b: Balance, option: String) -> String:
	return b.setting_options[option]["pair"]


## 노선 꼬리표 (v9c): "" (노선 없음) / "long" (장거리) / "city" (주택가)
static func option_route(b: Balance, option: String) -> String:
	return b.setting_options[option]["route"]


## 그 등급에서 줄 하나의 수치 (0.05 = 5%). 잡옵은 0
static func option_value(b: Balance, option: String, grade: int) -> float:
	return b.setting_options[option]["values"][grade]


## 옵션 id → 한 줄에 뽑힐 확률 (합 1). 그 등급 수치가 0인 옵션은 빠짐, 잡옵은 늘 포함. 순서 = json 부품 옵션 순서.
## 가중치 = 부품 "weights"에 있으면 그 값, 없으면 옵션 weight (v11 C14)
## s를 주면 그 회사 단계 전에는 안 뜨는 옵션("after", v9c: 운임 두 개는 대리점부터)도 빠짐. 안 주면(null) 다 넣음
## v11 C13 specials = false면 특수 옵션도 빠짐 (부품 등급보다 낮은 줄·이미 특수 줄이 나온 결과)
static func option_chances(b: Balance, part: String, grade: int, s: GameState = null, specials := true) -> Dictionary:
	var weights := {}
	var sum := 0.0
	var own: Dictionary = b.setting_parts[part]["weights"]   # v11 C14 그 부품만의 가중치 (사이드 스텝 상하차 20)
	for op in b.setting_parts[part]["options"]:
		var o: Dictionary = b.setting_options[op]
		if s != null and s.company_stage < o["after"]:
			continue
		if not specials and o["kind"] == "special":
			continue
		if o["kind"] == "junk" or o["values"][grade] != 0.0:
			weights[op] = float(own.get(op, o["weight"]))
			sum += weights[op]
	for op in weights:
		weights[op] = weights[op] / sum
	return weights


## v11 C11 줄 하나 = { "option": 옵션 id, "grade": 그 줄 등급 } (TruckState.settings[부품]["lines"]·pending["lines"]의 칸).
## 옛 모양(옵션 id 글자 하나 = 부품 등급 줄)도 받음. 화면은 줄을 직접 읽지 말고 line_option·line_grade로
static func line_option(line) -> String:
	return line["option"] if line is Dictionary else String(line)


## 줄 등급 (옛 모양 글자 줄이면 부품 등급 part_grade)
static func line_grade(line, part_grade: int) -> int:
	return int(line["grade"]) if line is Dictionary else part_grade


## v11 C11 부품 등급 grade에서 줄 번호 line_index(0 = 첫째 줄)에 나오는 줄 등급과 확률 { 등급: 확률 } (물음표 창, 굴리기도 이 값).
## 첫째 줄·순정은 { grade: 1.0 }, 그 밖은 { grade: line_keep_chance, grade − 1: 나머지 }
static func line_grade_chances(b: Balance, grade: int, line_index: int) -> Dictionary:
	if line_index == 0 or grade == 0 or b.line_keep_chance >= 1.0:
		return { grade: 1.0 }
	if b.line_keep_chance <= 0.0:
		return { grade - 1: 1.0 }
	return { grade: b.line_keep_chance, grade - 1: 1.0 - b.line_keep_chance }


## 그 트럭의 지금 쓰는 줄에서 그 옵션 합 (상한 적용 전)
static func total(b: Balance, t: TruckState, option: String) -> float:
	return t.option_total(b, option)


## 트럭 i의 부품을 지금 돌릴 수 있나? 못 하면 그 이유 (잠김 → 고르는 중 → 돈 순서)
static func block_reason(state: GameState, b: Balance, i: int, part: String) -> Block:
	if not unlocked(b, state, i, part):
		return Block.LOCKED
	var p := state.truck(i).part(part)
	if p["pending"] != null:
		return Block.PENDING
	if state.money < roll_cost(b, p["grade"], state) and state.box_tickets <= 0:   # v11 C18 큐브 무료권이 있으면 돈 없어도 됨
		return Block.NO_MONEY
	return Block.NONE


## 돌리기 1번. 못 돌리면 { "ok": false }.
## 돌렸으면 { "ok": true, "grade_up": bool, "pity": bool(천장으로 오름) } 이고 part의 "pending"에 새 상태가 들어감.
## v11 C63 등급이 오르면 Quest.on_grade_up (지금 할 일이 "N번 돌리기" 면 바로 완료, 알림 quest_done)
## pending = { "grade", "lines", "graduation": graduation_of 결과 (v11 C13, 화면은 새 결과 축하에 써도 됨. 고르면 choose가 스티커로 남김) }
static func try_roll(state: GameState, b: Balance, i: int, part: String, rng: RandomNumberGenerator) -> Dictionary:
	if block_reason(state, b, i, part) != Block.NONE:
		return { "ok": false }
	var p := state.truck(i).part(part)
	var grade: int = p["grade"]
	if state.box_tickets > 0:   # v11 C18 큐브 무료권 먼저 (등급과 상관없이 1장)
		state.box_tickets -= 1
		state.tickets_used += 1
	else:
		state.money -= roll_cost(b, grade, state)
	var up := false
	var pity := false
	if grade < max_grade(b):   # 최고 등급은 등급업 없음 (카운터 안 셈)
		var limit := ceiling(b, grade)
		if limit > 0:   # 천장 없는 등급(0)은 카운터도 안 셈, 확률로만
			p["counters"][grade] += 1
		if limit > 0 and p["counters"][grade] >= limit:
			up = true
			pity = true
		elif Enhance.random01(rng) < up_chance(b, grade, state):
			up = true
		if up:
			p["counters"][grade] = 0
	var new_grade := grade + 1 if up else grade
	var lines := []
	for k in line_count(b, new_grade):   # 줄 등급 → 그 등급 옵션 (줄 등급 굴리기는 둘째 줄부터, 순정 아닐 때만 난수를 씀)
		var lg := new_grade
		var gc := line_grade_chances(b, new_grade, k)
		if gc.size() > 1 and Enhance.random01(rng) >= gc[new_grade]:
			lg = new_grade - 1
		elif gc.size() == 1:
			lg = gc.keys()[0]
		var specials := lg == new_grade and not lines.any(func(l): return is_special(b, l["option"]))
		lines.append({ "option": _draw(option_chances(b, part, lg, state, specials), rng), "grade": lg })
	p["pending"] = { "grade": new_grade, "lines": lines, "graduation": graduation_of(b, new_grade, lines) }   # choose는 b가 없어서 미리 판정
	Stats.see_lines(b, state, new_grade, lines)   # 잡옵 도감 (고르기 전에)
	state.setting_rolls += 1
	state.parts_rolled[part] = true
	if up:
		Quest.on_grade_up(state, b)   # v11 C63 "N번 돌리기" 할 일은 등급업이면 바로 완료
	return { "ok": true, "grade_up": up, "pity": pity }


## v10c C2: 고르는 중에도 [돌리기] = 예전 것 고르고 돌리기. 고르는 중이면 "예전 것을 고른 뒤라면 돌릴 수 있나", 아니면 block_reason 그대로
static func reroll_block(state: GameState, b: Balance, i: int, part: String) -> Block:
	var block := block_reason(state, b, i, part)
	if block != Block.PENDING:
		return block
	# 예전 것 고르기 = pending만 비움 (choose). 잠깐 비우고 block_reason을 그대로 써서 규칙을 한 곳에만 둠
	var p := state.truck(i).part(part)
	var pending = p["pending"]
	p["pending"] = null
	block = block_reason(state, b, i, part)
	p["pending"] = pending
	return block


## v10c C2: 고르는 중이면 예전 것 고르기 → try_roll. 못 돌리면 { "ok": false }이고 새 결과(pending)는 그대로 남음.
## 고르는 중이 아니면 try_roll과 같음. 반환 모양도 try_roll과 같음
static func try_reroll(state: GameState, b: Balance, i: int, part: String, rng: RandomNumberGenerator) -> Dictionary:
	if reroll_block(state, b, i, part) != Block.NONE:
		return { "ok": false }
	choose(state, i, part, false)
	return try_roll(state, b, i, part, rng)


## 고르기: take_new면 새 상태(등급 + 줄)로, 아니면 예전 그대로. pending을 비운다. pending이 없으면 아무 일 없음.
## 카운터는 등급업 때 이미 0 (예전 것을 골라도 그대로 0)
static func choose(state: GameState, i: int, part: String, take_new: bool) -> void:
	var p := state.truck(i).part(part)
	var pending = p["pending"]
	if pending == null:
		return
	if take_new:
		p["grade"] = pending["grade"]
		p["lines"] = pending["lines"]
		_note_graduation(state, i, part, pending.get("graduation", {}))
	p["pending"] = null


## v11 C13 고른 새 줄이 졸업 조합(try_roll이 pending["graduation"]에 판정해 둠)이면 스티커로 남기고 알림
## { "type": "graduation", "truck", "part", "kind", "perfect" } (새 스티커이거나 반짝이로 오를 때만). 같은 부품·kind는 한 장
static func _note_graduation(state: GameState, i: int, part: String, grad: Dictionary) -> void:
	if grad.get("kind", "") == "":
		return
	var t := state.truck(i)
	for k in t.stickers:
		if k["part"] == part and k["kind"] == grad["kind"]:
			if k["perfect"] or not grad["perfect"]:
				return
			k["perfect"] = true
			state.add_event({ "type": "graduation", "truck": i, "part": part, "kind": grad["kind"], "perfect": true })
			return
	t.stickers.append({ "part": part, "kind": grad["kind"], "perfect": grad["perfect"] })
	state.add_event({ "type": "graduation", "truck": i, "part": part, "kind": grad["kind"], "perfect": grad["perfect"] })


## v11 C3: 트럭 i의 이 부품 옵션이 시간당 순수익(Trip.hourly_net)을 몇 % 올리나 (0.032 = +3.2%).
## { "now": 지금 줄, "new": 새 줄 (고르는 중일 때만 키가 있음) }. 기준 = 이 부품 줄을 다 뺀 시간당 순수익.
## 오버부스트처럼 확률로 걸리는 옵션은 hourly_net이 쓰는 기대값 그대로. 잡옵만 있으면 0. 상태는 그대로 (잠깐 바꿨다 되돌림)
static func income_gain(state: GameState, b: Balance, i: int, part: String) -> Dictionary:
	var p := state.truck(i).part(part)
	var grade: int = p["grade"]
	var lines: Array = p["lines"]
	p["lines"] = []
	var base := Trip.hourly_net(b, state, i)
	p["lines"] = lines
	var out := { "now": Trip.hourly_net(b, state, i) / base - 1.0 }
	if p["pending"] != null:
		p["grade"] = p["pending"]["grade"]
		p["lines"] = p["pending"]["lines"]
		out["new"] = Trip.hourly_net(b, state, i) / base - 1.0
		p["grade"] = grade
		p["lines"] = lines
	return out


## v11 C13 졸업 조합 (프로토 등급 부품만, 아니면 kind ""): { "kind": "" / "speed3" (이동 속도 3줄) / "own3" (같은 전용 옵션 3줄) /
## "special_speed2" (특수 + 이동 속도 2줄) / "build" (setting.builds 조합) / "junk3" (같은 잡옵 3줄, 장난 스티커), "perfect": 세 줄 다 프로토 }.
## t = TruckState, 지금 쓰는 줄 기준
static func graduation(b: Balance, t: TruckState, part: String) -> Dictionary:
	var p := t.part(part)
	return graduation_of(b, p["grade"], p["lines"])


## graduation을 등급·줄로 (고르는 중인 새 결과 pending["grade"]·["lines"]에도 씀). 순서대로 먼저 맞는 것
static func graduation_of(b: Balance, grade: int, lines: Array) -> Dictionary:
	var top := max_grade(b)
	if grade < top or lines.size() < line_count(b, top):
		return { "kind": "", "perfect": false }
	var ops := lines.map(line_option)
	var first: String = ops[0]
	var same := ops.count(first) == ops.size()
	var kind := ""
	if ops.count("speed") == ops.size():
		kind = "speed3"
	elif same and option_kind(b, first) == "own":
		kind = "own3"
	elif ops.count("speed") == ops.size() - 1 and ops.any(func(op): return is_special(b, op)):
		kind = "special_speed2"
	elif b.setting_builds.any(func(bd): return bd["lines"].keys().all(func(op): return ops.count(op) == int(bd["lines"][op]))):
		kind = "build"
	elif same and option_kind(b, first) == "junk":
		kind = "junk3"
	return { "kind": kind, "perfect": lines.all(func(l): return line_grade(l, grade) == top) }


## v11 C13 졸업한 적 있는 부품인가 (외형 업그레이드. 장난 스티커 junk3은 안 셈). 한 번 얻으면 줄을 바꿔도 남음 (TruckState.stickers)
static func graduated(t: TruckState, part: String) -> bool:
	return t.stickers.any(func(k): return k["part"] == part and k["kind"] != "junk3")


## v11 C13 줄 하나(line = { option, grade })의 실제 시간당 수익 변화 (0.08 = +8%). 기준 = 트럭 i의 이 부품 줄을 다 뺀 시간당 순수익,
## 그 위에 이 줄 하나만 붙였을 때. 확률로 걸리는 옵션은 기대값. 효과가 없으면 0 (엔진 보호·보관함 옵션 등). 상태는 그대로
## 같은 결과(지금 줄 또는 고르는 중인 새 줄)에 이 줄이 있으면 그 결과의 다른 줄은 그대로 두고 잼 (풀부스트처럼 다른 줄과 맞물리는 옵션).
## 어느 결과에도 없으면 이 줄 하나만
static func line_income(b: Balance, state: GameState, i: int, part: String, line) -> float:
	var p := state.truck(i).part(part)
	var lines: Array = p["lines"]
	var rest := []
	for set in [lines, p["pending"]["lines"] if p["pending"] != null else []]:
		var k: int = set.find(line)
		if k >= 0:
			rest = set.duplicate()
			rest.remove_at(k)
			break
	p["lines"] = rest
	var base := Trip.hourly_net(b, state, i)
	p["lines"] = rest + [line]
	var gain := Trip.hourly_net(b, state, i) / base - 1.0
	p["lines"] = lines
	return gain


## 줄 하나 뽑기: option_chances 비율로
static func _draw(chances: Dictionary, rng: RandomNumberGenerator) -> String:
	var r := Enhance.random01(rng)
	var last := ""
	for op in chances:
		last = op
		r -= chances[op]
		if r < 0.0:
			return op
	return last   # 실수 찌꺼기로 합이 1에 조금 못 미칠 때
