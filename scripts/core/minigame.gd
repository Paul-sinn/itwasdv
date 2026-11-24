## 미니게임 3개 (v11 C7): 짐 싣기 퍼즐, 지름길 찾기, 중고 부품 복권. 안 해도 손해 없음, 하면 보너스. 누를 때만 열림 (자동으로 안 뜸).
## 화면 없이 돌아가는 계산 코드. (scripts/core 규칙) 판 만들기·복권 굴리기는 이 파일에만. 화면은 이 함수들만 부른다. 숫자는 balance.json "minigame".
##   짐 싣기: 쿨타임은 켜 둔 시간(stats.seconds_on) 기준. 버프 = 내 트럭(트럭 0)의 다음 laps 바퀴 적재량 × (1 + bonus)
##            (Trip._start_lap이 바퀴를 출발할 때 쓰고 1씩 줄임. 꺼둔 동안·평균 시간당 수입에는 안 들어감)
##   지름길: 급송을 받은 뒤(Rush.accept가 state.rush_route = 0) 그 급송에 한 번. 배수는 남은 급송 배송 단가에 rush.pay_mult와 같이 곱함 (Trip)
##   복권: 중고 부품상이 와 있는 날(visitor_today = "dealer") 그 방문에 한 번 (state.scratch_day = visitor_day). 상은 돈(시간당 내 돈의 몇 분치)·스페어만
extends RefCounted

const Balance = preload("res://scripts/core/balance.gd")
const Company = preload("res://scripts/core/company.gd")
const Enhance = preload("res://scripts/core/enhance.gd")
const GameState = preload("res://scripts/core/game_state.gd")

const DIRS: Array[Vector2i] = [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]
const EPS := 1e-9   ## 20/24 같은 점수·길이 비율을 단계 기준과 비교할 때 실수 찌꺼기 여유


# --- 짐 싣기 퍼즐 ---

## 짐 싣기 퍼즐을 지금 할 수 있나 (쿨타임이 끝났나)
static func load_ready(state: GameState, b: Balance) -> bool:
	return load_wait(state, b) <= 0.0


## 쿨타임 남은 초 (켜 둔 시간 기준, 0 = 지금 가능)
static func load_wait(state: GameState, _b: Balance) -> float:
	return maxf(0.0, state.load_ready_at - _seconds_on(state))


## 판 하나: { "w", "h", "pieces": [ [Vector2i…] … ] }. 조각 칸은 조각 왼쪽 위(가장 작은 x·y) 기준, 줄 순서(y, x).
## 판 전체를 조각 수만큼 붙어 있는 덩어리로 나눠 만들어서, 조각을 원래 자리에 놓으면 딱 찬다 (돌리기 없음). 같은 seed = 같은 판
static func load_puzzle(b: Balance, seed: int) -> Dictionary:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed
	var w := b.mini_load_w
	var h := b.mini_load_h
	var lo := b.mini_load_pieces[0]
	var k := lo + _pick(rng, b.mini_load_pieces[1] - lo + 1)
	var owner := PackedInt32Array()
	owner.resize(w * h)
	owner.fill(-1)
	var cells := _shuffled(rng, w * h)
	var regions: Array = []   # 조각마다 칸 번호 (y × w + x)
	for r in k:
		owner[cells[r]] = r
		regions.append([cells[r]])
	var left := w * h - k
	while left > 0:
		# 가장 작은 조각부터 (같으면 앞 번호) 옆 빈칸을 하나 붙임 → 조각 크기가 고르게
		var order := range(k)
		order.sort_custom(func(a, c): return regions[a].size() < regions[c].size() or (regions[a].size() == regions[c].size() and a < c))
		for r: int in order:
			var free := _free_next(regions[r], owner, w, h)
			if not free.is_empty():
				var c: int = free[_pick(rng, free.size())]
				owner[c] = r
				regions[r].append(c)
				left -= 1
				break
	var pieces: Array = []
	for reg: Array in regions:
		reg.sort()
		var top := Vector2i(w, h)
		for c: int in reg:
			top = top.min(_xy(c, w))
		pieces.append(reg.map(func(c): return _xy(c, w) - top))
	return { "w": w, "h": h, "pieces": pieces }


## placed = 조각 번호 → 놓은 자리(Vector2i, 조각 왼쪽 위 칸). 판 밖으로 나가거나 다른 조각과 겹친 조각은 0 (겹친 둘 다).
## 점수 = 제대로 놓은 조각 칸 수 ÷ 판 칸 수 (0~1). 없는 조각 번호는 버림
static func load_score(puzzle: Dictionary, placed: Dictionary) -> float:
	var w: int = puzzle["w"]
	var h: int = puzzle["h"]
	var pieces: Array = puzzle["pieces"]
	if w * h <= 0:
		return 0.0
	var used := {}   # 칸 → 놓인 조각 수
	for idx in placed:
		if typeof(idx) != TYPE_INT or idx < 0 or idx >= pieces.size():
			continue
		for c: Vector2i in pieces[idx]:
			var at: Vector2i = c + placed[idx]
			used[at] = used.get(at, 0) + 1
	var filled := 0
	for idx in placed:
		if typeof(idx) != TYPE_INT or idx < 0 or idx >= pieces.size():
			continue
		var ok := true
		for c: Vector2i in pieces[idx]:
			var at: Vector2i = c + placed[idx]
			if at.x < 0 or at.y < 0 or at.x >= w or at.y >= h or used[at] > 1:
				ok = false
				break
		if ok:
			filled += pieces[idx].size()
	return float(filled) / (w * h)


## 지금 적재량 버프 { "laps": 남은 바퀴, "bonus": +비율 } (화면 표시용. 바퀴가 0이면 { 0, 0.0 })
static func load_buff(state: GameState) -> Dictionary:
	return { "laps": state.load_laps, "bonus": state.load_bonus if state.load_laps > 0 else 0.0 }


## 퍼즐을 끝냄 (다 채움·시간 끝·[그만] 모두): 쿨타임 시작 + 점수 단계의 버프 → { "laps", "bonus" }.
## 버프가 없으면(점수가 낮음) { 0, 0.0 }이고 하던 버프는 그대로. 쿨타임 중이면 아무것도 안 하고 { 0, 0.0 }
static func apply_load(state: GameState, b: Balance, score: float) -> Dictionary:
	if not load_ready(state, b):
		return { "laps": 0, "bonus": 0.0 }
	state.load_ready_at = _seconds_on(state) + b.mini_load_cooldown
	state.minigames += 1   # v11 C20 할 일 minigames (세 미니게임 다)
	for tier: Array in b.mini_load_tiers:
		if score >= tier[0] - EPS and tier[1] > 0.0:
			state.load_laps = b.mini_load_laps
			state.load_bonus = tier[1]
			return { "laps": b.mini_load_laps, "bonus": tier[1] }
	return { "laps": 0, "bonus": 0.0 }


# --- 지름길 찾기 ---

## 격자 w × h 위 출발점과 들를 집들 (모두 다른 칸): { "w", "h", "start": Vector2i, "points": [Vector2i…] }. 같은 seed = 같은 판
static func route_puzzle(b: Balance, seed: int) -> Dictionary:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed
	var w := b.mini_route_w
	var cells := _shuffled(rng, w * b.mini_route_h)
	var points: Array = []
	for k in range(1, b.mini_route_points + 1):
		points.append(_xy(cells[k], w))
	return { "w": w, "h": b.mini_route_h, "start": _xy(cells[0], w), "points": points }


## order(집 번호)대로 돈 길이 = 출발점부터 칸 사이 가로 + 세로 거리의 합 (출발점으로 안 돌아옴). 다 안 이어도 됨 (화면의 "지금 길이")
static func route_len(puzzle: Dictionary, order: Array) -> int:
	var at: Vector2i = puzzle["start"]
	var sum := 0
	for k: int in order:
		var p: Vector2i = puzzle["points"][k]
		sum += absi(p.x - at.x) + absi(p.y - at.y)
		at = p
	return sum


## 가장 짧은 길이 (집 수가 8 이하라 순서를 전부 따져 봄. balance.gd가 8 이하로 막음)
static func route_best(puzzle: Dictionary) -> int:
	var points: Array = puzzle["points"]
	var used := PackedByteArray()
	used.resize(points.size())
	used.fill(0)
	return _best_from(points, puzzle["start"], used, points.size())


## 급송을 받은 뒤(남은 급송이 있고) 이 급송에서 아직 지름길 찾기를 안 했나
static func route_ready(state: GameState) -> bool:
	return state.rush_left > 0 and state.rush_route == 0.0


## 다 이은 길(order = 집 번호를 한 번씩 다)을 냄 → 그 급송 보상 배수 (최단의 tier 배 안이면 그 배수, 아니면 1.0).
## 남은 급송 배송 단가에 곱함 (state.rush_route). 지금 못 하거나(route_ready 아님) 다 안 이었으면 1.0이고 아무것도 안 바뀜
static func apply_route(state: GameState, b: Balance, puzzle: Dictionary, order: Array) -> float:
	var n: int = puzzle["points"].size()
	if not route_ready(state) or order.size() != n:
		return 1.0
	var seen := {}
	for k in order:
		if typeof(k) != TYPE_INT or k < 0 or k >= n or seen.has(k):
			return 1.0
		seen[k] = true
	var ratio := float(route_len(puzzle, order)) / maxi(route_best(puzzle), 1)
	var mult := 1.0
	for tier: Array in b.mini_route_tiers:
		if ratio <= tier[0] + EPS:
			mult = tier[1]
			break
	state.rush_route = mult
	state.minigames += 1
	return mult


# --- 중고 부품 복권 ---

## 중고 부품상이 와 있는 날이고 그 방문에 아직 안 긁었나
static func scratch_ready(state: GameState, _b: Balance) -> bool:
	return state.visitor_today == "dealer" and state.scratch_day != state.visitor_day


## 복권 장 수만큼 상을 따로따로 굴림: [ { "kind": "money", "amount": 원 } 또는 { "kind": "spare", "amount": 개 } … ].
## 돈 = floor(지금 시간당 내 돈(Company.hourly_net, 주간 보상과 같은 기준) × 분 ÷ 60). 화면은 고르기 전까지 안 보여 줌
static func scratch_cards(state: GameState, b: Balance, rng: RandomNumberGenerator) -> Array:
	var cards: Array = []
	var hourly := Company.hourly_net(b, state)
	for n in b.mini_scratch_cards:
		var r := Enhance.random01(rng)
		var prize: Dictionary = b.mini_scratch_prizes[-1]   # 확률 합이 실수 찌꺼기로 1 아래일 때 마지막 상
		for pz: Dictionary in b.mini_scratch_prizes:
			if r < pz["chance"]:
				prize = pz
				break
			r -= pz["chance"]
		if prize["kind"] == "money":
			cards.append({ "kind": "money", "amount": floori(hourly * prize["minutes"] / 60.0) })
		else:
			cards.append({ "kind": "spare", "amount": prize["count"] })
	return cards


## cards[pick]의 상을 줌 (돈 → state.money, 스페어 → state.spares) + 이 방문은 긁음. 돌려줌 { "kind", "amount" }.
## 못 긁는 날이거나 pick이 범위 밖이면 {} (아무것도 안 바뀜)
static func apply_scratch(state: GameState, b: Balance, cards: Array, pick: int) -> Dictionary:
	if not scratch_ready(state, b) or pick < 0 or pick >= cards.size():
		return {}
	var prize: Dictionary = cards[pick]
	if prize["kind"] == "money":
		state.money += prize["amount"]
	else:
		state.spares += prize["amount"]
	state.scratch_day = state.visitor_day
	state.minigames += 1
	return { "kind": prize["kind"], "amount": prize["amount"] }


# --- 안쪽 ---

static func _seconds_on(state: GameState) -> float:
	return float(state.stats.get("seconds_on", 0.0))


## 칸 번호 (y × w + x) → 칸
@warning_ignore("integer_division")
static func _xy(c: int, w: int) -> Vector2i:
	return Vector2i(c % w, c / w)


## 0 ~ n−1 정수 하나 (Enhance.random01로)
static func _pick(rng: RandomNumberGenerator, n: int) -> int:
	return mini(floori(Enhance.random01(rng) * n), n - 1)


## 0 ~ n−1을 섞은 목록
static func _shuffled(rng: RandomNumberGenerator, n: int) -> PackedInt32Array:
	var a := PackedInt32Array(range(n))
	for i in range(n - 1, 0, -1):
		var j := _pick(rng, i + 1)
		var t := a[i]
		a[i] = a[j]
		a[j] = t
	return a


## 조각 칸들 옆의 빈칸 번호 (겹치지 않게 한 번씩)
static func _free_next(region: Array, owner: PackedInt32Array, w: int, h: int) -> Array:
	var out: Array = []
	for c: int in region:
		for d: Vector2i in DIRS:
			var x := _xy(c, w).x + d.x
			var y := _xy(c, w).y + d.y
			if x >= 0 and y >= 0 and x < w and y < h and owner[y * w + x] == -1 and not out.has(y * w + x):
				out.append(y * w + x)
	return out


## at에서 아직 안 간 집 left곳을 다 도는 가장 짧은 길이
static func _best_from(points: Array, at: Vector2i, used: PackedByteArray, left: int) -> int:
	if left == 0:
		return 0
	var best := 1 << 30
	for k in points.size():
		if used[k] == 0:
			var p: Vector2i = points[k]
			used[k] = 1
			best = mini(best, absi(p.x - at.x) + absi(p.y - at.y) + _best_from(points, p, used, left - 1))
			used[k] = 0
	return best
