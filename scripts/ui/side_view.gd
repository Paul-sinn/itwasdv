## v11 옆 화면 (횡스크롤, docs/PROTOTYPE_V11.md · UI_PLAN 결정 로그 2026-11-19). 캔버스 480x270 한 장에 층을 다른 빠르기로 흘림
## (Feel.SIDE_LAYERS: 하늘 0.05 → 먼 산 → 먼 마을 → 바탕 들판·집 줄 0.8 → 길 1 → 트럭 → 앞쪽 1.3). 트럭은 왼쪽 3분의 1쯤 제자리, 배경이 왼쪽으로.
## 작은 창은 town.gd가 이 그림을 붙임 (같은 그림).
## 그림 = Feel.SIDE_DIR <이름>.png + manifest.json (자리 숫자는 manifest에서, 코드에 안 박음). 파일·manifest가 없으면 Feel 기본 자리·도형.
## U2 배달: 서는 곳 = 집 줄 조각 그림 속 문. 땅 거리(travel)는 서는 곳마다 "다음 서는 곳에서 문이 트럭 옆에 오는 거리"로 계획(plan)해 그 사이를
##   진행에 따라 곧게 감 (_follow). 계획 거리는 U14b 이상 거리(ideal: 진행 × Road.leg_length → 3배 상한·움직임 줄이기 1배)에서 가장 가까운 문,
##   단 이상의 SIDE_DOOR_SHRINK ~ STRETCH배이고 화면 흐름 상한을 안 넘을 때만 (못 찾으면 이상 거리 그대로 = 문 없는 자리에 섬). 서 있으면 진행이 안 늘어 다 멈춤.
##   배달 모습 4단계·돌발·연속 배송·속도 단계 효과는 Road.acts 그대로 옆 화면 자리로, 조각 위 낱개(고양이 등)는 1칸씩 들썩
## 아직 없음: 마을 바꾸기·지나가는 차·로고 (U3)
## 그리기만 한다. 계산은 town.set_drive가 넘긴 값(Trip)만 씀
extends Node2D

const Feel = preload("res://scripts/ui/feel.gd")
const Prefs = preload("res://scripts/ui/prefs.gd")
const Road = preload("res://scripts/ui/road.gd")
const Truck = preload("res://scripts/ui/truck.gd")

var travel := 0.0        ## 화면 땅 거리 (길 층 칸). 서는 곳마다 문에 맞춘 계획(plan) 위
var ideal := 0.0         ## U14b 땅 거리 그대로 (진행이 는 만큼 × 구간 길이. 확인 ⑤의 흐름 배수는 이걸로)
var leg_len := 0.0       ## 구간 하나 이상 땅 길이 (칸. 0 = 아직 상태를 안 받음)
var mult := 1.0          ## 그리는 배수 (진짜 배수, 움직임 줄이기면 1까지)
var phase := "drive"     ## 보이는 트럭이 하는 일 (Trip.phase)
var delivery := 0        ## 배달 모습 0~3 (Road.delivery_stage)
var acts: Array[String] = []   ## 지금 그리는 연출 이름들 (Road.acts)
var plan := []           ## 지금 구간 [시작 진행 누계, 시작 땅, 설 진행 누계, 설 땅, 그때 구간 길이, 문에 서나, 흐름 여유 배수] (확인 ④⑤)
var last_stop := []      ## 마지막으로 닿은 서는 곳 [진행 누계, 땅, 문에 섰나]
var shuffle_seed := 0    ## 조각 섞기 씨앗 (연출용 난수, main이 켤 때마다 다르게)
var box_color := Feel.COLOR_TRUCK_BOX   ## 트럭 그림이 없을 때 도형 짐칸 색·랩핑 (보이는 트럭 것, town이 넣음)
var wrap := ""
var dir := Feel.SIDE_DIR ## 그림 폴더 (use_dir)
var man := {}            ## manifest: { "files": 그림 이름 → {w, h, y, doors, …}, "road": 길 숫자 }
var road := {}           ## 길 숫자 (Feel.SIDE_ROAD 위에 manifest 값)
var drawn := {}          ## 이번 그림에 쓴 것: 그림 경로, 또는 도형이면 "shape:층" (확인용)
var layers_shown: Array = []   ## 층마다 [이름, 빠르기, 흐른 칸 (정수), 위 y], 그린 순서 (확인 ①⑤)
var pieces_shown: Array = []   ## 그린 조각마다 [층, 조각 번호 k, 그림 이름, Rect2] (확인 ③)
var doors_shown: Array = []    ## 이번 그림의 문 (캔버스 자리 = 문 가운데 아래) (확인 ④)
var props_shown: Array = []    ## 이번 그림의 낱개 [그림 이름, Rect2, 움직인 칸 Vector2] (확인)
var fx_shown: Array = []       ## 이번 그림의 연출 [이름, 자리 …] ("driver", "parcel", "smoke", "bounce" …) (확인 ④)
var truck_drawn := Rect2()     ## 이번에 그린 트럭 (통통 포함)
var log = null           ## 미리보기(tests/preview_side.gd)가 배열을 넣으면 그린 것을 ["tex"/"rect"/"poly"/"circle", …]로 적음
var _p := -1.0           ## 지금 구간 진행도 (Trip.lap_stop_progress. −1 = 아직 안 받음)
var _n := 0              ## 이번 바퀴 서는 곳 수 (Trip.stops)
var _g := 0.0            ## 진행 누계 (바퀴가 바뀌어도 이어 셈. 계획은 이걸로)
var _chain := PackedByteArray()   ## 이번 바퀴 연속 배송 곳 (TruckState.lap_chain)
var _t := 0.0            ## 연출 시계 (진짜 초)
var _stop_t := 0.0       ## 선 뒤 지난 초
var _chain_left := 0.0   ## 연속 배송: 기사가 옆집까지 뛰어가는 남은 초
var _tex := {}           ## 그림 이름 → Texture2D (없는 파일은 null). 파일마다 한 번만 읽음
var _lift := {}          ## 그림 → 아래 투명 줄 수 (트럭 바퀴 바닥 맞추기)


func _init() -> void:
	use_dir(Feel.SIDE_DIR)


## 그림 폴더 (<이름>.png + manifest.json). 확인 스크립트가 없는 폴더·시험 manifest로 바꿔 봄 (문 자리가 바뀌니 계획도 다시)
func use_dir(d: String) -> void:
	dir = d
	man = read_manifest(d + "manifest.json")
	road = Feel.SIDE_ROAD.merged(man["road"], true)
	_tex.clear()
	_lift.clear()
	plan = []


## manifest.json → { "files": 그림 이름(확장자 뺀 파일 이름) → 항목, "road": 아는 길 숫자만 }.
## "files"는 [{file, …}] 목록 또는 {이름: {…}} 둘 다, 길 숫자는 맨 위·"road" 묶음·road 그림 항목 어디든. 파일이 없거나 깨지면 빈 것 (기본 숫자·도형, 깨졌으면 경고)
static func read_manifest(path: String) -> Dictionary:
	var out := { "files": {}, "road": {} }
	if not FileAccess.file_exists(path):
		return out
	var json := JSON.new()
	if json.parse(FileAccess.get_file_as_string(path)) != OK or not json.data is Dictionary:
		push_warning("옆 화면 manifest를 못 읽음 (기본 자리·도형으로): %s" % path)
		return out
	var j: Dictionary = json.data
	var files = j.get("files", {})
	if files is Array:
		for e in files:
			if e is Dictionary and e.has("file"):
				out["files"][String(e["file"]).get_file().get_basename()] = e
	elif files is Dictionary:
		for k in files:
			if files[k] is Dictionary:
				out["files"][String(k).get_file().get_basename()] = files[k]
	for src in [j, j.get("road"), out["files"].get("road")]:
		if src is Dictionary:
			for k in Feel.SIDE_ROAD:
				if src.get(k) is float:
					out["road"][k] = src[k]
	return out


## 그림 (없으면 null = 도형)
func tex(name: String) -> Texture2D:
	if not _tex.has(name):
		_tex[name] = Truck.load_art(dir + name + ".png")
	return _tex[name]


## town.set_drive가 매 프레임 (보이는 트럭: 노선 Trip.route_id, 진짜 배수 Trip.speed_mult, 진행도 Trip.lap_stop_progress, 서는 곳 수 Trip.stops,
## 하는 일 Trip.phase, 배달 모습 Road.delivery_stage, 돌발 "flat"/"drowsy"/"", 이번 바퀴 연속 배송 곳).
## 진행이 는 만큼 누계를 더하고 (바퀴가 바뀌어 0으로 돌아가면 지난 바퀴 남은 몫 + 새 진행도 → 안 튐) 땅 거리는 계획 위 그 누계 자리
func set_state(route: String, m: float, progress := 0.0, places := 0, p := "drive", d := 0, incident := "", chain := PackedByteArray()) -> void:
	var reduce: bool = Prefs.get_value("ui/reduce_motion")
	mult = minf(m, 1.0) if reduce else m
	leg_len = Road.leg_length(Road.map(route)["lap"] * Feel.SIDE_GROUND_PX, places, mult, m)
	if (p == "stop" or p == "incident") and not (phase == "stop" or phase == "incident"):
		_stop_t = 0.0
	phase = p
	delivery = d
	_chain = chain
	var dp := 0.0
	if _p >= 0.0:
		dp = progress - _p if progress >= _p else _n + 1.0 - _p + progress
	_p = progress
	_n = places
	_g += dp
	ideal += dp * leg_len
	_follow((1.0 if reduce else Feel.ROAD_FLOW_CAP) / Road.flow_mult(mult))
	acts = Road.acts(mult, p, d, incident, route, _chain_left > 0.0)


## 연속 배송 이벤트: 기사가 옆집(다음 문)까지 뛰어갔다 옴
func chain_run() -> void:
	_chain_left = Feel.CHAIN_RUN_SECONDS
	if not acts.has("chain"):
		acts.append("chain")


## 땅 거리 = 지금 계획 위 (진행 누계로 곧게). 설 곳에 닿으면 그 자리에서 다음 계획 (한 번에 여러 곳을 지나도 차례로),
## 구간 길이가 바뀌면 (단계·노선·움직임 줄이기) 지금 자리에서 다시 → 안 튐. stretch = 화면 흐름 상한까지 남은 배수
func _follow(stretch: float) -> void:
	var eps := 0.000001   # 진행 누계는 소수 더하기라 설 곳에 아주 조금 모자랄 수 있음 → 닿은 것으로
	if plan.is_empty() or (_g < plan[2] - eps and absf(leg_len - plan[4]) > plan[4] * 0.01):
		plan = _plan_from(_g, travel, stretch)
	var guard := 0
	while _g >= plan[2] - eps and guard < 1000:
		last_stop = [plan[2], plan[3], plan[5]]
		plan = _plan_from(plan[2], plan[3], stretch)
		guard += 1
	travel = lerpf(plan[1], plan[3], (_g - plan[0]) / (plan[2] - plan[0]))


## 진행 누계 g0, 땅 x0에서 다음 서는 곳까지: [g0, x0, g1, x1, 구간 길이, 문에 서나, stretch]
func _plan_from(g0: float, x0: float, stretch: float) -> Array:
	var q := _p - (_g - g0)   # 계획 시작 자리의 이번 바퀴 진행
	if absf(q - roundf(q)) < 0.000001:
		q = roundf(q)
	var g1 := g0 + next_stop(q, _n, _chain) - q
	var want := (g1 - g0) * leg_len
	var x1 := x0 + want
	var door := false
	for t: float in door_travels(x0 + want * Feel.SIDE_DOOR_SHRINK, x0 + want * minf(stretch, Feel.SIDE_DOOR_STRETCH)):
		if not door or absf(t - x0 - want) < absf(x1 - x0 - want):
			x1 = t
			door = true
	return [g0, x0, g1, x1, leg_len, door, stretch]


## 진행 q 다음에 서는 곳 (이번 바퀴 진행 값): 연속 배송으로 건너뛰는 곳은 안 섬, 이번 바퀴에 더 없으면 다음 바퀴 1번 = n + 2
## (다음 바퀴 연속 배송은 아직 모름 → 섬). q가 음수(큰 걸음으로 지난 바퀴에서 계획)면 이번 바퀴 1번
static func next_stop(q: float, n: int, chain: PackedByteArray) -> float:
	var h := 1 if q < 0.0 else floori(q) + 1
	while h <= n and h <= chain.size() and chain[h - 1] == 1:
		h += 1
	return float(h) if h <= n else n + 2.0


## 문이 오는 트럭 옆 x (캔버스)
func door_x() -> float:
	var r := truck_rect()
	return r.position.x + r.size.x * Feel.SIDE_DOOR_AT


## 땅 거리 a 초과 ~ b 이하에서 집 줄의 문이 트럭 옆(door_x)에 오는 땅 거리들 (흐른 칸 = 내림(땅 × 빠르기)이라 + 0.5칸)
func door_travels(a: float, b: float) -> Array:
	var row := _layer("row")
	var v: float = row[1]
	var w := _piece_w(row)
	var at := door_x()
	var out := []
	for k in range(floori((a * v + at) / w) - 1, floori((b * v + at) / w) + 1):
		var pc := layer_piece(row, k)
		for d: Vector2 in doors(pc[0], pc[1], row[3]):
			var t := (k * w + d.x - at + 0.5) / v
			if t > a and t <= b:
				out.append(t)
	return out


## 조각 그림 img(섞기 번호 pick)의 문 자리들 (조각 왼쪽 위 기준, 문 가운데 아래). manifest "doors" ([x, y] = 그림 안, 또는 x만 = 그림 아래 끝)가 먼저,
## 그림만 있으면 Feel.SIDE_DOORS (캔버스 y), 그림이 없으면 도형 집의 문. 사이 구간처럼 집이 없는 조각은 빈 목록 (manifest 빈 목록 그대로)
func doors(img: String, pick: int, shape: Array) -> Array:
	var e: Dictionary = man["files"].get(img, {})
	var top := _top(img, shape)
	var out := []
	if e.get("doors") is Array:
		var t := tex(img)
		var h: float = e.get("h", t.get_height() if t != null else shape[1] - shape[0])
		for d in e["doors"]:
			if d is Array and d.size() >= 2:
				out.append(Vector2(d[0], d[1]))
			elif d is float:
				out.append(Vector2(d, h))
		return out
	if tex(img) != null:
		for d: Array in Feel.SIDE_DOORS.get(img, []):
			out.append(Vector2(d[0], d[1] - top))
		return out
	for i in Feel.SIDE_HOUSES:
		out.append(Vector2(_house_x(i, pick) + Feel.SIDE_HOUSE_SIZE.x / 2.0, shape[1] - shape[0] - 6.0))
	return out


## 도형 집 i의 벽 왼쪽 (조각 안 x)
func _house_x(i: int, pick: int) -> float:
	return float(Feel.BIG_CANVAS.x) * i / Feel.SIDE_HOUSES + Feel.SIDE_HOUSE_X0 + Feel.SIDE_HOUSE_JITTER * pick


## 조각 위 낱개 [[낱개 그림 이름, 조각 왼쪽 위 기준 발 자리 (가운데 아래)], …]. manifest "spots" ({종류: [x, y] 또는 [[x, y], …]}, 그림 안 자리)가 먼저,
## 없으면 Feel.SIDE_PROPS (캔버스 y. 그림이 없으면 "shape" 줄 → 마을 낱개 SIDE_PROP_KINDS). 종류 이름이 "cat"처럼 짧으면 마을 앞글자를 붙임
func props(img: String, shape: Array) -> Array:
	var village := img.get_slice("_", 0)
	var kinds: Dictionary = Feel.SIDE_PROP_KINDS.get(village, {})
	var e: Dictionary = man["files"].get(img, {})
	var out := []
	if e.get("spots") is Dictionary:
		for k: String in e["spots"]:
			var list = e["spots"][k]
			if list is Array and not list.is_empty() and not list[0] is Array:
				list = [list]
			for s in list:
				if s is Array and s.size() >= 2:
					out.append([kinds.get(k, k if k.contains("_") else village + "_" + k), Vector2(s[0], s[1])])
		return out
	var top := _top(img, shape)
	for p: Array in Feel.SIDE_PROPS.get(img if tex(img) != null else "shape", []):
		var name: String = kinds.get(p[0], p[0]) if tex(img) == null else p[0]
		if Feel.SIDE_PROP_SHAPES.has(name):
			out.append([name, Vector2(p[1], p[2] - top)])
	return out


func _process(delta: float) -> void:
	var real := delta / Engine.time_scale if Engine.time_scale > 0.0 else delta
	_t += real
	_stop_t += real
	_chain_left = maxf(0.0, _chain_left - real)
	queue_redraw()


## 조각 섞기: k번째 조각이 그림 몇 번인가 (0 ~ n − 1). n개 한 묶음씩 섞고 (씨앗 + 묶음 번호), 묶음 첫 조각이 앞 묶음 끝과 같으면 둘째와 바꿈
## → 무작위 순서인데 같은 조각이 바로 이어 나오지 않음. k만으로 정해져서 몇 번을 다시 그려도 같음. 둘이면 번갈아, 하나면 늘 0
static func piece(seed: int, k: int, n: int) -> int:
	if n <= 2:
		return posmod(k + seed, n) if n == 2 else 0
	var b := floori(float(k) / n)
	var bag := _bag(seed, b, n)
	if bag[0] == _bag(seed, b - 1, n)[n - 1]:
		bag[0] = bag[1]
		bag[1] = _bag(seed, b - 1, n)[n - 1]
	return bag[posmod(k, n)]


static func _bag(seed: int, b: int, n: int) -> Array:
	var rng := RandomNumberGenerator.new()
	rng.seed = hash([seed, b])
	var out := range(n)
	for i in range(n - 1, 0, -1):
		var j := rng.randi_range(0, i)
		var t = out[i]
		out[i] = out[j]
		out[j] = t
	return out


## 층 layer의 k번째 조각 [그림 이름, 섞기 번호]
func layer_piece(layer: Array, k: int) -> Array:
	var names: Array = layer[2]
	var pick := piece(shuffle_seed + String(layer[0]).hash(), k, names.size())
	return [names[pick], pick]


func _layer(name: String) -> Array:
	for l: Array in Feel.SIDE_LAYERS:
		if l[0] == name:
			return l
	return []


## 층 조각 폭 = 첫 그림 폭 (없으면 캔버스 폭)
## shortcut: 한 층의 조각은 다 첫 그림과 같은 폭이라고 봄 (그림 페인 = 화면 한 장 폭 480). 폭이 다른 조각이 생기면 조각마다 누적 자리로
func _piece_w(layer: Array) -> float:
	var first := tex(layer[2][0])
	return float(first.get_width()) if first != null else float(Feel.BIG_CANVAS.x)


func _draw() -> void:
	drawn.clear()
	layers_shown.clear()
	pieces_shown.clear()
	doors_shown.clear()
	props_shown.clear()
	fx_shown.clear()
	var props_here := []
	for layer: Array in Feel.SIDE_LAYERS:
		_draw_layer(layer, props_here)
		if layer[0] == "row":
			_draw_props(props_here)
		elif layer[0] == "road":
			var door := _stop_door()
			var r := _truck_at()
			_draw_behind(r, door)
			_draw_truck(r)
			_draw_over(r, door)
	if acts.has("speed_lines"):   # 단계 2+: 화면을 가로지르는 줄 (왼쪽으로)
		var cycle := Feel.FX_CYCLE / maxf(Road.flow(mult, phase, delivery), 0.001)
		for k in Feel.SPEED_LINES * 2:
			var f := fmod(_t / cycle * 1.5 + float(k) / (Feel.SPEED_LINES * 2), 1.0)
			var y := 20.0 + (Feel.BIG_CANVAS.y - 40.0) * (k + 0.5) / (Feel.SPEED_LINES * 2)
			_rect(Rect2(Feel.BIG_CANVAS.x * (1.0 - f), y, 40.0, 1.0), Feel.COLOR_SPEED_LINE)
		fx_shown.append(["speed_lines"])


## 층 하나: 흐른 칸 = 땅 거리 × 빠르기 (정수로 내림 → 그림이 칸에 맞음). 조각 폭마다 한 장, 그림이 여럿이면 섞어서.
## 집 줄이면 조각마다 문 자리(doors_shown)와 얹을 낱개(props_here)를 모음
func _draw_layer(layer: Array, props_here: Array) -> void:
	var name: String = layer[0]
	var shape: Array = layer[3]
	var off := floorf(travel * layer[1])
	var w := _piece_w(layer)
	layers_shown.append([name, layer[1], off, _top(layer[2][0], shape)])
	for k in range(floori(off / w), floori((off + Feel.BIG_CANVAS.x - 1.0) / w) + 1):
		var pc := layer_piece(layer, k)
		var img: String = pc[0]
		var at := Vector2(k * w - off, _top(img, shape))
		var t := tex(img)
		var r: Rect2
		if t != null:
			r = Rect2(at, t.get_size())
			_texture(t, r)
			drawn[dir + img + ".png"] = true
		else:
			r = Rect2(at.x, shape[0], w, shape[1] - shape[0])
			_shape(name, r, shape[2], pc[1])
			drawn["shape:" + name] = true
		pieces_shown.append([name, k, img, r])
		if name == "row":
			for d: Vector2 in doors(img, pc[1], shape):
				doors_shown.append(at + d)
			for p: Array in props(img, shape):
				props_here.append([p[0], at + p[1], k])


## 그림 위 y: manifest가 먼저, 없으면 도형 위 y
func _top(img: String, shape: Array) -> float:
	return float(man["files"].get(img, {}).get("y", shape[0]))


## 그림이 없을 때 층 도형 (조각 r 안. 흐르는 게 보이게 산·집·점선·울타리. 간격은 480을 나눠 떨어져서 조각 이음매에서 안 튐)
func _shape(name: String, r: Rect2, color: Color, pick: int) -> void:
	match name:
		"mountain":   # 산 셋 (양옆 조각과 겹쳐도 조각마다 같아서 이어짐)
			for i in 3:
				var x := r.position.x + r.size.x * (i + 0.5) / 3.0
				_poly(PackedVector2Array([Vector2(x - 110.0, r.end.y), Vector2(x, r.position.y + 14.0 * (i % 2)), Vector2(x + 110.0, r.end.y)]), color)
		"row":   # 돌담 + 집 (조각 번호대로 색·자리가 달라서 섞이는 게 보임). 문 = doors()와 같은 자리
			_rect(Rect2(r.position.x, r.end.y - 12.0, r.size.x, 12.0), color)
			var s := Feel.SIDE_HOUSE_SIZE
			for i in Feel.SIDE_HOUSES:
				var x := r.position.x + _house_x(i, pick)
				var wall := Rect2(x, r.end.y - 6.0 - s.y, s.x, s.y)
				_rect(wall, Feel.COLOR_SIDE_HOUSE[pick % Feel.COLOR_SIDE_HOUSE.size()])
				_poly(PackedVector2Array([Vector2(x - 6.0, wall.position.y), Vector2(x + s.x / 2.0, wall.position.y - 24.0), Vector2(x + s.x + 6.0, wall.position.y)]), Feel.COLOR_SIDE_ROOF)
				_rect(Rect2(x + s.x / 2.0 - 6.0, wall.end.y - 18.0, 12.0, 18.0), Feel.COLOR_SIDE_FENCE)
		"road":   # 연석 → 아스팔트 → 가운데 점선 (길 숫자대로)
			_rect(Rect2(r.position.x, road["road_y"], r.size.x, road["road_bottom"] - road["road_y"]), Feel.COLOR_SIDE_CURB)
			_rect(Rect2(r.position.x, road["asphalt_top"], r.size.x, road["asphalt_bottom"] - road["asphalt_top"]), color)
			for x in range(0, int(r.size.x), int(Feel.SIDE_DASH_EVERY)):
				_rect(Rect2(r.position.x + x, road["dash_y"] - Feel.SIDE_DASH.y / 2.0, Feel.SIDE_DASH.x, Feel.SIDE_DASH.y), Feel.COLOR_SIDE_DASH)
		"front":   # 풀 + 나무 울타리
			_rect(r, color)
			_rect(Rect2(r.position.x, r.position.y + 14.0, r.size.x, 3.0), Feel.COLOR_SIDE_FENCE)
			for x in range(0, int(r.size.x), int(Feel.SIDE_FENCE_EVERY)):
				_rect(Rect2(r.position.x + x, r.position.y + 8.0, 4.0, 22.0), Feel.COLOR_SIDE_FENCE)
		_:   # 하늘·먼 마을·바탕 들판 = 색 띠
			_rect(r, color)


## 낱개 (집 줄 조각 위, 이웃 조각에 안 가려지게 조각을 다 그린 뒤): 그림 (없으면 도형), 발 = 자리. 한 번 초의 반 동안 1칸 들썩 (조각마다 박자 다르게)
func _draw_props(list: Array) -> void:
	var still: bool = Prefs.get_value("ui/reduce_motion")
	for p: Array in list:
		var name: String = p[0]
		var motion: Array = Feel.SIDE_PROP_MOTION.get(name, [Vector2.ZERO, 1.0])
		var moved: Vector2 = Vector2.ZERO if still or fmod(_t + 0.37 * p[2], motion[1]) < motion[1] / 2.0 else motion[0]
		var t := tex(name)
		var size: Vector2 = t.get_size() if t != null else Feel.SIDE_PROP_SHAPES[name][0]
		var r := Rect2(p[1] - Vector2(floorf(size.x / 2.0), size.y) + moved, size)
		if t != null:
			_texture(t, r)
			drawn[dir + name + ".png"] = true
		else:
			_rect(r, Feel.SIDE_PROP_SHAPES[name][1])
			drawn["shape:" + name] = true
		props_shown.append([name, r, moved])


## 지금 선 곳(또는 다음에 설 곳)의 문: 트럭 옆에 가장 가까운 화면 속 문 (문 없는 자리에 섰으면 가장 가까운 문, 문이 하나도 없으면 트럭 옆 집 줄 아래 끝)
func _stop_door() -> Vector2:
	var at := door_x()
	var best := Vector2(at, _layer("row")[3][1])
	var found := false
	for d: Vector2 in doors_shown:
		if not found or absf(d.x - at) < absf(best.x - at):
			best = d
			found = true
	return best


## 이번에 그릴 트럭 자리 = truck_rect + 달리는 동안 1칸 통통 (움직임 줄이기면 안 함)
func _truck_at() -> Rect2:
	var r := truck_rect()
	if acts.has("exhaust") and not Prefs.get_value("ui/reduce_motion") and fmod(_t, Feel.SIDE_BOUNCE_SECONDS) >= Feel.SIDE_BOUNCE_SECONDS / 2.0:
		r.position.y -= 1.0
		fx_shown.append(["bounce"])
	return r


## 트럭 그림 사각형 (캔버스 좌표): 왼쪽 끝 SIDE_TRUCK_X, 바퀴 바닥(그림 아래 투명 줄 뺌) = 길 숫자 wheel_y_own (아래쪽 차선)
func truck_rect() -> Rect2:
	var t := tex(Feel.SIDE_TRUCK)
	if t == null:
		var size := Vector2(Feel.TRUCK_SIZE.x, Truck.body_height()) * Feel.SIDE_TRUCK_SHAPE_SCALE
		return Rect2(Vector2(Feel.SIDE_TRUCK_X, roundf(road["wheel_y_own"] - size.y)), size)
	if not _lift.has(t):
		_lift[t] = t.get_height() - t.get_image().get_used_rect().end.y
	return Rect2(Vector2(Feel.SIDE_TRUCK_X, road["wheel_y_own"] - t.get_height() + _lift[t]), t.get_size())


## 트럭: 그림이 없으면 옆모습 도형 (Truck.body_shapes + 바퀴 둘, 짐칸 색·랩핑은 보이는 트럭 것)
func _draw_truck(r: Rect2, tint := Color.WHITE) -> void:
	var t := tex(Feel.SIDE_TRUCK)
	if t != null:
		_texture(t, r, tint)
		drawn[dir + Feel.SIDE_TRUCK + ".png"] = true
		if tint == Color.WHITE:
			truck_drawn = r
		return
	drawn["shape:truck"] = true
	if tint != Color.WHITE:   # 잔상: 도형은 네모 하나
		_rect(r, Color(Feel.COLOR_AFTERIMAGE, tint.a))
		return
	truck_drawn = r
	var k := Feel.SIDE_TRUCK_SHAPE_SCALE
	var to := Transform2D(0.0, Vector2(k, k), 0.0, r.position)
	for s: Array in Truck.body_shapes(1, box_color, wrap):
		_poly(to * (s[0] as PackedVector2Array), s[1])
	for x: float in [0.22, 0.78]:
		_circle(to * Vector2(Feel.TRUCK_SIZE.x * x, Feel.TRUCK_SIZE.y + Feel.WHEEL_RADIUS * 0.6), Feel.WHEEL_RADIUS * k, Feel.COLOR_WHEEL)


## 트럭보다 먼저 (= 뒤에): 잔상·배기 연기·빛줄기, 길 건너 문으로 가는 기사 (트럭 뒤로 지나감), 돌발 (펑크 타이어·쉬는 기사)
func _draw_behind(r: Rect2, door: Vector2) -> void:
	var ground: float = road["wheel_y_own"]
	if acts.has("light_streak"):   # 단계 3: 미등에서 화면 왼쪽 끝으로
		var y := ground + Feel.SIDE_TAIL_LIGHT.y
		_rect(Rect2(0.0, y - Feel.LIGHT_STREAK_WIDTH / 2.0, r.position.x + Feel.SIDE_TAIL_LIGHT.x, Feel.LIGHT_STREAK_WIDTH), Feel.COLOR_LIGHT_STREAK)
		fx_shown.append(["light_streak"])
	if acts.has("afterimage"):   # 단계 2+: 뒤(왼쪽)로 흐린 잔상
		for k in range(Feel.AFTERIMAGES, 0, -1):
			_draw_truck(Rect2(r.position - Vector2(Feel.AFTERIMAGE_GAP * 2.0 * k, 0.0), r.size), Color(1, 1, 1, Feel.AFTERIMAGE_ALPHA / k))
		fx_shown.append(["afterimage"])
	if acts.has("exhaust") and not Prefs.get_value("ui/reduce_motion"):   # 배기구에서 뒤·위로 퍼지는 연기
		for k in Feel.EXHAUST_PUFFS:
			var f := fmod(_t / Feel.EXHAUST_SECONDS + float(k) / Feel.EXHAUST_PUFFS, 1.0)
			var c := Feel.COLOR_SMOKE
			c.a *= 0.6 * (1.0 - f)
			var at := Vector2(r.position.x + Feel.SIDE_EXHAUST.x - 14.0 * f, ground + Feel.SIDE_EXHAUST.y - 6.0 * f)
			_circle(at, 1.5 + 3.0 * f, c)
			fx_shown.append(["smoke", at])
	var out := Vector2(r.end.x, ground) + Feel.SIDE_DRIVER_FROM   # 기사가 내리는 곳 (운전석 옆)
	if acts.has("walk"):   # 배달 모습 0: 서서 기사가 문 앞까지 갔다 옴 (곧게)
		var p := fmod(_stop_t, Feel.WALK_SECONDS) / Feel.WALK_SECONDS
		_driver(out.lerp(door, 1.0 - absf(1.0 - 2.0 * p)))
	if _chain_left > 0.0:   # 연속 배송: 문에서 옆집(오른쪽 다음 문)까지 뛰어갔다 옴
		var next := door
		for d: Vector2 in doors_shown:
			if d.x > door.x + 4.0 and (next == door or d.x < next.x):
				next = d
		var k := 1.0 - absf(1.0 - 2.0 * (1.0 - _chain_left / Feel.CHAIN_RUN_SECONDS))
		_driver(door.lerp(next, k))
		fx_shown.append(["chain", door, next])
	if acts.has("flat"):   # 펑크: 뒷바퀴 뒤에 타이어, 기사가 쪼그려 앉음
		_circle(Vector2(r.position.x - 8.0, ground - Feel.SPARE_TIRE_RADIUS), Feel.SPARE_TIRE_RADIUS, Feel.COLOR_WHEEL)
		_driver(Vector2(r.position.x - 2.0, ground + roundf(sin(_t * 8.0))))
		fx_shown.append(["flat"])
	if acts.has("rest"):   # 졸음: 트럭 앞에 서서 쉼 (말풍선 글자는 town이 원래 해상도 층에)
		_driver(Vector2(r.end.x + 6.0, ground))
		fx_shown.append(["rest"])


## 트럭 위에: 던지는·날리는 상자, 바람선 (단계 1+), 터보 불꽃 (단계 2+)
func _draw_over(r: Rect2, door: Vector2) -> void:
	var cycle := Feel.FX_CYCLE / maxf(Road.flow(mult, phase, delivery), 0.001)
	var from := Vector2(r.end.x - r.size.x * 0.3, r.position.y + 6.0)
	if acts.has("throw"):   # 배달 모습 1·2: 상자를 문 앞으로 휙
		_parcel(from, door, fmod(_stop_t, Feel.THROW_SECONDS) / Feel.THROW_SECONDS)
	if acts.has("fly"):   # 배달 모습 3: 안 서고 문과 그 옆으로 슝슝
		var p := fmod(_stop_t, Feel.FLY_SECONDS) / Feel.FLY_SECONDS
		for to: Vector2 in [door, Vector2(door.x + Feel.SIDE_HOUSE_SIZE.x, door.y)]:
			_parcel(from, to, p)
	if acts.has("wind"):   # 트럭 위·아래로 뒤로 흐르는 하얀 줄
		for k in Feel.WIND_LINES:
			var f := fmod(_t / cycle + float(k) / Feel.WIND_LINES, 1.0)
			var x := r.end.x - f * (r.size.x + 30.0)
			for y: float in [r.position.y - 3.0 - k * 3.0, road["wheel_y_own"] + 2.0 + k * 2.0]:
				_rect(Rect2(x, y, Feel.WIND_LINE_LENGTH, 1.0), Feel.COLOR_WIND)
		fx_shown.append(["wind"])
	if acts.has("turbo"):   # 배기구 불꽃
		var at := Vector2(r.position.x + Feel.SIDE_EXHAUST.x, road["wheel_y_own"] + Feel.SIDE_EXHAUST.y)
		_poly(PackedVector2Array([at + Vector2(0, -2), at + Vector2(-7 - 2.0 * sin(_t * 30.0), 0), at + Vector2(0, 2)]), Feel.COLOR_FLAME)
		fx_shown.append(["turbo"])


## 기사 (발 가운데 at): 몸 + 머리
func _driver(at: Vector2) -> void:
	var s := Feel.SIDE_DRIVER_SIZE
	_rect(Rect2(at.x - s.x / 2.0, at.y - s.y * 0.7, s.x, s.y * 0.7), Feel.COLOR_DRIVER)
	_circle(Vector2(at.x, at.y - s.y * 0.85), s.x * 0.45, Feel.COLOR_TRUNK)
	fx_shown.append(["driver", at])


## 상자가 from → to로 포물선 (p = 0~1)
func _parcel(from: Vector2, to: Vector2, p: float) -> void:
	var at := from.lerp(to, p) - Vector2(0, Feel.THROW_ARC * 4.0 * p * (1.0 - p))
	_rect(Rect2(at - Feel.SIDE_PARCEL_SIZE / 2.0, Feel.SIDE_PARCEL_SIZE), Feel.COLOR_PARCEL)
	fx_shown.append(["parcel", at, to])


# ---- 그리기 도우미: 미리보기면 log에 적음 ----

func _texture(t: Texture2D, r: Rect2, tint := Color.WHITE) -> void:
	draw_texture_rect(t, r, false, tint)
	if log != null:
		log.append(["tex", t, r, tint])


func _rect(r: Rect2, c: Color) -> void:
	draw_rect(r, c)
	if log != null:
		log.append(["rect", r, c])


func _poly(p: PackedVector2Array, c: Color) -> void:
	draw_colored_polygon(p, c)
	if log != null:
		log.append(["poly", p, c])


func _circle(at: Vector2, radius: float, c: Color) -> void:
	draw_circle(at, radius, c)
	if log != null:
		log.append(["circle", at, radius, c])
