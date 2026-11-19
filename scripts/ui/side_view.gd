## v11 옆 화면 (횡스크롤, docs/PROTOTYPE_V11.md · UI_PLAN 결정 로그 2026-11-19). 캔버스 480x270 한 장에 층을 다른 빠르기로 흘림
## (Feel.SIDE_LAYERS: 하늘 0.05 → 먼 산 → 먼 마을 → 바탕 들판·집 줄 0.8 → 길 1 → 트럭 → 앞쪽 1.3). 트럭은 왼쪽 3분의 1쯤 제자리, 배경이 왼쪽으로.
## 작은 창은 town.gd가 이 그림을 통째로 줄여 붙임 (같은 그림).
## 그림 = Feel.SIDE_DIR <이름>.png + manifest.json (자리 숫자는 manifest에서, 코드에 안 박음). 파일·manifest가 없으면 Feel 기본 자리·도형.
## 땅 거리 = (끝낸 구간 + 진행도) × 구간 길이 (Road.leg_length, v10c U14b와 같은 식): 3배 상한, 움직임 줄이기 1배, 서 있으면 멈춤.
## 아직 없음: 배달 문·조각을 문에 맞추기 (U2: piece가 조각 고르는 곳), 마을 바꾸기·지나가는 차 (U3: 차는 트럭 뒤·앞쪽 층 앞에).
## 그리기만 한다. 계산은 town.set_drive가 넘긴 값(Trip)만 씀
extends Node2D

const Feel = preload("res://scripts/ui/feel.gd")
const Prefs = preload("res://scripts/ui/prefs.gd")
const Road = preload("res://scripts/ui/road.gd")
const Truck = preload("res://scripts/ui/truck.gd")

var travel := 0.0        ## 땅 거리 (길 층 칸). set_state가 진행도가 는 만큼 더함
var leg_len := 0.0       ## 구간 하나 땅 길이 (칸. 0 = 아직 상태를 안 받음)
var mult := 1.0          ## 그리는 배수 (진짜 배수, 움직임 줄이기면 1까지)
var shuffle_seed := 0    ## 조각 섞기 씨앗 (연출용 난수, main이 켤 때마다 다르게)
var box_color := Feel.COLOR_TRUCK_BOX   ## 트럭 그림이 없을 때 도형 짐칸 색·랩핑 (보이는 트럭 것, town이 넣음)
var wrap := ""
var dir := Feel.SIDE_DIR ## 그림 폴더 (use_dir)
var man := {}            ## manifest: { "files": 그림 이름 → {w, h, y, …}, "road": 길 숫자 }
var road := {}           ## 길 숫자 (Feel.SIDE_ROAD 위에 manifest 값)
var drawn := {}          ## 이번 그림에 쓴 것: 그림 경로, 또는 도형이면 "shape:층" (확인용)
var layers_shown: Array = []   ## 층마다 [이름, 빠르기, 흐른 칸 (정수), 위 y], 그린 순서 (확인 ①⑤)
var pieces_shown: Array = []   ## 그린 조각마다 [층, 조각 번호 k, 그림 이름, Rect2] (확인 ③)
var log = null           ## 미리보기(tests/preview_side.gd)가 배열을 넣으면 그린 것을 ["tex"/"rect"/"poly"/"circle", …]로 적음
var _p := -1.0           ## 지금 구간 진행도 (Trip.lap_stop_progress. −1 = 아직 안 받음)
var _n := 0              ## 이번 바퀴 서는 곳 수 (Trip.stops)
var _tex := {}           ## 그림 이름 → Texture2D (없는 파일은 null). 파일마다 한 번만 읽음
var _lift := {}          ## 그림 → 아래 투명 줄 수 (트럭 바퀴 바닥 맞추기)


func _init() -> void:
	use_dir(Feel.SIDE_DIR)


## 그림 폴더 (<이름>.png + manifest.json). 확인 스크립트가 없는 폴더·시험 manifest로 바꿔 봄
func use_dir(d: String) -> void:
	dir = d
	man = read_manifest(d + "manifest.json")
	road = Feel.SIDE_ROAD.merged(man["road"], true)
	_tex.clear()
	_lift.clear()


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


## town.set_drive가 매 프레임 (보이는 트럭: 노선 Trip.route_id, 진짜 배수 Trip.speed_mult, 진행도 Trip.lap_stop_progress, 서는 곳 수 Trip.stops).
## 진행도가 는 만큼 땅 거리를 더함 (바퀴가 바뀌어 0으로 돌아가면 지난 바퀴 남은 몫 + 새 진행도 → 안 튐). 서 있으면 진행도가 안 늘어서 다 멈춤
func set_state(route: String, m: float, progress := 0.0, places := 0) -> void:
	mult = minf(m, 1.0) if Prefs.get_value("ui/reduce_motion") else m
	leg_len = Road.leg_length(Road.map(route)["lap"] * Feel.SIDE_GROUND_PX, places, mult, m)
	if _p >= 0.0:
		travel += (progress - _p if progress >= _p else _n + 1.0 - _p + progress) * leg_len
	_p = progress
	_n = places


func _process(_delta: float) -> void:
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


func _draw() -> void:
	drawn.clear()
	layers_shown.clear()
	pieces_shown.clear()
	for layer: Array in Feel.SIDE_LAYERS:
		_draw_layer(layer)
		if layer[0] == "road":
			_draw_truck()


## 층 하나: 흐른 칸 = 땅 거리 × 빠르기 (정수로 내림 → 그림이 칸에 맞음). 첫 그림 폭(없으면 캔버스 폭)마다 한 장, 그림이 여럿이면 섞어서.
## shortcut: 한 층의 조각은 다 첫 그림과 같은 폭이라고 봄 (그림 페인 = 화면 한 장 폭 480). 폭이 다른 조각이 생기면 조각마다 누적 자리로
func _draw_layer(layer: Array) -> void:
	var name: String = layer[0]
	var names: Array = layer[2]
	var shape: Array = layer[3]
	var off := floorf(travel * layer[1])
	var first := tex(names[0])
	var w := float(first.get_width()) if first != null else float(Feel.BIG_CANVAS.x)
	layers_shown.append([name, layer[1], off, _top(names[0], shape)])
	for k in range(floori(off / w), floori((off + Feel.BIG_CANVAS.x - 1.0) / w) + 1):
		var pick := piece(shuffle_seed + name.hash(), k, names.size())
		var img: String = names[pick]
		var at := Vector2(k * w - off, _top(img, shape))
		var t := tex(img)
		var r: Rect2
		if t != null:
			r = Rect2(at, t.get_size())
			_texture(t, r)
			drawn[dir + img + ".png"] = true
		else:
			r = Rect2(at.x, shape[0], w, shape[1] - shape[0])
			_shape(name, r, shape[2], pick)
			drawn["shape:" + name] = true
		pieces_shown.append([name, k, img, r])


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
		"row":   # 돌담 + 집 (조각 번호대로 색·자리가 달라서 섞이는 게 보임)
			_rect(Rect2(r.position.x, r.end.y - 12.0, r.size.x, 12.0), color)
			for i in Feel.SIDE_HOUSES:
				var x := r.position.x + r.size.x * i / Feel.SIDE_HOUSES + 30.0 + 24.0 * pick
				var wall := Rect2(x, r.end.y - 50.0, 64.0, 44.0)
				_rect(wall, Feel.COLOR_SIDE_HOUSE[pick % Feel.COLOR_SIDE_HOUSE.size()])
				_poly(PackedVector2Array([Vector2(x - 6.0, wall.position.y), Vector2(x + 32.0, wall.position.y - 24.0), Vector2(x + 70.0, wall.position.y)]), Feel.COLOR_SIDE_ROOF)
				_rect(Rect2(x + 26.0, wall.end.y - 18.0, 12.0, 18.0), Feel.COLOR_SIDE_FENCE)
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
func _draw_truck() -> void:
	var r := truck_rect()
	var t := tex(Feel.SIDE_TRUCK)
	if t != null:
		_texture(t, r)
		drawn[dir + Feel.SIDE_TRUCK + ".png"] = true
		return
	drawn["shape:truck"] = true
	var k := Feel.SIDE_TRUCK_SHAPE_SCALE
	var to := Transform2D(0.0, Vector2(k, k), 0.0, r.position)
	for s: Array in Truck.body_shapes(1, box_color, wrap):
		_poly(to * (s[0] as PackedVector2Array), s[1])
	for x: float in [0.22, 0.78]:
		_circle(to * Vector2(Feel.TRUCK_SIZE.x * x, Feel.TRUCK_SIZE.y + Feel.WHEEL_RADIUS * 0.6), Feel.WHEEL_RADIUS * k, Feel.COLOR_WHEEL)


# ---- 그리기 도우미: 미리보기면 log에 적음 ----

func _texture(t: Texture2D, r: Rect2) -> void:
	draw_texture_rect(t, r, false)
	if log != null:
		log.append(["tex", t, r])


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
